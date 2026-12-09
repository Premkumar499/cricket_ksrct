import uuid

from sqlalchemy import (
    Boolean,
    CheckConstraint,
    ForeignKey,
    Index,
    SmallInteger,
    String,
    UniqueConstraint,
)
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.db.base import Base, TimestampMixin


class Team(Base, TimestampMixin):
    __tablename__ = "teams"
    __table_args__ = (
        UniqueConstraint("tournament_id", "seed_number", name="uq_teams_tournament_seed"),
        UniqueConstraint("tournament_id", "name", name="uq_teams_tournament_name"),
        CheckConstraint("pool IN ('A', 'B', 'C', 'D')", name="ck_teams_pool"),
        CheckConstraint("seed_number BETWEEN 1 AND 512", name="ck_teams_seed_range"),
        Index("ix_teams_pool_seed", "tournament_id", "pool", "seed_number"),
    )

    id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    tournament_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("tournaments.id", ondelete="RESTRICT"),
        nullable=False,
    )
    seed_number: Mapped[int] = mapped_column(SmallInteger, nullable=False)
    name: Mapped[str] = mapped_column(String(200), nullable=False)
    short_name: Mapped[str] = mapped_column(String(16), nullable=False)  # Non-unique across 142 teams
    pool: Mapped[str] = mapped_column(String(2), nullable=False)
    state_name: Mapped[str | None] = mapped_column(String(64), nullable=True)
    logo_url: Mapped[str | None] = mapped_column(String(512), nullable=True)
    captain_name: Mapped[str | None] = mapped_column(String(120), nullable=True)
    manager_name: Mapped[str | None] = mapped_column(String(120), nullable=True)
    manager_phone: Mapped[str | None] = mapped_column(String(32), nullable=True)
    coach_name: Mapped[str | None] = mapped_column(String(120), nullable=True)

    players: Mapped[list["TeamPlayer"]] = relationship(
        "TeamPlayer",
        back_populates="team",
        cascade="all, delete-orphan",
        lazy="selectin",
    )


class TeamPlayer(Base, TimestampMixin):
    __tablename__ = "team_players"
    __table_args__ = (Index("ix_team_players_team_id", "team_id"),)

    id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    team_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("teams.id", ondelete="CASCADE"),
        nullable=False,
    )
    full_name: Mapped[str] = mapped_column(String(120), nullable=False)
    jersey_number: Mapped[int | None] = mapped_column(SmallInteger, nullable=True)
    playing_role: Mapped[str | None] = mapped_column(String(64), nullable=True)
    aiu_number_id: Mapped[str | None] = mapped_column(String(64), nullable=True)
    is_captain: Mapped[bool] = mapped_column(Boolean, nullable=False, default=False)

    team: Mapped["Team"] = relationship("Team", back_populates="players")
