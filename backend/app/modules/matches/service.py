bimport uuid
from decimal import ROUND_HALF_UP, Decimal
from typing import Any

from sqlalchemy import or_, select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload
from sqlalchemy.orm.exc import StaleDataError

from app.core.exceptions import ConflictError, ForbiddenError, NotFoundError, ValidationDomainError
from app.core.telemetry import TOURNAMENT_SCORE_UPDATES_TOTAL
from app.modules.audit.router import add_audit_log
from app.modules.matches.models import Match, TeamStanding
from app.modules.users.models import User


def validate_and_convert_overs(overs_val: Decimal | None, max_overs: int) -> Decimal | None:
    """
    Validates cricket overs notation (e.g. 18.4 = 18 overs, 4 balls) and converts
    to exact decimal overs (18 + 4/6 ≈ 18.667) for AIU/ICC Net Run Rate calculation.
    """
    if overs_val is None:
        return None
    if overs_val < 0:
        raise ValidationDomainError("Overs cannot be negative")
    whole_overs = int(overs_val)
    balls = int(((overs_val - Decimal(whole_overs)) * 10).to_integral_value(rounding=ROUND_HALF_UP))
    if balls < 0 or balls > 5:
        raise ValidationDomainError(
            f"Invalid cricket overs '{overs_val}': ball count .{balls} must be between .0 and .5"
        )
    exact = Decimal(whole_overs) + (Decimal(balls) / Decimal(6))
    if exact > Decimal(max_overs):
        raise ValidationDomainError(
            f"Overs '{overs_val}' exceed scheduled quota of {max_overs} overs per side"
        )
    return exact


def format_score_display(
    runs: int | None,
    wickets: int | None,
    overs: Decimal | None,
    explicit_display: str | None = None,
) -> str | None:
    if explicit_display:
        return explicit_display.strip()
    if runs is None:
        return None
    w_part = f"/{wickets}" if wickets is not None else ""
    o_part = f" ({overs:.1f})" if overs is not None else ""
    return f"{runs}{w_part}{o_part}"


async def recompute_team_standings(
    db: AsyncSession,
    tournament_id: uuid.UUID,
    team_ids: set[uuid.UUID],
) -> None:
    """
    Deterministically recomputes TeamStanding rows from authoritative COMPLETED/ABANDONED
    matches so score edits or winner corrections never double-count points or NRR.

    Uses WITH FOR UPDATE on team_standings rows only — no joined tables — to avoid the
    PostgreSQL restriction that FOR UPDATE cannot be applied to the nullable side of an
    outer join (which lazy="joined" would have caused).
    """
    for tid in sorted(team_ids):
        standing = await db.scalar(
            select(TeamStanding)
            .where(TeamStanding.tournament_id == tournament_id, TeamStanding.team_id == tid)
            .with_for_update()
        )
        if standing is None:
            standing = TeamStanding(tournament_id=tournament_id, team_id=tid)
            db.add(standing)

        completed_matches = (
            await db.scalars(
                select(Match).where(
                    Match.tournament_id == tournament_id,
                    Match.status.in_(("COMPLETED", "ABANDONED")),
                    or_(Match.team1_id == tid, Match.team2_id == tid),
                )
            )
        ).all()

        played = won = lost = tied = nr = points = 0
        runs_for = runs_against = 0
        overs_for = Decimal("0")
        overs_against = Decimal("0")

        for m in completed_matches:
            played += 1
            is_team1 = m.team1_id == tid
            if m.status == "ABANDONED" or m.result_type == "NO_RESULT":
                nr += 1
                points += 1
                continue

            if m.result_type == "TIE" and m.winner_team_id is None:
                tied += 1
                points += 1
            elif m.winner_team_id == tid:
                won += 1
                points += 2
            else:
                lost += 1

            my_runs = m.team1_runs if is_team1 else m.team2_runs
            my_wkts = m.team1_wickets if is_team1 else m.team2_wickets
            my_overs = m.team1_overs if is_team1 else m.team2_overs

            opp_runs = m.team2_runs if is_team1 else m.team1_runs
            opp_wkts = m.team2_wickets if is_team1 else m.team1_wickets
            opp_overs = m.team2_overs if is_team1 else m.team1_overs

            if my_runs is not None and my_overs is not None and opp_runs is not None and opp_overs is not None:
                # AIU/ICC NRR rule: if a team is bowled out (10 wickets), count full quota overs
                eff_my_overs = (
                    Decimal(m.overs_per_side)
                    if my_wkts == 10
                    else (validate_and_convert_overs(my_overs, m.overs_per_side) or Decimal("0"))
                )
                eff_opp_overs = (
                    Decimal(m.overs_per_side)
                    if opp_wkts == 10
                    else (validate_and_convert_overs(opp_overs, m.overs_per_side) or Decimal("0"))
                )
                if eff_my_overs > 0 and eff_opp_overs > 0:
                    runs_for += my_runs
                    overs_for += eff_my_overs
                    runs_against += opp_runs
                    overs_against += eff_opp_overs

        if overs_for > 0 and overs_against > 0:
            nrr = ((Decimal(runs_for) / overs_for) - (Decimal(runs_against) / overs_against)).quantize(
                Decimal("0.001"), rounding=ROUND_HALF_UP
            )
        else:
            nrr = Decimal("0.000")

        standing.played = played
        standing.won = won
        standing.lost = lost
        standing.tied = tied
        standing.no_result = nr
        standing.points = points
        standing.runs_scored = runs_for
        standing.overs_faced = overs_for.quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)
        standing.runs_conceded = runs_against
        standing.overs_bowled = overs_against.quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)
        standing.nrr = nrr


async def update_match_score_and_advance_bracket(
    db: AsyncSession,
    *,
    match_id: uuid.UUID,
    payload: Any,
    actor: User,
) -> tuple[Match, list[dict[str, Any]]]:
    # Lock only the matches rows (no joined tables) in ascending match_number order.
    # PostgreSQL rejects FOR UPDATE on the nullable side of an outer join, so we use
    # lazy="select" on Match relationships and fetch them separately where needed.
    related = (
        await db.scalars(
            select(Match)
            .where(
                or_(
                    Match.id == match_id,
                    Match.source_match1_id == match_id,
                    Match.source_match2_id == match_id,
                )
            )
            .order_by(Match.match_number.asc())
            .with_for_update()
        )
    ).all()

    target = next((m for m in related if m.id == match_id), None)
    if target is None:
        raise NotFoundError("Match not found")

    # Enforce ground-level authorization for SCORER accounts scoped to a specific venue
    if (
        actor.role == "SCORER"
        and actor.assigned_venue_id is not None
        and target.venue_id != actor.assigned_venue_id
    ):
        raise ForbiddenError(
            "GROUND_SCOPE_VIOLATION",
            "Scorer account is only authorized to update matches on their assigned ground.",
        )

    # Optimistic concurrency control
    if payload.version is not None and target.version != payload.version:
        raise ConflictError(
            "CONCURRENT_MODIFICATION",
            f"Match #{target.match_number} was updated by another user. Refresh and try again.",
            details={"expected_version": payload.version, "current_version": target.version},
        )

    # Validate cricket overs notation
    validate_and_convert_overs(payload.team1_overs, target.overs_per_side)
    validate_and_convert_overs(payload.team2_overs, target.overs_per_side)

    if payload.winner_team_id is not None and payload.winner_team_id not in (
        target.team1_id,
        target.team2_id,
    ):
        raise ValidationDomainError("Winning team must be one of the two teams playing the match")

    downstreams = [m for m in related if m.id != target.id]

    # Guard against changing winner after a downstream knockout match has already started
    if target.winner_team_id and payload.winner_team_id != target.winner_team_id:
        for dm in downstreams:
            if dm.status in ("LIVE", "COMPLETED"):
                raise ConflictError(
                    "DOWNSTREAM_MATCH_LOCKED",
                    f"Cannot change winner of Match #{target.match_number} because "
                    f"downstream Match #{dm.match_number} is already {dm.status}.",
                )

    before = {
        "status": target.status,
        "team1_score_display": target.team1_score_display,
        "team2_score_display": target.team2_score_display,
        "winner_team_id": str(target.winner_team_id) if target.winner_team_id else None,
        "version": target.version,
    }

    affected_teams: set[uuid.UUID] = set()
    for tid in (target.team1_id, target.team2_id):
        if tid is not None:
            affected_teams.add(tid)

    target.status = payload.status
    if "team1_runs" in payload.model_fields_set:
        target.team1_runs = payload.team1_runs
    if "team1_wickets" in payload.model_fields_set:
        target.team1_wickets = payload.team1_wickets
    if "team1_overs" in payload.model_fields_set:
        target.team1_overs = payload.team1_overs
    if (
        "team1_score_display" in payload.model_fields_set
        or "team1_runs" in payload.model_fields_set
    ):
        target.team1_score_display = format_score_display(
            target.team1_runs,
            target.team1_wickets,
            target.team1_overs,
            payload.team1_score_display,
        )

    if "team2_runs" in payload.model_fields_set:
        target.team2_runs = payload.team2_runs
    if "team2_wickets" in payload.model_fields_set:
        target.team2_wickets = payload.team2_wickets
    if "team2_overs" in payload.model_fields_set:
        target.team2_overs = payload.team2_overs
    if (
        "team2_score_display" in payload.model_fields_set
        or "team2_runs" in payload.model_fields_set
    ):
        target.team2_score_display = format_score_display(
            target.team2_runs,
            target.team2_wickets,
            target.team2_overs,
            payload.team2_score_display,
        )

    if "winner_team_id" in payload.model_fields_set:
        target.winner_team_id = payload.winner_team_id
    if "result_type" in payload.model_fields_set:
        target.result_type = payload.result_type
    elif target.status == "COMPLETED" and target.result_type is None:
        target.result_type = "NORMAL" if target.winner_team_id else "NO_RESULT"
    if "result_summary" in payload.model_fields_set:
        target.result_summary = payload.result_summary
    if "player_of_match" in payload.model_fields_set:
        target.player_of_match = payload.player_of_match

    target.version += 1

    # Determine loser for Semi-Final → 3rd-place match (Match #141) bracket advancement
    loser_team_id: uuid.UUID | None = None
    if target.winner_team_id and target.team1_id and target.team2_id:
        loser_team_id = (
            target.team2_id if target.winner_team_id == target.team1_id else target.team1_id
        )

    # Advance winner (and loser where outcome == "LOSER") into downstream bracket slots.
    # Always record every downstream match in advanced_info so callers know which slots
    # were evaluated — even when the slot already holds the correct team (pre-seeded bracket).
    advanced_info: list[dict[str, Any]] = []
    if target.status == "COMPLETED" and target.winner_team_id:
        for dm in downstreams:
            changed = False
            if dm.source_match1_id == target.id:
                adv_id = (
                    loser_team_id
                    if dm.source_match1_outcome == "LOSER"
                    else target.winner_team_id
                )
                if adv_id:
                    slot_updated = dm.team1_id != adv_id
                    dm.team1_id = adv_id
                    changed = True
                    advanced_info.append(
                        {
                            "match_number": dm.match_number,
                            "slot": "team1",
                            "team_id": str(adv_id),
                            "was_updated": slot_updated,
                        }
                    )
            if dm.source_match2_id == target.id:
                adv_id = (
                    loser_team_id
                    if dm.source_match2_outcome == "LOSER"
                    else target.winner_team_id
                )
                if adv_id:
                    slot_updated = dm.team2_id != adv_id
                    dm.team2_id = adv_id
                    changed = True
                    advanced_info.append(
                        {
                            "match_number": dm.match_number,
                            "slot": "team2",
                            "team_id": str(adv_id),
                            "was_updated": slot_updated,
                        }
                    )
            if changed:
                dm.version += 1
    else:
        for dm in downstreams:
            if dm.status != "UPCOMING":
                continue
            changed = False
            if dm.source_match1_id == target.id and dm.team1_id is not None:
                dm.team1_id = None
                changed = True
            if dm.source_match2_id == target.id and dm.team2_id is not None:
                dm.team2_id = None
                changed = True
            if changed:
                dm.version += 1

    try:
        await db.flush()
    except StaleDataError as exc:
        await db.rollback()
        raise ConflictError(
            "CONCURRENT_MODIFICATION",
            "Match was updated by another user. Refresh and try again.",
            details={"expected_version": payload.version},
        ) from exc
    if affected_teams:
        await recompute_team_standings(db, target.tournament_id, affected_teams)

    target_id = target.id
    add_audit_log(
        db,
        action="MATCH_SCORE_UPDATED",
        entity_type="match",
        entity_id=str(target_id),
        actor_user_id=actor.id,
        before_state=before,
        after_state={
            "status": target.status,
            "team1_score_display": target.team1_score_display,
            "team2_score_display": target.team2_score_display,
            "winner_team_id": str(target.winner_team_id) if target.winner_team_id else None,
            "version": target.version,
            "advanced_downstream": advanced_info,
        },
    )

    await db.commit()

    # Re-fetch target with relationships after commit.
    # We cannot use db.refresh() because lazy="select" relationships are not
    # automatically loaded by refresh — a fresh query with selectinload is required.
    target = await db.scalar(
        select(Match)
        .where(Match.id == target_id)
        .options(
            selectinload(Match.venue),
            selectinload(Match.team1),
            selectinload(Match.team2),
            selectinload(Match.winner_team),
        )
    )
    TOURNAMENT_SCORE_UPDATES_TOTAL.labels(target.status).inc()
    return target, advanced_info
