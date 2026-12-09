import asyncio
import uuid
from io import BytesIO
from pathlib import Path

from PIL import Image, ImageOps
from starlette.concurrency import run_in_threadpool

from app.core.config import Settings
from app.core.exceptions import AppError

Image.MAX_IMAGE_PIXELS = 25_000_000  # Guard against decompression bombs
_IMAGE_SEMAPHORE = asyncio.Semaphore(4)

ALLOWED_MAGIC = {
    "JPEG": "image/jpeg",
    "PNG": "image/png",
    "WEBP": "image/webp",
}


def _sanitize_and_encode_webp(
    raw_bytes: bytes,
    max_dim: int = 1600,
    thumb_dim: int = 400,
) -> tuple[bytes, bytes, int]:
    try:
        with Image.open(BytesIO(raw_bytes)) as img:
            fmt = (img.format or "").upper()
            if fmt not in ALLOWED_MAGIC:
                raise ValueError(f"Unsupported image format: {fmt}")

            # Auto-orient and strip EXIF/GPS metadata by creating a clean RGB/RGBA image
            img = ImageOps.exif_transpose(img)
            if img.mode not in ("RGB", "RGBA"):
                img = img.convert("RGB")

            full_img = img.copy()
            full_img.thumbnail((max_dim, max_dim), Image.Resampling.LANCZOS)
            full_buf = BytesIO()
            full_img.save(full_buf, format="WEBP", quality=84, method=4)
            full_bytes = full_buf.getvalue()

            thumb_img = img.copy()
            thumb_img.thumbnail((thumb_dim, thumb_dim), Image.Resampling.LANCZOS)
            thumb_buf = BytesIO()
            thumb_img.save(thumb_buf, format="WEBP", quality=78, method=4)
            thumb_bytes = thumb_buf.getvalue()

            return full_bytes, thumb_bytes, len(full_bytes)
    except ValueError as exc:
        raise AppError(
            "UNSUPPORTED_IMAGE_FORMAT",
            "Only valid JPEG, PNG, or WebP images are permitted (SVG is disallowed).",
            status_code=415,
        ) from exc
    except Exception as exc:
        raise AppError(
            "UNSUPPORTED_IMAGE_FORMAT",
            "Uploaded file could not be decoded as a valid image.",
            status_code=415,
        ) from exc


class LocalMediaStorage:
    def __init__(self, settings: Settings) -> None:
        self.root = Path(settings.media_root)
        self.url_prefix = settings.media_url_prefix.rstrip("/")
        self.max_bytes = settings.max_upload_bytes
        (self.root / "full").mkdir(parents=True, exist_ok=True)
        (self.root / "thumb").mkdir(parents=True, exist_ok=True)

    async def save_image(self, raw_bytes: bytes, subfolder: str = "gallery") -> tuple[str, str, int]:
        if len(raw_bytes) > self.max_bytes:
            raise AppError(
                "FILE_TOO_LARGE",
                f"Image exceeds maximum allowed size of {self.max_bytes // (1024 * 1024)} MB.",
                status_code=413,
            )

        async with _IMAGE_SEMAPHORE:
            full_bytes, thumb_bytes, size_bytes = await run_in_threadpool(
                _sanitize_and_encode_webp, raw_bytes
            )

        file_id = f"{subfolder}_{uuid.uuid4().hex}.webp"
        full_path = self.root / "full" / file_id
        thumb_path = self.root / "thumb" / file_id

        await run_in_threadpool(full_path.write_bytes, full_bytes)
        await run_in_threadpool(thumb_path.write_bytes, thumb_bytes)

        return (
            f"{self.url_prefix}/full/{file_id}",
            f"{self.url_prefix}/thumb/{file_id}",
            size_bytes,
        )

    async def delete_by_url(self, *urls: str | None) -> None:
        for url in urls:
            if not url or not url.startswith(self.url_prefix + "/"):
                continue
            rel = url[len(self.url_prefix) + 1 :]
            candidate = (self.root / rel).resolve()
            if str(candidate).startswith(str(self.root.resolve())) and candidate.is_file():
                await run_in_threadpool(candidate.unlink, True)
