import hashlib
import time
from typing import Any

import orjson
from redis.asyncio import Redis


class IdempotencyStore:
    def __init__(self, redis_client: Redis | None = None) -> None:
        self._redis = redis_client
        self._memory: dict[str, tuple[float, bytes]] = {}

    def _make_key(self, scope: str, idempotency_key: str) -> str:
        digest = hashlib.sha256(f"{scope}:{idempotency_key}".encode()).hexdigest()[:32]
        return f"idemp:v1:{digest}"

    async def get(self, scope: str, idempotency_key: str | None) -> dict[str, Any] | None:
        if not idempotency_key:
            return None
        key = self._make_key(scope, idempotency_key)
        if self._redis is not None:
            try:
                raw = await self._redis.get(key)
                if raw:
                    return orjson.loads(raw)
            except Exception:
                pass
        item = self._memory.get(key)
        if item and item[0] > time.monotonic():
            return orjson.loads(item[1])
        return None

    async def set(
        self,
        scope: str,
        idempotency_key: str | None,
        response_data: dict[str, Any],
        ttl_seconds: int = 86400,
    ) -> None:
        if not idempotency_key:
            return
        key = self._make_key(scope, idempotency_key)
        raw = orjson.dumps(response_data)
        if self._redis is not None:
            try:
                await self._redis.set(key, raw, ex=ttl_seconds)
                return
            except Exception:
                pass
        self._memory[key] = (time.monotonic() + ttl_seconds, raw)
