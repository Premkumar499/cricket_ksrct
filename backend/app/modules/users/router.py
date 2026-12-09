import uuid
from datetime import UTC, datetime
from typing import Any

from fastapi import APIRouter, Depends, Query, status
from pydantic import BaseModel, ConfigDict, EmailStr, Field
from sqlalchemy import func, select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.dependencies import get_current_user, get_db, require_roles
from app.core.exceptions import ConflictError, NotFoundError
from app.core.security import hash_password
from app.modules.audit.router import add_audit_log
from app.modules.auth.models import RefreshToken
from app.modules.users.models import User
from app.utils.etag import envelope

router = APIRouter(prefix="/users", tags=["Users"])


class UserCreateInput(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)

    email: EmailStr
    full_name: str = Field(min_length=2, max_length=120)
    password: str = Field(min_length=8, max_length=128)
    role: str = Field(pattern="^(SUPER_ADMIN|TOURNAMENT_ADMIN|SCORER)$")
    assigned_venue_id: uuid.UUID | None = None


class UserUpdateInput(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)

    full_name: str | None = Field(default=None, min_length=2, max_length=120)
    password: str | None = Field(default=None, min_length=8, max_length=128)
    role: str | None = Field(default=None, pattern="^(SUPER_ADMIN|TOURNAMENT_ADMIN|SCORER)$")
    assigned_venue_id: uuid.UUID | None = None
    is_active: bool | None = None


def _serialize_user(u: User) -> dict[str, Any]:
    return {
        "id": str(u.id),
        "email": u.email,
        "full_name": u.full_name,
        "role": u.role,
        "assigned_venue_id": str(u.assigned_venue_id) if u.assigned_venue_id else None,
        "is_active": u.is_active,
        "created_at": u.created_at.isoformat(),
    }


@router.get("/me")
async def get_me(current_user: User = Depends(get_current_user)) -> dict[str, Any]:
    return envelope(_serialize_user(current_user))


@router.get("")
async def list_users(
    limit: int = Query(default=50, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
    _: User = Depends(require_roles("SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
) -> dict[str, Any]:
    total = (await db.scalar(select(func.count(User.id)))) or 0
    rows = (
        await db.scalars(select(User).order_by(User.created_at.asc()).limit(limit).offset(offset))
    ).all()
    return envelope(
        [_serialize_user(u) for u in rows],
        pagination={"total": total, "limit": limit, "offset": offset, "has_more": (offset + limit) < total},
    )


@router.post("", status_code=status.HTTP_201_CREATED)
async def create_user(
    payload: UserCreateInput,
    actor: User = Depends(require_roles("SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
) -> dict[str, Any]:
    email_norm = payload.email.lower()
    exists = await db.scalar(select(User.id).where(User.email == email_norm))
    if exists:
        raise ConflictError("DUPLICATE_EMAIL", f"User with email '{email_norm}' already exists")

    user = User(
        email=email_norm,
        full_name=payload.full_name,
        password_hash=await hash_password(payload.password),
        role=payload.role,
        assigned_venue_id=payload.assigned_venue_id,
        is_active=True,
    )
    db.add(user)
    await db.flush()
    add_audit_log(
        db,
        action="USER_CREATED",
        entity_type="user",
        entity_id=str(user.id),
        actor_user_id=actor.id,
        after_state={"email": user.email, "role": user.role},
    )
    await db.commit()
    await db.refresh(user)
    return envelope(_serialize_user(user))


@router.patch("/{user_id}")
async def update_user(
    user_id: uuid.UUID,
    payload: UserUpdateInput,
    actor: User = Depends(require_roles("SUPER_ADMIN")),
    db: AsyncSession = Depends(get_db),
) -> dict[str, Any]:
    user = await db.scalar(select(User).where(User.id == user_id))
    if user is None:
        raise NotFoundError("User not found")

    revoke_sessions = False
    if payload.full_name is not None:
        user.full_name = payload.full_name
    if payload.role is not None:
        user.role = payload.role
        revoke_sessions = True
    if "assigned_venue_id" in payload.model_fields_set:
        user.assigned_venue_id = payload.assigned_venue_id
    if payload.is_active is not None:
        user.is_active = payload.is_active
        if not payload.is_active:
            revoke_sessions = True
    if payload.password is not None:
        user.password_hash = await hash_password(payload.password)
        revoke_sessions = True

    if revoke_sessions:
        await db.execute(
            update(RefreshToken)
            .where(RefreshToken.user_id == user.id, RefreshToken.revoked_at.is_(None))
            .values(revoked_at=datetime.now(UTC))
        )

    add_audit_log(
        db,
        action="USER_UPDATED",
        entity_type="user",
        entity_id=str(user.id),
        actor_user_id=actor.id,
        after_state={"role": user.role, "is_active": user.is_active},
    )
    await db.commit()
    await db.refresh(user)
    return envelope(_serialize_user(user))
