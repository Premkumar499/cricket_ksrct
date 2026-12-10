import uuid
from datetime import UTC, datetime, timedelta
from typing import Any

from fastapi import APIRouter, Body, Depends, Request, Response, status
from pydantic import BaseModel, ConfigDict, EmailStr, Field
from sqlalchemy import select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.dependencies import get_db
from app.core.config import get_settings
from app.core.exceptions import UnauthorizedError
from app.core.security import (
    create_access_token,
    generate_opaque_refresh_token,
    hash_opaque_token,
    verify_password,
)
from app.modules.audit.router import add_audit_log
from app.modules.auth.models import RefreshToken
from app.modules.users.models import User
from app.utils.etag import envelope

router = APIRouter(prefix="/auth", tags=["Authentication"])


class LoginRequest(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)

    email: EmailStr
    password: str = Field(min_length=4, max_length=128)


class RefreshRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    refresh_token: str | None = None


def _user_dto(user: User) -> dict[str, Any]:
    return {
        "id": str(user.id),
        "email": user.email,
        "full_name": user.full_name,
        "role": user.role,
        "assigned_venue_id": str(user.assigned_venue_id) if user.assigned_venue_id else None,
        "is_active": user.is_active,
    }


def _set_refresh_cookie(response: Response, raw_token: str) -> None:
    settings = get_settings()
    response.set_cookie(
        key=settings.refresh_cookie_name,
        value=raw_token,
        httponly=True,
        secure=settings.cookie_secure,
        samesite="lax",
        max_age=settings.refresh_token_expire_days * 86400,
        path="/api/v1/auth",
    )


@router.post("/login")
async def login(
    payload: LoginRequest,
    request: Request,
    response: Response,
    db: AsyncSession = Depends(get_db),
) -> dict[str, Any]:
    settings = get_settings()
    email_norm = payload.email.lower()
    user = await db.scalar(select(User).where(User.email == email_norm))

    if user is None or not user.is_active:
        raise UnauthorizedError("INVALID_CREDENTIALS", "Invalid email or password")

    is_valid = await verify_password(payload.password, user.password_hash)
    if not is_valid:
        user.failed_login_attempts += 1
        add_audit_log(
            db,
            action="AUTH_LOGIN_FAILED",
            entity_type="user",
            entity_id=str(user.id),
            actor_user_id=user.id,
            ip_address=request.client.host if request.client else None,
        )
        await db.commit()
        raise UnauthorizedError("INVALID_CREDENTIALS", "Invalid email or password")

    user.failed_login_attempts = 0
    user.locked_until = None

    raw_refresh, refresh_hash = generate_opaque_refresh_token()
    family_id = uuid.uuid4()
    db.add(
        RefreshToken(
            user_id=user.id,
            family_id=family_id,
            token_hash=refresh_hash,
            expires_at=datetime.now(UTC)
            + timedelta(days=settings.refresh_token_expire_days),
            ip_address=request.client.host if request.client else None,
            user_agent=(request.headers.get("User-Agent") or "")[:255],
        )
    )
    add_audit_log(
        db,
        action="AUTH_LOGIN_SUCCESS",
        entity_type="user",
        entity_id=str(user.id),
        actor_user_id=user.id,
        ip_address=request.client.host if request.client else None,
    )
    await db.commit()

    access_token, expires_in = create_access_token(user.id, user.role, user.assigned_venue_id)
    _set_refresh_cookie(response, raw_refresh)
    return envelope(
        {
            "access_token": access_token,
            "refresh_token": raw_refresh,
            "token_type": "bearer",
            "expires_in": expires_in,
            "user": _user_dto(user),
        }
    )


@router.post("/refresh")
async def refresh_access_token(
    request: Request,
    response: Response,
    payload: RefreshRequest | None = Body(default=None),
    db: AsyncSession = Depends(get_db),
) -> dict[str, Any]:
    settings = get_settings()
    raw_token = (payload.refresh_token if payload and payload.refresh_token else None) or request.cookies.get(
        settings.refresh_cookie_name
    )
    if not raw_token:
        raise UnauthorizedError("REFRESH_TOKEN_MISSING", "Refresh token is required")

    token_hash = hash_opaque_token(raw_token)
    stored = await db.scalar(
        select(RefreshToken).where(RefreshToken.token_hash == token_hash).with_for_update()
    )
    now = datetime.now(UTC)

    if stored is None:
        raise UnauthorizedError("INVALID_REFRESH_TOKEN", "Invalid refresh token")

    if stored.revoked_at is not None:
        # Token family reuse detection -> revoke entire family
        await db.execute(
            update(RefreshToken)
            .where(RefreshToken.family_id == stored.family_id, RefreshToken.revoked_at.is_(None))
            .values(revoked_at=now)
        )
        add_audit_log(
            db,
            action="AUTH_REFRESH_REUSE_DETECTED",
            entity_type="refresh_token_family",
            entity_id=str(stored.family_id),
            actor_user_id=stored.user_id,
        )
        await db.commit()
        response.delete_cookie(settings.refresh_cookie_name, path="/api/v1/auth")
        raise UnauthorizedError("REFRESH_TOKEN_REVOKED", "Session revoked due to token reuse")

    expires_at = stored.expires_at
    if expires_at.tzinfo is None:
        expires_at = expires_at.replace(tzinfo=UTC)
    if expires_at < now:
        stored.revoked_at = now
        await db.commit()
        raise UnauthorizedError("REFRESH_TOKEN_EXPIRED", "Refresh token expired")

    user = await db.scalar(select(User).where(User.id == stored.user_id))
    if user is None or not user.is_active:
        stored.revoked_at = now
        await db.commit()
        raise UnauthorizedError("ACCOUNT_INACTIVE", "User account is inactive")

    # Rotate refresh token inside same family_id
    stored.revoked_at = now
    new_raw_refresh, new_hash = generate_opaque_refresh_token()
    db.add(
        RefreshToken(
            user_id=user.id,
            family_id=stored.family_id,
            token_hash=new_hash,
            expires_at=now + timedelta(days=settings.refresh_token_expire_days),
            ip_address=request.client.host if request.client else None,
            user_agent=(request.headers.get("User-Agent") or "")[:255],
        )
    )
    await db.commit()

    access_token, expires_in = create_access_token(user.id, user.role, user.assigned_venue_id)
    _set_refresh_cookie(response, new_raw_refresh)
    return envelope(
        {
            "access_token": access_token,
            "refresh_token": new_raw_refresh,
            "token_type": "bearer",
            "expires_in": expires_in,
            "user": _user_dto(user),
        }
    )


@router.post("/logout", status_code=status.HTTP_204_NO_CONTENT)
async def logout(
    request: Request,
    response: Response,
    payload: RefreshRequest | None = Body(default=None),
    db: AsyncSession = Depends(get_db),
) -> Response:
    settings = get_settings()
    raw_token = (payload.refresh_token if payload and payload.refresh_token else None) or request.cookies.get(
        settings.refresh_cookie_name
    )
    if raw_token:
        token_hash = hash_opaque_token(raw_token)
        stored = await db.scalar(select(RefreshToken).where(RefreshToken.token_hash == token_hash))
        if stored:
            await db.execute(
                update(RefreshToken)
                .where(
                    RefreshToken.family_id == stored.family_id,
                    RefreshToken.revoked_at.is_(None),
                )
                .values(revoked_at=datetime.now(UTC))
            )
            await db.commit()

    response.delete_cookie(settings.refresh_cookie_name, path="/api/v1/auth")
    response.status_code = status.HTTP_204_NO_CONTENT
    return response
