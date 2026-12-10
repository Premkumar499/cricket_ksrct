from typing import Any

from fastapi import FastAPI, Request, status
from fastapi.exceptions import RequestValidationError
from fastapi.responses import Response
from starlette.exceptions import HTTPException as StarletteHTTPException

from app.core.logging import get_logger, request_id_ctx

logger = get_logger("exceptions")


class AppError(Exception):
    def __init__(
        self,
        code: str,
        message: str,
        status_code: int = status.HTTP_400_BAD_REQUEST,
        details: Any = None,
        headers: dict[str, str] | None = None,
    ) -> None:
        super().__init__(message)
        self.code = code
        self.message = message
        self.status_code = status_code
        self.details = details
        self.headers = headers


class NotFoundError(AppError):
    def __init__(self, message: str = "Requested resource not found", details: Any = None) -> None:
        super().__init__("RESOURCE_NOT_FOUND", message, status.HTTP_404_NOT_FOUND, details)


class ConflictError(AppError):
    def __init__(
        self,
        code: str = "CONFLICT",
        message: str = "Resource conflict occurred",
        details: Any = None,
    ) -> None:
        super().__init__(code, message, status.HTTP_409_CONFLICT, details)


class UnauthorizedError(AppError):
    def __init__(
        self,
        code: str = "AUTH_REQUIRED",
        message: str = "Authentication required",
    ) -> None:
        super().__init__(
            code,
            message,
            status.HTTP_401_UNAUTHORIZED,
            headers={"WWW-Authenticate": "Bearer"},
        )


class ForbiddenError(AppError):
    def __init__(
        self,
        code: str = "INSUFFICIENT_PERMISSIONS",
        message: str = "You do not have permission to perform this action",
    ) -> None:
        super().__init__(code, message, status.HTTP_403_FORBIDDEN)


class ValidationDomainError(AppError):
    def __init__(self, message: str, details: Any = None) -> None:
        # HTTP_422_UNPROCESSABLE_CONTENT is the non-deprecated name in Starlette ≥ 0.41
        super().__init__(
            "VALIDATION_ERROR",
            message,
            status.HTTP_422_UNPROCESSABLE_CONTENT,
            details,
        )


def _error_payload(code: str, message: str, details: Any = None) -> dict[str, Any]:
    err: dict[str, Any] = {
        "code": code,
        "message": message,
        "request_id": request_id_ctx.get() or "req_unknown",
    }
    if details is not None:
        err["details"] = details
    return {"error": err}


def register_exception_handlers(app: FastAPI) -> None:
    def _json_resp(
        status_code: int,
        content: dict[str, Any],
        headers: dict[str, str] | None = None,
    ) -> Response:
        import orjson
        return Response(
            content=orjson.dumps(content),
            status_code=status_code,
            media_type="application/json",
            headers=headers,
        )

    @app.exception_handler(AppError)
    async def handle_app_error(_: Request, exc: AppError) -> Response:
        return _json_resp(
            status_code=exc.status_code,
            content=_error_payload(exc.code, exc.message, exc.details),
            headers=exc.headers,
        )

    @app.exception_handler(RequestValidationError)
    async def handle_validation_error(_: Request, exc: RequestValidationError) -> Response:
        cleaned_errors = []
        for item in exc.errors():
            cleaned_errors.append(
                {
                    "loc": list(item.get("loc", ())),
                    "msg": item.get("msg", "Invalid value"),
                    "type": item.get("type", "value_error"),
                }
            )
        return _json_resp(
            status_code=status.HTTP_422_UNPROCESSABLE_CONTENT,
            content=_error_payload("VALIDATION_ERROR", "Request validation failed", cleaned_errors),
        )

    @app.exception_handler(StarletteHTTPException)
    async def handle_http_exception(_: Request, exc: StarletteHTTPException) -> Response:
        code_map = {
            400: "BAD_REQUEST",
            401: "AUTH_REQUIRED",
            403: "INSUFFICIENT_PERMISSIONS",
            404: "RESOURCE_NOT_FOUND",
            405: "METHOD_NOT_ALLOWED",
            409: "CONFLICT",
            413: "FILE_TOO_LARGE",
            415: "UNSUPPORTED_MEDIA_TYPE",
            429: "RATE_LIMIT_EXCEEDED",
        }
        return _json_resp(
            status_code=exc.status_code,
            content=_error_payload(
                code_map.get(exc.status_code, "HTTP_ERROR"),
                str(exc.detail),
            ),
        )

    @app.exception_handler(Exception)
    async def handle_unexpected_error(request: Request, exc: Exception) -> Response:
        from sqlalchemy.exc import OperationalError
        from sqlalchemy.exc import TimeoutError as SATimeoutError

        is_transient_db = isinstance(
            exc,
            (OperationalError, SATimeoutError, TimeoutError, ConnectionRefusedError),
        ) or "PostgresConnectionError" in type(exc).__name__ or "InterfaceError" in type(exc).__name__

        if is_transient_db:
            logger.warning(
                "transient_database_unavailable",
                path=request.url.path,
                method=request.method,
                exc_type=type(exc).__name__,
                exc_msg=str(exc),
            )
            return _json_resp(
                status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
                content=_error_payload(
                    "SERVICE_UNAVAILABLE",
                    "Database service is temporarily unavailable. Please retry shortly.",
                ),
                headers={"Retry-After": "5"},
            )

        logger.error(
            "unhandled_server_exception",
            path=request.url.path,
            method=request.method,
            exc_type=type(exc).__name__,
            exc_msg=str(exc),
        )
        return _json_resp(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            content=_error_payload("INTERNAL_ERROR", "An unexpected internal server error occurred"),
        )
