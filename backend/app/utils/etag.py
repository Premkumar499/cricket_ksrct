import hashlib
from typing import Any

import orjson
from fastapi import Request, Response, status

from app.core.logging import request_id_ctx


def envelope(data: Any, pagination: dict[str, Any] | None = None) -> dict[str, Any]:
    meta: dict[str, Any] = {"request_id": request_id_ctx.get() or "req_local"}
    if pagination is not None:
        meta["pagination"] = pagination
    return {"data": data, "meta": meta}


def respond_with_etag(
    request: Request,
    data: Any,
    pagination: dict[str, Any] | None = None,
    max_age: int = 5,
) -> Response:
    body_obj = envelope(data, pagination=pagination)
    # Hash only `data` (excluding unique request_id) so ETag stays stable across requests!
    digest = hashlib.blake2b(orjson.dumps(data), digest_size=12).hexdigest()
    etag = f'W/"{digest}"'

    if_none_match = request.headers.get("If-None-Match")
    headers = {
        "ETag": etag,
        "Cache-Control": f"public, max-age={max_age}, must-revalidate",
    }
    if if_none_match and etag in [tag.strip() for tag in if_none_match.split(",")]:
        return Response(status_code=status.HTTP_304_NOT_MODIFIED, headers=headers)

    return Response(
        content=orjson.dumps(body_obj),
        media_type="application/json",
        headers=headers,
    )
