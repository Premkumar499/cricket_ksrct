import uuid
from datetime import date, datetime
from typing import Any

from sqlalchemy import Boolean, CheckConstraint, Date, DateTime, String
from sqlalchemy.dialects.postgresql import JSONB, UUID
from sqlalchemy.orm import Mapped, mapped_column

from app.db.base import Base, TimestampMixin


class Tournament(Base, TimestampMixin):
    __tablename__ = "tournaments"
    __table_args__ = (
        CheckConstraint("end_date >= start_date", name="ck_tournaments_date_range"),
    )

    id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    slug: Mapped[str] = mapped_column(String(80), unique=True, nullable=False, index=True)
    name: Mapped[str] = mapped_column(String(200), nullable=False)
    organizing_university: Mapped[str] = mapped_column(String(200), nullable=False)
    host_institution: Mapped[str] = mapped_column(String(200), nullable=False)
    location: Mapped[str] = mapped_column(String(200), nullable=False)
    start_date: Mapped[date] = mapped_column(Date, nullable=False)
    end_date: Mapped[date] = mapped_column(Date, nullable=False)
    countdown_target: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)
    whatsapp_group_url: Mapped[str | None] = mapped_column(String(512), nullable=True)
    overs_by_stage: Mapped[dict[str, Any]] = mapped_column(
        JSONB,
        nullable=False,
        default=lambda: {"POOL": 20, "PQ": 20, "QF": 30, "SF": 50, "LSF": 50, "FINALS": 50},
    )
    is_active: Mapped[bool] = mapped_column(Boolean, nullable=False, default=True)
