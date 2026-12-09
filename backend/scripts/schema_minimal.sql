-- Minimal PostgreSQL 16 Schema: Security Data + Dynamic Tournament Data + Large File Metadata
-- Static directory content (accommodation, food, transport, contacts, rules, places) stays in frontend.

CREATE EXTENSION IF NOT EXISTS pg_trgm;

BEGIN;

-- ============================================================================
-- 1. SECURITY & AUDIT DATA
-- ============================================================================

CREATE TABLE venues (
    id UUID PRIMARY KEY,
    code VARCHAR(16) NOT NULL UNIQUE,
    name VARCHAR(160) NOT NULL,
    address TEXT NOT NULL,
    description TEXT,
    distance_km NUMERIC(5, 2),
    map_link VARCHAR(512),
    image_url VARCHAR(512),
    facilities JSONB NOT NULL DEFAULT '[]'::jsonb,
    rules JSONB NOT NULL DEFAULT '[]'::jsonb,
    is_reserve BOOLEAN NOT NULL DEFAULT FALSE,
    display_order INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE users (
    id UUID PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    full_name VARCHAR(120) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(32) NOT NULL DEFAULT 'TOURNAMENT_ADMIN',
    assigned_venue_id UUID REFERENCES venues(id) ON DELETE SET NULL,
    failed_login_attempts INTEGER NOT NULL DEFAULT 0,
    locked_until TIMESTAMPTZ,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT ck_users_role CHECK (role IN ('SUPER_ADMIN', 'TOURNAMENT_ADMIN', 'SCORER'))
);

CREATE TABLE refresh_tokens (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    family_id UUID NOT NULL,
    token_hash VARCHAR(64) NOT NULL UNIQUE,
    expires_at TIMESTAMPTZ NOT NULL,
    revoked_at TIMESTAMPTZ,
    ip_address VARCHAR(64),
    user_agent VARCHAR(255),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX ix_refresh_tokens_user_active ON refresh_tokens (user_id);
CREATE INDEX ix_refresh_tokens_family ON refresh_tokens (family_id);

CREATE TABLE audit_logs (
    id BIGSERIAL PRIMARY KEY,
    actor_user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    action VARCHAR(80) NOT NULL,
    entity_type VARCHAR(64) NOT NULL,
    entity_id VARCHAR(80) NOT NULL,
    before_state JSONB,
    after_state JSONB,
    ip_address VARCHAR(64),
    request_id VARCHAR(64),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX ix_audit_logs_action ON audit_logs (action);
CREATE INDEX ix_audit_logs_entity_time ON audit_logs (entity_type, entity_id, created_at);

-- ============================================================================
-- 2. DYNAMIC TOURNAMENT DATA (MATCHES, TEAMS, STANDINGS, ALERTS, FEEDBACK)
-- ============================================================================

CREATE TABLE tournaments (
    id UUID PRIMARY KEY,
    slug VARCHAR(80) NOT NULL UNIQUE,
    name VARCHAR(200) NOT NULL,
    organizing_university VARCHAR(200) NOT NULL,
    host_institution VARCHAR(200) NOT NULL,
    location VARCHAR(200) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    countdown_target TIMESTAMPTZ NOT NULL,
    whatsapp_group_url VARCHAR(512),
    overs_by_stage JSONB NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT ck_tournaments_date_range CHECK (end_date >= start_date)
);

CREATE TABLE teams (
    id UUID PRIMARY KEY,
    tournament_id UUID NOT NULL REFERENCES tournaments(id) ON DELETE RESTRICT,
    seed_number SMALLINT NOT NULL,
    name VARCHAR(200) NOT NULL,
    short_name VARCHAR(16) NOT NULL,
    pool VARCHAR(2) NOT NULL,
    state_name VARCHAR(64),
    logo_url VARCHAR(512),
    captain_name VARCHAR(120),
    manager_name VARCHAR(120),
    manager_phone VARCHAR(32),
    coach_name VARCHAR(120),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT uq_teams_tournament_seed UNIQUE (tournament_id, seed_number),
    CONSTRAINT uq_teams_tournament_name UNIQUE (tournament_id, name),
    CONSTRAINT ck_teams_pool CHECK (pool IN ('A', 'B', 'C', 'D')),
    CONSTRAINT ck_teams_seed_range CHECK (seed_number BETWEEN 1 AND 512)
);
CREATE INDEX ix_teams_pool_seed ON teams (tournament_id, pool, seed_number);

CREATE TABLE matches (
    id UUID PRIMARY KEY,
    tournament_id UUID NOT NULL REFERENCES tournaments(id) ON DELETE RESTRICT,
    match_number SMALLINT NOT NULL,
    stage VARCHAR(16) NOT NULL DEFAULT 'POOL',
    scheduled_date DATE NOT NULL,
    session VARCHAR(4) NOT NULL,
    scheduled_time TIME,
    overs_per_side SMALLINT NOT NULL DEFAULT 20,
    venue_id UUID REFERENCES venues(id) ON DELETE SET NULL,
    team1_id UUID REFERENCES teams(id) ON DELETE RESTRICT,
    team2_id UUID REFERENCES teams(id) ON DELETE RESTRICT,
    source_match1_id UUID REFERENCES matches(id) ON DELETE RESTRICT,
    source_match1_outcome VARCHAR(10),
    source_match2_id UUID REFERENCES matches(id) ON DELETE RESTRICT,
    source_match2_outcome VARCHAR(10),
    team1_placeholder VARCHAR(120),
    team2_placeholder VARCHAR(120),
    status VARCHAR(16) NOT NULL DEFAULT 'UPCOMING',
    team1_runs SMALLINT,
    team1_wickets SMALLINT,
    team1_overs NUMERIC(4, 1),
    team1_score_display VARCHAR(32),
    team2_runs SMALLINT,
    team2_wickets SMALLINT,
    team2_overs NUMERIC(4, 1),
    team2_score_display VARCHAR(32),
    winner_team_id UUID REFERENCES teams(id) ON DELETE RESTRICT,
    result_type VARCHAR(16),
    result_summary VARCHAR(255),
    player_of_match VARCHAR(120),
    version INTEGER NOT NULL DEFAULT 1,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT uq_matches_tournament_number UNIQUE (tournament_id, match_number),
    CONSTRAINT ck_matches_positive_number CHECK (match_number > 0),
    CONSTRAINT ck_matches_distinct_teams CHECK (team1_id IS NULL OR team2_id IS NULL OR team1_id <> team2_id),
    CONSTRAINT ck_matches_valid_winner CHECK (winner_team_id IS NULL OR winner_team_id = team1_id OR winner_team_id = team2_id),
    CONSTRAINT ck_matches_session CHECK (session IN ('FN', 'AN')),
    CONSTRAINT ck_matches_status CHECK (status IN ('UPCOMING', 'LIVE', 'COMPLETED', 'ABANDONED', 'SCRATCHED')),
    CONSTRAINT ck_matches_t1_wickets CHECK (team1_wickets IS NULL OR team1_wickets BETWEEN 0 AND 10),
    CONSTRAINT ck_matches_t2_wickets CHECK (team2_wickets IS NULL OR team2_wickets BETWEEN 0 AND 10),
    CONSTRAINT ck_matches_version CHECK (version >= 1)
);
CREATE INDEX ix_matches_schedule_lookup ON matches (tournament_id, scheduled_date, session, match_number);
CREATE INDEX ix_matches_status ON matches (tournament_id, status, scheduled_date);
CREATE UNIQUE INDEX uq_matches_active_venue_slot ON matches (venue_id, scheduled_date, session)
    WHERE venue_id IS NOT NULL AND status NOT IN ('ABANDONED', 'SCRATCHED');

CREATE TABLE team_standings (
    id UUID PRIMARY KEY,
    tournament_id UUID NOT NULL REFERENCES tournaments(id) ON DELETE RESTRICT,
    team_id UUID NOT NULL UNIQUE REFERENCES teams(id) ON DELETE CASCADE,
    played SMALLINT NOT NULL DEFAULT 0,
    won SMALLINT NOT NULL DEFAULT 0,
    lost SMALLINT NOT NULL DEFAULT 0,
    tied SMALLINT NOT NULL DEFAULT 0,
    no_result SMALLINT NOT NULL DEFAULT 0,
    points SMALLINT NOT NULL DEFAULT 0,
    runs_scored INTEGER NOT NULL DEFAULT 0,
    overs_faced NUMERIC(7, 2) NOT NULL DEFAULT 0,
    runs_conceded INTEGER NOT NULL DEFAULT 0,
    overs_bowled NUMERIC(7, 2) NOT NULL DEFAULT 0,
    nrr NUMERIC(7, 3) NOT NULL DEFAULT 0.000,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT uq_standings_tournament_team UNIQUE (tournament_id, team_id),
    CONSTRAINT ck_standings_math CHECK (played = won + lost + tied + no_result)
);
CREATE INDEX ix_standings_leaderboard ON team_standings (tournament_id, points, nrr, won);

CREATE TABLE announcements (
    id UUID PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    message TEXT NOT NULL,
    announcement_type VARCHAR(16) NOT NULL DEFAULT 'info',
    is_pinned BOOLEAN NOT NULL DEFAULT FALSE,
    is_published BOOLEAN NOT NULL DEFAULT TRUE,
    created_by UUID REFERENCES users(id) ON DELETE SET NULL,
    published_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT ck_announcements_type CHECK (announcement_type IN ('info', 'important', 'update'))
);
CREATE INDEX ix_announcements_feed ON announcements (is_published, is_pinned, published_at);

CREATE TABLE feedback_submissions (
    id UUID PRIMARY KEY,
    submitter_name VARCHAR(120) NOT NULL,
    submitter_role VARCHAR(64) NOT NULL,
    message TEXT NOT NULL,
    status VARCHAR(24) NOT NULL DEFAULT 'NEW',
    admin_notes TEXT,
    ip_hash VARCHAR(64),
    resolved_by UUID REFERENCES users(id) ON DELETE SET NULL,
    resolved_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT ck_feedback_status CHECK (status IN ('NEW', 'IN_REVIEW', 'RESOLVED', 'SPAM'))
);
CREATE INDEX ix_feedback_status_created ON feedback_submissions (status, created_at);

-- ============================================================================
-- 3. HEAVY / LARGE FILE METADATA (Binaries stored on Disk / S3 / Cloudflare R2)
-- ============================================================================

CREATE TABLE gallery_items (
    id UUID PRIMARY KEY,
    category VARCHAR(24) NOT NULL DEFAULT 'matches',
    caption VARCHAR(255) NOT NULL,
    image_url VARCHAR(512) NOT NULL,
    thumbnail_url VARCHAR(512) NOT NULL,
    file_size_bytes INTEGER NOT NULL DEFAULT 0,
    mime_type VARCHAR(64) NOT NULL DEFAULT 'image/webp',
    match_id UUID REFERENCES matches(id) ON DELETE SET NULL,
    uploaded_by UUID REFERENCES users(id) ON DELETE SET NULL,
    display_order INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT ck_gallery_category CHECK (category IN ('opening', 'matches', 'awards', 'venues'))
);
CREATE INDEX ix_gallery_category_order ON gallery_items (category, display_order, created_at);

COMMIT;
