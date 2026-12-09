import uuid
from typing import Any

from fastapi import APIRouter, Depends, Query, Request, Response, status
from pydantic import BaseModel, ConfigDict, Field
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.dependencies import get_cache, get_db, get_event_broker, require_roles
from app.core.exceptions import NotFoundError
from app.integrations.cache import CacheService
from app.modules.announcements.models import Announcement
from app.modules.audit.router import add_audit_log
from app.modules.events.broker import EventBroker
from app.modules.users.models import User
from app.utils.etag import envelope, respond_with_etag

router = APIRouter(prefix="/announcements", tags=["Announcements"])


class AnnouncementCreateInput(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)

    title: str = Field(min_length=2, max_length=200)
    message: str = Field(min_length=2, max_length=3000)
    type: str = Field(default="info", pattern="^(info|important|update)$")
    is_pinned: bool = False


class AnnouncementUpdateInput(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)

    title: str | None = Field(default=None, min_length=2, max_length=200)
    message: str | None = Field(default=None, min_length=2, max_length=3000)
    type: str | None = Field(default=None, pattern="^(info|important|update)$")
    is_pinned: bool | None = None
    is_published: bool | None = None


def _serialize_ann(a: Announcement) -> dict[str, Any]:
    return {
        "id": str(a.id),
        "title": a.title,
        "message": a.message,
        "type": a.announcement_type,
        "announcement_type": a.announcement_type,
        "is_pinned": a.is_pinned,
        "is_published": a.is_published,
        "timestamp": a.published_at.isoformat(),
        "published_at": a.published_at.isoformat(),
    }


@router.get("")
async def list_announcements(
    request: Request,
    ann_type: str | None = Query(default=None, alias="type", pattern="^(info|important|update)$"),
    limit: int = Query(default=30, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> Response:
    cache_key = f"cache:v1:announcements:list:{ann_type or 'all'}:{limit}:{offset}"

    async def _load() -> dict[str, Any]:
        stmt = select(Announcement).where(Announcement.is_published.is_(True))
        count_stmt = select(func.count(Announcement.id)).where(Announcement.is_published.is_(True))
        if ann_type:
            stmt = stmt.where(Announcement.announcement_type == ann_type)
            count_stmt = count_stmt.where(Announcement.announcement_type == ann_type)

        total = (await db.scalar(count_stmt)) or 0
        rows = (
            await db.scalars(
                stmt.order_by(Announcement.is_pinned.desc(), Announcement.published_at.desc())
                .limit(limit)
                .offset(offset)
            )
        ).all()
        return {
            "items": [_serialize_ann(a) for a in rows],
            "pagination": {
                "total": total,
                "limit": limit,
                "offset": offset,
                "has_more": (offset + limit) < total,
            },
        }

    cached = await cache.get_or_set_json(cache_key, 30, _load)
    return respond_with_etag(request, cached["items"], pagination=cached["pagination"], max_age=10)


@router.post("", status_code=status.HTTP_201_CREATED)
async def create_announcement(
    payload: AnnouncementCreateInput,
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
    broker: EventBroker = Depends(get_event_broker),
) -> dict[str, Any]:
    ann = Announcement(
        title=payload.title,
        message=payload.message,
        announcement_type=payload.type,
        is_pinned=payload.is_pinned,
        is_published=True,
        created_by=actor.id,
    )
    db.add(ann)
    await db.flush()
    add_audit_log(
        db,
        action="ANNOUNCEMENT_PUBLISHED",
        entity_type="announcement",
        entity_id=str(ann.id),
        actor_user_id=actor.id,
        after_state={"title": ann.title, "type": ann.announcement_type},
    )
    await db.commit()
    await db.refresh(ann)
    await cache.invalidate_prefix("cache:v1:announcements:")
    dto = _serialize_ann(ann)
    await broker.publish("announcement.published", dto)
    return envelope(dto)


@router.patch("/{ann_id}")
async def update_announcement(
    ann_id: uuid.UUID,
    payload: AnnouncementUpdateInput,
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
    broker: EventBroker = Depends(get_event_broker),
) -> dict[str, Any]:
    ann = await db.scalar(select(Announcement).where(Announcement.id == ann_id))
    if ann is None:
        raise NotFoundError("Announcement not found")

    if payload.title is not None:
        ann.title = payload.title
    if payload.message is not None:
        ann.message = payload.message
    if payload.type is not None:
        ann.announcement_type = payload.type
    if payload.is_pinned is not None:
        ann.is_pinned = payload.is_pinned
    if payload.is_published is not None:
        ann.is_published = payload.is_published

    add_audit_log(
        db,
        action="ANNOUNCEMENT_UPDATED",
        entity_type="announcement",
        entity_id=str(ann.id),
        actor_user_id=actor.id,
    )
    await db.commit()
    await db.refresh(ann)
    await cache.invalidate_prefix("cache:v1:announcements:")
    dto = _serialize_ann(ann)
    await broker.publish("announcement.updated", dto)
    return envelope(dto)


@router.delete("/{ann_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_announcement(
    ann_id: uuid.UUID,
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
    broker: EventBroker = Depends(get_event_broker),
) -> Response:
    ann = await db.scalar(select(Announcement).where(Announcement.id == ann_id))
    if ann is None:
        raise NotFoundError("Announcement not found")

    add_audit_log(
        db,
        action="ANNOUNCEMENT_DELETED",
        entity_type="announcement",
        entity_id=str(ann.id),
        actor_user_id=actor.id,
        before_state={"title": ann.title},
    )
    await db.delete(ann)
    await db.commit()
    await cache.invalidate_prefix("cache:v1:announcements:")
    await broker.publish("announcement.deleted", {"id": str(ann_id)})
    return Response(status_code=status.HTTP_204_NO_CONTENT)
