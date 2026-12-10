import json
from functools import lru_cache
from pathlib import Path
from typing import Any

STATIC_CONTENT_PATH = Path(__file__).resolve().parent / "static_content.json"


@lru_cache(maxsize=1)
def load_static_content() -> dict[str, list[dict[str, Any]]]:
    if not STATIC_CONTENT_PATH.exists():
        return {}
    return json.loads(STATIC_CONTENT_PATH.read_text(encoding="utf-8"))
