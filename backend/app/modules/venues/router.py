import uuid
from decimal import Decimal
from typing import Any

from fastapi import APIRouter, Depends, File, Request, Response, UploadFile, status
from pydantic import BaseModel, ConfigDict, Field
from sqlalchemy import func, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.dependencies import get_cache, get_db, get_storage, require_roles
from app.core.exceptions import ConflictError, NotFoundError
from app.integrations.cache import CacheService
from app.integrations.storage import LocalMediaStorage
from app.modules.audit.router import add_audit_log
from app.modules.users.models import User
from app.modules.venues.models import Venue
from app.utils.etag import envelope, respond_with_etag

router = APIRouter(prefix="/venues", tags=["Venues"])


class VenueCreateInput(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)

    code: str | None = Field(default=None, max_length=16)
    name: str = Field(min_length=2, max_length=160)
    address: str = Field(min_length=2, max_length=500)
    description: str | None = Field(default=None, max_length=1000)
    distance_km: Decimal | None = Field(default=None, ge=0, le=500)
    map_link: str | None = Field(default=None, max_length=512)
    image_url: str | None = Field(default=None, max_length=512)
    facilities: list[str] = Field(default_factory=list)
    rules: list[str] = Field(default_factory=list)
    is_reserve: bool = False


class VenueUpdateInput(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)

    name: str | None = Field(default=None, min_length=2, max_length=160)
    address: str | None = Field(default=None, min_length=2, max_length=500)
    description: str | None = Field(default=None, max_length=1000)
    distance_km: Decimal | None = Field(default=None, ge=0, le=500)
    map_link: str | None = Field(default=None, max_length=512)
    image_url: str | None = Field(default=None, max_length=512)
    facilities: list[str] | None = None
    rules: list[str] | None = None
    is_reserve: bool | None = None


def _serialize_venue(v: Venue) -> dict[str, Any]:
    return {
        "id": str(v.id),
        "code": v.code,
        "name": v.name,
        "address": v.address,
        "description": v.description,
        "distance_km": float(v.distance_km) if v.distance_km is not None else None,
        "map_link": v.map_link,
        "mapLink": v.map_link,
        "image_url": v.image_url,
        "image": v.image_url,
        "facilities": v.facilities or [],
        "rules": v.rules or [],
        "is_reserve": v.is_reserve,
        "display_order": v.display_order,
    }


@router.get("")
async def list_venues(
    request: Request,
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> Response:
    async def _load() -> list[dict[str, Any]]:
        rows = (
            await db.scalars(select(Venue).order_by(Venue.display_order.asc(), Venue.code.asc()))
        ).all()
        return [_serialize_venue(v) for v in rows]

    data = await cache.get_or_set_json("cache:v1:venues:list", 300, _load)
    return respond_with_etag(request, data, max_age=30)


@router.post("", status_code=status.HTTP_201_CREATED)
async def create_venue(
    payload: VenueCreateInput,
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> dict[str, Any]:
    max_order = (await db.scalar(select(func.max(Venue.display_order)))) or 0
    code = payload.code or f"G{max_order + 1}"
    venue = Venue(
        code=code,
        name=payload.name,
        address=payload.address,
        description=payload.description,
        distance_km=payload.distance_km,
        map_link=payload.map_link,
        image_url=payload.image_url,
        facilities=payload.facilities,
        rules=payload.rules,
        is_reserve=payload.is_reserve,
        display_order=max_order + 1,
    )
    db.add(venue)
    try:
        await db.flush()
    except IntegrityError as exc:
        await db.rollback()
        raise ConflictError("DUPLICATE_VENUE", f"Venue code '{code}' already exists") from exc

    add_audit_log(
        db,
        action="VENUE_CREATED",
        entity_type="venue",
        entity_id=str(venue.id),
        actor_user_id=actor.id,
        after_state={"code": venue.code, "name": venue.name},
    )
    await db.commit()
    await db.refresh(venue)
    await cache.invalidate_prefix("cache:v1:venues:", "cache:v1:matches:")
    return envelope(_serialize_venue(venue))


@router.patch("/{venue_id}")
async def update_venue(
    venue_id: uuid.UUID,
    payload: VenueUpdateInput,
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> dict[str, Any]:
    venue = await db.scalar(select(Venue).where(Venue.id == venue_id))
    if venue is None:
        raise NotFoundError("Venue not found")

    for field in (
        "name",
        "address",
        "description",
        "distance_km",
        "map_link",
        "image_url",
        "facilities",
        "rules",
        "is_reserve",
    ):
        if field in payload.model_fields_set:
            setattr(venue, field, getattr(payload, field))

    add_audit_log(
        db,
        action="VENUE_UPDATED",
        entity_type="venue",
        entity_id=str(venue.id),
        actor_user_id=actor.id,
        after_state={"name": venue.name},
    )
    await db.commit()
    await db.refresh(venue)
    await cache.invalidate_prefix("cache:v1:venues:", "cache:v1:matches:")
    return envelope(_serialize_venue(venue))


@router.post("/{venue_id}/image")
async def upload_venue_image(
    venue_id: uuid.UUID,
    file: UploadFile = File(...),
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
    storage: LocalMediaStorage = Depends(get_storage),
    cache: CacheService = Depends(get_cache),
) -> dict[str, Any]:
    venue = await db.scalar(select(Venue).where(Venue.id == venue_id))
    if venue is None:
        raise NotFoundError("Venue not found")

    raw_bytes = await file.read()
    old_url = venue.image_url
    full_url, _, _ = await storage.save_image(raw_bytes, subfolder="venue")
    venue.image_url = full_url

    add_audit_log(
        db,
        action="VENUE_IMAGE_UPLOADED",
        entity_type="venue",
        entity_id=str(venue.id),
        actor_user_id=actor.id,
        after_state={"image_url": full_url},
    )
    await db.commit()
    await db.refresh(venue)
    if old_url:
        await storage.delete_by_url(old_url)
    await cache.invalidate_prefix("cache:v1:venues:")
    return envelope(_serialize_venue(venue))


@router.delete("/{venue_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_venue(
    venue_id: uuid.UUID,
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
    storage: LocalMediaStorage = Depends(get_storage),
    cache: CacheService = Depends(get_cache),
) -> Response:
    venue = await db.scalar(select(Venue).where(Venue.id == venue_id))
    if venue is None:
        raise NotFoundError("Venue not found")

    old_url = venue.image_url
    add_audit_log(
        db,
        action="VENUE_DELETED",
        entity_type="venue",
        entity_id=str(venue.id),
        actor_user_id=actor.id,
        before_state={"name": venue.name},
    )
    await db.delete(venue)
    try:
        await db.commit()
    except IntegrityError as exc:
        await db.rollback()
        raise ConflictError(
            "VENUE_IN_USE",
            "Cannot delete venue because it is referenced by existing matches or users.",
        ) from exc
    if old_url:
        await storage.delete_by_url(old_url)
    await cache.invalidate_prefix("cache:v1:venues:", "cache:v1:matches:")
    return Response(status_code=status.HTTP_204_NO_CONTENT)
