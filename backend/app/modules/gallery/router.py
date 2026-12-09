import uuid
from typing import Any

from fastapi import APIRouter, Depends, File, Form, Query, Request, Response, UploadFile, status
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.dependencies import get_cache, get_db, get_storage, require_roles
from app.core.exceptions import NotFoundError, ValidationDomainError
from app.integrations.cache import CacheService
from app.integrations.storage import LocalMediaStorage
from app.modules.audit.router import add_audit_log
from app.modules.gallery.models import GalleryItem
from app.modules.users.models import User
from app.utils.etag import envelope, respond_with_etag

router = APIRouter(prefix="/gallery", tags=["Gallery"])


def _serialize_gallery(g: GalleryItem) -> dict[str, Any]:
    return {
        "id": str(g.id),
        "category": g.category,
        "caption": g.caption,
        "src": g.image_url,
        "image_url": g.image_url,
        "thumbnail_url": g.thumbnail_url,
        "file_size_bytes": g.file_size_bytes,
        "created_at": g.created_at.isoformat(),
    }


@router.get("")
async def list_gallery(
    request: Request,
    category: str | None = Query(default=None, pattern="^(opening|matches|awards|venues)$"),
    limit: int = Query(default=60, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> Response:
    cache_key = f"cache:v1:gallery:list:{category or 'all'}:{limit}:{offset}"

    async def _load() -> dict[str, Any]:
        stmt = select(GalleryItem)
        count_stmt = select(func.count(GalleryItem.id))
        if category:
            stmt = stmt.where(GalleryItem.category == category)
            count_stmt = count_stmt.where(GalleryItem.category == category)

        total = (await db.scalar(count_stmt)) or 0
        rows = (
            await db.scalars(
                stmt.order_by(GalleryItem.created_at.desc(), GalleryItem.display_order.asc())
                .limit(limit)
                .offset(offset)
            )
        ).all()
        return {
            "items": [_serialize_gallery(g) for g in rows],
            "pagination": {
                "total": total,
                "limit": limit,
                "offset": offset,
                "has_more": (offset + limit) < total,
            },
        }

    cached = await cache.get_or_set_json(cache_key, 120, _load)
    return respond_with_etag(request, cached["items"], pagination=cached["pagination"], max_age=30)


@router.post("", status_code=status.HTTP_201_CREATED)
async def upload_gallery_photo(
    file: UploadFile = File(...),
    caption: str = Form(..., min_length=1, max_length=255),
    category: str = Form(default="matches"),
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
    storage: LocalMediaStorage = Depends(get_storage),
    cache: CacheService = Depends(get_cache),
) -> dict[str, Any]:
    if category not in {"opening", "matches", "awards", "venues"}:
        raise ValidationDomainError("Category must be one of: opening, matches, awards, venues")

    raw_bytes = await file.read()
    full_url, thumb_url, size_bytes = await storage.save_image(raw_bytes, subfolder="gallery")

    item = GalleryItem(
        category=category,
        caption=caption.strip(),
        image_url=full_url,
        thumbnail_url=thumb_url,
        file_size_bytes=size_bytes,
        mime_type="image/webp",
        uploaded_by=actor.id,
    )
    db.add(item)
    try:
        await db.flush()
        add_audit_log(
            db,
            action="GALLERY_PHOTO_UPLOADED",
            entity_type="gallery_item",
            entity_id=str(item.id),
            actor_user_id=actor.id,
            after_state={"category": category, "caption": item.caption},
        )
        await db.commit()
    except Exception:
        await db.rollback()
        await storage.delete_by_url(full_url, thumb_url)
        raise

    await db.refresh(item)
    await cache.invalidate_prefix("cache:v1:gallery:")
    return envelope(_serialize_gallery(item))


@router.delete("/{item_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_gallery_photo(
    item_id: uuid.UUID,
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
    storage: LocalMediaStorage = Depends(get_storage),
    cache: CacheService = Depends(get_cache),
) -> Response:
    item = await db.scalar(select(GalleryItem).where(GalleryItem.id == item_id))
    if item is None:
        raise NotFoundError("Gallery photo not found")

    full_url, thumb_url = item.image_url, item.thumbnail_url
    add_audit_log(
        db,
        action="GALLERY_PHOTO_DELETED",
        entity_type="gallery_item",
        entity_id=str(item.id),
        actor_user_id=actor.id,
        before_state={"caption": item.caption},
    )
    await db.delete(item)
    await db.commit()
    await storage.delete_by_url(full_url, thumb_url)
    await cache.invalidate_prefix("cache:v1:gallery:")
    return Response(status_code=status.HTTP_204_NO_CONTENT)
