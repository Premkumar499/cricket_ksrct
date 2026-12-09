from fastapi import APIRouter, Request, status
from fastapi.responses import JSONResponse
from sqlalchemy import text

router = APIRouter(tags=["Health"])


@router.get("/health/live")
async def health_live() -> dict[str, str]:
    return {"status": "alive"}


@router.get("/health/ready")
async def health_ready(request: Request) -> JSONResponse:
    checks: dict[str, str] = {}
    overall_ok = True

    session_factory = getattr(request.app.state, "session_factory", None)
    if session_factory is None:
        checks["database"] = "not_initialized"
        overall_ok = False
    else:
        try:
            async with session_factory() as session:
                await session.execute(text("SELECT 1"))
            checks["database"] = "ok"
        except Exception as exc:
            checks["database"] = f"error: {type(exc).__name__}"
            overall_ok = False

    redis_client = getattr(request.app.state, "redis", None)
    if redis_client is None:
        checks["redis"] = "disabled_using_memory_fallback"
    else:
        try:
            await redis_client.ping()
            checks["redis"] = "ok"
        except Exception:
            checks["redis"] = "degraded_using_memory_fallback"

    return JSONResponse(
        status_code=status.HTTP_200_OK if overall_ok else status.HTTP_503_SERVICE_UNAVAILABLE,
        content={"status": "ready" if overall_ok else "unready", "checks": checks},
    )
