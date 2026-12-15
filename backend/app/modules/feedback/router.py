import hashlib
import uuid
from datetime import UTC, datetime
from typing import Any

from fastapi import APIRouter, Depends, Header, Query, Request, status
from pydantic import BaseModel, ConfigDict, Field
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.dependencies import get_db, get_idempotency, require_roles
from app.core.exceptions import NotFoundError
from app.modules.audit.router import add_audit_log
from app.modules.feedback.models import FeedbackSubmission
from app.modules.users.models import User
from app.utils.etag import envelope
from app.utils.idempotency import IdempotencyStore

router = APIRouter(prefix="/feedback", tags=["Feedback & Support"])


class FeedbackCreateInput(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)

    name: str = Field(min_length=2, max_length=120)
    role: str = Field(min_length=2, max_length=64)
    message: str = Field(min_length=3, max_length=3000)


class FeedbackTriageInput(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)

    status: str = Field(pattern="^(NEW|IN_REVIEW|RESOLVED|SPAM)$")
    admin_notes: str | None = Field(default=None, max_length=2000)


def _serialize_fb(item: FeedbackSubmission) -> dict[str, Any]:
    return {
        "id": str(item.id),
        "name": item.submitter_name,
        "role": item.submitter_role,
        "message": item.message,
        "status": item.status,
        "admin_notes": item.admin_notes,
        "date": item.created_at.isoformat(),
        "created_at": item.created_at.isoformat(),
        "resolved_at": item.resolved_at.isoformat() if item.resolved_at else None,
    }


@router.post("", status_code=status.HTTP_201_CREATED)
async def submit_feedback(
    payload: FeedbackCreateInput,
    request: Request,
    idempotency_key: str | None = Header(default=None, alias="Idempotency-Key"),
    db: AsyncSession = Depends(get_db),
    idemp: IdempotencyStore = Depends(get_idempotency),
) -> dict[str, Any]:
    client_ip = request.client.host if request.client else "unknown"
    replayed = await idemp.get(f"feedback:{client_ip}", idempotency_key)
    if replayed is not None:
        return envelope(replayed)

    ip_hash = hashlib.sha256(f"sziu-fb:{client_ip}".encode()).hexdigest()[:32]
    fb = FeedbackSubmission(
        submitter_name=payload.name,
        submitter_role=payload.role,
        message=payload.message,
        status="NEW",
        ip_hash=ip_hash,
    )
    db.add(fb)
    await db.commit()
    await db.refresh(fb)

    dto = _serialize_fb(fb)
    await idemp.set(f"feedback:{client_ip}", idempotency_key, dto, ttl_seconds=86400)
    return envelope(dto)


@router.get("")
async def list_feedback(
    status_filter: str | None = Query(
        default=None, alias="status", pattern="^(NEW|IN_REVIEW|RESOLVED|SPAM)$"
    ),
    limit: int = Query(default=100, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
    _: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
) -> dict[str, Any]:
    stmt = select(FeedbackSubmission)
    count_stmt = select(func.count(FeedbackSubmission.id))
    if status_filter:
        stmt = stmt.where(FeedbackSubmission.status == status_filter)
        count_stmt = count_stmt.where(FeedbackSubmission.status == status_filter)

    total = (await db.scalar(count_stmt)) or 0
    rows = (
        await db.scalars(
            stmt.order_by(FeedbackSubmission.created_at.desc()).limit(limit).offset(offset)
        )
    ).all()
    return envelope(
        [_serialize_fb(r) for r in rows],
        pagination={
            "total": total,
            "limit": limit,
            "offset": offset,
            "has_more": (offset + limit) < total,
        },
    )


@router.patch("/{feedback_id}")
async def triage_feedback(
    feedback_id: uuid.UUID,
    payload: FeedbackTriageInput,
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
) -> dict[str, Any]:
    fb = await db.scalar(select(FeedbackSubmission).where(FeedbackSubmission.id == feedback_id))
    if fb is None:
        raise NotFoundError("Feedback item not found")

    fb.status = payload.status
    if payload.admin_notes is not None:
        fb.admin_notes = payload.admin_notes
    if payload.status == "RESOLVED":
        fb.resolved_by = actor.id
        fb.resolved_at = datetime.now(UTC)

    add_audit_log(
        db,
        action="FEEDBACK_TRIAGED",
        entity_type="feedback_submission",
        entity_id=str(fb.id),
        actor_user_id=actor.id,
        after_state={"status": fb.status},
    )
    await db.commit()
    await db.refresh(fb)
    return envelope(_serialize_fb(fb))


@router.post("/bulk-delete")
async def bulk_delete_feedback(
    payload: dict[str, list[uuid.UUID]],
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
) -> dict[str, Any]:
    ids = payload.get("ids") or []
    if not ids:
        return envelope({"deleted": 0})
    from sqlalchemy import delete

    result = await db.execute(
        delete(FeedbackSubmission).where(FeedbackSubmission.id.in_(ids))
    )
    await db.commit()
    return envelope({"deleted": result.rowcount or 0})


@router.delete("/{feedback_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_feedback(
    feedback_id: uuid.UUID,
    actor: User = Depends(require_roles("TOURNAMENT_ADMIN", "SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
) -> None:
    fb = await db.scalar(select(FeedbackSubmission).where(FeedbackSubmission.id == feedback_id))
    if fb is None:
        raise NotFoundError("Feedback item not found")

    add_audit_log(
        db,
        action="FEEDBACK_DELETED",
        entity_type="feedback_submission",
        entity_id=str(fb.id),
        actor_user_id=actor.id,
        before_state={"submitter_name": fb.submitter_name, "status": fb.status},
    )
    await db.delete(fb)
    await db.commit()
