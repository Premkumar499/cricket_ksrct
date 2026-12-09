import uuid
from collections.abc import AsyncGenerator, Callable

from fastapi import Depends, Request
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.exceptions import ForbiddenError, UnauthorizedError
from app.core.security import decode_access_token
from app.integrations.cache import CacheService
from app.integrations.storage import LocalMediaStorage
from app.modules.events.broker import EventBroker
from app.modules.users.models import User
from app.utils.idempotency import IdempotencyStore

bearer_scheme = HTTPBearer(auto_error=False)


async def get_db(request: Request) -> AsyncGenerator[AsyncSession, None]:
    session_factory = request.app.state.session_factory
    async with session_factory() as session:
        try:
            yield session
        except Exception:
            await session.rollback()
            raise


def get_cache(request: Request) -> CacheService:
    return request.app.state.cache


def get_storage(request: Request) -> LocalMediaStorage:
    return request.app.state.storage


def get_event_broker(request: Request) -> EventBroker:
    return request.app.state.event_broker


def get_idempotency(request: Request) -> IdempotencyStore:
    return request.app.state.idempotency


async def get_current_user(
    credentials: HTTPAuthorizationCredentials | None = Depends(bearer_scheme),
    db: AsyncSession = Depends(get_db),
) -> User:
    if credentials is None or not credentials.credentials:
        raise UnauthorizedError("AUTH_REQUIRED", "Missing Bearer authentication token")

    claims = decode_access_token(credentials.credentials)
    try:
        user_id = uuid.UUID(claims["sub"])
    except (KeyError, ValueError) as exc:
        raise UnauthorizedError("INVALID_TOKEN", "Malformed subject claim in token") from exc

    user = await db.scalar(select(User).where(User.id == user_id))
    if user is None or not user.is_active:
        raise UnauthorizedError("ACCOUNT_INACTIVE", "User account not found or inactive")
    return user


def require_roles(*allowed_roles: str) -> Callable[..., User]:
    async def _guard(user: User = Depends(get_current_user)) -> User:
        if user.role not in allowed_roles:
            raise ForbiddenError(
                "INSUFFICIENT_PERMISSIONS",
                f"Role '{user.role}' is not authorized. Required: {', '.join(allowed_roles)}",
            )
        return user

    return _guard
