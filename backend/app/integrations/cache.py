import asyncio
import time
from collections.abc import Awaitable, Callable
from typing import Any

import orjson
from redis.asyncio import Redis

from app.core.logging import get_logger
from app.core.telemetry import CACHE_OPERATIONS_TOTAL

logger = get_logger("cache")


class CacheService:
    """
    Resilient read-through cache supporting Redis with automatic graceful fallback
    to an in-process TTL cache + single-flight asyncio.Lock stampede protection.
    """

    def __init__(self, redis_client: Redis | None = None) -> None:
        self._redis = redis_client
        self._memory: dict[str, tuple[float, bytes]] = {}
        self._locks: dict[str, asyncio.Lock] = {}

    def _get_lock(self, key: str) -> asyncio.Lock:
        lock = self._locks.get(key)
        if lock is None:
            if len(self._locks) > 2048:
                self._locks.clear()
            lock = asyncio.Lock()
            self._locks[key] = lock
        return lock

    async def get_raw(self, key: str) -> bytes | None:
        if self._redis is not None:
            try:
                val = await self._redis.get(key)
                if val is not None:
                    CACHE_OPERATIONS_TOTAL.labels("get", "hit").inc()
                    return val
                CACHE_OPERATIONS_TOTAL.labels("get", "miss").inc()
                return None
            except Exception as exc:
                CACHE_OPERATIONS_TOTAL.labels("get", "error").inc()
                logger.warning("redis_get_fallback", key=key, error=str(exc))

        entry = self._memory.get(key)
        if entry is not None:
            expires_at, data = entry
            if expires_at > time.monotonic():
                CACHE_OPERATIONS_TOTAL.labels("get", "hit").inc()
                return data
            self._memory.pop(key, None)
        CACHE_OPERATIONS_TOTAL.labels("get", "miss").inc()
        return None

    async def set_raw(self, key: str, payload: bytes, ttl_seconds: int = 30) -> None:
        if self._redis is not None:
            try:
                await self._redis.set(key, payload, ex=ttl_seconds)
                CACHE_OPERATIONS_TOTAL.labels("set", "ok").inc()
                return
            except Exception as exc:
                CACHE_OPERATIONS_TOTAL.labels("set", "error").inc()
                logger.warning("redis_set_fallback", key=key, error=str(exc))

        if len(self._memory) > 4096:
            now = time.monotonic()
            self._memory = {k: v for k, v in self._memory.items() if v[0] > now}
        self._memory[key] = (time.monotonic() + ttl_seconds, payload)
        CACHE_OPERATIONS_TOTAL.labels("set", "ok").inc()

    async def get_or_set_json(
        self,
        key: str,
        ttl_seconds: int,
        loader: Callable[[], Awaitable[Any]],
    ) -> Any:
        cached = await self.get_raw(key)
        if cached is not None:
            return orjson.loads(cached)

        async with self._get_lock(key):
            # Re-check after acquiring single-flight lock
            cached = await self.get_raw(key)
            if cached is not None:
                return orjson.loads(cached)

            fresh = await loader()
            serialized = orjson.dumps(fresh)
            await self.set_raw(key, serialized, ttl_seconds=ttl_seconds)
            return orjson.loads(serialized)

    async def invalidate_prefix(self, *prefixes: str) -> None:
        for prefix in prefixes:
            for k in [k for k in list(self._memory.keys()) if k.startswith(prefix)]:
                self._memory.pop(k, None)

        if self._redis is not None:
            try:
                for prefix in prefixes:
                    keys = [k async for k in self._redis.scan_iter(match=f"{prefix}*", count=200)]
                    if keys:
                        await self._redis.delete(*keys)
                CACHE_OPERATIONS_TOTAL.labels("invalidate", "ok").inc()
            except Exception as exc:
                CACHE_OPERATIONS_TOTAL.labels("invalidate", "error").inc()
                logger.warning("redis_invalidate_failed", prefixes=prefixes, error=str(exc))
