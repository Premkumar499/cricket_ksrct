from collections.abc import AsyncGenerator

from sqlalchemy import Connection, event
from sqlalchemy.ext.asyncio import (
    AsyncEngine,
    AsyncSession,
    async_sessionmaker,
    create_async_engine,
)

from app.core.config import Settings


def ensure_sqlite_schema(connection: Connection) -> None:
    from app.db.registry import Base
    from app.modules.audit.models import AuditLog
    from app.modules.matches.models import Match

    Base.metadata.create_all(connection)

    audit_columns = connection.exec_driver_sql("PRAGMA table_info('audit_logs')").all()
    id_type = next((row[2].upper() for row in audit_columns if row[1] == "id"), None)
    if id_type != "INTEGER":
        columns = ", ".join(
            connection.dialect.identifier_preparer.quote(column.name)
            for column in AuditLog.__table__.columns
        )
        connection.exec_driver_sql(
            "CREATE TEMP TABLE _audit_logs_backup AS SELECT * FROM audit_logs"
        )
        AuditLog.__table__.drop(connection)
        AuditLog.__table__.create(connection)
        connection.exec_driver_sql(
            f"INSERT INTO audit_logs ({columns}) SELECT {columns} FROM _audit_logs_backup"
        )
        connection.exec_driver_sql("DROP TABLE _audit_logs_backup")

    venue_slot_index = next(
        index
        for index in Match.__table__.indexes
        if index.name == "uq_matches_active_venue_slot"
    )
    index_sql = connection.exec_driver_sql(
        "SELECT sql FROM sqlite_master WHERE type='index' AND name='uq_matches_active_venue_slot'"
    ).scalar_one_or_none()
    expected_predicate = "WHERE VENUE_ID IS NOT NULL AND STATUS NOT IN ('ABANDONED', 'SCRATCHED')"
    if index_sql is None or expected_predicate not in " ".join(index_sql.upper().split()):
        connection.exec_driver_sql("DROP INDEX IF EXISTS uq_matches_active_venue_slot")
        venue_slot_index.create(connection)


def build_engine(settings: Settings) -> AsyncEngine:
    connect_args: dict = {}
    if settings.database_url.startswith("postgresql+asyncpg"):
        connect_args = {
            "command_timeout": 10,
            "server_settings": {
                "statement_timeout": "5000",
                "lock_timeout": "2000",
            },
        }
    if settings.database_url.startswith("sqlite"):
        connect_args = {"check_same_thread": False}
        engine = create_async_engine(
            settings.database_url,
            pool_pre_ping=True,
            echo=settings.debug,
            connect_args=connect_args,
        )
        @event.listens_for(engine.sync_engine, "connect")
        def enable_foreign_keys(dbapi_connection, _connection_record) -> None:
            cursor = dbapi_connection.cursor()
            cursor.execute("PRAGMA foreign_keys=ON")
            cursor.close()

        return engine
    return create_async_engine(
        settings.database_url,
        pool_pre_ping=True,
        pool_size=max(settings.db_pool_size, 10),
        max_overflow=min(settings.db_max_overflow, 10),
        pool_timeout=5.0,
        pool_use_lifo=True,
        pool_recycle=settings.db_pool_recycle,
        echo=settings.debug,
        connect_args=connect_args,
    )


def build_session_factory(engine: AsyncEngine) -> async_sessionmaker[AsyncSession]:
    return async_sessionmaker(
        bind=engine,
        class_=AsyncSession,
        expire_on_commit=False,
        autoflush=False,
    )


async def yield_session(
    session_factory: async_sessionmaker[AsyncSession],
) -> AsyncGenerator[AsyncSession, None]:
    async with session_factory() as session:
        try:
            yield session
        except Exception:
            await session.rollback()
            raise
