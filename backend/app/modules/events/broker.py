import asyncio
import contextlib
import uuid
from collections.abc import AsyncGenerator
from datetime import UTC, datetime
from typing import Any

import orjson
from redis.asyncio import Redis

from app.core.logging import get_logger
from app.core.telemetry import SSE_ACTIVE_CONNECTIONS

logger = get_logger("events")
REDIS_CHANNEL = "sziu:tournament:events"


class EventBroker:
    """
    Asynchronous Server-Sent Events (SSE) broadcaster using Redis Pub/Sub when available
    and seamless in-process queue fan-out as fallback. Never holds database connections.
    """

    def __init__(self, redis_client: Redis | None = None) -> None:
        self._redis = redis_client
        self._subscribers: set[asyncio.Queue[str]] = set()
        self._listener_task: asyncio.Task | None = None

    async def start(self) -> None:
        if self._redis is not None:
            try:
                await self._redis.ping()
                self._listener_task = asyncio.create_task(self._redis_listener())
            except Exception as exc:
                logger.warning("sse_redis_pubsub_unavailable_using_local", error=str(exc))

    async def stop(self) -> None:
        if self._listener_task is not None:
            self._listener_task.cancel()
            with contextlib.suppress(asyncio.CancelledError, Exception):
                await self._listener_task

    async def _redis_listener(self) -> None:
        assert self._redis is not None
        pubsub = self._redis.pubsub()
        try:
            await pubsub.subscribe(REDIS_CHANNEL)
            async for msg in pubsub.listen():
                if msg and msg.get("type") == "message":
                    raw = msg["data"]
                    text = raw.decode("utf-8") if isinstance(raw, bytes) else str(raw)
                    self._fanout_local(text)
        except asyncio.CancelledError:
            raise
        except Exception as exc:
            logger.warning("sse_redis_listener_stopped", error=str(exc))
        finally:
            with contextlib.suppress(Exception):
                await pubsub.unsubscribe(REDIS_CHANNEL)
                await pubsub.aclose()  # aclose() is the non-deprecated form in redis-py ≥ 5.0.1

    def _fanout_local(self, formatted_frame: str) -> None:
        for q in list(self._subscribers):
            if q.full():
                with contextlib.suppress(asyncio.QueueEmpty):
                    q.get_nowait()
            with contextlib.suppress(asyncio.QueueFull):
                q.put_nowait(formatted_frame)

    async def publish(self, event_type: str, payload: dict[str, Any]) -> None:
        event_id = uuid.uuid4().hex[:16]
        envelope = {
            "id": event_id,
            "type": event_type,
            "timestamp": datetime.now(UTC).isoformat(),
            "data": payload,
        }
        json_str = orjson.dumps(envelope).decode("utf-8")
        frame = f"id: {event_id}\nevent: {event_type}\ndata: {json_str}\n\n"

        if self._redis is not None and self._listener_task and not self._listener_task.done():
            try:
                await self._redis.publish(REDIS_CHANNEL, frame)
                return
            except Exception as exc:
                logger.warning("sse_redis_publish_fallback", error=str(exc))

        self._fanout_local(frame)

    async def subscribe(self) -> AsyncGenerator[str, None]:
        queue: asyncio.Queue[str] = asyncio.Queue(maxsize=64)
        self._subscribers.add(queue)
        SSE_ACTIVE_CONNECTIONS.inc()
        try:
            yield "retry: 3000\nevent: connected\ndata: {\"status\":\"connected\"}\n\n"
            while True:
                try:
                    frame = await asyncio.wait_for(queue.get(), timeout=15.0)
                    yield frame
                except TimeoutError:
                    yield ": keep-alive\n\n"
        finally:
            self._subscribers.discard(queue)
            SSE_ACTIVE_CONNECTIONS.dec()
