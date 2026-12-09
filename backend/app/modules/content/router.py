import uuid
from typing import Any

from fastapi import APIRouter, Depends, Request, Response
from pydantic import BaseModel, ConfigDict, Field
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.dependencies import get_cache, get_db, require_roles
from app.core.exceptions import NotFoundError
from app.integrations.cache import CacheService
from app.modules.audit.router import add_audit_log
from app.modules.content.models import QuickLink, RuleSection, TouristPlace
from app.modules.users.models import User
from app.utils.etag import envelope, respond_with_etag

router = APIRouter(prefix="/content", tags=["Rules, Quick Links & Places"])


class RuleSectionUpdateInput(BaseModel):
    model_config = ConfigDict(extra="forbid")

    title: str | None = Field(default=None, min_length=2, max_length=200)
    items: list[str] = Field(min_length=1)


class QuickLinkUpdateInput(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)

    label: str = Field(min_length=1, max_length=80)
    path: str = Field(min_length=1, max_length=200)


@router.get("/rules")
async def list_rules(
    request: Request,
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> Response:
    async def _load() -> list[dict[str, Any]]:
        rows = (await db.scalars(select(RuleSection).order_by(RuleSection.display_order.asc()))).all()
        return [
            {
                "id": r.slug,
                "uuid": str(r.id),
                "slug": r.slug,
                "title": r.title,
                "icon_name": r.icon_name,
                "items": r.items or [],
            }
            for r in rows
        ]

    data = await cache.get_or_set_json("cache:v1:content:rules", 300, _load)
    return respond_with_etag(request, data, max_age=60)


@router.patch("/rules/{slug}")
async def update_rule_section(
    slug: str,
    payload: RuleSectionUpdateInput,
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> dict[str, Any]:
    sec = await db.scalar(select(RuleSection).where(RuleSection.slug == slug))
    if sec is None:
        raise NotFoundError(f"Rule section '{slug}' not found")

    if payload.title is not None:
        sec.title = payload.title.strip()
    sec.items = [line.strip() for line in payload.items if line.strip()]
    add_audit_log(
        db,
        action="RULES_UPDATED",
        entity_type="rule_section",
        entity_id=sec.slug,
        actor_user_id=actor.id,
        after_state={"item_count": len(sec.items)},
    )
    await db.commit()
    await db.refresh(sec)
    await cache.invalidate_prefix("cache:v1:content:rules")
    return envelope(
        {
            "id": sec.slug,
            "uuid": str(sec.id),
            "slug": sec.slug,
            "title": sec.title,
            "icon_name": sec.icon_name,
            "items": sec.items,
        }
    )


@router.get("/quick-links")
async def list_quick_links(
    request: Request,
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> Response:
    async def _load() -> list[dict[str, Any]]:
        rows = (
            await db.scalars(
                select(QuickLink)
                .where(QuickLink.is_enabled.is_(True))
                .order_by(QuickLink.display_order.asc())
            )
        ).all()
        return [
            {
                "id": str(q.id),
                "label": q.label,
                "path": q.path,
                "iconName": q.icon_name,
                "color": q.color_classes,
                "section": q.section,
                "display_order": q.display_order,
            }
            for q in rows
        ]

    data = await cache.get_or_set_json("cache:v1:content:quick_links", 300, _load)
    return respond_with_etag(request, data, max_age=60)


@router.patch("/quick-links/{link_id}")
async def update_quick_link(
    link_id: uuid.UUID,
    payload: QuickLinkUpdateInput,
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> dict[str, Any]:
    link = await db.scalar(select(QuickLink).where(QuickLink.id == link_id))
    if link is None:
        raise NotFoundError("Quick link not found")

    link.label = payload.label
    link.path = payload.path
    add_audit_log(
        db,
        action="QUICK_LINK_UPDATED",
        entity_type="quick_link",
        entity_id=str(link.id),
        actor_user_id=actor.id,
        after_state={"label": link.label, "path": link.path},
    )
    await db.commit()
    await db.refresh(link)
    await cache.invalidate_prefix("cache:v1:content:quick_links")
    return envelope(
        {
            "id": str(link.id),
            "label": link.label,
            "path": link.path,
            "iconName": link.icon_name,
            "color": link.color_classes,
            "section": link.section,
        }
    )


@router.get("/places")
async def list_tourist_places(
    request: Request,
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> Response:
    async def _load() -> list[dict[str, Any]]:
        rows = (
            await db.scalars(select(TouristPlace).order_by(TouristPlace.display_order.asc()))
        ).all()
        return [
            {
                "id": str(p.id),
                "name": p.name,
                "location": p.location,
                "timings": p.timings,
                "description": p.description,
                "image": p.image_url,
                "mapLink": p.map_link,
            }
            for p in rows
        ]

    data = await cache.get_or_set_json("cache:v1:content:places", 600, _load)
    return respond_with_etag(request, data, max_age=120)
