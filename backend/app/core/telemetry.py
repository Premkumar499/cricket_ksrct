from fastapi import FastAPI, Response
from prometheus_client import CONTENT_TYPE_LATEST, Counter, Gauge, Histogram, generate_latest

from app.core.config import Settings

HTTP_REQUESTS_TOTAL = Counter(
    "http_requests_total",
    "Total HTTP requests by method, route template, and status code",
    ["method", "route", "status"],
)
HTTP_REQUEST_DURATION_SECONDS = Histogram(
    "http_request_duration_seconds",
    "HTTP request latency histogram in seconds",
    ["method", "route"],
    buckets=(0.005, 0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1.0, 2.5, 5.0),
)
HTTP_REQUESTS_IN_PROGRESS = Gauge(
    "http_requests_in_progress",
    "Number of HTTP requests currently being processed",
)
CACHE_OPERATIONS_TOTAL = Counter(
    "cache_operations_total",
    "Cache lookups and mutations by result",
    ["operation", "result"],
)
SSE_ACTIVE_CONNECTIONS = Gauge(
    "sse_active_connections",
    "Active Server-Sent Events live stream subscribers",
)
TOURNAMENT_SCORE_UPDATES_TOTAL = Counter(
    "tournament_score_updates_total",
    "Total match score/result updates committed",
    ["status"],
)


def setup_telemetry(app: FastAPI, settings: Settings, async_engine=None) -> None:
    @app.get("/metrics", include_in_schema=False)
    async def prometheus_metrics() -> Response:
        return Response(content=generate_latest(), media_type=CONTENT_TYPE_LATEST)

    if settings.otel_enabled:
        from opentelemetry import trace
        from opentelemetry.instrumentation.fastapi import FastAPIInstrumentor
        from opentelemetry.instrumentation.sqlalchemy import SQLAlchemyInstrumentor
        from opentelemetry.sdk.resources import Resource
        from opentelemetry.sdk.trace import TracerProvider

        resource = Resource.create({"service.name": settings.otel_service_name})
        provider = TracerProvider(resource=resource)
        trace.set_tracer_provider(provider)
        FastAPIInstrumentor.instrument_app(app)
        if async_engine is not None:
            SQLAlchemyInstrumentor().instrument(engine=async_engine.sync_engine)
