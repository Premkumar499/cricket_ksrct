import uuid
from decimal import Decimal
from typing import Any

from fastapi import APIRouter, Depends, Query, Request, Response, status
from pydantic import BaseModel, ConfigDict, Field
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.dependencies import get_cache, get_db, require_roles
from app.core.exceptions import NotFoundError
from app.integrations.cache import CacheService
from app.modules.audit.router import add_audit_log
from app.modules.logistics.models import Accommodation, Contact, FoodSpot, TransportRoute
from app.modules.users.models import User
from app.utils.etag import envelope, respond_with_etag

router = APIRouter(prefix="/logistics", tags=["Logistics & Directory"])


# --- Accommodations ---
class AccommodationInput(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)

    name: str = Field(min_length=2, max_length=160)
    type: str = Field(default="Players Accommodation", max_length=64)
    address: str = Field(min_length=2, max_length=500)
    distance: str | None = Field(default="Near Campus", max_length=160)
    check_in: str | None = Field(default="12:00 PM", max_length=32)
    check_out: str | None = Field(default="11:00 AM", max_length=32)
    facilities: list[str] = Field(default_factory=lambda: ["Wi-Fi", "Attached Bathroom", "Hot Water"])
    contact: str | None = Field(default=None, max_length=160)
    image: str | None = Field(default=None, max_length=512)
    latitude: Decimal | None = None
    longitude: Decimal | None = None
    map_query: str | None = Field(default=None, max_length=255)


def _serialize_acc(a: Accommodation) -> dict[str, Any]:
    contact_str = (
        f"{a.contact_label}: {a.contact_phone}"
        if a.contact_label and a.contact_phone
        else (a.contact_phone or a.contact_label or "")
    )
    return {
        "id": str(a.id),
        "name": a.name,
        "type": a.accommodation_type,
        "address": a.address,
        "distance": a.distance_info or "On Campus",
        "checkIn": a.check_in_time or "12:00 PM",
        "checkOut": a.check_out_time or "11:00 AM",
        "facilities": a.facilities or [],
        "contact": contact_str,
        "contact_phone": a.contact_phone,
        "image": a.image_url or "https://images.unsplash.com/photo-1555854877-bab0e564b8d5?auto=format&fit=crop&q=80&w=800",
        "coordinates": (
            {"lat": float(a.latitude), "lng": float(a.longitude)}
            if a.latitude is not None and a.longitude is not None
            else None
        ),
        "mapQuery": a.map_query,
    }


@router.get("/accommodations")
async def list_accommodations(
    request: Request,
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> Response:
    async def _load() -> list[dict[str, Any]]:
        rows = (
            await db.scalars(select(Accommodation).order_by(Accommodation.display_order.asc()))
        ).all()
        return [_serialize_acc(a) for a in rows]

    data = await cache.get_or_set_json("cache:v1:logistics:accommodations", 300, _load)
    return respond_with_etag(request, data, max_age=60)


@router.post("/accommodations", status_code=status.HTTP_201_CREATED)
async def create_accommodation(
    payload: AccommodationInput,
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> dict[str, Any]:
    max_order = (await db.scalar(select(func.max(Accommodation.display_order)))) or 0
    acc = Accommodation(
        name=payload.name,
        accommodation_type=payload.type,
        address=payload.address,
        distance_info=payload.distance,
        check_in_time=payload.check_in,
        check_out_time=payload.check_out,
        facilities=payload.facilities,
        contact_phone=payload.contact,
        image_url=payload.image,
        latitude=payload.latitude,
        longitude=payload.longitude,
        map_query=payload.map_query,
        display_order=max_order + 1,
    )
    db.add(acc)
    await db.flush()
    add_audit_log(db, action="ACCOMMODATION_CREATED", entity_type="accommodation", entity_id=str(acc.id), actor_user_id=actor.id)
    await db.commit()
    await db.refresh(acc)
    await cache.invalidate_prefix("cache:v1:logistics:accommodations")
    return envelope(_serialize_acc(acc))


@router.patch("/accommodations/{acc_id}")
async def update_accommodation(
    acc_id: uuid.UUID,
    payload: AccommodationInput,
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> dict[str, Any]:
    acc = await db.scalar(select(Accommodation).where(Accommodation.id == acc_id))
    if acc is None:
        raise NotFoundError("Accommodation not found")
    acc.name = payload.name
    acc.accommodation_type = payload.type
    acc.address = payload.address
    acc.distance_info = payload.distance
    acc.contact_label = None
    acc.contact_phone = payload.contact
    if payload.facilities:
        acc.facilities = payload.facilities
    if payload.image:
        acc.image_url = payload.image
    add_audit_log(db, action="ACCOMMODATION_UPDATED", entity_type="accommodation", entity_id=str(acc.id), actor_user_id=actor.id)
    await db.commit()
    await db.refresh(acc)
    await cache.invalidate_prefix("cache:v1:logistics:accommodations")
    return envelope(_serialize_acc(acc))


@router.delete("/accommodations/{acc_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_accommodation(
    acc_id: uuid.UUID,
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> Response:
    acc = await db.scalar(select(Accommodation).where(Accommodation.id == acc_id))
    if acc is None:
        raise NotFoundError("Accommodation not found")
    add_audit_log(db, action="ACCOMMODATION_DELETED", entity_type="accommodation", entity_id=str(acc.id), actor_user_id=actor.id)
    await db.delete(acc)
    await db.commit()
    await cache.invalidate_prefix("cache:v1:logistics:accommodations")
    return Response(status_code=status.HTTP_204_NO_CONTENT)


# --- Food Spots ---
class FoodSpotInput(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)

    category: str = Field(default="NEARBY_RESTAURANT", pattern="^(OFFICIAL_MEAL|NEARBY_RESTAURANT)$")
    name: str = Field(min_length=2, max_length=160)
    type: str | None = Field(default="Restaurant", max_length=64)
    cuisine: str | None = Field(default=None, max_length=160)
    time: str | None = Field(default=None, max_length=120)
    distance: str | None = Field(default="Near Venue", max_length=160)
    cost: str | None = Field(default=None, max_length=64)
    map_link: str | None = Field(default=None, max_length=512)


def _serialize_food(f: FoodSpot) -> dict[str, Any]:
    return {
        "id": str(f.id),
        "category": f.category,
        "name": f.name,
        "meal": f.name,
        "type": f.food_type or "Restaurant",
        "cuisine": f.cuisine_or_area or "",
        "time": f.timing_info,
        "venue": f.venue_or_distance or "",
        "distance": f.venue_or_distance or "Check Map",
        "cost": f.cost_display,
        "rating": float(f.rating) if f.rating is not None else 4.5,
        "mapLink": f.map_link or "https://maps.google.com",
    }


@router.get("/food-spots")
async def list_food_spots(
    request: Request,
    category: str | None = Query(default=None, pattern="^(OFFICIAL_MEAL|NEARBY_RESTAURANT)$"),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> Response:
    cache_key = f"cache:v1:logistics:food:{category or 'ALL'}"

    async def _load() -> list[dict[str, Any]]:
        stmt = select(FoodSpot)
        if category:
            stmt = stmt.where(FoodSpot.category == category)
        rows = (await db.scalars(stmt.order_by(FoodSpot.display_order.asc()))).all()
        return [_serialize_food(f) for f in rows]

    data = await cache.get_or_set_json(cache_key, 300, _load)
    return respond_with_etag(request, data, max_age=60)


@router.post("/food-spots", status_code=status.HTTP_201_CREATED)
async def create_food_spot(
    payload: FoodSpotInput,
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> dict[str, Any]:
    max_order = (await db.scalar(select(func.max(FoodSpot.display_order)))) or 0
    spot = FoodSpot(
        category=payload.category,
        name=payload.name,
        food_type=payload.type,
        cuisine_or_area=payload.cuisine,
        timing_info=payload.time,
        venue_or_distance=payload.distance,
        cost_display=payload.cost,
        map_link=payload.map_link,
        display_order=max_order + 1,
    )
    db.add(spot)
    await db.flush()
    add_audit_log(db, action="FOOD_SPOT_CREATED", entity_type="food_spot", entity_id=str(spot.id), actor_user_id=actor.id)
    await db.commit()
    await db.refresh(spot)
    await cache.invalidate_prefix("cache:v1:logistics:food")
    return envelope(_serialize_food(spot))


@router.patch("/food-spots/{spot_id}")
async def update_food_spot(
    spot_id: uuid.UUID,
    payload: FoodSpotInput,
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> dict[str, Any]:
    spot = await db.scalar(select(FoodSpot).where(FoodSpot.id == spot_id))
    if spot is None:
        raise NotFoundError("Food spot not found")
    spot.name = payload.name
    spot.category = payload.category
    spot.food_type = payload.type
    spot.cuisine_or_area = payload.cuisine
    spot.timing_info = payload.time
    spot.venue_or_distance = payload.distance
    spot.cost_display = payload.cost
    if payload.map_link is not None:
        spot.map_link = payload.map_link
    add_audit_log(db, action="FOOD_SPOT_UPDATED", entity_type="food_spot", entity_id=str(spot.id), actor_user_id=actor.id)
    await db.commit()
    await db.refresh(spot)
    await cache.invalidate_prefix("cache:v1:logistics:food")
    return envelope(_serialize_food(spot))


@router.delete("/food-spots/{spot_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_food_spot(
    spot_id: uuid.UUID,
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> Response:
    spot = await db.scalar(select(FoodSpot).where(FoodSpot.id == spot_id))
    if spot is None:
        raise NotFoundError("Food spot not found")
    add_audit_log(db, action="FOOD_SPOT_DELETED", entity_type="food_spot", entity_id=str(spot.id), actor_user_id=actor.id)
    await db.delete(spot)
    await db.commit()
    await cache.invalidate_prefix("cache:v1:logistics:food")
    return Response(status_code=status.HTTP_204_NO_CONTENT)


# --- Transport ---
class TransportInput(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)

    route: str = Field(min_length=2, max_length=160)
    description: str | None = Field(default=None, max_length=1000)
    mode: str | None = Field(default="College Bus", max_length=64)
    timings: list[str] = Field(default_factory=lambda: ["Available on request"])
    contact: str | None = Field(default=None, max_length=160)
    image: str | None = Field(default=None, max_length=512)


def _serialize_transport(t: TransportRoute) -> dict[str, Any]:
    contact_str = (
        f"{t.contact_name}: {t.contact_phone}"
        if t.contact_name and t.contact_phone
        else (t.contact_phone or t.contact_name or "")
    )
    return {
        "id": str(t.id),
        "category": t.category,
        "title": t.title,
        "route": t.title,
        "description": t.description or "",
        "mode": t.mode or "College Bus",
        "timings": t.timings or [],
        "fare_inr": t.fare_inr,
        "contact": contact_str,
        "contact_name": t.contact_name,
        "contact_phone": t.contact_phone,
        "image": t.image_url,
    }


@router.get("/transport")
async def list_transport(
    request: Request,
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> Response:
    async def _load() -> list[dict[str, Any]]:
        rows = (
            await db.scalars(select(TransportRoute).order_by(TransportRoute.display_order.asc()))
        ).all()
        return [_serialize_transport(t) for t in rows]

    data = await cache.get_or_set_json("cache:v1:logistics:transport", 300, _load)
    return respond_with_etag(request, data, max_age=60)


@router.post("/transport", status_code=status.HTTP_201_CREATED)
async def create_transport(
    payload: TransportInput,
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> dict[str, Any]:
    max_order = (await db.scalar(select(func.max(TransportRoute.display_order)))) or 0
    tr = TransportRoute(
        title=payload.route,
        description=payload.description or payload.route,
        mode=payload.mode,
        timings=payload.timings,
        contact_phone=payload.contact,
        image_url=payload.image,
        display_order=max_order + 1,
    )
    db.add(tr)
    await db.flush()
    add_audit_log(db, action="TRANSPORT_CREATED", entity_type="transport_route", entity_id=str(tr.id), actor_user_id=actor.id)
    await db.commit()
    await db.refresh(tr)
    await cache.invalidate_prefix("cache:v1:logistics:transport")
    return envelope(_serialize_transport(tr))


@router.patch("/transport/{tr_id}")
async def update_transport(
    tr_id: uuid.UUID,
    payload: TransportInput,
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> dict[str, Any]:
    tr = await db.scalar(select(TransportRoute).where(TransportRoute.id == tr_id))
    if tr is None:
        raise NotFoundError("Transport route not found")
    tr.title = payload.route
    if payload.description is not None:
        tr.description = payload.description
    tr.mode = payload.mode
    tr.contact_name = None
    tr.contact_phone = payload.contact
    if payload.timings:
        tr.timings = payload.timings
    add_audit_log(db, action="TRANSPORT_UPDATED", entity_type="transport_route", entity_id=str(tr.id), actor_user_id=actor.id)
    await db.commit()
    await db.refresh(tr)
    await cache.invalidate_prefix("cache:v1:logistics:transport")
    return envelope(_serialize_transport(tr))


@router.delete("/transport/{tr_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_transport(
    tr_id: uuid.UUID,
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> Response:
    tr = await db.scalar(select(TransportRoute).where(TransportRoute.id == tr_id))
    if tr is None:
        raise NotFoundError("Transport route not found")
    add_audit_log(db, action="TRANSPORT_DELETED", entity_type="transport_route", entity_id=str(tr.id), actor_user_id=actor.id)
    await db.delete(tr)
    await db.commit()
    await cache.invalidate_prefix("cache:v1:logistics:transport")
    return Response(status_code=status.HTTP_204_NO_CONTENT)


# --- Contacts (Organizing Committee, Support, Emergency, Ambulances, Hospitals) ---
@router.get("/contacts")
async def list_contacts(
    request: Request,
    category: str | None = Query(default=None),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> Response:
    cache_key = f"cache:v1:logistics:contacts:{category or 'ALL'}"

    async def _load() -> list[dict[str, Any]]:
        stmt = select(Contact)
        if category:
            stmt = stmt.where(Contact.category == category.upper())
        rows = (await db.scalars(stmt.order_by(Contact.display_order.asc()))).all()
        return [
            {
                "id": str(c.id),
                "category": c.category,
                "name": c.name,
                "role": c.role_or_type,
                "type": c.role_or_type,
                "location": c.affiliation_or_location or "",
                "affiliation": c.affiliation_or_location or "",
                "distance": c.distance_info or "",
                "phone": c.phone or "",
                "email": c.email,
                "mapLink": c.map_link,
                "available24x7": c.available_24x7,
                "is_highlighted": c.is_highlighted,
            }
            for c in rows
        ]

    data = await cache.get_or_set_json(cache_key, 300, _load)
    return respond_with_etag(request, data, max_age=60)
