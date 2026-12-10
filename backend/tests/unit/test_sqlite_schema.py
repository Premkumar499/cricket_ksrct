import pytest
from sqlalchemy import create_engine, event, select, text
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.core.config import Settings
from app.db.registry import Base
from app.db.session import build_engine, ensure_sqlite_schema
from app.modules.audit.models import AuditLog


def test_legacy_sqlite_venue_index_becomes_partial(tmp_path):
    database_path = tmp_path / "legacy-index.db"
    engine = create_engine(f"sqlite:///{database_path}")
    with engine.begin() as connection:
        Base.metadata.create_all(connection)
        connection.exec_driver_sql("DROP INDEX uq_matches_active_venue_slot")
        connection.exec_driver_sql(
            """
            CREATE UNIQUE INDEX uq_matches_active_venue_slot
            ON matches (venue_id, scheduled_date, session)
            """
        )

        ensure_sqlite_schema(connection)

        index_sql = connection.exec_driver_sql(
            "SELECT sql FROM sqlite_master WHERE name='uq_matches_active_venue_slot'"
        ).scalar_one()
        assert "WHERE VENUE_ID IS NOT NULL AND STATUS NOT IN" in index_sql.upper()
    engine.dispose()


async def test_sqlite_engine_enforces_foreign_keys(tmp_path):
    database_path = tmp_path / "foreign-keys.db"
    engine = build_engine(Settings(database_url=f"sqlite+aiosqlite:///{database_path}"))
    async with engine.begin() as connection:
        await connection.run_sync(Base.metadata.create_all)
        assert await connection.scalar(text("PRAGMA foreign_keys")) == 1
        with pytest.raises(IntegrityError):
            await connection.execute(
                text(
                    """
                    INSERT INTO teams (id, tournament_id, seed_number, name, short_name, pool)
                    VALUES (:id, :tournament_id, 1, 'Test Team', 'TEST', 'A')
                    """
                ),
                {"id": "a" * 32, "tournament_id": "b" * 32},
            )
    await engine.dispose()


def test_legacy_sqlite_audit_log_id_migration_preserves_rows(tmp_path):
    database_path = tmp_path / "legacy.db"
    engine = create_engine(f"sqlite:///{database_path}")

    @event.listens_for(engine, "connect")
    def enable_foreign_keys(dbapi_connection, _connection_record):
        cursor = dbapi_connection.cursor()
        cursor.execute("PRAGMA foreign_keys=ON")
        cursor.close()

    with engine.begin() as connection:
        Base.metadata.create_all(connection)
        connection.exec_driver_sql("DROP TABLE audit_logs")
        connection.exec_driver_sql(
            """
            CREATE TABLE audit_logs (
                id BIGINT NOT NULL PRIMARY KEY,
                actor_user_id CHAR(32),
                action VARCHAR(80) NOT NULL,
                entity_type VARCHAR(64) NOT NULL,
                entity_id VARCHAR(80) NOT NULL,
                before_state JSON,
                after_state JSON,
                ip_address VARCHAR(64),
                request_id VARCHAR(64),
                created_at DATETIME DEFAULT CURRENT_TIMESTAMP NOT NULL,
                FOREIGN KEY (actor_user_id) REFERENCES users(id) ON DELETE SET NULL
            )
            """
        )
        connection.exec_driver_sql(
            """
            INSERT INTO audit_logs (id, action, entity_type, entity_id)
            VALUES (41, 'TEST', 'test', 'legacy-row')
            """
        )
        ensure_sqlite_schema(connection)
        assert connection.exec_driver_sql("PRAGMA foreign_key_check").all() == []

    with Session(engine) as session:
        preserved = session.scalar(select(AuditLog).where(AuditLog.id == 41))
        assert preserved is not None
        assert preserved.entity_id == "legacy-row"

        session.add(AuditLog(action="TEST", entity_type="test", entity_id="new-row"))
        session.flush()
        assert session.scalar(
            select(AuditLog.id).where(AuditLog.entity_id == "new-row")
        ) == 42

    engine.dispose()
