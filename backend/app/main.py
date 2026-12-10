from contextlib import asynccontextmanager
from pathlib import Path

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from redis.asyncio import Redis

from app.api.health import router as health_router
from app.api.v1.router import api_v1_router
from app.core.config import Settings, get_settings
from app.core.exceptions import register_exception_handlers
from app.core.logging import configure_logging, get_logger
from app.core.telemetry import setup_telemetry
from app.db.session import build_engine, build_session_factory, ensure_sqlite_schema
from app.integrations.cache import CacheService
from app.integrations.storage import LocalMediaStorage
from app.middleware.observability import ObservabilityMiddleware
from app.middleware.rate_limit import RateLimitMiddleware
from app.modules.events.broker import EventBroker
from app.utils.idempotency import IdempotencyStore


def create_app(custom_settings: Settings | None = None) -> FastAPI:
    settings = custom_settings or get_settings()
    configure_logging(settings.log_level)
    logger = get_logger("lifespan")

    media_dir = Path(settings.media_root)
    media_dir.mkdir(parents=True, exist_ok=True)

    @asynccontextmanager
    async def lifespan(app: FastAPI):
        engine = build_engine(settings)
        session_factory = build_session_factory(engine)
        if settings.database_url.startswith("sqlite"):
            async with engine.begin() as connection:
                await connection.run_sync(ensure_sqlite_schema)
            logger.info("offline_database_ready", database_url=settings.database_url)
        redis_client: Redis | None = None
        if settings.redis_url:
            try:
                candidate = Redis.from_url(
                    settings.redis_url,
                    socket_connect_timeout=0.5,
                    socket_timeout=0.5,
                )
                await candidate.ping()
                redis_client = candidate
                logger.info("redis_connected", url=settings.redis_url)
            except Exception as exc:
                logger.warning("redis_unavailable_using_in_memory_fallback", error=str(exc))

        event_broker = EventBroker(redis_client)
        await event_broker.start()

        app.state.settings = settings
        app.state.engine = engine
        app.state.session_factory = session_factory
        app.state.redis = redis_client
        app.state.cache = CacheService(redis_client)
        app.state.storage = LocalMediaStorage(settings)
        app.state.event_broker = event_broker
        app.state.idempotency = IdempotencyStore(redis_client)

        logger.info("backend_started", environment=settings.environment)
        try:
            yield
        finally:
            await event_broker.stop()
            if redis_client is not None:
                await redis_client.aclose()
            await engine.dispose()
            logger.info("backend_stopped")

    docs_enabled = settings.environment != "production"
    app = FastAPI(
        title=settings.project_name,
        version="1.0.0",
        docs_url=f"{settings.api_v1_prefix}/docs" if docs_enabled else None,
        redoc_url=f"{settings.api_v1_prefix}/redoc" if docs_enabled else None,
        openapi_url=f"{settings.api_v1_prefix}/openapi.json" if docs_enabled else None,
        lifespan=lifespan,
    )

    app.add_middleware(ObservabilityMiddleware)
    app.add_middleware(RateLimitMiddleware)
    app.add_middleware(
        CORSMiddleware,
        allow_origins=settings.cors_origins,
        allow_credentials=True,
        allow_methods=["GET", "POST", "PATCH", "DELETE", "OPTIONS"],
        allow_headers=[
            "Authorization",
            "Content-Type",
            "Idempotency-Key",
            "If-None-Match",
            "X-Request-ID",
        ],
        expose_headers=["ETag", "Retry-After", "X-Request-ID"],
        max_age=3600,
    )

    register_exception_handlers(app)
    setup_telemetry(app, settings)

    app.include_router(health_router)
    app.include_router(api_v1_router, prefix=settings.api_v1_prefix)
    app.mount(settings.media_url_prefix, StaticFiles(directory=str(media_dir)), name="media")

    return app


app = create_app()
