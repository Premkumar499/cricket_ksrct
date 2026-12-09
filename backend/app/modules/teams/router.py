import uuid
from typing import Any

from fastapi import APIRouter, Depends, Query, Request, Response, status
from pydantic import BaseModel, ConfigDict, Field
from sqlalchemy import func, or_, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.dependencies import get_cache, get_db, require_roles
from app.core.exceptions import ConflictError, NotFoundError
from app.integrations.cache import CacheService
from app.modules.audit.router import add_audit_log
from app.modules.matches.models import TeamStanding
from app.modules.teams.models import Team, TeamPlayer
from app.modules.tournaments.models import Tournament
from app.modules.users.models import User
from app.utils.etag import envelope, respond_with_etag

router = APIRouter(prefix="/teams", tags=["Teams"])


class TeamCreateInput(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)

    seed_number: int | None = Field(default=None, ge=1, le=512)
    name: str = Field(min_length=2, max_length=200)
    short_name: str = Field(min_length=1, max_length=16)
    pool: str = Field(default="A", pattern="^[ABCD]$")
    state_name: str | None = Field(default=None, max_length=64)
    logo_url: str | None = Field(default=None, max_length=512)
    captain_name: str | None = Field(default=None, max_length=120)
    manager_name: str | None = Field(default=None, max_length=120)
    manager_phone: str | None = Field(default=None, max_length=32)
    coach_name: str | None = Field(default=None, max_length=120)
    players: list[str] = Field(default_factory=list)


class TeamUpdateInput(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)

    name: str | None = Field(default=None, min_length=2, max_length=200)
    short_name: str | None = Field(default=None, min_length=1, max_length=16)
    pool: str | None = Field(default=None, pattern="^[ABCD]$")
    state_name: str | None = Field(default=None, max_length=64)
    logo_url: str | None = Field(default=None, max_length=512)
    captain_name: str | None = Field(default=None, max_length=120)
    manager_name: str | None = Field(default=None, max_length=120)
    manager_phone: str | None = Field(default=None, max_length=32)
    coach_name: str | None = Field(default=None, max_length=120)
    players: list[str] | None = None


def _serialize_team(team: Team) -> dict[str, Any]:
    player_names = [p.full_name for p in (team.players or [])]
    return {
        "id": str(team.id),
        "tournament_id": str(team.tournament_id),
        "seed_number": team.seed_number,
        "name": team.name,
        "short_name": team.short_name,
        "shortName": team.short_name,
        "pool": team.pool,
        "pool_label": f"Pool {team.pool}",
        "state_name": team.state_name,
        "logo": team.logo_url or "🏏",
        "logo_url": team.logo_url,
        "captain": team.captain_name,
        "captain_name": team.captain_name,
        "manager": team.manager_name,
        "manager_name": team.manager_name,
        "manager_phone": team.manager_phone,
        "coach": team.coach_name,
        "coach_name": team.coach_name,
        "players": player_names,
        "player_count": len(player_names),
    }


@router.get("")
async def list_teams(
    request: Request,
    q: str | None = Query(default=None, max_length=100),
    pool: str | None = Query(default=None, pattern="^(A|B|C|D|Pool A|Pool B|Pool C|Pool D)$"),
    state: str | None = Query(default=None, max_length=64),
    limit: int = Query(default=200, ge=1, le=250),
    offset: int = Query(default=0, ge=0),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> Response:
    norm_pool = pool.replace("Pool ", "") if pool else None
    cache_key = f"cache:v1:teams:list:{q or ''}:{norm_pool or ''}:{state or ''}:{limit}:{offset}"

    async def _load() -> dict[str, Any]:
        stmt = select(Team)
        count_stmt = select(func.count(Team.id))
        if norm_pool:
            stmt = stmt.where(Team.pool == norm_pool)
            count_stmt = count_stmt.where(Team.pool == norm_pool)
        if state:
            stmt = stmt.where(Team.state_name == state)
            count_stmt = count_stmt.where(Team.state_name == state)
        if q:
            like_q = f"%{q.strip()}%"
            cond = or_(Team.name.ilike(like_q), Team.short_name.ilike(like_q))
            stmt = stmt.where(cond)
            count_stmt = count_stmt.where(cond)

        total = (await db.scalar(count_stmt)) or 0
        rows = (
            await db.scalars(stmt.order_by(Team.seed_number.asc()).limit(limit).offset(offset))
        ).all()
        return {
            "items": [_serialize_team(t) for t in rows],
            "pagination": {
                "total": total,
                "limit": limit,
                "offset": offset,
                "has_more": (offset + limit) < total,
            },
        }

    cached = await cache.get_or_set_json(cache_key, 300, _load)
    return respond_with_etag(request, cached["items"], pagination=cached["pagination"], max_age=30)


@router.get("/{team_id}")
async def get_team(
    team_id: uuid.UUID,
    db: AsyncSession = Depends(get_db),
) -> dict[str, Any]:
    team = await db.scalar(select(Team).where(Team.id == team_id))
    if team is None:
        raise NotFoundError("Team not found")
    return envelope(_serialize_team(team))


@router.post("", status_code=status.HTTP_201_CREATED)
async def create_team(
    payload: TeamCreateInput,
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> dict[str, Any]:
    tournament = await db.scalar(select(Tournament).where(Tournament.is_active.is_(True)).limit(1))
    if tournament is None:
        raise NotFoundError("No active tournament found")

    seed_no = payload.seed_number
    if seed_no is None:
        max_seed = await db.scalar(
            select(func.max(Team.seed_number)).where(Team.tournament_id == tournament.id)
        )
        seed_no = (max_seed or 0) + 1

    team = Team(
        tournament_id=tournament.id,
        seed_number=seed_no,
        name=payload.name,
        short_name=payload.short_name,
        pool=payload.pool,
        state_name=payload.state_name,
        logo_url=payload.logo_url if payload.logo_url and payload.logo_url != "🏏" else None,
        captain_name=payload.captain_name,
        manager_name=payload.manager_name,
        manager_phone=payload.manager_phone,
        coach_name=payload.coach_name,
    )
    for p_name in [p.strip() for p in payload.players if p.strip()]:
        team.players.append(
            TeamPlayer(
                full_name=p_name,
                is_captain=(payload.captain_name is not None and p_name == payload.captain_name),
            )
        )
    db.add(team)
    try:
        await db.flush()
    except IntegrityError as exc:
        await db.rollback()
        raise ConflictError(
            "DUPLICATE_TEAM",
            "A team with the same name or seed number already exists in this tournament.",
        ) from exc

    db.add(TeamStanding(tournament_id=tournament.id, team_id=team.id))
    add_audit_log(
        db,
        action="TEAM_CREATED",
        entity_type="team",
        entity_id=str(team.id),
        actor_user_id=actor.id,
        after_state={"name": team.name, "seed_number": team.seed_number},
    )
    await db.commit()
    await db.refresh(team)
    await cache.invalidate_prefix("cache:v1:teams:", "cache:v1:tournament:", "cache:v1:standings:")
    return envelope(_serialize_team(team))


@router.patch("/{team_id}")
async def update_team(
    team_id: uuid.UUID,
    payload: TeamUpdateInput,
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> dict[str, Any]:
    team = await db.scalar(select(Team).where(Team.id == team_id))
    if team is None:
        raise NotFoundError("Team not found")

    for attr in (
        "name",
        "short_name",
        "pool",
        "state_name",
        "captain_name",
        "manager_name",
        "manager_phone",
        "coach_name",
    ):
        val = getattr(payload, attr)
        if val is not None:
            setattr(team, attr, val)

    if "logo_url" in payload.model_fields_set:
        team.logo_url = payload.logo_url if payload.logo_url and payload.logo_url != "🏏" else None

    if payload.players is not None:
        team.players.clear()
        for p_name in [p.strip() for p in payload.players if p.strip()]:
            team.players.append(
                TeamPlayer(
                    full_name=p_name,
                    is_captain=(team.captain_name is not None and p_name == team.captain_name),
                )
            )

    add_audit_log(
        db,
        action="TEAM_UPDATED",
        entity_type="team",
        entity_id=str(team.id),
        actor_user_id=actor.id,
        after_state={"name": team.name, "short_name": team.short_name},
    )
    try:
        await db.commit()
    except IntegrityError as exc:
        await db.rollback()
        raise ConflictError("DUPLICATE_TEAM", "Team name conflicts with an existing team") from exc

    await db.refresh(team)
    await cache.invalidate_prefix("cache:v1:teams:", "cache:v1:matches:", "cache:v1:standings:")
    return envelope(_serialize_team(team))


@router.delete("/{team_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_team(
    team_id: uuid.UUID,
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> Response:
    team = await db.scalar(select(Team).where(Team.id == team_id))
    if team is None:
        raise NotFoundError("Team not found")

    add_audit_log(
        db,
        action="TEAM_DELETED",
        entity_type="team",
        entity_id=str(team.id),
        actor_user_id=actor.id,
        before_state={"name": team.name},
    )
    await db.delete(team)
    try:
        await db.commit()
    except IntegrityError as exc:
        await db.rollback()
        raise ConflictError(
            "TEAM_IN_USE",
            "Cannot delete team because it is referenced by scheduled matches.",
        ) from exc

    await cache.invalidate_prefix("cache:v1:teams:", "cache:v1:tournament:", "cache:v1:standings:")
    return Response(status_code=status.HTTP_204_NO_CONTENT)
