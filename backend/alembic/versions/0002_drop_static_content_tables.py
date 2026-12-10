"""drop static content tables

Revision ID: 0002_drop_static
Revises: 907f87c6fbc3
Create Date: 2026-12-10 11:26:00.000000
"""

from alembic import op

revision = "0002_drop_static"
down_revision = "907f87c6fbc3"
branch_labels = None
depends_on = None

STATIC_TABLES = (
    "rule_sections",
    "quick_links",
    "tourist_places",
    "accommodations",
    "food_spots",
    "transport_routes",
    "contacts",
)


def upgrade() -> None:
    for table in STATIC_TABLES:
        op.execute(f"DROP TABLE IF EXISTS {table} CASCADE")


def downgrade() -> None:
    # Restore from backup_pre_simplify.dump if rollback is needed
    pass
