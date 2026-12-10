import logging
import uuid
from datetime import date, time
from decimal import Decimal
from typing import Any

from fastapi import APIRouter, Depends, Query, Request, Response, status
from pydantic import BaseModel, ConfigDict, Field
from sqlalchemy import func, or_, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload
from sqlalchemy.orm.exc import StaleDataError

from app.api.dependencies import get_cache, get_db, get_event_broker, require_roles
from app.core.exceptions import ConflictError, NotFoundError, ValidationDomainError
from app.integrations.cache import CacheService
from app.modules.audit.router import add_audit_log
from app.modules.events.broker import EventBroker
from app.modules.matches.models import Match, TeamStanding
from app.modules.matches.service import update_match_score_and_advance_bracket
from app.modules.teams.models import Team
from app.modules.tournaments.models import Tournament
from app.modules.users.models import User
from app.utils.etag import envelope, respond_with_etag

logger = logging.getLogger(__name__)
router = APIRouter(tags=["Matches & Standings"])


def _raise_match_integrity_error(exc: IntegrityError, match_number: int | None = None) -> None:
    """Map PostgreSQL/SQLite IntegrityError constraints to truthful domain errors."""
    orig = exc.orig
    constraint_name = getattr(orig, "constraint_name", None) or ""
    err_text = str(orig) if orig else str(exc)
    logger.warning("Match integrity error (constraint=%s): %s", constraint_name or "unknown", err_text)

    if constraint_name == "uq_matches_active_venue_slot" or "uq_matches_active_venue_slot" in err_text:
        raise ConflictError(
            "VENUE_SLOT_OCCUPIED",
            "Selected venue is already booked for another active match on this date and session.",
        ) from exc
    if constraint_name == "uq_matches_tournament_number" or "uq_matches_tournament_number" in err_text:
        msg = (
            f"Match #{match_number} already exists in this tournament."
            if match_number is not None
            else "A match with this number already exists in this tournament."
        )
        raise ConflictError("DUPLICATE_MATCH", msg) from exc
    if "venue_id" in constraint_name or "matches_venue_id_fkey" in err_text:
        raise NotFoundError("Referenced venue was not found.") from exc
    if (
        "team1_id" in constraint_name
        or "team2_id" in constraint_name
        or "matches_team1_id_fkey" in err_text
        or "matches_team2_id_fkey" in err_text
    ):
        raise NotFoundError("Referenced team was not found.") from exc
    if "tournament_id" in constraint_name or "matches_tournament_id_fkey" in err_text:
        raise NotFoundError("Referenced tournament was not found.") from exc
    raise ValidationDomainError("Match could not be saved due to a database constraint.") from exc

# ---------------------------------------------------------------------------
# Pydantic schemas
# ---------------------------------------------------------------------------

class MatchCreateInput(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)

    match_number: int = Field(ge=1, le=999)
    stage: str = Field(default="POOL", max_length=16)
    scheduled_date: date
    session: str = Field(default="FN", pattern="^(FN|AN|Morning|Afternoon)$")
    scheduled_time: time | None = None
    overs_per_side: int = Field(default=20, ge=5, le=50)
    venue_id: uuid.UUID | None = None
    team1_id: uuid.UUID | None = None
    team2_id: uuid.UUID | None = None
    team1_placeholder: str | None = Field(default=None, max_length=120)
    team2_placeholder: str | None = Field(default=None, max_length=120)


class MatchAdminUpdateInput(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)

    overs_per_side: int | None = Field(default=None, ge=5, le=50)
    venue_id: uuid.UUID | None = None
    team1_id: uuid.UUID | None = None
    team2_id: uuid.UUID | None = None
    team1_placeholder: str | None = Field(default=None, max_length=120)
    team2_placeholder: str | None = Field(default=None, max_length=120)
    version: int | None = Field(default=None, ge=1)


class MatchScoreUpdateInput(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)

    status: str = Field(
        pattern="^(UPCOMING|LIVE|COMPLETED|ABANDONED|SCRATCHED|upcoming|live|completed)$"
    )
    team1_runs: int | None = Field(default=None, ge=0, le=999)
    team1_wickets: int | None = Field(default=None, ge=0, le=10)
    team1_overs: Decimal | None = None
    team1_score_display: str | None = Field(default=None, max_length=32)
    team2_runs: int | None = Field(default=None, ge=0, le=999)
    team2_wickets: int | None = Field(default=None, ge=0, le=10)
    team2_overs: Decimal | None = None
    team2_score_display: str | None = Field(default=None, max_length=32)
    winner_team_id: uuid.UUID | None = None
    result_type: str | None = Field(
        default=None, pattern="^(NORMAL|TIE|NO_RESULT|WALKOVER)$"
    )
    result_summary: str | None = Field(default=None, max_length=255)
    player_of_match: str | None = Field(default=None, max_length=120)
    version: int | None = Field(default=None, ge=1)


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

def _norm_session(s: str) -> str:
    return "FN" if s in ("FN", "Morning") else "AN"


def _match_options() -> list:
    """selectinload options for read-heavy queries; never used with with_for_update()."""
    return [
        selectinload(Match.venue),
        selectinload(Match.team1),
        selectinload(Match.team2),
        selectinload(Match.winner_team),
    ]


def serialize_match(m: Match) -> dict[str, Any]:
    session_label = "Morning" if m.session == "FN" else "Afternoon"
    session_time = "8:00 AM - 11:00 AM" if m.session == "FN" else "1:00 PM - 4:00 PM"
    date_display = f"{m.scheduled_date.day} {m.scheduled_date.strftime('%b %Y')}"

    t1_name = m.team1.name if m.team1 else (m.team1_placeholder or "TBD")
    t2_name = m.team2.name if m.team2 else (m.team2_placeholder or "TBD")
    venue_name = m.venue.name if m.venue else "TBD"
    winner_name = m.winner_team.name if m.winner_team else None

    return {
        "id": str(m.id),
        "match_number": m.match_number,
        "matchNumber": m.match_number,
        "stage": None if m.stage == "POOL" else m.stage,
        "raw_stage": m.stage,
        "scheduled_date": m.scheduled_date.isoformat(),
        "date": date_display,
        "session": session_label,
        "session_code": m.session,
        "time": session_time,
        "overs_per_side": m.overs_per_side,
        "venue_id": str(m.venue_id) if m.venue_id else None,
        "venue": venue_name,
        "venue_details": (
            {
                "id": str(m.venue.id),
                "code": m.venue.code,
                "name": m.venue.name,
                "map_link": m.venue.map_link,
            }
            if m.venue
            else None
        ),
        "team1_id": str(m.team1_id) if m.team1_id else None,
        "team2_id": str(m.team2_id) if m.team2_id else None,
        "teamA": str(m.team1_id) if m.team1_id else "",
        "teamB": str(m.team2_id) if m.team2_id else "",
        "team1": t1_name,
        "team2": t2_name,
        "team1_pool": f"Pool {m.team1.pool}" if m.team1 else None,
        "team2_pool": f"Pool {m.team2.pool}" if m.team2 else None,
        "team1_short": m.team1.short_name if m.team1 else None,
        "team2_short": m.team2.short_name if m.team2 else None,
        "status": m.status.lower() if m.status in ("UPCOMING", "LIVE", "COMPLETED") else "completed",
        "raw_status": m.status,
        "team1_runs": m.team1_runs,
        "team1_wickets": m.team1_wickets,
        "team1_overs": str(m.team1_overs) if m.team1_overs is not None else None,
        "team1Score": m.team1_score_display,
        "team1_score_display": m.team1_score_display,
        "team2_runs": m.team2_runs,
        "team2_wickets": m.team2_wickets,
        "team2_overs": str(m.team2_overs) if m.team2_overs is not None else None,
        "team2Score": m.team2_score_display,
        "team2_score_display": m.team2_score_display,
        "scores": {
            "teamA": m.team1_score_display or "",
            "teamB": m.team2_score_display or "",
        },
        "winner_team_id": str(m.winner_team_id) if m.winner_team_id else None,
        "winningTeam": str(m.winner_team_id) if m.winner_team_id else None,
        "winner": winner_name,
        "result_type": m.result_type,
        "result": m.result_summary,
        "result_summary": m.result_summary,
        "playerOfMatch": m.player_of_match,
        "player_of_match": m.player_of_match,
        "version": m.version,
    }


# ---------------------------------------------------------------------------
# Endpoints
# ---------------------------------------------------------------------------

@router.get("/matches")
async def list_matches(
    request: Request,
    scheduled_date: date | None = Query(default=None, alias="date"),
    session: str | None = Query(default=None, pattern="^(FN|AN|Morning|Afternoon)$"),
    status_filter: str | None = Query(default=None, alias="status"),
    stage: str | None = Query(default=None),
    team_id: uuid.UUID | None = Query(default=None),
    venue_id: uuid.UUID | None = Query(default=None),
    limit: int = Query(default=200, ge=1, le=250),
    offset: int = Query(default=0, ge=0),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> Response:
    norm_sess = _norm_session(session) if session else None
    norm_status = status_filter.upper() if status_filter else None
    cache_key = (
        f"cache:v1:matches:list:{scheduled_date or ''}:{norm_sess or ''}:"
        f"{norm_status or ''}:{stage or ''}:{team_id or ''}:{venue_id or ''}:{limit}:{offset}"
    )

    async def _load() -> dict[str, Any]:
        stmt = select(Match).options(*_match_options())
        count_stmt = select(func.count(Match.id))
        if scheduled_date:
            stmt = stmt.where(Match.scheduled_date == scheduled_date)
            count_stmt = count_stmt.where(Match.scheduled_date == scheduled_date)
        if norm_sess:
            stmt = stmt.where(Match.session == norm_sess)
            count_stmt = count_stmt.where(Match.session == norm_sess)
        if norm_status:
            stmt = stmt.where(Match.status == norm_status)
            count_stmt = count_stmt.where(Match.status == norm_status)
        if stage:
            stmt = stmt.where(Match.stage == stage.upper())
            count_stmt = count_stmt.where(Match.stage == stage.upper())
        if team_id:
            cond = or_(Match.team1_id == team_id, Match.team2_id == team_id)
            stmt = stmt.where(cond)
            count_stmt = count_stmt.where(cond)
        if venue_id:
            stmt = stmt.where(Match.venue_id == venue_id)
            count_stmt = count_stmt.where(Match.venue_id == venue_id)

        total = (await db.scalar(count_stmt)) or 0
        rows = (
            await db.scalars(stmt.order_by(Match.match_number.asc()).limit(limit).offset(offset))
        ).all()
        return {
            "items": [serialize_match(m) for m in rows],
            "pagination": {
                "total": total,
                "limit": limit,
                "offset": offset,
                "has_more": (offset + limit) < total,
            },
        }

    cached = await cache.get_or_set_json(cache_key, 10, _load)
    return respond_with_etag(request, cached["items"], pagination=cached["pagination"], max_age=5)


@router.get("/matches/{id_or_number}")
async def get_match(
    id_or_number: str,
    request: Request,
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> Response:
    cache_key = f"cache:v1:matches:detail:{id_or_number}"

    async def _load() -> dict[str, Any]:
        if id_or_number.isdigit():
            m = await db.scalar(
                select(Match)
                .where(Match.match_number == int(id_or_number))
                .options(*_match_options())
            )
        else:
            try:
                uid = uuid.UUID(id_or_number)
            except ValueError as exc:
                raise NotFoundError(f"Match '{id_or_number}' not found") from exc
            m = await db.scalar(
                select(Match)
                .where(Match.id == uid)
                .options(*_match_options())
            )
        if m is None:
            raise NotFoundError(f"Match '{id_or_number}' not found")
        return serialize_match(m)

    data = await cache.get_or_set_json(cache_key, 10, _load)
    return respond_with_etag(request, data, max_age=5)


@router.post("/matches", status_code=status.HTTP_201_CREATED)
async def create_match(
    payload: MatchCreateInput,
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
    broker: EventBroker = Depends(get_event_broker),
) -> dict[str, Any]:
    if payload.team1_id and payload.team2_id and payload.team1_id == payload.team2_id:
        raise ValidationDomainError("Team 1 and Team 2 must be distinct universities")

    tournament = await db.scalar(select(Tournament).where(Tournament.is_active.is_(True)).limit(1))
    if tournament is None:
        raise NotFoundError("No active tournament configured")

    sess_code = _norm_session(payload.session)
    m = Match(
        tournament_id=tournament.id,
        match_number=payload.match_number,
        stage=payload.stage.upper(),
        scheduled_date=payload.scheduled_date,
        session=sess_code,
        scheduled_time=payload.scheduled_time
        or (time(8, 0) if sess_code == "FN" else time(13, 0)),
        overs_per_side=payload.overs_per_side,
        venue_id=payload.venue_id,
        team1_id=payload.team1_id,
        team2_id=payload.team2_id,
        team1_placeholder=payload.team1_placeholder,
        team2_placeholder=payload.team2_placeholder,
        status="UPCOMING",
    )
    db.add(m)
    try:
        await db.flush()
    except IntegrityError as exc:
        await db.rollback()
        _raise_match_integrity_error(exc, match_number=payload.match_number)

    add_audit_log(
        db,
        action="MATCH_CREATED",
        entity_type="match",
        entity_id=str(m.id),
        actor_user_id=actor.id,
        after_state={"match_number": m.match_number, "date": m.scheduled_date.isoformat()},
    )
    saved_id = m.id
    await db.commit()

    # Re-fetch with relationships after commit
    m = await db.scalar(
        select(Match).where(Match.id == saved_id).options(*_match_options())
    )
    await cache.invalidate_prefix("cache:v1:matches:", "cache:v1:tournament:")
    dto = serialize_match(m)
    await broker.publish("match.updated", {"match_number": m.match_number, "match": dto})
    return envelope(dto)


@router.patch("/matches/{match_id}")
async def update_match_schedule(
    match_id: uuid.UUID,
    payload: MatchAdminUpdateInput,
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
    broker: EventBroker = Depends(get_event_broker),
) -> dict[str, Any]:
    # Lock the match row alone — no joins, so FOR UPDATE is legal.
    m = await db.scalar(select(Match).where(Match.id == match_id).with_for_update())
    if m is None:
        raise NotFoundError("Match not found")

    if payload.version is not None and m.version != payload.version:
        raise ConflictError(
            "CONCURRENT_MODIFICATION",
            "Match was modified by another administrator. Refresh and retry.",
            details={"expected_version": payload.version, "current_version": m.version},
        )

    if payload.overs_per_side is not None:
        m.overs_per_side = payload.overs_per_side
    if "venue_id" in payload.model_fields_set:
        m.venue_id = payload.venue_id
    if "team1_id" in payload.model_fields_set:
        m.team1_id = payload.team1_id
    if "team2_id" in payload.model_fields_set:
        m.team2_id = payload.team2_id
    if "team1_placeholder" in payload.model_fields_set:
        m.team1_placeholder = payload.team1_placeholder
    if "team2_placeholder" in payload.model_fields_set:
        m.team2_placeholder = payload.team2_placeholder

    if m.team1_id and m.team2_id and m.team1_id == m.team2_id:
        raise ValidationDomainError("Team 1 and Team 2 must be distinct universities")

    m.version += 1
    add_audit_log(
        db,
        action="MATCH_SCHEDULE_UPDATED",
        entity_type="match",
        entity_id=str(m.id),
        actor_user_id=actor.id,
        after_state={"match_number": m.match_number, "version": m.version},
    )
    saved_id = m.id
    try:
        await db.commit()
    except StaleDataError as exc:
        await db.rollback()
        raise ConflictError(
            "CONCURRENT_MODIFICATION",
            "Match was modified by another administrator. Refresh and retry.",
            details={"expected_version": payload.version},
        ) from exc
    except IntegrityError as exc:
        await db.rollback()
        _raise_match_integrity_error(exc, match_number=m.match_number)

    # Re-fetch with relationships after commit — lazy="select" won't auto-load them.
    m = await db.scalar(
        select(Match).where(Match.id == saved_id).options(*_match_options())
    )
    await cache.invalidate_prefix("cache:v1:matches:")
    dto = serialize_match(m)
    await broker.publish("match.updated", {"match_number": m.match_number, "match": dto})
    return envelope(dto)


@router.patch("/matches/{match_id}/score")
async def update_match_score(
    match_id: uuid.UUID,
    payload: MatchScoreUpdateInput,
    actor: User = Depends(require_roles("SCORER", "TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
    broker: EventBroker = Depends(get_event_broker),
) -> dict[str, Any]:
    payload.status = payload.status.upper()
    updated_match, advanced = await update_match_score_and_advance_bracket(
        db,
        match_id=match_id,
        payload=payload,
        actor=actor,
    )
    await cache.invalidate_prefix("cache:v1:matches:", "cache:v1:standings:")
    dto = serialize_match(updated_match)
    event_name = "match.completed" if updated_match.status == "COMPLETED" else "match.updated"
    await broker.publish(
        event_name,
        {
            "match_number": updated_match.match_number,
            "status": updated_match.status,
            "match": dto,
            "advanced_downstream_matches": advanced,
        },
    )
    return envelope({"match": dto, "advanced_downstream_matches": advanced})


@router.delete("/matches/{match_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_match(
    match_id: uuid.UUID,
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
    broker: EventBroker = Depends(get_event_broker),
) -> Response:
    m = await db.scalar(select(Match).where(Match.id == match_id))
    if m is None:
        raise NotFoundError("Match not found")

    m_num = m.match_number
    add_audit_log(
        db,
        action="MATCH_DELETED",
        entity_type="match",
        entity_id=str(m.id),
        actor_user_id=actor.id,
        before_state={"match_number": m_num},
    )
    await db.delete(m)
    try:
        await db.commit()
    except IntegrityError as exc:
        await db.rollback()
        raise ConflictError(
            "MATCH_REFERENCED_BY_BRACKET",
            f"Match #{m_num} cannot be deleted because downstream knockout matches depend on its outcome.",
        ) from exc

    await cache.invalidate_prefix("cache:v1:matches:", "cache:v1:tournament:")
    await broker.publish("match.deleted", {"match_number": m_num, "id": str(match_id)})
    return Response(status_code=status.HTTP_204_NO_CONTENT)


@router.get("/standings")
async def list_standings(
    request: Request,
    pool: str | None = Query(default=None, pattern="^(A|B|C|D)$"),
    only_active: bool = Query(default=False),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> Response:
    cache_key = f"cache:v1:standings:list:{pool or 'ALL'}:{only_active}"

    async def _load() -> list[dict[str, Any]]:
        # Use selectinload so team attributes are available outside a greenlet context.
        # The explicit join on Team is for WHERE/ORDER filtering only.
        stmt = (
            select(TeamStanding)
            .options(selectinload(TeamStanding.team))
            .join(Team, TeamStanding.team_id == Team.id)
        )
        if pool:
            stmt = stmt.where(Team.pool == pool)
        if only_active:
            stmt = stmt.where(TeamStanding.played > 0)

        rows = (
            await db.scalars(
                stmt.order_by(
                    TeamStanding.points.desc(),
                    TeamStanding.nrr.desc(),
                    TeamStanding.won.desc(),
                )
            )
        ).all()

        result = []
        for idx, s in enumerate(rows, 1):
            nrr_val = float(s.nrr)
            nrr_str = f"+{s.nrr:.3f}" if nrr_val > 0 else f"{s.nrr:.3f}"
            result.append(
                {
                    "position": idx,
                    "team_id": str(s.team_id),
                    "teamId": str(s.team_id),
                    "team": s.team.name,
                    "short_name": s.team.short_name,
                    "pool": s.team.pool,
                    "seed_number": s.team.seed_number,
                    "played": s.played,
                    "won": s.won,
                    "lost": s.lost,
                    "tied": s.tied,
                    "nr": s.no_result,
                    "no_result": s.no_result,
                    "points": s.points,
                    "nrr": nrr_val,
                    "nrr_display": nrr_str,
                }
            )
        return result

    data = await cache.get_or_set_json(cache_key, 30, _load)
    return respond_with_etag(request, data, max_age=10)
