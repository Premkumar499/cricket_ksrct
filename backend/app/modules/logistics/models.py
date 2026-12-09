import uuid
from decimal import Decimal

from sqlalchemy import Boolean, Index, Integer, Numeric, String, Text
from sqlalchemy.dialects.postgresql import JSONB, UUID
from sqlalchemy.orm import Mapped, mapped_column

from app.db.base import Base, TimestampMixin


class Accommodation(Base, TimestampMixin):
    __tablename__ = "accommodations"

    id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    name: Mapped[str] = mapped_column(String(160), nullable=False)
    accommodation_type: Mapped[str] = mapped_column(String(64), nullable=False)
    address: Mapped[str] = mapped_column(Text, nullable=False)
    distance_info: Mapped[str | None] = mapped_column(String(160), nullable=True)
    check_in_time: Mapped[str | None] = mapped_column(String(32), nullable=True)
    check_out_time: Mapped[str | None] = mapped_column(String(32), nullable=True)
    facilities: Mapped[list[str]] = mapped_column(JSONB, nullable=False, default=list)
    contact_label: Mapped[str | None] = mapped_column(String(160), nullable=True)
    contact_phone: Mapped[str | None] = mapped_column(String(64), nullable=True)
    image_url: Mapped[str | None] = mapped_column(String(512), nullable=True)
    latitude: Mapped[Decimal | None] = mapped_column(Numeric(11, 8), nullable=True)
    longitude: Mapped[Decimal | None] = mapped_column(Numeric(11, 8), nullable=True)
    map_query: Mapped[str | None] = mapped_column(String(255), nullable=True)
    display_order: Mapped[int] = mapped_column(Integer, nullable=False, default=0)


class FoodSpot(Base, TimestampMixin):
    __tablename__ = "food_spots"
    __table_args__ = (Index("ix_food_spots_category", "category", "display_order"),)

    id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    category: Mapped[str] = mapped_column(
        String(32), nullable=False, default="NEARBY_RESTAURANT"
    )  # OFFICIAL_MEAL or NEARBY_RESTAURANT
    name: Mapped[str] = mapped_column(String(160), nullable=False)
    food_type: Mapped[str | None] = mapped_column(String(64), nullable=True)
    cuisine_or_area: Mapped[str | None] = mapped_column(String(160), nullable=True)
    timing_info: Mapped[str | None] = mapped_column(String(120), nullable=True)
    venue_or_distance: Mapped[str | None] = mapped_column(String(160), nullable=True)
    cost_display: Mapped[str | None] = mapped_column(String(64), nullable=True)
    rating: Mapped[Decimal | None] = mapped_column(Numeric(2, 1), nullable=True)
    map_link: Mapped[str | None] = mapped_column(String(512), nullable=True)
    display_order: Mapped[int] = mapped_column(Integer, nullable=False, default=0)


class TransportRoute(Base, TimestampMixin):
    __tablename__ = "transport_routes"

    id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    category: Mapped[str] = mapped_column(String(32), nullable=False, default="STATION_PICKUP")
    title: Mapped[str] = mapped_column(String(160), nullable=False)
    description: Mapped[str | None] = mapped_column(Text, nullable=True)
    mode: Mapped[str | None] = mapped_column(String(64), nullable=True)
    timings: Mapped[list[str]] = mapped_column(JSONB, nullable=False, default=list)
    fare_inr: Mapped[int | None] = mapped_column(Integer, nullable=True)
    contact_name: Mapped[str | None] = mapped_column(String(160), nullable=True)
    contact_phone: Mapped[str | None] = mapped_column(String(64), nullable=True)
    image_url: Mapped[str | None] = mapped_column(String(512), nullable=True)
    display_order: Mapped[int] = mapped_column(Integer, nullable=False, default=0)


class Contact(Base, TimestampMixin):
    __tablename__ = "contacts"
    __table_args__ = (Index("ix_contacts_category_order", "category", "display_order"),)

    id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    category: Mapped[str] = mapped_column(
        String(40), nullable=False
    )  # PATRON | ORGANIZING_COMMITTEE | FUNCTIONAL_COMMITTEE | SUPPORT | EMERGENCY | AMBULANCE | HOSPITAL
    name: Mapped[str] = mapped_column(String(160), nullable=False)
    role_or_type: Mapped[str] = mapped_column(String(200), nullable=False)
    affiliation_or_location: Mapped[str | None] = mapped_column(String(255), nullable=True)
    distance_info: Mapped[str | None] = mapped_column(String(64), nullable=True)
    phone: Mapped[str | None] = mapped_column(String(80), nullable=True)
    email: Mapped[str | None] = mapped_column(String(160), nullable=True)
    map_link: Mapped[str | None] = mapped_column(String(512), nullable=True)
    available_24x7: Mapped[bool] = mapped_column(Boolean, nullable=False, default=False)
    is_highlighted: Mapped[bool] = mapped_column(Boolean, nullable=False, default=False)
    display_order: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
