from functools import lru_cache
from pathlib import Path

from pydantic import field_validator
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=(".env", "../.env"),
        env_file_encoding="utf-8",
        case_sensitive=False,
        extra="ignore",
    )

    environment: str = "development"
    project_name: str = "SZIU Cricket 2026-27 API"
    api_v1_prefix: str = "/api/v1"
    debug: bool = False

    # Database
    database_url: str = f"sqlite+aiosqlite:///{(Path(__file__).resolve().parents[2] / 'offline.db').as_posix()}"
    db_pool_size: int = 5
    db_max_overflow: int = 5
    db_pool_recycle: int = 1800

    # Redis (optional; falls back cleanly to in-memory cache/broker)
    redis_url: str | None = "redis://localhost:6379/0"

    # Auth / JWT
    jwt_secret_key: str = "dev-only-sziu-cricket-2026-27-secret-key-minimum-32-bytes"
    jwt_algorithm: str = "HS256"
    access_token_expire_minutes: int = 30
    refresh_token_expire_days: int = 7
    cookie_secure: bool = False
    refresh_cookie_name: str = "sziu_refresh_token"

    # Initial seeded accounts
    initial_admin_email: str = "admin@ksrct.ac.in"
    initial_admin_password: str = "KsrctCricket@2026"
    initial_scorer_email: str = "scorer@ksrct.ac.in"
    initial_scorer_password: str = "KsrctScorer@2026"

    # CORS
    cors_origins: list[str] = [
        "http://localhost:5173",
        "http://localhost:4173",
        "http://localhost:3000",
        "http://127.0.0.1:5173",
        "capacitor://localhost",
        "https://localhost",
        "http://localhost",
    ]

    # Media uploads
    media_root: str = str(Path(__file__).resolve().parents[2] / "media")
    media_url_prefix: str = "/media"
    max_upload_bytes: int = 5 * 1024 * 1024  # 5 MB

    # Observability
    otel_enabled: bool = False
    otel_service_name: str = "sziu-cricket-api"
    log_level: str = "INFO"

    @field_validator("cors_origins", mode="before")
    @classmethod
    def parse_cors_origins(cls, v: str | list[str]) -> list[str]:
        if isinstance(v, str):
            v = v.strip()
            if v.startswith("["):
                import json

                return json.loads(v)
            return [origin.strip() for origin in v.split(",") if origin.strip()]
        return v


@lru_cache
def get_settings() -> Settings:
    return Settings()
