import uuid
from datetime import date, datetime, time
from decimal import Decimal

from sqlalchemy import (
    CheckConstraint,
    Date,
    DateTime,
    ForeignKey,
    Index,
    Integer,
    Numeric,
    SmallInteger,
    String,
    Time,
    UniqueConstraint,
    func,
    text,
)
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.db.base import Base, TimestampMixin
from app.modules.teams.models import Team
from app.modules.venues.models import Venue


class Match(Base, TimestampMixin):
    __tablename__ = "matches"
    __table_args__ = (
        UniqueConstraint("tournament_id", "match_number", name="uq_matches_tournament_number"),
        CheckConstraint("match_number > 0", name="ck_matches_positive_number"),
        CheckConstraint(
            "team1_id IS NULL OR team2_id IS NULL OR team1_id <> team2_id",
            name="ck_matches_distinct_teams",
        ),
        CheckConstraint(
            "winner_team_id IS NULL OR winner_team_id = team1_id OR winner_team_id = team2_id",
            name="ck_matches_valid_winner",
        ),
        CheckConstraint("session IN ('FN', 'AN')", name="ck_matches_session"),
        CheckConstraint(
            "status IN ('UPCOMING', 'LIVE', 'COMPLETED', 'ABANDONED', 'SCRATCHED')",
            name="ck_matches_status",
        ),
        CheckConstraint(
            "team1_wickets IS NULL OR team1_wickets BETWEEN 0 AND 10",
            name="ck_matches_t1_wickets",
        ),
        CheckConstraint(
            "team2_wickets IS NULL OR team2_wickets BETWEEN 0 AND 10",
            name="ck_matches_t2_wickets",
        ),
        CheckConstraint("version >= 1", name="ck_matches_version"),
        Index(
            "ix_matches_schedule_lookup",
            "tournament_id",
            "scheduled_date",
            "session",
            "match_number",
        ),
        Index("ix_matches_status", "tournament_id", "status", "scheduled_date"),
        Index("ix_matches_source1", "source_match1_id"),
        Index("ix_matches_source2", "source_match2_id"),
        Index(
            "uq_matches_active_venue_slot",
            "venue_id",
            "scheduled_date",
            "session",
            unique=True,
            postgresql_where=text(
                "venue_id IS NOT NULL AND status NOT IN ('ABANDONED', 'SCRATCHED')"
            ),
            sqlite_where=text("venue_id IS NOT NULL AND status NOT IN ('ABANDONED', 'SCRATCHED')"),
        ),
    )

    id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    tournament_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("tournaments.id", ondelete="RESTRICT"),
        nullable=False,
    )
    match_number: Mapped[int] = mapped_column(SmallInteger, nullable=False)
    stage: Mapped[str] = mapped_column(String(16), nullable=False, default="POOL")
    scheduled_date: Mapped[date] = mapped_column(Date, nullable=False)
    session: Mapped[str] = mapped_column(String(4), nullable=False)  # FN or AN
    scheduled_time: Mapped[time | None] = mapped_column(Time, nullable=True)
    overs_per_side: Mapped[int] = mapped_column(SmallInteger, nullable=False, default=20)

    venue_id: Mapped[uuid.UUID | None] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("venues.id", ondelete="SET NULL"),
        nullable=True,
    )
    team1_id: Mapped[uuid.UUID | None] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("teams.id", ondelete="RESTRICT"),
        nullable=True,
    )
    team2_id: Mapped[uuid.UUID | None] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("teams.id", ondelete="RESTRICT"),
        nullable=True,
    )
    source_match1_id: Mapped[uuid.UUID | None] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("matches.id", ondelete="RESTRICT"),
        nullable=True,
    )
    source_match1_outcome: Mapped[str | None] = mapped_column(String(10), nullable=True)
    source_match2_id: Mapped[uuid.UUID | None] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("matches.id", ondelete="RESTRICT"),
        nullable=True,
    )
    source_match2_outcome: Mapped[str | None] = mapped_column(String(10), nullable=True)
    team1_placeholder: Mapped[str | None] = mapped_column(String(120), nullable=True)
    team2_placeholder: Mapped[str | None] = mapped_column(String(120), nullable=True)

    status: Mapped[str] = mapped_column(String(16), nullable=False, default="UPCOMING")
    team1_runs: Mapped[int | None] = mapped_column(SmallInteger, nullable=True)
    team1_wickets: Mapped[int | None] = mapped_column(SmallInteger, nullable=True)
    team1_overs: Mapped[Decimal | None] = mapped_column(Numeric(4, 1), nullable=True)
    team1_score_display: Mapped[str | None] = mapped_column(String(32), nullable=True)
    team2_runs: Mapped[int | None] = mapped_column(SmallInteger, nullable=True)
    team2_wickets: Mapped[int | None] = mapped_column(SmallInteger, nullable=True)
    team2_overs: Mapped[Decimal | None] = mapped_column(Numeric(4, 1), nullable=True)
    team2_score_display: Mapped[str | None] = mapped_column(String(32), nullable=True)

    winner_team_id: Mapped[uuid.UUID | None] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("teams.id", ondelete="RESTRICT"),
        nullable=True,
    )
    result_type: Mapped[str | None] = mapped_column(String(16), nullable=True)
    result_summary: Mapped[str | None] = mapped_column(String(255), nullable=True)
    player_of_match: Mapped[str | None] = mapped_column(String(120), nullable=True)
    version: Mapped[int] = mapped_column(Integer, nullable=False, default=1)
    __mapper_args__ = {"version_id_col": version, "version_id_generator": False}

    # lazy="select" keeps FOR UPDATE queries on the matches table free of LEFT OUTER JOINs.
    # PostgreSQL rejects "FOR UPDATE cannot be applied to the nullable side of an outer join".
    # Read-only list/detail endpoints use selectinload() explicitly for one-shot eager loading.
    venue: Mapped[Venue | None] = relationship("Venue", foreign_keys=[venue_id], lazy="select")
    team1: Mapped[Team | None] = relationship("Team", foreign_keys=[team1_id], lazy="select")
    team2: Mapped[Team | None] = relationship("Team", foreign_keys=[team2_id], lazy="select")
    winner_team: Mapped[Team | None] = relationship(
        "Team", foreign_keys=[winner_team_id], lazy="select"
    )


class TeamStanding(Base):
    __tablename__ = "team_standings"
    __table_args__ = (
        UniqueConstraint("tournament_id", "team_id", name="uq_standings_tournament_team"),
        CheckConstraint(
            "played = won + lost + tied + no_result",
            name="ck_standings_math",
        ),
        Index("ix_standings_leaderboard", "tournament_id", "points", "nrr", "won"),
    )

    id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    tournament_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("tournaments.id", ondelete="RESTRICT"),
        nullable=False,
    )
    team_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("teams.id", ondelete="CASCADE"),
        unique=True,
        nullable=False,
    )
    played: Mapped[int] = mapped_column(SmallInteger, nullable=False, default=0)
    won: Mapped[int] = mapped_column(SmallInteger, nullable=False, default=0)
    lost: Mapped[int] = mapped_column(SmallInteger, nullable=False, default=0)
    tied: Mapped[int] = mapped_column(SmallInteger, nullable=False, default=0)
    no_result: Mapped[int] = mapped_column(SmallInteger, nullable=False, default=0)
    points: Mapped[int] = mapped_column(SmallInteger, nullable=False, default=0)
    runs_scored: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    overs_faced: Mapped[Decimal] = mapped_column(Numeric(7, 2), nullable=False, default=Decimal("0"))
    runs_conceded: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    overs_bowled: Mapped[Decimal] = mapped_column(
        Numeric(7, 2), nullable=False, default=Decimal("0")
    )
    nrr: Mapped[Decimal] = mapped_column(Numeric(7, 3), nullable=False, default=Decimal("0.000"))
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        server_default=func.now(),
        onupdate=func.now(),
        nullable=False,
    )

    # lazy="select" for the same FOR UPDATE safety reason as Match above.
    team: Mapped[Team] = relationship("Team", foreign_keys=[team_id], lazy="select")
