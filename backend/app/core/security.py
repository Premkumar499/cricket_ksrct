import hashlib
import secrets
import uuid
from datetime import UTC, datetime, timedelta
from typing import Any

import jwt
from pwdlib import PasswordHash
from pwdlib.hashers.argon2 import Argon2Hasher
from starlette.concurrency import run_in_threadpool

from app.core.config import get_settings
from app.core.exceptions import UnauthorizedError

password_hasher = PasswordHash(
    (
        Argon2Hasher(
            time_cost=3,
            memory_cost=65536,
            parallelism=4,
        ),
    )
)


async def hash_password(plain_password: str) -> str:
    return await run_in_threadpool(password_hasher.hash, plain_password)


async def verify_password(plain_password: str, hashed_password: str) -> bool:
    return await run_in_threadpool(password_hasher.verify, plain_password, hashed_password)


def hash_opaque_token(raw_token: str) -> str:
    return hashlib.sha256(raw_token.encode("utf-8")).hexdigest()


def generate_opaque_refresh_token() -> tuple[str, str]:
    raw = secrets.token_urlsafe(32)
    return raw, hash_opaque_token(raw)


def create_access_token(
    user_id: uuid.UUID,
    role: str,
    assigned_venue_id: uuid.UUID | None = None,
) -> tuple[str, int]:
    settings = get_settings()
    now = datetime.now(UTC)
    expires_in = settings.access_token_expire_minutes * 60
    payload: dict[str, Any] = {
        "sub": str(user_id),
        "role": role,
        "venue_id": str(assigned_venue_id) if assigned_venue_id else None,
        "iat": int(now.timestamp()),
        "exp": int((now + timedelta(seconds=expires_in)).timestamp()),
        "iss": "sziu-cricket-api",
        "aud": "sziu-cricket-client",
        "jti": uuid.uuid4().hex,
    }
    encoded = jwt.encode(payload, settings.jwt_secret_key, algorithm=settings.jwt_algorithm)
    return encoded, expires_in


def decode_access_token(token: str) -> dict[str, Any]:
    settings = get_settings()
    try:
        return jwt.decode(
            token,
            settings.jwt_secret_key,
            algorithms=[settings.jwt_algorithm],
            audience="sziu-cricket-client",
            issuer="sziu-cricket-api",
        )
    except jwt.ExpiredSignatureError as exc:
        raise UnauthorizedError("TOKEN_EXPIRED", "Access token has expired") from exc
    except jwt.InvalidTokenError as exc:
        raise UnauthorizedError("INVALID_TOKEN", "Invalid authentication token") from exc
