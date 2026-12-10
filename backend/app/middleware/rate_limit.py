import time
from collections import defaultdict, deque

import orjson
from fastapi import Request, Response, status
from starlette.middleware.base import BaseHTTPMiddleware

from app.core.logging import get_logger, request_id_ctx

logger = get_logger("rate_limit")


class RateLimitMiddleware(BaseHTTPMiddleware):
    """Redis-backed rate limiter with automatic in-memory fallback."""

    def __init__(self, app, window_seconds: int = 60) -> None:
        super().__init__(app)
        self.window_seconds = window_seconds
        self._mem_buckets: dict[str, deque[float]] = defaultdict(deque)

    def _limit_for_request(self, request: Request) -> int | None:
        path = request.url.path
        if path.startswith("/health/") or path == "/metrics":
            return None
        if path.startswith("/api/v1/auth/"):
            return 60
        # Exempt public GET/HEAD reads so spectators behind a shared college Wi-Fi NAT IP are never blocked
        if request.method in ("GET", "HEAD"):
            return None
        if path.startswith("/api/v1/feedback") and request.method == "POST":
            return 60
        if path.startswith("/api/"):
            return 120
        return None

    async def _check_redis(self, redis_client, key: str, limit: int) -> tuple[bool, int]:
        pipe = redis_client.pipeline()
        pipe.incr(key)
        pipe.ttl(key)
        count, ttl = await pipe.execute()
        if ttl == -1:
            await redis_client.expire(key, self.window_seconds)
            ttl = self.window_seconds
        return count <= limit, max(1, int(ttl))

    def _check_memory(self, key: str, limit: int) -> tuple[bool, int]:
        now = time.monotonic()
        bucket = self._mem_buckets[key]
        cutoff = now - self.window_seconds
        while bucket and bucket[0] < cutoff:
            bucket.popleft()
        if len(bucket) >= limit:
            retry_after = max(1, int(self.window_seconds - (now - bucket[0])))
            return False, retry_after
        bucket.append(now)
        return True, self.window_seconds

    async def dispatch(self, request: Request, call_next) -> Response:
        limit = self._limit_for_request(request)
        if limit is None:
            return await call_next(request)

        client_ip = request.client.host if request.client else "unknown"
        bucket_name = "auth" if request.url.path.startswith("/api/v1/auth/") else (
            "feedback" if request.url.path.startswith("/api/v1/feedback") else "api"
        )
        key = f"rl:{bucket_name}:{client_ip}"

        allowed = True
        retry_after = self.window_seconds
        redis_client = getattr(request.app.state, "redis", None)
        if redis_client is not None:
            try:
                allowed, retry_after = await self._check_redis(redis_client, key, limit)
            except Exception:
                allowed, retry_after = self._check_memory(key, limit)
        else:
            allowed, retry_after = self._check_memory(key, limit)

        if not allowed:
            logger.warning("rate_limit_exceeded", ip=client_ip, bucket=bucket_name, path=request.url.path)
            payload = {
                "error": {
                    "code": "RATE_LIMIT_EXCEEDED",
                    "message": "Too many requests. Please retry later.",
                    "request_id": request_id_ctx.get() or "req_unknown",
                }
            }
            return Response(
                content=orjson.dumps(payload),
                status_code=status.HTTP_429_TOO_MANY_REQUESTS,
                media_type="application/json",
                headers={"Retry-After": str(retry_after)},
            )

        return await call_next(request)
