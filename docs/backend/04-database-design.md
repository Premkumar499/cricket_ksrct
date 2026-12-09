# 04 — PostgreSQL Database Architecture

## 1. Domain Entity Analysis & Normalization Principles

The database schema is designed in **Third Normal Form (3NF)** for **PostgreSQL 16**, directly derived from the verified tournament datasets (`source/TOURNAMENT_SOURCE_DATA.md`, `source/scraped_fixtures_2026_27.json`, `src/data/*`, and all 30 frontend pages).

### Key Domain Constraints Discovered During Codebase Audit
1. **Non-Unique Team Abbreviations:** Across the 142 participating universities, `short_name` collides frequently (e.g., `AU` appears 6 times; `KU` and `PU` 5 times; `BU` and `JNTU` 4 times). Therefore, `(tournament_id, seed_number)` and `(tournament_id, lower(name))` carry `UNIQUE` constraints, whereas `short_name` is **indexed but non-unique**.
2. **Self-Referential Knockout Bracket DAG:** Matches `27–142` reference upstream match outcomes (`"Winner of Match X"` and, for Match #141 `LSF`, `"Loser of Match 139"` vs `"Loser of Match 140"`), while Seeds `#1` (`VTU, BELGAM`), `#71` (`REVA UNIVERSITY`), `#72` (`ANNA UNIVERSITY, CHENNAI`), and `#142` (`OSMANIA UNIVERSITY`) enter directly at Quarter-Finals (`Matches 135–138`). Modeling `source_match1_id` + `source_match1_outcome` (`WINNER` | `LOSER`) and `source_match2_id` + `source_match2_outcome` natively in PostgreSQL enables **100% server-enforced atomic bracket advancement**.
3. **Dynamic Daily Ground Assignment:** Matches initially have `venue_id = NULL` (`"TBD"`) until the Organizing Committee assigns daily grounds (`G1`–`G13`). Once assigned, a **partial unique index** guarantees no two active matches can double-book the same ground in the same `(scheduled_date, session)`.
4. **No Unnecessary Tables:** Rather than creating separate single-row tables for emergency contacts, committee members, ambulances, and hospitals, a unified `contacts` table discriminated by `category` serves `/contacts`, `/emergency`, and `/committee` cleanly without schema bloat. Similarly, `food_spots` cleanly supports both official campus meals and nearby restaurants.

---

## 2. Entity Relationship Diagram (ERD)

```mermaid
erDiagram
    USERS ||--o{ REFRESH_TOKENS : "owns"
    USERS ||--o{ ANNOUNCEMENTS : "publishes"
    USERS ||--o{ GALLERY_ITEMS : "uploads"
    USERS ||--o{ AUDIT_LOGS : "triggers"
    VENUES ||--o{ USERS : "assigned_ground_for_scorer"

    TOURNAMENTS ||--o{ TEAMS : "registers"
    TOURNAMENTS ||--o{ MATCHES : "schedules"
    TOURNAMENTS ||--o{ TEAM_STANDINGS : "ranks"

    TEAMS ||--o{ TEAM_PLAYERS : "rosters"
    TEAMS ||--|| TEAM_STANDINGS : "has_standing"
    TEAMS ||--o{ MATCHES : "plays_as_team1_or_team2"

    VENUES ||--o{ MATCHES : "hosts"
    MATCHES ||--o{ MATCHES : "advances_winner_or_loser_to"
    MATCHES ||--o{ GALLERY_ITEMS : "featured_in"

    USERS {
        uuid id PK
        varchar email "UNIQUE"
        varchar full_name
        varchar password_hash "Argon2id"
        varchar role "SUPER_ADMIN | TOURNAMENT_ADMIN | SCORER"
        uuid assigned_venue_id FK "Nullable for SCORER scope"
        int failed_login_attempts
        timestamptz locked_until
        boolean is_active
        timestamptz created_at
        timestamptz updated_at
    }

    REFRESH_TOKENS {
        uuid id PK
        uuid user_id FK
        uuid family_id "Token rotation family"
        varchar token_hash "SHA-256 of opaque token"
        timestamptz expires_at
        timestamptz revoked_at
        inet ip_address
        varchar user_agent
        timestamptz created_at
    }

    TOURNAMENTS {
        uuid id PK
        varchar slug "UNIQUE e.g. sziu-men-2026-27"
        varchar name
        varchar organizing_university
        varchar host_institution
        date start_date
        date end_date
        timestamptz countdown_target
        varchar whatsapp_group_url
        jsonb overs_by_stage
        boolean is_active
        timestamptz created_at
        timestamptz updated_at
    }

    VENUES {
        uuid id PK
        varchar code "UNIQUE e.g. G1..G13, RG1"
        varchar name
        text address
        text description
        numeric distance_km
        varchar map_link
        varchar image_url
        jsonb facilities
        jsonb rules
        boolean is_reserve
        int display_order
        timestamptz created_at
        timestamptz updated_at
    }

    TEAMS {
        uuid id PK
        uuid tournament_id FK
        smallint seed_number "1..142 UNIQUE per tournament"
        varchar name "UNIQUE per tournament"
        varchar short_name "Non-unique e.g. AU, BU"
        varchar pool "A | B | C | D"
        varchar state_name "KA | TN | AP | TG | KL | PY"
        varchar logo_url
        varchar captain_name
        varchar manager_name
        varchar manager_phone
        varchar coach_name
        timestamptz created_at
        timestamptz updated_at
    }

    TEAM_PLAYERS {
        uuid id PK
        uuid team_id FK
        varchar full_name
        smallint jersey_number
        varchar playing_role
        varchar aiu_number_id
        boolean is_captain
        timestamptz created_at
        timestamptz updated_at
    }

    MATCHES {
        uuid id PK
        uuid tournament_id FK
        smallint match_number "1..142 UNIQUE per tournament"
        varchar stage "POOL | PQ | QF1..4 | SF1..2 | LSF | FINALS"
        date scheduled_date
        varchar session "FN | AN"
        time scheduled_time
        smallint overs_per_side "20 | 30 | 50"
        uuid venue_id FK "Nullable when TBD"
        uuid team1_id FK "Nullable until upstream resolved"
        uuid team2_id FK "Nullable until upstream resolved"
        uuid source_match1_id FK "Self-FK upstream match 1"
        varchar source_match1_outcome "WINNER | LOSER"
        uuid source_match2_id FK "Self-FK upstream match 2"
        varchar source_match2_outcome "WINNER | LOSER"
        varchar team1_placeholder "e.g. Winner of Match 1"
        varchar team2_placeholder "e.g. Loser of Match 140"
        varchar status "UPCOMING | LIVE | COMPLETED | ABANDONED | SCRATCHED"
        smallint team1_runs
        smallint team1_wickets
        numeric team1_overs
        varchar team1_score_display
        smallint team2_runs
        smallint team2_wickets
        numeric team2_overs
        varchar team2_score_display
        uuid winner_team_id FK
        varchar result_type "NORMAL | TIE | NO_RESULT | WALKOVER"
        varchar result_summary
        varchar player_of_match
        int version "Optimistic lock counter"
        timestamptz created_at
        timestamptz updated_at
    }

    TEAM_STANDINGS {
        uuid id PK
        uuid tournament_id FK
        uuid team_id FK "UNIQUE 1:1 with TEAMS"
        smallint played
        smallint won
        smallint lost
        smallint tied
        smallint no_result
        smallint points
        int runs_scored
        numeric overs_faced
        int runs_conceded
        numeric overs_bowled
        numeric nrr "NUMERIC(7,3)"
        timestamptz updated_at
    }

    ANNOUNCEMENTS {
        uuid id PK
        varchar title
        text message
        varchar announcement_type "info | important | update"
        boolean is_pinned
        boolean is_published
        uuid created_by FK
        timestamptz published_at
        timestamptz created_at
        timestamptz updated_at
    }

    GALLERY_ITEMS {
        uuid id PK
        varchar category "opening | matches | awards | venues"
        varchar caption
        varchar image_url
        varchar thumbnail_url
        int file_size_bytes
        varchar mime_type
        uuid match_id FK
        uuid uploaded_by FK
        int display_order
        timestamptz created_at
    }

    ACCOMMODATIONS {
        uuid id PK
        varchar name
        varchar accommodation_type "MANAGERS | PLAYERS | OFFICIALS"
        text address
        varchar distance_info
        varchar check_in_time
        varchar check_out_time
        jsonb facilities
        varchar contact_label
        varchar contact_phone
        varchar image_url
        numeric latitude
        numeric longitude
        varchar map_query
        int display_order
        timestamptz created_at
        timestamptz updated_at
    }

    FOOD_SPOTS {
        uuid id PK
        varchar category "OFFICIAL_MEAL | NEARBY_RESTAURANT"
        varchar name
        varchar food_type
        varchar cuisine_or_area
        varchar timing_info
        varchar venue_or_distance
        varchar cost_display
        numeric rating
        varchar map_link
        int display_order
        timestamptz created_at
        timestamptz updated_at
    }

    TRANSPORT_ROUTES {
        uuid id PK
        varchar category "STATION_PICKUP | OPTIONAL_PICKUP | CAMPUS_SHUTTLE"
        varchar title
        text description
        varchar mode
        jsonb timings
        int fare_inr
        varchar contact_name
        varchar contact_phone
        varchar image_url
        int display_order
        timestamptz created_at
        timestamptz updated_at
    }

    CONTACTS {
        uuid id PK
        varchar category "PATRON | ORGANIZING_COMMITTEE | FUNCTIONAL_COMMITTEE | SUPPORT | EMERGENCY | AMBULANCE | HOSPITAL"
        varchar name
        varchar role_or_type
        varchar affiliation_or_location
        varchar distance_info
        varchar phone
        varchar email
        varchar map_link
        boolean available_24x7
        boolean is_highlighted
        int display_order
        timestamptz created_at
        timestamptz updated_at
    }

    RULE_SECTIONS {
        uuid id PK
        varchar slug "UNIQUE"
        varchar title
        varchar icon_name
        jsonb items
        int display_order
        timestamptz created_at
        timestamptz updated_at
    }

    QUICK_LINKS {
        uuid id PK
        varchar label
        varchar path
        varchar icon_name
        varchar color_classes
        varchar section "PRIMARY | ORGANIZER"
        boolean is_enabled
        int display_order
        timestamptz updated_at
    }

    TOURIST_PLACES {
        uuid id PK
        varchar name
        varchar location
        varchar timings
        text description
        varchar image_url
        varchar map_link
        int display_order
        timestamptz created_at
        timestamptz updated_at
    }

    FEEDBACK_SUBMISSIONS {
        uuid id PK
        varchar submitter_name
        varchar submitter_role "Player | Team Manager | Coach | Official | Student | Other"
        text message
        varchar status "NEW | IN_REVIEW | RESOLVED | SPAM"
        text admin_notes
        varchar ip_hash
        uuid resolved_by FK
        timestamptz resolved_at
        timestamptz created_at
    }

    AUDIT_LOGS {
        bigint id PK
        uuid actor_user_id FK
        varchar action "e.g. MATCH_SCORE_UPDATED"
        varchar entity_type
        varchar entity_id
        jsonb before_state
        jsonb after_state
        inet ip_address
        varchar request_id
        timestamptz created_at
    }
```

---

## 3. Relationship Cardinality Summary

| Relationship | Type | Foreign Key & `ON DELETE` Policy | Integrity Purpose |
|---|---|---|---|
| `teams` <-> `team_standings` | **One-to-One (1:1)** | `team_standings.team_id` (`UNIQUE`, `ON DELETE CASCADE`) | Every registered university has exactly one standings row. |
| `tournaments` -> `teams`, `matches` | **One-to-Many (1:N)** | `tournament_id` (`ON DELETE RESTRICT`) | Prevents accidental deletion of an active tournament containing fixtures. |
| `teams` -> `team_players` | **One-to-Many (1:N)** | `team_players.team_id` (`ON DELETE CASCADE`) | Deleting a draft team removes its roster entries cleanly. |
| `venues` -> `matches` | **One-to-Many (1:N)** | `matches.venue_id` (`NULLABLE`, `ON DELETE SET NULL`) | Allows `"TBD"` ground assignments and safe venue edits. |
| `matches` -> `matches` (Bracket) | **Self-Referencing DAG (1:N)** | `source_match1_id`, `source_match2_id` (`ON DELETE RESTRICT`) | Models knockout progression (`Winner/Loser of Match X`) directly in relational form. |
| `teams` <-> `matches` | **Many-to-Many (M:N via 2 role FKs)** | `matches.team1_id`, `matches.team2_id`, `matches.winner_team_id` (`ON DELETE RESTRICT`) | A cricket match strictly involves at most 2 fixed slots (`team1`, `team2`), so two explicit FKs with `CHECK` constraints are far cleaner and faster than an unbounded join table. |

---

## 4. Detailed Table Constraints & Data Integrity Rules

All primary keys use **UUIDv7** (time-ordered UUIDs generated in Python via `uuid6`/`uuid7` or Postgres `gen_random_uuid()`), except append-only `audit_logs` which uses `BIGINT GENERATED ALWAYS AS IDENTITY` for compact sequential B-Tree insertion. All timestamps use `TIMESTAMPTZ` (`TIMESTAMP WITH TIME ZONE` stored in UTC).

### Critical Declarative `CHECK` & `UNIQUE` Constraints

1. **`teams` Table:**
   - `UNIQUE (tournament_id, seed_number)` + `CHECK (seed_number BETWEEN 1 AND 512)`
   - `UNIQUE (tournament_id, name)`
   - `CHECK (pool IN ('A', 'B', 'C', 'D'))`
2. **`matches` Table:**
   - `UNIQUE (tournament_id, match_number)` + `CHECK (match_number > 0)`
   - `CHECK (team1_id IS NULL OR team2_id IS NULL OR team1_id <> team2_id)` — **A team can never be scheduled against itself.**
   - `CHECK (winner_team_id IS NULL OR winner_team_id = team1_id OR winner_team_id = team2_id)` — **The declared winner must be one of the two participating teams.**
   - `CHECK (session IN ('FN', 'AN'))`
   - `CHECK (status IN ('UPCOMING', 'LIVE', 'COMPLETED', 'ABANDONED', 'SCRATCHED'))`
   - `CHECK (overs_per_side IN (20, 30, 50) OR (overs_per_side BETWEEN 5 AND 50))` — Supports AIU rain-curtailed overs (5–50) while defaulting to 20/30/50.
   - `CHECK (team1_wickets IS NULL OR team1_wickets BETWEEN 0 AND 10)` (and same for `team2_wickets`).
   - `CHECK (team1_runs IS NULL OR team1_runs >= 0)` (and same for `team2_runs`).
   - `CHECK (source_match1_outcome IS NULL OR source_match1_outcome IN ('WINNER', 'LOSER'))`
   - `CHECK (version >= 1)`
3. **`team_standings` Table:**
   - `UNIQUE (tournament_id, team_id)`
   - `CHECK (played = won + lost + tied + no_result)` — **Mathematical consistency enforced at the storage engine level.**
   - `CHECK (played >= 0 AND won >= 0 AND lost >= 0 AND tied >= 0 AND no_result >= 0 AND points >= 0)`
4. **`tournaments` Table:**
   - `CHECK (end_date >= start_date)`
5. **`feedback_submissions` Table:**
   - `CHECK (char_length(trim(submitter_name)) BETWEEN 2 AND 120)`
   - `CHECK (char_length(trim(message)) BETWEEN 5 AND 3000)`

---

## 5. Indexing Strategy (Zero Redundant Indexes)

Every index maps directly to an actual frontend query pattern or foreign-key join (`PostgreSQL does not auto-index foreign key columns`):

| Table | Index Name | Definition | Query Accelerated |
|---|---|---|---|
| `matches` | `ix_matches_schedule_lookup` | `(tournament_id, scheduled_date, session, match_number)` | Powers `/schedule` (`MatchTimeView` & `MatchScheduleTable`) date + FN/AN session filter and sort in a single index scan. |
| `matches` | `ix_matches_status` | `(tournament_id, status, scheduled_date DESC)` | Powers `/results` (`COMPLETED` matches) and live ticker (`LIVE` matches). |
| `matches` | `uq_matches_active_venue_slot` | **Partial Unique:** `UNIQUE (venue_id, scheduled_date, session) WHERE venue_id IS NOT NULL AND status NOT IN ('ABANDONED', 'SCRATCHED')` | **Prevents double-booking Ground G1–G13** on the same date & session while permitting multiple `"TBD"` (`venue_id IS NULL`) rows! |
| `matches` | `ix_matches_source1` / `ix_matches_source2` | `(source_match1_id)` and `(source_match2_id) WHERE source_match1_id IS NOT NULL` | Instant $O(\log N)$ lookup of downstream knockout match(es) when a match finishes. |
| `matches` | `ix_matches_team1` / `ix_matches_team2` | `(team1_id)` and `(team2_id)` | Team-specific fixture filtering and FK join performance. |
| `teams` | `ix_teams_pool_seed` | `(tournament_id, pool, seed_number)` | Powers `FixturesView` (`Pool A`–`Pool D` ordered by seed 1..142). |
| `teams` | `ix_teams_search_trgm` | `USING gin (name gin_trgm_ops, short_name gin_trgm_ops)` (`pg_trgm`) | Sub-millisecond case-insensitive substring search (`ILIKE '%query%'`) on `/teams`. |
| `team_standings` | `ix_standings_leaderboard` | `(tournament_id, points DESC, nrr DESC, won DESC)` | Powers `/results` Points Table leaderboard without in-memory sorting. |
| `announcements` | `ix_announcements_feed` | `(is_published, is_pinned DESC, published_at DESC) WHERE is_published = TRUE` | Partial index powering Home `AnnouncementCard` and `/notifications` feed. |
| `gallery_items` | `ix_gallery_category_order` | `(category, display_order ASC, created_at DESC)` | Powers `/gallery` tab filtering (`opening`, `matches`, `awards`). |
| `contacts` | `ix_contacts_category_order` | `(category, display_order ASC)` | Powers `/contacts`, `/emergency`, and `/committee`. |
| `feedback_submissions` | `ix_feedback_status_created` | `(status, created_at DESC)` | Powers `/admin/feedback` inbox triage & pagination. |
| `refresh_tokens` | `ix_refresh_tokens_hash` | `UNIQUE (token_hash)` + `(user_id) WHERE revoked_at IS NULL` | Instant token validation and user session revocation. |
| `audit_logs` | `ix_audit_logs_entity_time` | `(entity_type, entity_id, created_at DESC)` | Audit history lookup for any match, team, or user. |

---

## 6. Concurrency, Race Conditions & Locking Strategy

### Identified Race Conditions & Engineered Solutions

| Race Condition Scenario | Failure Without Protection | PostgreSQL + Application Control |
|---|---|---|
| **1. Dual Scorer / Admin Simultaneous Score Edit** (Two officials edit Match #14 at the same time) | Second `PATCH` silently overwrites first official's score/winner ("Lost Update"). | **Optimistic Concurrency Control (`version` column):** Client submits `version: 3`. SQL executes `UPDATE matches SET ..., version = version + 1 WHERE id = $1 AND version = 3`. If `rowcount == 0`, abort and return `409 Conflict` with latest match payload. |
| **2. Match Completion + Downstream Knockout Advancement** (Match #139 `SF1` and Match #140 `SF2` finish at the exact same millisecond, both updating downstream Match #142 `FINALS` and Match #141 `LSF`) | Concurrent updates on Match #142 could clobber `team1_id` vs `team2_id` or deadlock if locks are acquired out of order. | **Pessimistic Row-Level Locking (`SELECT ... FOR UPDATE`) in Deterministic ID Order:** Inside a single transaction, lock target match + downstream dependent matches ordered by `match_number ASC`, apply column-targeted updates (`team1_id` when `source_match1_id = current.id`, `team2_id` when `source_match2_id = current.id`), increment downstream `version`, and update `team_standings`. |
| **3. Result Correction / Reversal** (Admin changes winner of completed Match #1 from Mandya Univ to Annamalai Univ before Match #27 starts) | Downstream Match #27 retains wrong team; `team_standings` double-counts `played` and `won`! | **Idempotent Re-projection + State Guard:** Before altering a `COMPLETED` match's winner, `MatchService` locks downstream matches `FOR UPDATE`, verifies downstream Match #27 is still `UPCOMING` (blocking reversal with `409 Conflict` if Match #27 is already `LIVE`/`COMPLETED`), recomputes both teams' `team_standings` from authoritative completed match rows (`SUM/COUNT` aggregation rather than fragile `played = played + 1` increments!), and updates Match #27's slot atomically. |
| **4. Double-Booking Ground G1** (Two coordinators assign Ground 1 to Match #5 and Match #6 for `17 Dec FN`) | Two teams arrive at Ground 1 simultaneously. | **Partial Unique Index `uq_matches_active_venue_slot`:** PostgreSQL rejects the second commit immediately with `UniqueViolationError` (`23505`), mapped to HTTP `409 Conflict` (`VENUE_SLOT_OCCUPIED`). |
| **5. Double-Tap Form Submission on Slow Mobile Network** (Spectator taps "Submit Feedback" twice) | Duplicate feedback tickets created. | **`Idempotency-Key` Header + Frontend Submit Lock:** FastAPI caches `(idempotency_key, route, body_hash) -> response` in Redis for 24 hours; retries replay the original `201 Created` response. |

### Transaction Isolation Level
- **Default Isolation:** PostgreSQL `READ COMMITTED` for all standard reads and single-row writes (maximizes throughput, zero unnecessary serialization aborts).
- **Explicit Locking for Multi-Row Mutations:** `MatchService.record_result()` uses `READ COMMITTED` combined with explicit `SELECT ... FOR UPDATE` in ascending primary-key / `match_number` order on affected `matches` and `team_standings` rows. Because `team_standings` is recomputed deterministically from committed + current-tx completed matches for the two locked teams, phantom drift is impossible without paying global `SERIALIZABLE` retry overhead.

---

## 7. SQLAlchemy 2.0 Declarative Model Design (Core Excerpt)

```python
from datetime import date, datetime, time
from decimal import Decimal
import uuid
from sqlalchemy import (
    CheckConstraint, Date, DateTime, ForeignKey, Index, Integer,
    Numeric, SmallInteger, String, Text, Time, UniqueConstraint, func, text,
)
from sqlalchemy.dialects.postgresql import JSONB, UUID
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column, relationship


class Base(DeclarativeBase):
    pass


class TimestampMixin:
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), nullable=False
    )
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), onupdate=func.now(), nullable=False
    )


class Team(Base, TimestampMixin):
    __tablename__ = "teams"
    __table_args__ = (
        UniqueConstraint("tournament_id", "seed_number", name="uq_teams_tournament_seed"),
        UniqueConstraint("tournament_id", "name", name="uq_teams_tournament_name"),
        CheckConstraint("pool IN ('A', 'B', 'C', 'D')", name="ck_teams_pool"),
        CheckConstraint("seed_number BETWEEN 1 AND 512", name="ck_teams_seed_range"),
        Index("ix_teams_pool_seed", "tournament_id", "pool", "seed_number"),
    )

    id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    tournament_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("tournaments.id", ondelete="RESTRICT"), nullable=False
    )
    seed_number: Mapped[int] = mapped_column(SmallInteger, nullable=False)
    name: Mapped[str] = mapped_column(String(200), nullable=False)
    short_name: Mapped[str] = mapped_column(String(16), nullable=False)  # Intentionally non-unique
    pool: Mapped[str] = mapped_column(String(2), nullable=False)
    state_name: Mapped[str | None] = mapped_column(String(64))
    logo_url: Mapped[str | None] = mapped_column(String(512))
    captain_name: Mapped[str | None] = mapped_column(String(120))
    manager_name: Mapped[str | None] = mapped_column(String(120))
    manager_phone: Mapped[str | None] = mapped_column(String(32))
    coach_name: Mapped[str | None] = mapped_column(String(120))

    players: Mapped[list["TeamPlayer"]] = relationship(
        back_populates="team", cascade="all, delete-orphan", lazy="raise"
    )
    standing: Mapped["TeamStanding | None"] = relationship(
        back_populates="team", uselist=False, cascade="all, delete-orphan", lazy="raise"
    )


class Match(Base, TimestampMixin):
    __tablename__ = "matches"
    __table_args__ = (
        UniqueConstraint("tournament_id", "match_number", name="uq_matches_tournament_number"),
        CheckConstraint(
            "team1_id IS NULL OR team2_id IS NULL OR team1_id <> team2_id",
            name="ck_matches_distinct_teams",
        ),
        CheckConstraint(
            "winner_team_id IS NULL OR winner_team_id = team1_id OR winner_team_id = team2_id",
            name="ck_matches_valid_winner",
        ),
        CheckConstraint("session IN ('FN', 'AN')", name="ck_matches_session"),
        CheckConstraint(
            "status IN ('UPCOMING', 'LIVE', 'COMPLETED', 'ABANDONED', 'SCRATCHED')",
            name="ck_matches_status",
        ),
        Index(
            "ix_matches_schedule_lookup",
            "tournament_id", "scheduled_date", "session", "match_number",
        ),
        Index(
            "uq_matches_active_venue_slot",
            "venue_id", "scheduled_date", "session",
            unique=True,
            postgresql_where=text(
                "venue_id IS NOT NULL AND status NOT IN ('ABANDONED', 'SCRATCHED')"
            ),
        ),
    )

    id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    tournament_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("tournaments.id", ondelete="RESTRICT"), nullable=False
    )
    match_number: Mapped[int] = mapped_column(SmallInteger, nullable=False)
    stage: Mapped[str] = mapped_column(String(16), nullable=False, default="POOL")
    scheduled_date: Mapped[date] = mapped_column(Date, nullable=False)
    session: Mapped[str] = mapped_column(String(4), nullable=False)
    scheduled_time: Mapped[time | None] = mapped_column(Time)
    overs_per_side: Mapped[int] = mapped_column(SmallInteger, nullable=False, default=20)

    venue_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("venues.id", ondelete="SET NULL")
    )
    team1_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("teams.id", ondelete="RESTRICT")
    )
    team2_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("teams.id", ondelete="RESTRICT")
    )
    source_match1_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("matches.id", ondelete="RESTRICT")
    )
    source_match1_outcome: Mapped[str | None] = mapped_column(String(10))
    source_match2_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("matches.id", ondelete="RESTRICT")
    )
    source_match2_outcome: Mapped[str | None] = mapped_column(String(10))
    team1_placeholder: Mapped[str | None] = mapped_column(String(80))
    team2_placeholder: Mapped[str | None] = mapped_column(String(80))

    status: Mapped[str] = mapped_column(String(16), nullable=False, default="UPCOMING")
    team1_runs: Mapped[int | None] = mapped_column(SmallInteger)
    team1_wickets: Mapped[int | None] = mapped_column(SmallInteger)
    team1_overs: Mapped[Decimal | None] = mapped_column(Numeric(4, 1))
    team1_score_display: Mapped[str | None] = mapped_column(String(32))
    team2_runs: Mapped[int | None] = mapped_column(SmallInteger)
    team2_wickets: Mapped[int | None] = mapped_column(SmallInteger)
    team2_overs: Mapped[Decimal | None] = mapped_column(Numeric(4, 1))
    team2_score_display: Mapped[str | None] = mapped_column(String(32))

    winner_team_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("teams.id", ondelete="RESTRICT")
    )
    result_type: Mapped[str | None] = mapped_column(String(16))
    result_summary: Mapped[str | None] = mapped_column(String(255))
    player_of_match: Mapped[str | None] = mapped_column(String(120))
    version: Mapped[int] = mapped_column(Integer, nullable=False, default=1)
```

---

## 8. Migration Plan, Query Optimization & Backup/Restore Strategy

### 8.1 Alembic Expand-and-Contract Migration Strategy
- **Revision `0001_enable_extensions`:** Enables `pg_trgm` (fast team search) and `pg_stat_statements` (query performance diagnostics).
- **Revision `0002_initial_core_schema`:** Creates `users`, `refresh_tokens`, `tournaments`, `venues`, `teams`, `team_players`, `matches`, `team_standings`.
- **Revision `0003_content_logistics_audit`:** Creates `announcements`, `gallery_items`, `accommodations`, `food_spots`, `transport_routes`, `contacts`, `rule_sections`, `quick_links`, `tourist_places`, `feedback_submissions`, `audit_logs`.
- **Zero-Downtime Rule:** Production schema updates strictly follow **Expand -> Migrate -> Contract**:
  1. *Expand:* Add nullable columns or new tables (`CREATE INDEX CONCURRENTLY` outside tx blocks for large tables).
  2. *Deploy App:* Roll out new FastAPI code reading/writing the expanded schema.
  3. *Contract:* Drop deprecated columns only in a subsequent release after old containers are retired.
  4. Every migration must implement a verified `downgrade()` function tested in CI (`alembic upgrade head && alembic downgrade -1 && alembic upgrade head`).

### 8.2 Query Optimization Rules
1. **Zero N+1 Queries:** `MatchRepository.list_schedule()` uses `joinedload(Match.team1)`, `joinedload(Match.team2)`, and `joinedload(Match.venue)` in a **single SQL `LEFT OUTER JOIN` query** returning all 142 matches in < 3 ms.
2. **Column Projection for High-Frequency Polls:** Live score endpoints select only match ID, status, scores, winner, and `version` rather than transferring heavy descriptions.
3. **Pre-Computed NRR & Standings:** Net Run Rate (`(total_runs_scored / total_overs_faced) - (total_runs_conceded / total_overs_bowled)`, treating all-out innings as full quota overs per AIU/ICC cricket rules!) is persisted in `team_standings` on match completion so `GET /api/v1/standings` is a pure indexed `SELECT` with zero runtime aggregation cost.

### 8.3 Backup and Restoration Strategy
- **Continuous WAL Archiving + Automated Logical Backups:**
  - **Hourly `pg_dump -Fc` (Custom Compressed Format)** during active tournament days (15 Dec – 28 Dec 2026), encrypted with AES-256 (`gpg`/`age`) and uploaded to offsite S3/Cloudflare R2 storage (`RPO <= 1 hour` on low-cost VPS; `RPO < 5 minutes` with managed Postgres continuous WAL Point-in-Time Recovery [PITR]).
  - **Pre-Migration Snapshot:** CI/CD automatically runs `pg_dump -Fc` immediately before executing `alembic upgrade head`.
- **Automated Restoration Verification (`scripts/backup_verify.sh`):**
  - Weekly (and 48 hours prior to tournament start on Dec 15), an automated job spins up an ephemeral Postgres 16 container, runs `pg_restore --exit-on-error`, verifies row counts (`142` teams, `142` matches, FK integrity checks), and alerts Slack/Email if restoration fails (**Target RTO: < 15 minutes**).
