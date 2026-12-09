from typing import Any

from fastapi import APIRouter, Depends, Request, Response
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.dependencies import get_cache, get_db
from app.core.exceptions import NotFoundError
from app.integrations.cache import CacheService
from app.modules.matches.models import Match
from app.modules.teams.models import Team
from app.modules.tournaments.models import Tournament
from app.utils.etag import respond_with_etag

router = APIRouter(prefix="/tournament", tags=["Tournament"])


@router.get("/current")
async def get_current_tournament(
    request: Request,
    db: AsyncSession = Depends(get_db),
    cache: CacheService = Depends(get_cache),
) -> Response:
    async def _load() -> dict[str, Any]:
        tournament = await db.scalar(
            select(Tournament).where(Tournament.is_active.is_(True)).limit(1)
        )
        if tournament is None:
            raise NotFoundError("No active tournament configured")

        total_teams = (
            await db.scalar(select(func.count(Team.id)).where(Team.tournament_id == tournament.id))
        ) or 0
        total_matches = (
            await db.scalar(
                select(func.count(Match.id)).where(Match.tournament_id == tournament.id)
            )
        ) or 0
        state_rows = (
            await db.execute(
                select(Team.state_name, func.count(Team.id))
                .where(Team.tournament_id == tournament.id, Team.state_name.is_not(None))
                .group_by(Team.state_name)
                .order_by(func.count(Team.id).desc())
            )
        ).all()

        return {
            "id": str(tournament.id),
            "slug": tournament.slug,
            "name": tournament.name,
            "organizing_university": tournament.organizing_university,
            "host_institution": tournament.host_institution,
            "location": tournament.location,
            "start_date": tournament.start_date.isoformat(),
            "end_date": tournament.end_date.isoformat(),
            "countdown_target": tournament.countdown_target.isoformat(),
            "whatsapp_group_url": tournament.whatsapp_group_url,
            "overs_by_stage": tournament.overs_by_stage,
            "total_teams": total_teams,
            "total_matches": total_matches,
            "states_represented": len(state_rows),
            "state_breakdown": [
                {"state": state_name, "count": cnt} for state_name, cnt in state_rows
            ],
        }

    data = await cache.get_or_set_json("cache:v1:tournament:current", 300, _load)
    return respond_with_etag(request, data, max_age=60)
