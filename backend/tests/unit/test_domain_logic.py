import asyncio
from decimal import Decimal
from io import BytesIO

import pytest
from PIL import Image

from app.core.exceptions import AppError, ValidationDomainError
from app.integrations.cache import CacheService
from app.integrations.storage import _sanitize_and_encode_webp
from app.modules.matches.service import format_score_display, validate_and_convert_overs


def test_cricket_overs_validation_and_math():
    assert validate_and_convert_overs(Decimal("20.0"), 20) == Decimal("20")
    converted = validate_and_convert_overs(Decimal("18.3"), 20)
    assert converted == Decimal("18.5")

    # .6 balls is invalid in cricket overs notation
    with pytest.raises(ValidationDomainError):
        validate_and_convert_overs(Decimal("19.6"), 20)

    # Exceeding scheduled match quota is rejected
    with pytest.raises(ValidationDomainError):
        validate_and_convert_overs(Decimal("20.1"), 20)


def test_format_score_display():
    assert format_score_display(148, 7, Decimal("20.0")) == "148/7 (20.0)"
    assert format_score_display(120, 10, Decimal("17.4")) == "120/10 (17.4)"
    assert format_score_display(None, None, None, "155/3") == "155/3"


async def test_single_flight_cache_prevents_stampede():
    cache = CacheService(redis_client=None)
    loader_calls = 0

    async def expensive_db_loader():
        nonlocal loader_calls
        loader_calls += 1
        await asyncio.sleep(0.03)
        return {"matches": 142}

    results = await asyncio.gather(
        *[cache.get_or_set_json("test:stampede", 30, expensive_db_loader) for _ in range(25)]
    )
    assert loader_calls == 1
    assert all(r == {"matches": 142} for r in results)


def test_image_sanitizer_encodes_webp_and_blocks_svg():
    buf = BytesIO()
    Image.new("RGB", (2000, 1200), color=(20, 80, 160)).save(buf, format="PNG")
    full_webp, thumb_webp, size = _sanitize_and_encode_webp(buf.getvalue())
    assert size > 0
    with Image.open(BytesIO(full_webp)) as out_full:
        assert out_full.format == "WEBP"
        assert max(out_full.size) <= 1600
    with Image.open(BytesIO(thumb_webp)) as out_thumb:
        assert out_thumb.format == "WEBP"
        assert max(out_thumb.size) <= 400

    svg_payload = b'<svg xmlns="http://www.w3.org/2000/svg"><script>alert(1)</script></svg>'
    with pytest.raises(AppError) as exc_info:
        _sanitize_and_encode_webp(svg_payload)
    assert exc_info.value.status_code == 415
