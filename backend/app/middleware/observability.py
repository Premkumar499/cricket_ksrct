import re
import time
import uuid

from starlette.middleware.base import BaseHTTPMiddleware
from starlette.requests import Request
from starlette.responses import Response

from app.core.logging import get_logger, request_id_ctx
from app.core.telemetry import (
    HTTP_REQUEST_DURATION_SECONDS,
    HTTP_REQUESTS_IN_PROGRESS,
    HTTP_REQUESTS_TOTAL,
)

logger = get_logger("http")
SAFE_REQ_ID_RE = re.compile(r"^[A-Za-z0-9_\-\.]{4,64}$")


class ObservabilityMiddleware(BaseHTTPMiddleware):
    async def dispatch(self, request: Request, call_next) -> Response:
        incoming_id = request.headers.get("X-Request-ID", "")
        req_id = incoming_id if SAFE_REQ_ID_RE.match(incoming_id) else f"req_{uuid.uuid4().hex[:24]}"
        token = request_id_ctx.set(req_id)

        start = time.perf_counter()
        HTTP_REQUESTS_IN_PROGRESS.inc()
        status_code = 500
        try:
            response = await call_next(request)
            status_code = response.status_code
            response.headers["X-Request-ID"] = req_id
            response.headers.setdefault("X-Content-Type-Options", "nosniff")
            return response
        finally:
            duration = time.perf_counter() - start
            HTTP_REQUESTS_IN_PROGRESS.dec()
            route = request.scope.get("route")
            route_path = getattr(route, "path", request.url.path)
            if route_path != "/metrics":
                HTTP_REQUESTS_TOTAL.labels(request.method, route_path, str(status_code)).inc()
                HTTP_REQUEST_DURATION_SECONDS.labels(request.method, route_path).observe(duration)
                if duration > 0.5 or status_code >= 500:
                    logger.info(
                        "http_request",
                        method=request.method,
                        path=request.url.path,
                        route=route_path,
                        status_code=status_code,
                        duration_ms=round(duration * 1000, 2),
                    )
            request_id_ctx.reset(token)
