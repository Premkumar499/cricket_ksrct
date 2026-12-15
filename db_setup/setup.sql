--
-- PostgreSQL database dump
--

\restrict QEF9bihd9cvQwlU898D335j3REQCP5kgun2SmdResp5mqmQKpG7CMdiUXidjFJd

-- Dumped from database version 16.16
-- Dumped by pg_dump version 16.16 (Ubuntu 16.16-0ubuntu0.24.04.1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: pg_trgm; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pg_trgm WITH SCHEMA public;


--
-- Name: EXTENSION pg_trgm; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pg_trgm IS 'text similarity measurement and index searching based on trigrams';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: accommodations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.accommodations (
    id uuid NOT NULL,
    name character varying(160) NOT NULL,
    accommodation_type character varying(64) NOT NULL,
    address text NOT NULL,
    distance_info character varying(160),
    check_in_time character varying(32),
    check_out_time character varying(32),
    facilities jsonb NOT NULL,
    contact_label character varying(160),
    contact_phone character varying(64),
    image_url character varying(512),
    latitude numeric(11,8),
    longitude numeric(11,8),
    map_query character varying(255),
    display_order integer NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: alembic_version; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.alembic_version (
    version_num character varying(32) NOT NULL
);


--
-- Name: announcements; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.announcements (
    id uuid NOT NULL,
    title character varying(200) NOT NULL,
    message text NOT NULL,
    announcement_type character varying(16) NOT NULL,
    is_pinned boolean NOT NULL,
    is_published boolean NOT NULL,
    created_by uuid,
    published_at timestamp with time zone DEFAULT now() NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_announcements_type CHECK (((announcement_type)::text = ANY ((ARRAY['info'::character varying, 'important'::character varying, 'update'::character varying])::text[])))
);


--
-- Name: audit_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.audit_logs (
    id bigint NOT NULL,
    actor_user_id uuid,
    action character varying(80) NOT NULL,
    entity_type character varying(64) NOT NULL,
    entity_id character varying(80) NOT NULL,
    before_state jsonb,
    after_state jsonb,
    ip_address character varying(64),
    request_id character varying(64),
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: audit_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.audit_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: audit_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.audit_logs_id_seq OWNED BY public.audit_logs.id;


--
-- Name: contacts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.contacts (
    id uuid NOT NULL,
    category character varying(40) NOT NULL,
    name character varying(160) NOT NULL,
    role_or_type character varying(200) NOT NULL,
    affiliation_or_location character varying(255),
    distance_info character varying(64),
    phone character varying(80),
    email character varying(160),
    map_link character varying(512),
    available_24x7 boolean NOT NULL,
    is_highlighted boolean NOT NULL,
    display_order integer NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: feedback_submissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.feedback_submissions (
    id uuid NOT NULL,
    submitter_name character varying(120) NOT NULL,
    submitter_role character varying(64) NOT NULL,
    message text NOT NULL,
    status character varying(24) NOT NULL,
    admin_notes text,
    ip_hash character varying(64),
    resolved_by uuid,
    resolved_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_feedback_status CHECK (((status)::text = ANY ((ARRAY['NEW'::character varying, 'IN_REVIEW'::character varying, 'RESOLVED'::character varying, 'SPAM'::character varying])::text[])))
);


--
-- Name: food_spots; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.food_spots (
    id uuid NOT NULL,
    category character varying(32) NOT NULL,
    name character varying(160) NOT NULL,
    food_type character varying(64),
    cuisine_or_area character varying(160),
    timing_info character varying(120),
    venue_or_distance character varying(160),
    cost_display character varying(64),
    rating numeric(2,1),
    map_link character varying(512),
    display_order integer NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: gallery_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.gallery_items (
    id uuid NOT NULL,
    category character varying(24) NOT NULL,
    caption character varying(255) NOT NULL,
    image_url character varying(512) NOT NULL,
    thumbnail_url character varying(512) NOT NULL,
    file_size_bytes integer NOT NULL,
    mime_type character varying(64) NOT NULL,
    match_id uuid,
    uploaded_by uuid,
    display_order integer NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_gallery_category CHECK (((category)::text = ANY ((ARRAY['opening'::character varying, 'matches'::character varying, 'awards'::character varying, 'venues'::character varying])::text[])))
);


--
-- Name: matches; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.matches (
    id uuid NOT NULL,
    tournament_id uuid NOT NULL,
    match_number smallint NOT NULL,
    stage character varying(16) NOT NULL,
    scheduled_date date NOT NULL,
    session character varying(4) NOT NULL,
    scheduled_time time without time zone,
    overs_per_side smallint NOT NULL,
    venue_id uuid,
    team1_id uuid,
    team2_id uuid,
    source_match1_id uuid,
    source_match1_outcome character varying(10),
    source_match2_id uuid,
    source_match2_outcome character varying(10),
    team1_placeholder character varying(120),
    team2_placeholder character varying(120),
    status character varying(16) NOT NULL,
    team1_runs smallint,
    team1_wickets smallint,
    team1_overs numeric(4,1),
    team1_score_display character varying(32),
    team2_runs smallint,
    team2_wickets smallint,
    team2_overs numeric(4,1),
    team2_score_display character varying(32),
    winner_team_id uuid,
    result_type character varying(16),
    result_summary character varying(255),
    player_of_match character varying(120),
    version integer NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_matches_distinct_teams CHECK (((team1_id IS NULL) OR (team2_id IS NULL) OR (team1_id <> team2_id))),
    CONSTRAINT ck_matches_positive_number CHECK ((match_number > 0)),
    CONSTRAINT ck_matches_session CHECK (((session)::text = ANY ((ARRAY['FN'::character varying, 'AN'::character varying])::text[]))),
    CONSTRAINT ck_matches_status CHECK (((status)::text = ANY ((ARRAY['UPCOMING'::character varying, 'LIVE'::character varying, 'COMPLETED'::character varying, 'ABANDONED'::character varying, 'SCRATCHED'::character varying])::text[]))),
    CONSTRAINT ck_matches_t1_wickets CHECK (((team1_wickets IS NULL) OR ((team1_wickets >= 0) AND (team1_wickets <= 10)))),
    CONSTRAINT ck_matches_t2_wickets CHECK (((team2_wickets IS NULL) OR ((team2_wickets >= 0) AND (team2_wickets <= 10)))),
    CONSTRAINT ck_matches_valid_winner CHECK (((winner_team_id IS NULL) OR (winner_team_id = team1_id) OR (winner_team_id = team2_id))),
    CONSTRAINT ck_matches_version CHECK ((version >= 1))
);


--
-- Name: quick_links; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.quick_links (
    id uuid NOT NULL,
    label character varying(80) NOT NULL,
    path character varying(200) NOT NULL,
    icon_name character varying(64) NOT NULL,
    color_classes character varying(120) NOT NULL,
    section character varying(24) NOT NULL,
    is_enabled boolean NOT NULL,
    display_order integer NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: refresh_tokens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.refresh_tokens (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    family_id uuid NOT NULL,
    token_hash character varying(64) NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    revoked_at timestamp with time zone,
    ip_address character varying(64),
    user_agent character varying(255),
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: rule_sections; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rule_sections (
    id uuid NOT NULL,
    slug character varying(64) NOT NULL,
    title character varying(200) NOT NULL,
    icon_name character varying(64) NOT NULL,
    items jsonb NOT NULL,
    display_order integer NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: team_standings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.team_standings (
    id uuid NOT NULL,
    tournament_id uuid NOT NULL,
    team_id uuid NOT NULL,
    played smallint NOT NULL,
    won smallint NOT NULL,
    lost smallint NOT NULL,
    tied smallint NOT NULL,
    no_result smallint NOT NULL,
    points smallint NOT NULL,
    runs_scored integer NOT NULL,
    overs_faced numeric(7,2) NOT NULL,
    runs_conceded integer NOT NULL,
    overs_bowled numeric(7,2) NOT NULL,
    nrr numeric(7,3) NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_standings_math CHECK ((played = (((won + lost) + tied) + no_result)))
);


--
-- Name: teams; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.teams (
    id uuid NOT NULL,
    tournament_id uuid NOT NULL,
    seed_number smallint NOT NULL,
    name character varying(200) NOT NULL,
    short_name character varying(16) NOT NULL,
    pool character varying(2) NOT NULL,
    state_name character varying(64),
    logo_url character varying(512),
    captain_name character varying(120),
    manager_name character varying(120),
    manager_phone character varying(32),
    coach_name character varying(120),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_teams_pool CHECK (((pool)::text = ANY ((ARRAY['A'::character varying, 'B'::character varying, 'C'::character varying, 'D'::character varying])::text[]))),
    CONSTRAINT ck_teams_seed_range CHECK (((seed_number >= 1) AND (seed_number <= 512)))
);


--
-- Name: tourist_places; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tourist_places (
    id uuid NOT NULL,
    name character varying(200) NOT NULL,
    location character varying(255) NOT NULL,
    timings character varying(200) NOT NULL,
    description text NOT NULL,
    image_url character varying(512),
    map_link character varying(512),
    display_order integer NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: tournaments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tournaments (
    id uuid NOT NULL,
    slug character varying(80) NOT NULL,
    name character varying(200) NOT NULL,
    organizing_university character varying(200) NOT NULL,
    host_institution character varying(200) NOT NULL,
    location character varying(200) NOT NULL,
    start_date date NOT NULL,
    end_date date NOT NULL,
    countdown_target timestamp with time zone NOT NULL,
    whatsapp_group_url character varying(512),
    overs_by_stage jsonb NOT NULL,
    is_active boolean NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_tournaments_date_range CHECK ((end_date >= start_date))
);


--
-- Name: transport_routes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.transport_routes (
    id uuid NOT NULL,
    category character varying(32) NOT NULL,
    title character varying(160) NOT NULL,
    description text,
    mode character varying(64),
    timings jsonb NOT NULL,
    fare_inr integer,
    contact_name character varying(160),
    contact_phone character varying(64),
    image_url character varying(512),
    display_order integer NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id uuid NOT NULL,
    email character varying(255) NOT NULL,
    full_name character varying(120) NOT NULL,
    password_hash character varying(255) NOT NULL,
    role character varying(32) NOT NULL,
    assigned_venue_id uuid,
    failed_login_attempts integer NOT NULL,
    locked_until timestamp with time zone,
    is_active boolean NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_users_role CHECK (((role)::text = ANY ((ARRAY['SUPER_ADMIN'::character varying, 'TOURNAMENT_ADMIN'::character varying, 'SCORER'::character varying])::text[])))
);


--
-- Name: venues; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.venues (
    id uuid NOT NULL,
    code character varying(16) NOT NULL,
    name character varying(160) NOT NULL,
    address text NOT NULL,
    description text,
    distance_km numeric(5,2),
    map_link character varying(512),
    image_url character varying(512),
    facilities jsonb NOT NULL,
    rules jsonb NOT NULL,
    is_reserve boolean NOT NULL,
    display_order integer NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: audit_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs ALTER COLUMN id SET DEFAULT nextval('public.audit_logs_id_seq'::regclass);


--
-- Data for Name: accommodations; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: alembic_version; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.alembic_version VALUES ('0002_drop_static');


--
-- Data for Name: announcements; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.announcements VALUES ('bc75ab90-2357-4971-b6f5-1284d35f7ed0', 'Daily Ground & Transport Update', 'Matches commence 17.12.2026 across Forenoon (8:00 AM) and Afternoon (1:00 PM) sessions. Teams must report 45 minutes prior to match start.', 'info', false, true, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');


--
-- Data for Name: audit_logs; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.audit_logs VALUES (1, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_9cc026baa46643839a6f602a', '2026-12-09 08:51:04.026731+00');
INSERT INTO public.audit_logs VALUES (2, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '70f1e393-0c4b-4639-9f5a-55b9fa3d7af7', 'null', 'null', NULL, 'req_77f6f336c7444a1eba067f9d', '2026-12-09 08:51:04.323497+00');
INSERT INTO public.audit_logs VALUES (3, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'AUTH_LOGIN_SUCCESS', 'user', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'null', 'null', '127.0.0.1', 'req_a7527719f04c458fa697a948', '2026-12-09 08:51:04.36494+00');
INSERT INTO public.audit_logs VALUES (4, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_856035cf4e464011946968f9', '2026-12-09 08:51:04.561196+00');
INSERT INTO public.audit_logs VALUES (5, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_UPLOADED', 'gallery_item', '81ec27e1-3aa3-41d2-ad52-24c5bc954c5d', 'null', '{"caption": "Integration Test Photo", "category": "matches"}', NULL, 'req_3a3b40c30a24498684e97e73', '2026-12-09 08:51:05.819718+00');
INSERT INTO public.audit_logs VALUES (6, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_DELETED', 'gallery_item', '81ec27e1-3aa3-41d2-ad52-24c5bc954c5d', '{"caption": "Integration Test Photo"}', 'null', NULL, 'req_ae437a9b670647baacb32a73', '2026-12-09 08:51:05.967145+00');
INSERT INTO public.audit_logs VALUES (7, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'AUTH_LOGIN_SUCCESS', 'user', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'null', 'null', '127.0.0.1', 'req_ee1b8ec731bf4488ad35ff83', '2026-12-09 08:51:15.351566+00');
INSERT INTO public.audit_logs VALUES (8, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_467ccbd9dfd54ce8919b6af8', '2026-12-09 08:51:15.49254+00');
INSERT INTO public.audit_logs VALUES (9, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'AUTH_LOGIN_SUCCESS', 'user', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'null', 'null', '127.0.0.1', 'req_2df2e233075a4b6b9c203b2e', '2026-12-09 08:51:24.795926+00');
INSERT INTO public.audit_logs VALUES (10, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_7c73abcd43024b3089d3303f', '2026-12-09 08:51:25.009587+00');
INSERT INTO public.audit_logs VALUES (11, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_c54842d695f34bb8a38d1840', '2026-12-09 08:56:22.37971+00');
INSERT INTO public.audit_logs VALUES (12, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', 'ce1a9e86-d9ec-4a4a-a5c1-c203b2a8b417', 'null', 'null', NULL, 'req_6d7a9fc4d53e498db9c6a119', '2026-12-09 08:56:22.783403+00');
INSERT INTO public.audit_logs VALUES (13, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'AUTH_LOGIN_SUCCESS', 'user', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'null', 'null', '127.0.0.1', 'req_44474262df004d6b9a299a3e', '2026-12-09 08:56:22.847184+00');
INSERT INTO public.audit_logs VALUES (14, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_41aacb42281b41cc9d45ef27', '2026-12-09 08:56:23.059547+00');
INSERT INTO public.audit_logs VALUES (15, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_UPLOADED', 'gallery_item', 'dbb8b67f-7769-461c-8987-0663cd359b37', 'null', '{"caption": "Integration Test Photo", "category": "matches"}', NULL, 'req_a775897f70f24030a8061dad', '2026-12-09 08:56:24.16697+00');
INSERT INTO public.audit_logs VALUES (16, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_DELETED', 'gallery_item', 'dbb8b67f-7769-461c-8987-0663cd359b37', '{"caption": "Integration Test Photo"}', 'null', NULL, 'req_7d7046e322644b67bb7ed88e', '2026-12-09 08:56:24.265895+00');
INSERT INTO public.audit_logs VALUES (17, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'deec1048-5a73-446f-9469-df3fadfe0b79', 'null', '{"version": 2, "match_number": 3}', NULL, 'req_85e24b6a5b124494b4f1da61', '2026-12-09 08:56:25.034652+00');
INSERT INTO public.audit_logs VALUES (18, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'AUTH_LOGIN_SUCCESS', 'user', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'null', 'null', '127.0.0.1', 'req_c038ceb89ff74c65bcc2ca45', '2026-12-09 08:56:37.38466+00');
INSERT INTO public.audit_logs VALUES (19, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_afbbbc3f1d524c53bbec4306', '2026-12-09 08:56:37.56373+00');
INSERT INTO public.audit_logs VALUES (20, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'deec1048-5a73-446f-9469-df3fadfe0b79', 'null', '{"version": 3, "match_number": 3}', NULL, 'req_03e245c75a7b4540bd799100', '2026-12-09 08:56:39.621587+00');
INSERT INTO public.audit_logs VALUES (21, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_c879659566a04e789541d5d9', '2026-12-09 08:57:54.0815+00');
INSERT INTO public.audit_logs VALUES (22, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', 'ca004ccb-a3aa-4e0e-a0e0-ce9d439f1274', 'null', 'null', NULL, 'req_b08117122fbe43518e4861ef', '2026-12-09 08:57:54.355048+00');
INSERT INTO public.audit_logs VALUES (23, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'AUTH_LOGIN_SUCCESS', 'user', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'null', 'null', '127.0.0.1', 'req_a6d2fa5e283248cd95c8c02b', '2026-12-09 08:57:54.394906+00');
INSERT INTO public.audit_logs VALUES (24, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_a668e140c7164bf49989a79b', '2026-12-09 08:57:54.603826+00');
INSERT INTO public.audit_logs VALUES (25, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "UPCOMING", "version": 1, "winner_team_id": null, "team1_score_display": null, "team2_score_display": null}', '{"status": "COMPLETED", "version": 2, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "advanced_downstream": [{"slot": "team2", "team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "match_number": 27}], "team1_score_display": "140/8 (20.0)", "team2_score_display": "144/4 (18.0)"}', NULL, 'req_04efded2093c4e35b3aca214', '2026-12-09 08:57:54.85397+00');
INSERT INTO public.audit_logs VALUES (26, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_UPLOADED', 'gallery_item', '4f0075f7-bf1e-4682-98a7-5731a452a307', 'null', '{"caption": "Integration Test Photo", "category": "matches"}', NULL, 'req_c84390fbed8045e59bdf30d2', '2026-12-09 08:57:56.373315+00');
INSERT INTO public.audit_logs VALUES (27, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_DELETED', 'gallery_item', '4f0075f7-bf1e-4682-98a7-5731a452a307', '{"caption": "Integration Test Photo"}', 'null', NULL, 'req_6b9dd48fa60e45c58e758612', '2026-12-09 08:57:56.497017+00');
INSERT INTO public.audit_logs VALUES (28, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'MATCH_SCORE_UPDATED', 'match', 'f1745329-2e25-47e3-8d6d-724a2cd242ea', '{"status": "UPCOMING", "version": 1, "winner_team_id": null, "team1_score_display": null, "team2_score_display": null}', '{"status": "LIVE", "version": 2, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": "54/1 (7.0)", "team2_score_display": null}', NULL, 'req_39a47d1d7ca14b8e8f939b47', '2026-12-09 08:57:56.840637+00');
INSERT INTO public.audit_logs VALUES (29, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', 'f1745329-2e25-47e3-8d6d-724a2cd242ea', '{"status": "LIVE", "version": 2, "winner_team_id": null, "team1_score_display": "54/1 (7.0)", "team2_score_display": null}', '{"status": "UPCOMING", "version": 3, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_7b471561d5ba4029ba85ad44', '2026-12-09 08:57:57.22705+00');
INSERT INTO public.audit_logs VALUES (30, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'deec1048-5a73-446f-9469-df3fadfe0b79', 'null', '{"version": 4, "match_number": 3}', NULL, 'req_6721eb62710e4003aa4209a8', '2026-12-09 08:57:57.514395+00');
INSERT INTO public.audit_logs VALUES (32, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'deec1048-5a73-446f-9469-df3fadfe0b79', 'null', '{"version": 5, "match_number": 3}', NULL, 'req_059cb8a1510d4f53a7fb15eb', '2026-12-09 08:57:57.605597+00');
INSERT INTO public.audit_logs VALUES (33, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_eb6741f0ebbf49b28d608b95', '2026-12-09 08:58:56.860553+00');
INSERT INTO public.audit_logs VALUES (34, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '859afc28-c8da-4ef5-93ff-a8fd790c585e', 'null', 'null', NULL, 'req_02afd56a36a04220ab9b17b5', '2026-12-09 08:58:57.077595+00');
INSERT INTO public.audit_logs VALUES (35, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'AUTH_LOGIN_SUCCESS', 'user', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'null', 'null', '127.0.0.1', 'req_0177242029e8460a9aaab075', '2026-12-09 08:58:57.132765+00');
INSERT INTO public.audit_logs VALUES (36, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_6e4e42e9a9b14e7f83800287', '2026-12-09 08:58:57.400578+00');
INSERT INTO public.audit_logs VALUES (37, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "COMPLETED", "version": 2, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "team1_score_display": "140/8 (20.0)", "team2_score_display": "144/4 (18.0)"}', '{"status": "COMPLETED", "version": 3, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "advanced_downstream": [], "team1_score_display": "140/8 (20.0)", "team2_score_display": "144/4 (18.0)"}', NULL, 'req_13d905da52934e77a2e228b0', '2026-12-09 08:58:57.788529+00');
INSERT INTO public.audit_logs VALUES (38, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_UPLOADED', 'gallery_item', '2b284ae8-cf26-4271-8f05-2ab131e72ace', 'null', '{"caption": "Integration Test Photo", "category": "matches"}', NULL, 'req_e74ed1039d0f40959e26c068', '2026-12-09 08:58:58.074204+00');
INSERT INTO public.audit_logs VALUES (39, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_DELETED', 'gallery_item', '2b284ae8-cf26-4271-8f05-2ab131e72ace', '{"caption": "Integration Test Photo"}', 'null', NULL, 'req_a349271e05c648cbb3496bce', '2026-12-09 08:58:58.230196+00');
INSERT INTO public.audit_logs VALUES (40, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'MATCH_SCORE_UPDATED', 'match', 'f1745329-2e25-47e3-8d6d-724a2cd242ea', '{"status": "UPCOMING", "version": 3, "winner_team_id": null, "team1_score_display": null, "team2_score_display": null}', '{"status": "LIVE", "version": 4, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": "54/1 (7.0)", "team2_score_display": null}', NULL, 'req_49a7a19e458e4da1bf0ee74e', '2026-12-09 08:58:58.346476+00');
INSERT INTO public.audit_logs VALUES (41, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', 'f1745329-2e25-47e3-8d6d-724a2cd242ea', '{"status": "LIVE", "version": 4, "winner_team_id": null, "team1_score_display": "54/1 (7.0)", "team2_score_display": null}', '{"status": "UPCOMING", "version": 5, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_77ec94e7ee144e0c838a4127', '2026-12-09 08:58:58.444063+00');
INSERT INTO public.audit_logs VALUES (42, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'deec1048-5a73-446f-9469-df3fadfe0b79', 'null', '{"version": 6, "match_number": 3}', NULL, 'req_12857e2cc9b641aa9af21ca5', '2026-12-09 08:58:58.583951+00');
INSERT INTO public.audit_logs VALUES (44, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'deec1048-5a73-446f-9469-df3fadfe0b79', 'null', '{"version": 7, "match_number": 3}', NULL, 'req_7d339bf09cd6465fa15c6331', '2026-12-09 08:58:58.67762+00');
INSERT INTO public.audit_logs VALUES (45, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_1dfdf051e5a8443fab99ea81', '2026-12-09 09:04:42.237729+00');
INSERT INTO public.audit_logs VALUES (46, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '938dd288-83b6-4581-9f73-ea799bb879a5', 'null', 'null', NULL, 'req_48076b2a1a9447acb5808d8c', '2026-12-09 09:04:42.454764+00');
INSERT INTO public.audit_logs VALUES (47, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'AUTH_LOGIN_SUCCESS', 'user', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'null', 'null', '127.0.0.1', 'req_f591f8316a38465cbec7ace1', '2026-12-09 09:04:42.479633+00');
INSERT INTO public.audit_logs VALUES (48, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_09e07fe9b0f34b3087c08e56', '2026-12-09 09:04:42.637832+00');
INSERT INTO public.audit_logs VALUES (49, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "COMPLETED", "version": 3, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "team1_score_display": "140/8 (20.0)", "team2_score_display": "144/4 (18.0)"}', '{"status": "COMPLETED", "version": 4, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "advanced_downstream": [{"slot": "team2", "team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "was_updated": false, "match_number": 27}], "team1_score_display": "140/8 (20.0)", "team2_score_display": "144/4 (18.0)"}', NULL, 'req_0e854985ff274715a9983743', '2026-12-09 09:04:42.871063+00');
INSERT INTO public.audit_logs VALUES (50, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "COMPLETED", "version": 4, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "team1_score_display": "140/8 (20.0)", "team2_score_display": "144/4 (18.0)"}', '{"status": "UPCOMING", "version": 5, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_1a4fb41151b04e0a8a1d9540', '2026-12-09 09:04:43.187387+00');
INSERT INTO public.audit_logs VALUES (51, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'f1b57314-3c4b-49f0-a7e1-eaed1cb0387e', 'null', '{"version": 4, "match_number": 27}', NULL, 'req_e3fedeb27edf430e842f596b', '2026-12-09 09:04:43.373173+00');
INSERT INTO public.audit_logs VALUES (52, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_UPLOADED', 'gallery_item', 'b458327c-275c-4f8a-ba81-9c32f302ce0b', 'null', '{"caption": "Integration Test Photo", "category": "matches"}', NULL, 'req_2b9e5c6fb9b64dcdb023fbaf', '2026-12-09 09:04:43.558739+00');
INSERT INTO public.audit_logs VALUES (53, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_DELETED', 'gallery_item', 'b458327c-275c-4f8a-ba81-9c32f302ce0b', '{"caption": "Integration Test Photo"}', 'null', NULL, 'req_95e403f1feba4224a3e71afe', '2026-12-09 09:04:43.829207+00');
INSERT INTO public.audit_logs VALUES (54, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'MATCH_SCORE_UPDATED', 'match', 'f1745329-2e25-47e3-8d6d-724a2cd242ea', '{"status": "UPCOMING", "version": 5, "winner_team_id": null, "team1_score_display": null, "team2_score_display": null}', '{"status": "LIVE", "version": 6, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": "54/1 (7.0)", "team2_score_display": null}', NULL, 'req_acd9ff826007452fbf2289bc', '2026-12-09 09:04:43.995612+00');
INSERT INTO public.audit_logs VALUES (55, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', 'f1745329-2e25-47e3-8d6d-724a2cd242ea', '{"status": "LIVE", "version": 6, "winner_team_id": null, "team1_score_display": "54/1 (7.0)", "team2_score_display": null}', '{"status": "UPCOMING", "version": 7, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_2149e49e10f640ad8187dfc7', '2026-12-09 09:04:44.155759+00');
INSERT INTO public.audit_logs VALUES (56, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'deec1048-5a73-446f-9469-df3fadfe0b79', 'null', '{"version": 8, "match_number": 3}', NULL, 'req_ef49e1848fb348be891d92c2', '2026-12-09 09:04:44.406895+00');
INSERT INTO public.audit_logs VALUES (58, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'deec1048-5a73-446f-9469-df3fadfe0b79', 'null', '{"version": 9, "match_number": 3}', NULL, 'req_63b2f3342c6945b483458a9f', '2026-12-09 09:04:44.503068+00');
INSERT INTO public.audit_logs VALUES (59, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'AUTH_LOGIN_SUCCESS', 'user', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'null', 'null', '127.0.0.1', 'req_639249885e67446c90db5f8c', '2026-12-09 09:11:03.861515+00');
INSERT INTO public.audit_logs VALUES (60, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_7ab0049bbd2b4411b3060af7', '2026-12-09 09:11:04.248598+00');
INSERT INTO public.audit_logs VALUES (61, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'MATCH_SCORE_UPDATED', 'match', 'f1745329-2e25-47e3-8d6d-724a2cd242ea', '{"status": "UPCOMING", "version": 7, "winner_team_id": null, "team1_score_display": null, "team2_score_display": null}', '{"status": "LIVE", "version": 8, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": "54/1 (7.0)", "team2_score_display": null}', NULL, 'req_e72c86676feb407db8625a45', '2026-12-09 09:11:04.568257+00');
INSERT INTO public.audit_logs VALUES (62, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', 'f1745329-2e25-47e3-8d6d-724a2cd242ea', '{"status": "LIVE", "version": 8, "winner_team_id": null, "team1_score_display": "54/1 (7.0)", "team2_score_display": null}', '{"status": "UPCOMING", "version": 9, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_3f6ec219ea564c4ab29c5751', '2026-12-09 09:11:04.949094+00');
INSERT INTO public.audit_logs VALUES (63, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'deec1048-5a73-446f-9469-df3fadfe0b79', 'null', '{"version": 10, "match_number": 3}', NULL, 'req_8131b760440340d48a0039b3', '2026-12-09 09:11:05.177444+00');
INSERT INTO public.audit_logs VALUES (65, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'deec1048-5a73-446f-9469-df3fadfe0b79', 'null', '{"version": 11, "match_number": 3}', NULL, 'req_cc89aa266bec4ce9af40cc9b', '2026-12-09 09:11:05.285906+00');
INSERT INTO public.audit_logs VALUES (66, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_89da4b63f2d040a9ab435d3c', '2026-12-09 09:11:05.456457+00');
INSERT INTO public.audit_logs VALUES (67, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '4cf81ea8-7c9a-41a1-970f-4cee0f89db42', 'null', 'null', NULL, 'req_e648531e85ec422382b4785b', '2026-12-09 09:11:05.652575+00');
INSERT INTO public.audit_logs VALUES (68, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "UPCOMING", "version": 5, "winner_team_id": null, "team1_score_display": null, "team2_score_display": null}', '{"status": "COMPLETED", "version": 6, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "advanced_downstream": [{"slot": "team2", "team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "was_updated": true, "match_number": 27}], "team1_score_display": "140/8 (20.0)", "team2_score_display": "144/4 (18.0)"}', NULL, 'req_178e3c7190324ad1b989ddd3', '2026-12-09 09:11:05.842382+00');
INSERT INTO public.audit_logs VALUES (69, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "COMPLETED", "version": 6, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "team1_score_display": "140/8 (20.0)", "team2_score_display": "144/4 (18.0)"}', '{"status": "UPCOMING", "version": 7, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_9f137a89f9df4d08afa44bbf', '2026-12-09 09:11:06.175319+00');
INSERT INTO public.audit_logs VALUES (70, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'f1b57314-3c4b-49f0-a7e1-eaed1cb0387e', 'null', '{"version": 6, "match_number": 27}', NULL, 'req_bc9344db55724b8c816577b8', '2026-12-09 09:11:06.276293+00');
INSERT INTO public.audit_logs VALUES (71, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_UPLOADED', 'gallery_item', '0ea55669-529c-43c8-b8dc-a049bbd0be43', 'null', '{"caption": "Integration Test Photo", "category": "matches"}', NULL, 'req_0d72d7d9d0ee4f208be5c3a7', '2026-12-09 09:11:06.400868+00');
INSERT INTO public.audit_logs VALUES (72, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_DELETED', 'gallery_item', '0ea55669-529c-43c8-b8dc-a049bbd0be43', '{"caption": "Integration Test Photo"}', 'null', NULL, 'req_85f80251a97e4041aa60be6c', '2026-12-09 09:11:06.727803+00');
INSERT INTO public.audit_logs VALUES (73, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'AUTH_LOGIN_SUCCESS', 'user', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'null', 'null', '127.0.0.1', 'req_f116fd85efa44bc5ae29e85a', '2026-12-09 09:12:23.178928+00');
INSERT INTO public.audit_logs VALUES (74, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_c6cbc8f9fc4e436281e113eb', '2026-12-09 09:12:23.375491+00');
INSERT INTO public.audit_logs VALUES (75, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'MATCH_SCORE_UPDATED', 'match', 'f1745329-2e25-47e3-8d6d-724a2cd242ea', '{"status": "UPCOMING", "version": 9, "winner_team_id": null, "team1_score_display": null, "team2_score_display": null}', '{"status": "LIVE", "version": 10, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": "54/1 (7.0)", "team2_score_display": null}', NULL, 'req_06bbdc4d43c74d51bedcc4c4', '2026-12-09 09:12:23.708239+00');
INSERT INTO public.audit_logs VALUES (76, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', 'f1745329-2e25-47e3-8d6d-724a2cd242ea', '{"status": "LIVE", "version": 10, "winner_team_id": null, "team1_score_display": "54/1 (7.0)", "team2_score_display": null}', '{"status": "UPCOMING", "version": 11, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_242ec1f789e54abfb4a08f3d', '2026-12-09 09:12:24.120851+00');
INSERT INTO public.audit_logs VALUES (77, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'deec1048-5a73-446f-9469-df3fadfe0b79', 'null', '{"version": 12, "match_number": 3}', NULL, 'req_d1f268be403845e28cc116ee', '2026-12-09 09:12:24.379474+00');
INSERT INTO public.audit_logs VALUES (79, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'deec1048-5a73-446f-9469-df3fadfe0b79', 'null', '{"version": 13, "match_number": 3}', NULL, 'req_161b773e87424be1af642bf1', '2026-12-09 09:12:24.463342+00');
INSERT INTO public.audit_logs VALUES (80, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_7b2d1a97403048bf97ff5c74', '2026-12-09 09:12:24.554169+00');
INSERT INTO public.audit_logs VALUES (81, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '0fec5503-d28c-493d-9883-8cba4f4f2684', 'null', 'null', NULL, 'req_c71de6ac77574905b8f91144', '2026-12-09 09:12:24.727364+00');
INSERT INTO public.audit_logs VALUES (82, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "UPCOMING", "version": 7, "winner_team_id": null, "team1_score_display": null, "team2_score_display": null}', '{"status": "COMPLETED", "version": 8, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "advanced_downstream": [{"slot": "team2", "team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "was_updated": true, "match_number": 27}], "team1_score_display": "140/8 (20.0)", "team2_score_display": "144/4 (18.0)"}', NULL, 'req_4828286942fc45a29ecc3ad7', '2026-12-09 09:12:24.779289+00');
INSERT INTO public.audit_logs VALUES (83, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "COMPLETED", "version": 8, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "team1_score_display": "140/8 (20.0)", "team2_score_display": "144/4 (18.0)"}', '{"status": "UPCOMING", "version": 9, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_b18e01d70bf4406691ee3d10', '2026-12-09 09:12:24.93703+00');
INSERT INTO public.audit_logs VALUES (84, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'f1b57314-3c4b-49f0-a7e1-eaed1cb0387e', 'null', '{"version": 8, "match_number": 27}', NULL, 'req_cb949c1e3cf746338ed68f90', '2026-12-09 09:12:25.051355+00');
INSERT INTO public.audit_logs VALUES (85, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_UPLOADED', 'gallery_item', '1656950c-f460-4454-97a3-30c25ea62f9b', 'null', '{"caption": "Integration Test Photo", "category": "matches"}', NULL, 'req_9598ea2e8cd94ab087eb4356', '2026-12-09 09:12:25.133061+00');
INSERT INTO public.audit_logs VALUES (86, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_DELETED', 'gallery_item', '1656950c-f460-4454-97a3-30c25ea62f9b', '{"caption": "Integration Test Photo"}', 'null', NULL, 'req_5514f7e82f334cb08735381e', '2026-12-09 09:12:25.366995+00');
INSERT INTO public.audit_logs VALUES (87, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'AUTH_LOGIN_SUCCESS', 'user', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'null', 'null', '127.0.0.1', 'req_2c1922a1628b48dba6fb128e', '2026-12-09 09:20:58.776375+00');
INSERT INTO public.audit_logs VALUES (88, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_8a84e480bdd546bda5e09e96', '2026-12-09 09:20:58.972166+00');
INSERT INTO public.audit_logs VALUES (89, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'MATCH_SCORE_UPDATED', 'match', 'f1745329-2e25-47e3-8d6d-724a2cd242ea', '{"status": "UPCOMING", "version": 11, "winner_team_id": null, "team1_score_display": null, "team2_score_display": null}', '{"status": "LIVE", "version": 12, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": "54/1 (7.0)", "team2_score_display": null}', NULL, 'req_17e52a845c9e41628fbac37c', '2026-12-09 09:20:59.277336+00');
INSERT INTO public.audit_logs VALUES (90, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', 'f1745329-2e25-47e3-8d6d-724a2cd242ea', '{"status": "LIVE", "version": 12, "winner_team_id": null, "team1_score_display": "54/1 (7.0)", "team2_score_display": null}', '{"status": "UPCOMING", "version": 13, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_52abe4709ce448b8a20c5705', '2026-12-09 09:20:59.412733+00');
INSERT INTO public.audit_logs VALUES (91, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'deec1048-5a73-446f-9469-df3fadfe0b79', 'null', '{"version": 14, "match_number": 3}', NULL, 'req_aab7f8dadf2647e4a1bf5901', '2026-12-09 09:20:59.553727+00');
INSERT INTO public.audit_logs VALUES (93, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'deec1048-5a73-446f-9469-df3fadfe0b79', 'null', '{"version": 15, "match_number": 3}', NULL, 'req_0e708f4d1dec45b7a94a460d', '2026-12-09 09:20:59.658208+00');
INSERT INTO public.audit_logs VALUES (94, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_1ef94ff27a2f4968a25c32de', '2026-12-09 09:20:59.832352+00');
INSERT INTO public.audit_logs VALUES (95, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', 'eb5508d2-805f-4b11-a33d-0d8f947f4c35', 'null', 'null', NULL, 'req_666752f6345e431cbac1df59', '2026-12-09 09:21:00.037178+00');
INSERT INTO public.audit_logs VALUES (96, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "UPCOMING", "version": 9, "winner_team_id": null, "team1_score_display": null, "team2_score_display": null}', '{"status": "COMPLETED", "version": 10, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "advanced_downstream": [{"slot": "team2", "team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "was_updated": true, "match_number": 27}], "team1_score_display": "140/8 (20.0)", "team2_score_display": "144/4 (18.0)"}', NULL, 'req_988e20b7848b4d68a35600c2', '2026-12-09 09:21:00.098115+00');
INSERT INTO public.audit_logs VALUES (97, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "COMPLETED", "version": 10, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "team1_score_display": "140/8 (20.0)", "team2_score_display": "144/4 (18.0)"}', '{"status": "UPCOMING", "version": 11, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_632b4885aa8d49caa60b2a22', '2026-12-09 09:21:00.272577+00');
INSERT INTO public.audit_logs VALUES (98, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'f1b57314-3c4b-49f0-a7e1-eaed1cb0387e', 'null', '{"version": 10, "match_number": 27}', NULL, 'req_3cfea34adfec480ca21a72da', '2026-12-09 09:21:00.344053+00');
INSERT INTO public.audit_logs VALUES (99, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_UPLOADED', 'gallery_item', '84dc408b-ffc6-4d5a-b0c0-dccd9a021867', 'null', '{"caption": "Integration Test Photo", "category": "matches"}', NULL, 'req_71942af6eaab4070bb461b52', '2026-12-09 09:21:00.434652+00');
INSERT INTO public.audit_logs VALUES (100, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_DELETED', 'gallery_item', '84dc408b-ffc6-4d5a-b0c0-dccd9a021867', '{"caption": "Integration Test Photo"}', 'null', NULL, 'req_f8716463a4c64ef7bf15a139', '2026-12-09 09:21:00.666583+00');
INSERT INTO public.audit_logs VALUES (101, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'AUTH_LOGIN_SUCCESS', 'user', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'null', 'null', '127.0.0.1', 'req_b28310cf04f94327aef6d765', '2026-12-09 09:46:02.51067+00');
INSERT INTO public.audit_logs VALUES (102, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_3428b03016cb4ef894c746fd', '2026-12-09 09:46:02.710784+00');
INSERT INTO public.audit_logs VALUES (103, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'MATCH_SCORE_UPDATED', 'match', 'f1745329-2e25-47e3-8d6d-724a2cd242ea', '{"status": "UPCOMING", "version": 13, "winner_team_id": null, "team1_score_display": null, "team2_score_display": null}', '{"status": "LIVE", "version": 14, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": "54/1 (7.0)", "team2_score_display": null}', NULL, 'req_31135c3b1a314bbc9726cb9d', '2026-12-09 09:46:03.180949+00');
INSERT INTO public.audit_logs VALUES (104, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', 'f1745329-2e25-47e3-8d6d-724a2cd242ea', '{"status": "LIVE", "version": 14, "winner_team_id": null, "team1_score_display": "54/1 (7.0)", "team2_score_display": null}', '{"status": "UPCOMING", "version": 15, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_a8c143b54c2d4805b33112b2', '2026-12-09 09:46:03.339149+00');
INSERT INTO public.audit_logs VALUES (105, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'deec1048-5a73-446f-9469-df3fadfe0b79', 'null', '{"version": 16, "match_number": 3}', NULL, 'req_36a236919f184545b2c48495', '2026-12-09 09:46:03.531269+00');
INSERT INTO public.audit_logs VALUES (107, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'deec1048-5a73-446f-9469-df3fadfe0b79', 'null', '{"version": 17, "match_number": 3}', NULL, 'req_6fb0e92ea4aa46eeaaadd9bc', '2026-12-09 09:46:03.733489+00');
INSERT INTO public.audit_logs VALUES (108, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_0409cc28bb44465dbebe297d', '2026-12-09 09:46:04.1232+00');
INSERT INTO public.audit_logs VALUES (109, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', 'a690b076-495c-4f3f-a475-67165815c63a', 'null', 'null', NULL, 'req_ac09a5bcef9a4cbca1764832', '2026-12-09 09:46:04.496247+00');
INSERT INTO public.audit_logs VALUES (110, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "UPCOMING", "version": 11, "winner_team_id": null, "team1_score_display": null, "team2_score_display": null}', '{"status": "COMPLETED", "version": 12, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "advanced_downstream": [{"slot": "team2", "team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "was_updated": true, "match_number": 27}], "team1_score_display": "140/8 (20.0)", "team2_score_display": "144/4 (18.0)"}', NULL, 'req_575f401ee0db42f58c7807f7', '2026-12-09 09:46:04.662031+00');
INSERT INTO public.audit_logs VALUES (111, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "COMPLETED", "version": 12, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "team1_score_display": "140/8 (20.0)", "team2_score_display": "144/4 (18.0)"}', '{"status": "UPCOMING", "version": 13, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_dd24197529914c8b9782ef22', '2026-12-09 09:46:05.068522+00');
INSERT INTO public.audit_logs VALUES (112, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'f1b57314-3c4b-49f0-a7e1-eaed1cb0387e', 'null', '{"version": 12, "match_number": 27}', NULL, 'req_b5c6c9040529490e9f5f43f4', '2026-12-09 09:46:05.212035+00');
INSERT INTO public.audit_logs VALUES (113, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_UPLOADED', 'gallery_item', 'cc7e3358-b1d8-4408-99b3-8b14bf4ab77f', 'null', '{"caption": "Integration Test Photo", "category": "matches"}', NULL, 'req_91a64e1c008b455ca8ff8165', '2026-12-09 09:46:05.397898+00');
INSERT INTO public.audit_logs VALUES (114, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_DELETED', 'gallery_item', 'cc7e3358-b1d8-4408-99b3-8b14bf4ab77f', '{"caption": "Integration Test Photo"}', 'null', NULL, 'req_23ec2c82c5e24c0d941fa5c7', '2026-12-09 09:46:05.783869+00');
INSERT INTO public.audit_logs VALUES (115, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'AUTH_LOGIN_SUCCESS', 'user', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'null', 'null', '127.0.0.1', 'req_c773c55c1f444ef9a1f200d1', '2026-12-09 10:42:34.658826+00');
INSERT INTO public.audit_logs VALUES (116, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_11f8ed1932184572a3d0fadb', '2026-12-09 10:42:34.862413+00');
INSERT INTO public.audit_logs VALUES (117, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'MATCH_SCORE_UPDATED', 'match', 'f1745329-2e25-47e3-8d6d-724a2cd242ea', '{"status": "UPCOMING", "version": 15, "winner_team_id": null, "team1_score_display": null, "team2_score_display": null}', '{"status": "LIVE", "version": 16, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": "54/1 (7.0)", "team2_score_display": null}', NULL, 'req_67af92be78ba44b1aea9833c', '2026-12-09 10:42:35.204621+00');
INSERT INTO public.audit_logs VALUES (118, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', 'f1745329-2e25-47e3-8d6d-724a2cd242ea', '{"status": "LIVE", "version": 16, "winner_team_id": null, "team1_score_display": "54/1 (7.0)", "team2_score_display": null}', '{"status": "UPCOMING", "version": 17, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_f6499333af0c4390823d72af', '2026-12-09 10:42:35.424284+00');
INSERT INTO public.audit_logs VALUES (119, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'deec1048-5a73-446f-9469-df3fadfe0b79', 'null', '{"version": 18, "match_number": 3}', NULL, 'req_a24e4016332041a597607d0a', '2026-12-09 10:42:35.631794+00');
INSERT INTO public.audit_logs VALUES (121, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'deec1048-5a73-446f-9469-df3fadfe0b79', 'null', '{"version": 19, "match_number": 3}', NULL, 'req_a2f502f45a804f8487feca7b', '2026-12-09 10:42:35.771369+00');
INSERT INTO public.audit_logs VALUES (122, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_14be476ce63444d7a548d4ed', '2026-12-09 10:42:35.977275+00');
INSERT INTO public.audit_logs VALUES (123, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', 'd36b3a34-1204-4487-a787-9bb506bdd959', 'null', 'null', NULL, 'req_10dc78b047c84920832ee99e', '2026-12-09 10:42:36.216154+00');
INSERT INTO public.audit_logs VALUES (124, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "UPCOMING", "version": 13, "winner_team_id": null, "team1_score_display": null, "team2_score_display": null}', '{"status": "COMPLETED", "version": 14, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "advanced_downstream": [{"slot": "team2", "team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "was_updated": true, "match_number": 27}], "team1_score_display": "140/8 (20.0)", "team2_score_display": "144/4 (18.0)"}', NULL, 'req_ffec36f2dcc64ba4834fb680', '2026-12-09 10:42:36.292013+00');
INSERT INTO public.audit_logs VALUES (125, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "COMPLETED", "version": 14, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "team1_score_display": "140/8 (20.0)", "team2_score_display": "144/4 (18.0)"}', '{"status": "UPCOMING", "version": 15, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_600e686cd2b3499d86fc310f', '2026-12-09 10:42:36.50069+00');
INSERT INTO public.audit_logs VALUES (126, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'f1b57314-3c4b-49f0-a7e1-eaed1cb0387e', 'null', '{"version": 14, "match_number": 27}', NULL, 'req_7d1a55e69ff448fd9a5fc466', '2026-12-09 10:42:36.590853+00');
INSERT INTO public.audit_logs VALUES (127, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_UPLOADED', 'gallery_item', 'a031f3da-6445-4f1f-b3c7-e4595c606c29', 'null', '{"caption": "Integration Test Photo", "category": "matches"}', NULL, 'req_bf8454aef4c84d278dc9e5d0', '2026-12-09 10:42:36.698047+00');
INSERT INTO public.audit_logs VALUES (128, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_DELETED', 'gallery_item', 'a031f3da-6445-4f1f-b3c7-e4595c606c29', '{"caption": "Integration Test Photo"}', 'null', NULL, 'req_586163cbd6524fa3963a8ba6', '2026-12-09 10:42:36.878861+00');
INSERT INTO public.audit_logs VALUES (129, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_833e8f84c5f44445afe42c8e', '2026-12-09 11:27:14.629668+00');
INSERT INTO public.audit_logs VALUES (130, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'ANNOUNCEMENT_DELETED', 'announcement', 'd3dd5384-9726-47e8-8326-31436ef9c431', '{"title": "Welcome to KSRCT — South Zone Men''s Cricket 2026-27"}', 'null', NULL, 'req_f28e54cc892f41de8c148194', '2026-12-09 11:29:25.120778+00');
INSERT INTO public.audit_logs VALUES (131, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'QUICK_LINK_UPDATED', 'quick_link', 'fbc4110a-4a58-4869-a873-dfe9a1a84e8a', 'null', '{"path": "/schedule", "label": "Match Schedul"}', NULL, 'req_94f37cb979bb40ddaaf690ff', '2026-12-09 11:30:24.953299+00');
INSERT INTO public.audit_logs VALUES (132, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'QUICK_LINK_UPDATED', 'quick_link', 'fbc4110a-4a58-4869-a873-dfe9a1a84e8a', 'null', '{"path": "/schedule", "label": "Match Schedule"}', NULL, 'req_d7ea71ff5f73479490801c65', '2026-12-09 11:30:40.058762+00');
INSERT INTO public.audit_logs VALUES (133, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'FEEDBACK_TRIAGED', 'feedback_submission', 'f7a5448c-9c6f-4f43-86a1-77097204b308', 'null', '{"status": "RESOLVED"}', NULL, 'req_78169588f895403da6d1457d', '2026-12-09 11:31:19.258281+00');
INSERT INTO public.audit_logs VALUES (134, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_DELETED', 'gallery_item', '33880cda-1182-4025-b60f-797e6dd970f4', '{"caption": "Championship Trophy Presentation"}', 'null', NULL, 'req_ecd7940fb1bc41519f0eee28', '2026-12-09 11:33:02.179213+00');
INSERT INTO public.audit_logs VALUES (135, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_986bc23073ec4231a6c56093', '2026-12-09 13:44:17.281053+00');
INSERT INTO public.audit_logs VALUES (136, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_UPLOADED', 'gallery_item', '1328825f-24d7-4f36-9855-7ae18c54ff63', 'null', '{"caption": "no", "category": "matches"}', NULL, 'req_f5fedd0cde574c38b29d7cfd', '2026-12-09 13:44:40.482294+00');
INSERT INTO public.audit_logs VALUES (137, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_DELETED', 'gallery_item', '1328825f-24d7-4f36-9855-7ae18c54ff63', '{"caption": "no"}', 'null', NULL, 'req_c7c4767a899643f5963bddd2', '2026-12-09 13:45:09.820318+00');
INSERT INTO public.audit_logs VALUES (138, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'FEEDBACK_TRIAGED', 'feedback_submission', 'c585059d-0d99-4292-a093-22a45aef15d1', 'null', '{"status": "RESOLVED"}', NULL, 'req_979e8f21d8284ccb8b3a468b', '2026-12-09 13:56:17.925351+00');
INSERT INTO public.audit_logs VALUES (139, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'FEEDBACK_TRIAGED', 'feedback_submission', 'c585059d-0d99-4292-a093-22a45aef15d1', 'null', '{"status": "NEW"}', NULL, 'req_c3edcc5ce571412ca7af37f6', '2026-12-09 13:56:19.256413+00');
INSERT INTO public.audit_logs VALUES (140, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'FEEDBACK_TRIAGED', 'feedback_submission', 'f7a5448c-9c6f-4f43-86a1-77097204b308', 'null', '{"status": "NEW"}', NULL, 'req_97590532389d4b0c8727e032', '2026-12-09 13:56:20.580183+00');
INSERT INTO public.audit_logs VALUES (141, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'AUTH_LOGIN_SUCCESS', 'user', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'null', 'null', '127.0.0.1', 'req_2217379757b9440f8e19373c', '2026-12-09 14:02:42.43351+00');
INSERT INTO public.audit_logs VALUES (142, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_bd39f92c51c84930b98e70a4', '2026-12-09 14:02:42.668577+00');
INSERT INTO public.audit_logs VALUES (143, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'MATCH_SCORE_UPDATED', 'match', 'f1745329-2e25-47e3-8d6d-724a2cd242ea', '{"status": "UPCOMING", "version": 17, "winner_team_id": null, "team1_score_display": null, "team2_score_display": null}', '{"status": "LIVE", "version": 18, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": "54/1 (7.0)", "team2_score_display": null}', NULL, 'req_1cbca7d8a7a8465394b5e585', '2026-12-09 14:02:42.936579+00');
INSERT INTO public.audit_logs VALUES (144, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', 'f1745329-2e25-47e3-8d6d-724a2cd242ea', '{"status": "LIVE", "version": 18, "winner_team_id": null, "team1_score_display": "54/1 (7.0)", "team2_score_display": null}', '{"status": "UPCOMING", "version": 19, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_f6ede05f2e2f439fa0518601', '2026-12-09 14:02:43.197092+00');
INSERT INTO public.audit_logs VALUES (145, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'deec1048-5a73-446f-9469-df3fadfe0b79', 'null', '{"version": 20, "match_number": 3}', NULL, 'req_da7175972a564b9d841b387d', '2026-12-09 14:02:43.490477+00');
INSERT INTO public.audit_logs VALUES (148, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_f8cf872b4119433dbb7fafd8', '2026-12-09 14:02:44.061441+00');
INSERT INTO public.audit_logs VALUES (149, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '8c2b6df0-b225-47b5-9f11-01a1f40cefc8', 'null', 'null', NULL, 'req_02fdc4213d7e42e9a08a16ec', '2026-12-09 14:02:44.419365+00');
INSERT INTO public.audit_logs VALUES (150, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "UPCOMING", "version": 15, "winner_team_id": null, "team1_score_display": null, "team2_score_display": null}', '{"status": "COMPLETED", "version": 16, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "advanced_downstream": [{"slot": "team2", "team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "was_updated": true, "match_number": 27}], "team1_score_display": "140/8 (20.0)", "team2_score_display": "144/4 (18.0)"}', NULL, 'req_f3be0e55b4734f4cbc5e63e4', '2026-12-09 14:02:44.563425+00');
INSERT INTO public.audit_logs VALUES (151, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "COMPLETED", "version": 16, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "team1_score_display": "140/8 (20.0)", "team2_score_display": "144/4 (18.0)"}', '{"status": "UPCOMING", "version": 17, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_57d6e442e5b2463c80240119', '2026-12-09 14:02:44.966374+00');
INSERT INTO public.audit_logs VALUES (152, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'f1b57314-3c4b-49f0-a7e1-eaed1cb0387e', 'null', '{"version": 16, "match_number": 27}', NULL, 'req_d058ce59706d43beb05c2b3e', '2026-12-09 14:02:45.097726+00');
INSERT INTO public.audit_logs VALUES (153, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_UPLOADED', 'gallery_item', '3f856d7d-ba41-48a1-8d61-f4097857145e', 'null', '{"caption": "Integration Test Photo", "category": "matches"}', NULL, 'req_0d5cff20f50241329b9b5619', '2026-12-09 14:02:45.258018+00');
INSERT INTO public.audit_logs VALUES (154, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_DELETED', 'gallery_item', '3f856d7d-ba41-48a1-8d61-f4097857145e', '{"caption": "Integration Test Photo"}', 'null', NULL, 'req_98afd0fe229d4018b3b85316', '2026-12-09 14:02:45.445241+00');
INSERT INTO public.audit_logs VALUES (147, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'deec1048-5a73-446f-9469-df3fadfe0b79', 'null', '{"version": 21, "match_number": 3}', NULL, 'req_81edd32ee01d447484ab607c', '2026-12-09 14:02:43.660986+00');
INSERT INTO public.audit_logs VALUES (155, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_9902d07568544ed78be3e4c0', '2026-12-09 16:13:47.909148+00');
INSERT INTO public.audit_logs VALUES (156, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_FAILED', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_e05004c3e3004455aa4a4957', '2026-12-09 16:34:53.704318+00');
INSERT INTO public.audit_logs VALUES (157, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_a9fbb5bb069748cd8312bce6', '2026-12-09 16:35:54.310428+00');
INSERT INTO public.audit_logs VALUES (158, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'ANNOUNCEMENT_PUBLISHED', 'announcement', 'ac256026-eb30-4b8c-9dfb-676f0ea43697', 'null', '{"type": "info", "title": "cdsv"}', NULL, 'req_e56f279350ce4a30a5d646da', '2026-12-09 16:36:03.052549+00');
INSERT INTO public.audit_logs VALUES (159, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_bf36b8c119ae4c419ebcfc93', '2026-12-09 16:37:07.407487+00');
INSERT INTO public.audit_logs VALUES (160, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'ANNOUNCEMENT_DELETED', 'announcement', 'ac256026-eb30-4b8c-9dfb-676f0ea43697', '{"title": "cdsv"}', 'null', NULL, 'req_0f9037860620412b878904c3', '2026-12-09 16:37:14.061008+00');
INSERT INTO public.audit_logs VALUES (161, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'ANNOUNCEMENT_PUBLISHED', 'announcement', 'c26151e6-137e-45c5-bb8a-94098344346d', 'null', '{"type": "info", "title": "xc c"}', NULL, 'req_70aaf3dd768c4239b3777be6', '2026-12-09 16:37:19.579786+00');
INSERT INTO public.audit_logs VALUES (162, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'ANNOUNCEMENT_DELETED', 'announcement', 'c26151e6-137e-45c5-bb8a-94098344346d', '{"title": "xc c"}', 'null', NULL, 'req_d9bbe66c92b648899974b73c', '2026-12-09 16:37:47.85827+00');
INSERT INTO public.audit_logs VALUES (163, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_UPLOADED', 'gallery_item', '1376c9ab-44bf-4148-8ae3-6addce6e1d6f', 'null', '{"caption": "", "category": "matches"}', NULL, 'req_0631695d69ac4dee9c608324', '2026-12-09 16:39:48.786816+00');
INSERT INTO public.audit_logs VALUES (164, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_UPLOADED', 'gallery_item', 'f1972c99-bb57-4635-b13f-d5b974cd4906', 'null', '{"caption": "", "category": "matches"}', NULL, 'req_8b8aae59ae574133aeb2320c', '2026-12-09 16:39:49.216199+00');
INSERT INTO public.audit_logs VALUES (165, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_UPLOADED', 'gallery_item', '379690f0-4176-45fb-b1dd-fc5a027b6f89', 'null', '{"caption": "", "category": "matches"}', NULL, 'req_cd059d1990da4a1fa39741af', '2026-12-09 16:39:49.657785+00');
INSERT INTO public.audit_logs VALUES (166, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_b1e4e4ca191d4c2683ccbc89', '2026-12-09 16:42:15.056282+00');
INSERT INTO public.audit_logs VALUES (167, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'VENUE_CREATED', 'venue', '6a25b528-ad91-4635-8cbd-252f5f6fcc88', 'null', '{"code": "G10", "name": "dsv sv"}', NULL, 'req_c7807bee17dc49f891eb4727', '2026-12-09 16:42:43.874608+00');
INSERT INTO public.audit_logs VALUES (168, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'VENUE_IMAGE_UPLOADED', 'venue', '6a25b528-ad91-4635-8cbd-252f5f6fcc88', 'null', '{"image_url": "/media/full/venue_2554873b408f44378d3b4f967ef3f640.webp"}', NULL, 'req_b8240da3148e4b7c94bdf8b5', '2026-12-09 16:42:43.965035+00');
INSERT INTO public.audit_logs VALUES (169, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'VENUE_CREATED', 'venue', 'c1699c7f-deb6-4400-9bec-bf9d2722348b', 'null', '{"code": "G11", "name": "New Match Ground"}', NULL, 'req_4c07b4697cda41d484116f8d', '2026-12-09 16:43:34.029221+00');
INSERT INTO public.audit_logs VALUES (170, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'VENUE_CREATED', 'venue', '4a205016-a3c7-46ab-bb02-4107e57b8422', 'null', '{"code": "G12", "name": "New Match Ground"}', NULL, 'req_d7071fabf34e411ebf9fd79c', '2026-12-09 16:43:36.148669+00');
INSERT INTO public.audit_logs VALUES (171, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'VENUE_DELETED', 'venue', '6a25b528-ad91-4635-8cbd-252f5f6fcc88', '{"name": "dsv sv"}', 'null', NULL, 'req_3ec33f308b114d04980f4184', '2026-12-09 16:45:12.982787+00');
INSERT INTO public.audit_logs VALUES (172, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_CREATED', 'match', '47c8705e-f71f-4e30-bf52-2ed6bf092714', 'null', '{"date": "2026-12-30", "match_number": 998}', NULL, 'req_f3c99c5f5f6a42edb526c326', '2026-12-09 16:51:07.501521+00');
INSERT INTO public.audit_logs VALUES (173, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_DELETED', 'match', '47c8705e-f71f-4e30-bf52-2ed6bf092714', '{"match_number": 998}', 'null', NULL, 'req_8da3f75cfffd47c0a34b7dcc', '2026-12-09 16:54:21.180682+00');
INSERT INTO public.audit_logs VALUES (174, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '08969867-5815-46fe-a63b-1676fda00670', 'null', 'null', NULL, 'req_bbacb592d3674332a508c0e1', '2026-12-09 16:58:06.057205+00');
INSERT INTO public.audit_logs VALUES (175, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_f8aadef3ca2d40b7bb91d4af', '2026-12-09 16:58:12.06462+00');
INSERT INTO public.audit_logs VALUES (176, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'FEEDBACK_TRIAGED', 'feedback_submission', 'b133df75-3776-4f26-aa4d-18bb1e798a59', 'null', '{"status": "RESOLVED"}', NULL, 'req_d8a79ee2d57a4f54a367bb80', '2026-12-09 16:58:17.685018+00');
INSERT INTO public.audit_logs VALUES (177, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'FEEDBACK_TRIAGED', 'feedback_submission', 'b133df75-3776-4f26-aa4d-18bb1e798a59', 'null', '{"status": "RESOLVED"}', NULL, 'req_98c6e4a00f1646a68fc32a48', '2026-12-09 16:58:21.596956+00');
INSERT INTO public.audit_logs VALUES (178, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'FEEDBACK_TRIAGED', 'feedback_submission', 'b133df75-3776-4f26-aa4d-18bb1e798a59', 'null', '{"status": "RESOLVED"}', NULL, 'req_a71c8bdc9c4840fcb4510675', '2026-12-09 16:58:23.218624+00');
INSERT INTO public.audit_logs VALUES (179, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'FEEDBACK_TRIAGED', 'feedback_submission', 'b133df75-3776-4f26-aa4d-18bb1e798a59', 'null', '{"status": "RESOLVED"}', NULL, 'req_42589f91e751426dbe0ad087', '2026-12-09 16:58:24.150134+00');
INSERT INTO public.audit_logs VALUES (180, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'FEEDBACK_TRIAGED', 'feedback_submission', 'b133df75-3776-4f26-aa4d-18bb1e798a59', 'null', '{"status": "RESOLVED"}', NULL, 'req_34f309c287804ce9ae4501ef', '2026-12-09 16:58:24.579968+00');
INSERT INTO public.audit_logs VALUES (181, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'FEEDBACK_TRIAGED', 'feedback_submission', 'b133df75-3776-4f26-aa4d-18bb1e798a59', 'null', '{"status": "RESOLVED"}', NULL, 'req_31df556683194f62851aae19', '2026-12-09 16:58:24.974913+00');
INSERT INTO public.audit_logs VALUES (182, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'FEEDBACK_TRIAGED', 'feedback_submission', 'b133df75-3776-4f26-aa4d-18bb1e798a59', 'null', '{"status": "RESOLVED"}', NULL, 'req_04ee6b08818449e09f38dbd9', '2026-12-09 16:58:37.868274+00');
INSERT INTO public.audit_logs VALUES (183, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'FEEDBACK_TRIAGED', 'feedback_submission', 'b133df75-3776-4f26-aa4d-18bb1e798a59', 'null', '{"status": "RESOLVED"}', NULL, 'req_5e94a0d3d9004eb09292db19', '2026-12-09 16:59:58.440456+00');
INSERT INTO public.audit_logs VALUES (184, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'FEEDBACK_TRIAGED', 'feedback_submission', 'b133df75-3776-4f26-aa4d-18bb1e798a59', 'null', '{"status": "RESOLVED"}', NULL, 'req_5859d03ea02c41738dd0a5a6', '2026-12-09 16:59:59.580023+00');
INSERT INTO public.audit_logs VALUES (185, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'FEEDBACK_TRIAGED', 'feedback_submission', 'e10086b2-4b9c-423d-96bb-d9eb217a4a5d', 'null', '{"status": "RESOLVED"}', NULL, 'req_7f5ed8d38e1f4c3899efca1e', '2026-12-09 17:00:05.000666+00');
INSERT INTO public.audit_logs VALUES (186, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'FEEDBACK_TRIAGED', 'feedback_submission', 'e10086b2-4b9c-423d-96bb-d9eb217a4a5d', 'null', '{"status": "NEW"}', NULL, 'req_aafc4f63c5e7474fa1c30761', '2026-12-09 17:00:06.95708+00');
INSERT INTO public.audit_logs VALUES (187, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'FEEDBACK_TRIAGED', 'feedback_submission', 'e10086b2-4b9c-423d-96bb-d9eb217a4a5d', 'null', '{"status": "RESOLVED"}', NULL, 'req_b9572a1caa5c414299838c74', '2026-12-09 17:00:07.943405+00');
INSERT INTO public.audit_logs VALUES (188, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'FEEDBACK_TRIAGED', 'feedback_submission', 'e10086b2-4b9c-423d-96bb-d9eb217a4a5d', 'null', '{"status": "NEW"}', NULL, 'req_4dffe77e4160459eb330f262', '2026-12-09 17:00:08.808369+00');
INSERT INTO public.audit_logs VALUES (189, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'FEEDBACK_TRIAGED', 'feedback_submission', 'e10086b2-4b9c-423d-96bb-d9eb217a4a5d', 'null', '{"status": "RESOLVED"}', NULL, 'req_a6391306a06c409bb5b49a63', '2026-12-09 17:00:09.849782+00');
INSERT INTO public.audit_logs VALUES (190, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'FEEDBACK_TRIAGED', 'feedback_submission', 'e10086b2-4b9c-423d-96bb-d9eb217a4a5d', 'null', '{"status": "NEW"}', NULL, 'req_39361fec338e4a3ea23c3386', '2026-12-09 17:00:10.898206+00');
INSERT INTO public.audit_logs VALUES (191, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'FEEDBACK_TRIAGED', 'feedback_submission', 'e10086b2-4b9c-423d-96bb-d9eb217a4a5d', 'null', '{"status": "RESOLVED"}', NULL, 'req_1f34121346394369966d34a4', '2026-12-09 17:00:11.480414+00');
INSERT INTO public.audit_logs VALUES (192, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'FEEDBACK_TRIAGED', 'feedback_submission', 'e10086b2-4b9c-423d-96bb-d9eb217a4a5d', 'null', '{"status": "NEW"}', NULL, 'req_1b9b3a9f45e949bc9a61fa13', '2026-12-09 17:00:11.909714+00');
INSERT INTO public.audit_logs VALUES (193, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'FEEDBACK_TRIAGED', 'feedback_submission', 'e10086b2-4b9c-423d-96bb-d9eb217a4a5d', 'null', '{"status": "RESOLVED"}', NULL, 'req_320efe90957c4bfdbf402692', '2026-12-09 17:00:13.259363+00');
INSERT INTO public.audit_logs VALUES (194, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'FEEDBACK_TRIAGED', 'feedback_submission', 'e10086b2-4b9c-423d-96bb-d9eb217a4a5d', 'null', '{"status": "NEW"}', NULL, 'req_5e3e7623d6014f35842b06eb', '2026-12-09 17:00:14.083334+00');
INSERT INTO public.audit_logs VALUES (195, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'FEEDBACK_TRIAGED', 'feedback_submission', 'b133df75-3776-4f26-aa4d-18bb1e798a59', 'null', '{"status": "NEW"}', NULL, 'req_54d11f26b5f740afb4fd05bd', '2026-12-09 17:00:16.214228+00');
INSERT INTO public.audit_logs VALUES (196, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'FEEDBACK_TRIAGED', 'feedback_submission', 'e10086b2-4b9c-423d-96bb-d9eb217a4a5d', 'null', '{"status": "RESOLVED"}', NULL, 'req_25899ccc2d3c4791aa2b51a4', '2026-12-09 17:00:18.911272+00');
INSERT INTO public.audit_logs VALUES (197, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'FEEDBACK_TRIAGED', 'feedback_submission', 'e10086b2-4b9c-423d-96bb-d9eb217a4a5d', 'null', '{"status": "NEW"}', NULL, 'req_e412806cfefb4e729ce8411b', '2026-12-09 17:00:20.536331+00');
INSERT INTO public.audit_logs VALUES (198, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'AUTH_LOGIN_SUCCESS', 'user', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'null', 'null', '127.0.0.1', 'req_a98252edb02f45529b65f40e', '2026-12-09 17:02:13.182939+00');
INSERT INTO public.audit_logs VALUES (199, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_ac0ec4cd6a7a46f9aa87b9a7', '2026-12-09 17:02:13.368146+00');
INSERT INTO public.audit_logs VALUES (200, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'MATCH_SCORE_UPDATED', 'match', 'f1745329-2e25-47e3-8d6d-724a2cd242ea', '{"status": "UPCOMING", "version": 19, "winner_team_id": null, "team1_score_display": null, "team2_score_display": null}', '{"status": "LIVE", "version": 20, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": "54/1 (7.0)", "team2_score_display": null}', NULL, 'req_37195177f1414b6d96950d61', '2026-12-09 17:02:13.554505+00');
INSERT INTO public.audit_logs VALUES (201, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', 'f1745329-2e25-47e3-8d6d-724a2cd242ea', '{"status": "LIVE", "version": 20, "winner_team_id": null, "team1_score_display": "54/1 (7.0)", "team2_score_display": null}', '{"status": "UPCOMING", "version": 21, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_75c2f3a973474f71b4939e39', '2026-12-09 17:02:13.6517+00');
INSERT INTO public.audit_logs VALUES (202, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'deec1048-5a73-446f-9469-df3fadfe0b79', 'null', '{"version": 22, "match_number": 3}', NULL, 'req_51008dfd69f64d29a3fecac3', '2026-12-09 17:02:13.757218+00');
INSERT INTO public.audit_logs VALUES (204, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'deec1048-5a73-446f-9469-df3fadfe0b79', 'null', '{"version": 23, "match_number": 3}', NULL, 'req_a98d8bfc15454f69a51d6771', '2026-12-09 17:02:13.820485+00');
INSERT INTO public.audit_logs VALUES (205, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_f11ddc392d374aff8d4ce33b', '2026-12-09 17:02:13.939714+00');
INSERT INTO public.audit_logs VALUES (206, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '915461c3-1ecc-4aac-9d97-63e2cf80ae50', 'null', 'null', NULL, 'req_fe8e422f0721435e8968ada2', '2026-12-09 17:02:14.057224+00');
INSERT INTO public.audit_logs VALUES (207, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "UPCOMING", "version": 17, "winner_team_id": null, "team1_score_display": null, "team2_score_display": null}', '{"status": "COMPLETED", "version": 18, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "advanced_downstream": [{"slot": "team2", "team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "was_updated": true, "match_number": 27}], "team1_score_display": "140/8 (20.0)", "team2_score_display": "144/4 (18.0)"}', NULL, 'req_99fa554dac274579a44f54f5', '2026-12-09 17:02:14.095158+00');
INSERT INTO public.audit_logs VALUES (208, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "COMPLETED", "version": 18, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "team1_score_display": "140/8 (20.0)", "team2_score_display": "144/4 (18.0)"}', '{"status": "UPCOMING", "version": 19, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_5794e133100646269b062798', '2026-12-09 17:02:14.21652+00');
INSERT INTO public.audit_logs VALUES (209, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'f1b57314-3c4b-49f0-a7e1-eaed1cb0387e', 'null', '{"version": 18, "match_number": 27}', NULL, 'req_6d00a54a8ab44b03af9279b1', '2026-12-09 17:02:14.263307+00');
INSERT INTO public.audit_logs VALUES (210, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_UPLOADED', 'gallery_item', '265d8853-b39d-42f3-b660-b41eb34b2cee', 'null', '{"caption": "Integration Test Photo", "category": "matches"}', NULL, 'req_4040d341568a468fa4a19d1a', '2026-12-09 17:02:14.331193+00');
INSERT INTO public.audit_logs VALUES (211, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_DELETED', 'gallery_item', '265d8853-b39d-42f3-b660-b41eb34b2cee', '{"caption": "Integration Test Photo"}', 'null', NULL, 'req_dac98850e0a84e5182115745', '2026-12-09 17:02:14.416018+00');
INSERT INTO public.audit_logs VALUES (212, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', 'de436626-c195-4e93-8d98-c85bf21bf9d5', 'null', 'null', NULL, 'req_f533638dc17f409c903182a9', '2026-12-09 17:57:51.728118+00');
INSERT INTO public.audit_logs VALUES (213, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', 'de436626-c195-4e93-8d98-c85bf21bf9d5', 'null', 'null', NULL, 'req_d733ee4a02c24cb9a043abd7', '2026-12-09 17:58:21.949626+00');
INSERT INTO public.audit_logs VALUES (214, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', 'de436626-c195-4e93-8d98-c85bf21bf9d5', 'null', 'null', NULL, 'req_63d3070b37fc4f7bbbf99151', '2026-12-09 17:58:22.068855+00');
INSERT INTO public.audit_logs VALUES (215, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', 'de436626-c195-4e93-8d98-c85bf21bf9d5', 'null', 'null', NULL, 'req_05f81721496d4db88fa2ba04', '2026-12-09 17:58:52.616768+00');
INSERT INTO public.audit_logs VALUES (216, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', 'de436626-c195-4e93-8d98-c85bf21bf9d5', 'null', 'null', NULL, 'req_bfa72facecf146719ba1498a', '2026-12-09 17:58:52.679194+00');
INSERT INTO public.audit_logs VALUES (217, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', 'de436626-c195-4e93-8d98-c85bf21bf9d5', 'null', 'null', NULL, 'req_130e4ebff7d448718de0eed7', '2026-12-09 18:00:01.591851+00');
INSERT INTO public.audit_logs VALUES (218, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', 'de436626-c195-4e93-8d98-c85bf21bf9d5', 'null', 'null', NULL, 'req_3dc96dfc94954d6fa28b1003', '2026-12-09 18:00:01.750411+00');
INSERT INTO public.audit_logs VALUES (219, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', 'de436626-c195-4e93-8d98-c85bf21bf9d5', 'null', 'null', NULL, 'req_34e487ff09d34cf9a10a4942', '2026-12-09 18:00:28.516957+00');
INSERT INTO public.audit_logs VALUES (220, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', 'de436626-c195-4e93-8d98-c85bf21bf9d5', 'null', 'null', NULL, 'req_c604b518dd53475d9edf12e1', '2026-12-09 18:00:28.747577+00');
INSERT INTO public.audit_logs VALUES (221, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', 'de436626-c195-4e93-8d98-c85bf21bf9d5', 'null', 'null', NULL, 'req_2cb6ac5f5dd14f2cae0f2e31', '2026-12-09 18:02:13.664547+00');
INSERT INTO public.audit_logs VALUES (222, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', 'de436626-c195-4e93-8d98-c85bf21bf9d5', 'null', 'null', NULL, 'req_689be10453a442649073e4c3', '2026-12-09 18:02:13.828836+00');
INSERT INTO public.audit_logs VALUES (223, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', 'de436626-c195-4e93-8d98-c85bf21bf9d5', 'null', 'null', NULL, 'req_05f0ccf2833c4efea99b99c3', '2026-12-09 18:02:53.089881+00');
INSERT INTO public.audit_logs VALUES (224, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', 'de436626-c195-4e93-8d98-c85bf21bf9d5', 'null', 'null', NULL, 'req_f429b8c9172e4a5aaeb76d0b', '2026-12-09 18:02:53.364009+00');
INSERT INTO public.audit_logs VALUES (225, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', 'de436626-c195-4e93-8d98-c85bf21bf9d5', 'null', 'null', NULL, 'req_3a0baf9fdb3d45bf9c8a1aa0', '2026-12-09 18:03:50.046546+00');
INSERT INTO public.audit_logs VALUES (226, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', 'de436626-c195-4e93-8d98-c85bf21bf9d5', 'null', 'null', NULL, 'req_b939d0873667495cb4980f9d', '2026-12-09 18:03:50.05187+00');
INSERT INTO public.audit_logs VALUES (227, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', 'de436626-c195-4e93-8d98-c85bf21bf9d5', 'null', 'null', NULL, 'req_8f35f4b0bddf458e81674657', '2026-12-09 18:04:14.406762+00');
INSERT INTO public.audit_logs VALUES (228, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', 'de436626-c195-4e93-8d98-c85bf21bf9d5', 'null', 'null', NULL, 'req_56d85c2d703f4240ab373591', '2026-12-09 18:04:14.523751+00');
INSERT INTO public.audit_logs VALUES (229, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', 'de436626-c195-4e93-8d98-c85bf21bf9d5', 'null', 'null', NULL, 'req_87c2753340aa47d0abdd86f6', '2026-12-09 18:05:33.536602+00');
INSERT INTO public.audit_logs VALUES (230, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', 'de436626-c195-4e93-8d98-c85bf21bf9d5', 'null', 'null', NULL, 'req_79c0885a8c454b3b88e7d48f', '2026-12-09 18:16:24.971034+00');
INSERT INTO public.audit_logs VALUES (231, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_85151d8b944147f39d434c84', '2026-12-09 18:27:48.34451+00');
INSERT INTO public.audit_logs VALUES (232, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_e55aa559a5854091bed01f2c', '2026-12-09 18:31:43.401961+00');
INSERT INTO public.audit_logs VALUES (233, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_92ab291d15064950b064cdde', '2026-12-09 18:39:53.403834+00');
INSERT INTO public.audit_logs VALUES (234, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'AUTH_LOGIN_SUCCESS', 'user', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'null', 'null', '127.0.0.1', 'req_0e59820327f6425eb77f6d94', '2026-12-10 04:14:17.110149+00');
INSERT INTO public.audit_logs VALUES (235, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_b8f0a4620a324e409afb5e6a', '2026-12-10 04:14:17.279257+00');
INSERT INTO public.audit_logs VALUES (236, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'MATCH_SCORE_UPDATED', 'match', 'f1745329-2e25-47e3-8d6d-724a2cd242ea', '{"status": "UPCOMING", "version": 21, "winner_team_id": null, "team1_score_display": null, "team2_score_display": null}', '{"status": "LIVE", "version": 22, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": "54/1 (7.0)", "team2_score_display": null}', NULL, 'req_3c10013bc0ab4439923cc244', '2026-12-10 04:14:17.662411+00');
INSERT INTO public.audit_logs VALUES (237, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', 'f1745329-2e25-47e3-8d6d-724a2cd242ea', '{"status": "LIVE", "version": 22, "winner_team_id": null, "team1_score_display": "54/1 (7.0)", "team2_score_display": null}', '{"status": "UPCOMING", "version": 23, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_6c66e6da4e534bddb057c3de', '2026-12-10 04:14:17.993573+00');
INSERT INTO public.audit_logs VALUES (238, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'deec1048-5a73-446f-9469-df3fadfe0b79', 'null', '{"version": 24, "match_number": 3}', NULL, 'req_80b5c3019e7343c79824b827', '2026-12-10 04:14:18.283709+00');
INSERT INTO public.audit_logs VALUES (240, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'deec1048-5a73-446f-9469-df3fadfe0b79', 'null', '{"version": 25, "match_number": 3}', NULL, 'req_eb1c28ed1c9e4d979c503c0e', '2026-12-10 04:14:18.477645+00');
INSERT INTO public.audit_logs VALUES (241, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_5b52cef0db454a0ca91ca45b', '2026-12-10 04:14:18.928764+00');
INSERT INTO public.audit_logs VALUES (242, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '59132592-3c79-4c12-a085-3e1e791ee8ef', 'null', 'null', NULL, 'req_41cc4f4dfd8c4d01ba46ee08', '2026-12-10 04:14:19.351585+00');
INSERT INTO public.audit_logs VALUES (243, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "UPCOMING", "version": 19, "winner_team_id": null, "team1_score_display": null, "team2_score_display": null}', '{"status": "COMPLETED", "version": 20, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "advanced_downstream": [{"slot": "team2", "team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "was_updated": true, "match_number": 27}], "team1_score_display": "140/8 (20.0)", "team2_score_display": "144/4 (18.0)"}', NULL, 'req_d31b3e29701842d291408bf9', '2026-12-10 04:14:19.506279+00');
INSERT INTO public.audit_logs VALUES (244, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "COMPLETED", "version": 20, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "team1_score_display": "140/8 (20.0)", "team2_score_display": "144/4 (18.0)"}', '{"status": "UPCOMING", "version": 21, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_8be77abd0ed54bc5ae7a8dba', '2026-12-10 04:14:19.957825+00');
INSERT INTO public.audit_logs VALUES (245, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCHEDULE_UPDATED', 'match', 'f1b57314-3c4b-49f0-a7e1-eaed1cb0387e', 'null', '{"version": 20, "match_number": 27}', NULL, 'req_29dadf561b73410daa06362f', '2026-12-10 04:14:20.210964+00');
INSERT INTO public.audit_logs VALUES (246, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_UPLOADED', 'gallery_item', '32198140-8b8c-4add-8ab1-57cd8e17fc99', 'null', '{"caption": "Integration Test Photo", "category": "matches"}', NULL, 'req_86ebe282299842cd9ddcc90c', '2026-12-10 04:14:20.461599+00');
INSERT INTO public.audit_logs VALUES (247, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_DELETED', 'gallery_item', '32198140-8b8c-4add-8ab1-57cd8e17fc99', '{"caption": "Integration Test Photo"}', 'null', NULL, 'req_d695cda6b02f4434afc5084d', '2026-12-10 04:14:20.859771+00');
INSERT INTO public.audit_logs VALUES (248, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_2d5d34a4944e4c1ca5610cce', '2026-12-10 04:14:51.500353+00');
INSERT INTO public.audit_logs VALUES (249, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_5e718b3d113240de84338f7e', '2026-12-10 04:25:01.908889+00');
INSERT INTO public.audit_logs VALUES (250, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "UPCOMING", "version": 21, "winner_team_id": null, "team1_score_display": null, "team2_score_display": null}', '{"status": "UPCOMING", "version": 22, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_561bf0be8d5b4d1ca8083f9c', '2026-12-10 04:34:20.493945+00');
INSERT INTO public.audit_logs VALUES (251, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "UPCOMING", "version": 22, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "team1_score_display": null, "team2_score_display": null}', '{"status": "UPCOMING", "version": 23, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_7b0892c12711496997cbb95e', '2026-12-10 04:34:52.808404+00');
INSERT INTO public.audit_logs VALUES (252, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'FEEDBACK_DELETED', 'feedback_submission', '0279cf77-2cfb-4520-860a-5b31bc51d680', '{"status": "NEW", "submitter_name": "Arjun Kumar"}', 'null', NULL, 'req_1a5e4e29cd2349d4a13d3d02', '2026-12-10 04:39:59.45236+00');
INSERT INTO public.audit_logs VALUES (253, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "UPCOMING", "version": 23, "winner_team_id": null, "team1_score_display": null, "team2_score_display": null}', '{"status": "UPCOMING", "version": 24, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_e6b95936b35948f0bf9f9ccd', '2026-12-10 04:42:01.768573+00');
INSERT INTO public.audit_logs VALUES (254, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "UPCOMING", "version": 24, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "team1_score_display": null, "team2_score_display": null}', '{"status": "COMPLETED", "version": 25, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "advanced_downstream": [{"slot": "team2", "team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "was_updated": true, "match_number": 27}], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_e3480cf3ea1f4f8492022fc9', '2026-12-10 04:42:31.568894+00');
INSERT INTO public.audit_logs VALUES (255, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "COMPLETED", "version": 25, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "team1_score_display": null, "team2_score_display": null}', '{"status": "UPCOMING", "version": 26, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_0ecc001ed9f74219ae55b691', '2026-12-10 04:44:20.326683+00');
INSERT INTO public.audit_logs VALUES (256, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_DELETED', 'gallery_item', '379690f0-4176-45fb-b1dd-fc5a027b6f89', '{"caption": ""}', 'null', NULL, 'req_9f7e6a6ad6634719a02e86a8', '2026-12-10 04:46:20.293318+00');
INSERT INTO public.audit_logs VALUES (257, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_DELETED', 'gallery_item', 'f1972c99-bb57-4635-b13f-d5b974cd4906', '{"caption": ""}', 'null', NULL, 'req_e64c59e93edd434e8f334f80', '2026-12-10 04:51:54.241789+00');
INSERT INTO public.audit_logs VALUES (258, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_DELETED', 'gallery_item', '1376c9ab-44bf-4148-8ae3-6addce6e1d6f', '{"caption": ""}', 'null', NULL, 'req_fa52557a9e2748da89fbbd24', '2026-12-10 04:51:57.836787+00');
INSERT INTO public.audit_logs VALUES (260, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_UPLOADED', 'gallery_item', 'fb611817-f526-46bc-8539-65d0a4b39d15', 'null', '{"caption": "", "category": "matches"}', NULL, 'req_d7577e6bb05444e7b3ef56e5', '2026-12-10 04:52:34.577652+00');
INSERT INTO public.audit_logs VALUES (266, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', 'a6fbce8d-22f0-49e2-99a9-6d2bf96ced5d', '{"status": "UPCOMING", "version": 1, "winner_team_id": null, "team1_score_display": null, "team2_score_display": null}', '{"status": "UPCOMING", "version": 2, "winner_team_id": "696972b0-f79e-42a0-83eb-4eaf8127c0e4", "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_6323e591b87944efb3fa6046', '2026-12-10 05:04:26.438281+00');
INSERT INTO public.audit_logs VALUES (259, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_UPLOADED', 'gallery_item', 'a99de9c0-74d2-4ff0-9d74-08d127a42058', 'null', '{"caption": "", "category": "matches"}', NULL, 'req_6473cd605de843f3bbaad4a5', '2026-12-10 04:52:33.703384+00');
INSERT INTO public.audit_logs VALUES (261, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_UPLOADED', 'gallery_item', '44599fd2-b0d4-4028-960c-eddfdb91e0ad', 'null', '{"caption": "", "category": "matches"}', NULL, 'req_66e5f9e67b5a4b0e8c542d90', '2026-12-10 04:52:35.212574+00');
INSERT INTO public.audit_logs VALUES (262, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_DELETED', 'gallery_item', 'fb611817-f526-46bc-8539-65d0a4b39d15', '{"caption": ""}', 'null', NULL, 'req_4e88049d4fd343a88c0ba22f', '2026-12-10 04:55:53.898353+00');
INSERT INTO public.audit_logs VALUES (263, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_DELETED', 'gallery_item', 'a99de9c0-74d2-4ff0-9d74-08d127a42058', '{"caption": ""}', 'null', NULL, 'req_3bd6e6a7497442d982b27a47', '2026-12-10 04:55:53.894695+00');
INSERT INTO public.audit_logs VALUES (264, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_DELETED', 'gallery_item', '44599fd2-b0d4-4028-960c-eddfdb91e0ad', '{"caption": ""}', 'null', NULL, 'req_3cdcff45c04f425f85e188fa', '2026-12-10 04:55:53.90142+00');
INSERT INTO public.audit_logs VALUES (265, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "UPCOMING", "version": 26, "winner_team_id": null, "team1_score_display": null, "team2_score_display": null}', '{"status": "UPCOMING", "version": 27, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_3aecc9db129e4fe1baa8d566', '2026-12-10 05:03:55.211656+00');
INSERT INTO public.audit_logs VALUES (267, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', 'a6fbce8d-22f0-49e2-99a9-6d2bf96ced5d', '{"status": "UPCOMING", "version": 2, "winner_team_id": "696972b0-f79e-42a0-83eb-4eaf8127c0e4", "team1_score_display": null, "team2_score_display": null}', '{"status": "UPCOMING", "version": 3, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_591524b9ab91427792803575', '2026-12-10 05:04:53.418202+00');
INSERT INTO public.audit_logs VALUES (268, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "UPCOMING", "version": 27, "winner_team_id": null, "team1_score_display": null, "team2_score_display": null}', '{"status": "UPCOMING", "version": 28, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_080f6766d4e44c419781bbbd', '2026-12-10 05:05:30.744207+00');
INSERT INTO public.audit_logs VALUES (269, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "UPCOMING", "version": 28, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "team1_score_display": null, "team2_score_display": null}', '{"status": "UPCOMING", "version": 29, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_8374524583694cc09ce83cad', '2026-12-10 05:05:35.928768+00');
INSERT INTO public.audit_logs VALUES (270, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '55ffef98-63f4-484c-b28f-5a5afefb6887', 'null', 'null', NULL, 'req_6eb0004add5b4b89a2dc2ba2', '2026-12-10 05:19:42.757778+00');
INSERT INTO public.audit_logs VALUES (271, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_60f821e9fec140a1a6b056f7', '2026-12-10 05:19:47.995348+00');
INSERT INTO public.audit_logs VALUES (272, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'AUTH_LOGIN_SUCCESS', 'user', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'null', 'null', '127.0.0.1', 'req_0bec6bd9eece4deb992e45a0', '2026-12-10 06:12:14.981369+00');
INSERT INTO public.audit_logs VALUES (273, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_35e5bddf458245e88615b193', '2026-12-10 06:12:15.101094+00');
INSERT INTO public.audit_logs VALUES (274, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_1a18f541871f48d390b5aad6', '2026-12-10 06:12:16.58256+00');
INSERT INTO public.audit_logs VALUES (275, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '858142ff-4581-4108-b900-345544d620bd', 'null', 'null', NULL, 'req_a3baf00259fd4abdbd319ae5', '2026-12-10 06:12:16.695278+00');
INSERT INTO public.audit_logs VALUES (276, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_UPLOADED', 'gallery_item', '65bf87bc-d7d6-41c3-92dd-0c15b010dc78', 'null', '{"caption": "Integration Test Photo", "category": "matches"}', NULL, 'req_741c0da1103e4df8bc0e872c', '2026-12-10 06:12:17.168408+00');
INSERT INTO public.audit_logs VALUES (277, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_DELETED', 'gallery_item', '65bf87bc-d7d6-41c3-92dd-0c15b010dc78', '{"caption": "Integration Test Photo"}', 'null', NULL, 'req_b00a79d6eddb4dbd84608aa4', '2026-12-10 06:12:17.273624+00');
INSERT INTO public.audit_logs VALUES (278, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'AUTH_LOGIN_SUCCESS', 'user', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'null', 'null', '127.0.0.1', 'req_6ea55a9c1f8c4712a200fd60', '2026-12-10 06:16:08.281172+00');
INSERT INTO public.audit_logs VALUES (279, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_9eae2d4cd61449a894ed3cf8', '2026-12-10 06:16:08.4589+00');
INSERT INTO public.audit_logs VALUES (280, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_0785f4da42cb4fb4bb522351', '2026-12-10 06:16:10.917882+00');
INSERT INTO public.audit_logs VALUES (281, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', 'f4e21db4-1906-40c2-b601-9a416fe2661d', 'null', 'null', NULL, 'req_c06c0b05caab449ea3294d29', '2026-12-10 06:16:11.097061+00');
INSERT INTO public.audit_logs VALUES (282, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_UPLOADED', 'gallery_item', '777dba54-0563-4cb7-b397-a297e7c10e5c', 'null', '{"caption": "Integration Test Photo", "category": "matches"}', NULL, 'req_d137c7c0fc6c46bc95a4f679', '2026-12-10 06:16:11.862981+00');
INSERT INTO public.audit_logs VALUES (283, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_DELETED', 'gallery_item', '777dba54-0563-4cb7-b397-a297e7c10e5c', '{"caption": "Integration Test Photo"}', 'null', NULL, 'req_2032e7827a0040859fbd9cf1', '2026-12-10 06:16:12.028773+00');
INSERT INTO public.audit_logs VALUES (284, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_d1557a6051cc467e8f646a8a', '2026-12-10 08:13:54.743096+00');
INSERT INTO public.audit_logs VALUES (285, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_acab88d9285541d98da3c728', '2026-12-10 08:15:16.882302+00');
INSERT INTO public.audit_logs VALUES (286, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_8004457fe7af49c2aa40e927', '2026-12-10 08:15:17.704727+00');
INSERT INTO public.audit_logs VALUES (287, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_5476a5b8afa04807be66a994', '2026-12-10 08:22:31.015999+00');
INSERT INTO public.audit_logs VALUES (288, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_b51869f90bce4e1097b4cc09', '2026-12-10 08:22:31.013827+00');
INSERT INTO public.audit_logs VALUES (289, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_1112e17d07504a648c6013a3', '2026-12-10 08:22:42.737839+00');
INSERT INTO public.audit_logs VALUES (290, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_442257f24e8f4ed38409bcfd', '2026-12-10 08:22:43.409329+00');
INSERT INTO public.audit_logs VALUES (291, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_aa09482bd9bf47bfbedcf65e', '2026-12-10 08:22:50.763789+00');
INSERT INTO public.audit_logs VALUES (292, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_0c1afe00082d4bf5a370e7a4', '2026-12-10 08:22:51.191339+00');
INSERT INTO public.audit_logs VALUES (293, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_75209da676c246e68aa4cf20', '2026-12-10 08:23:12.809676+00');
INSERT INTO public.audit_logs VALUES (294, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_c42e2b1c15004584941b3562', '2026-12-10 08:23:12.882939+00');
INSERT INTO public.audit_logs VALUES (295, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_2737f55c8121428a91554eb7', '2026-12-10 08:23:24.615654+00');
INSERT INTO public.audit_logs VALUES (303, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_0a2c45ceb95b402e8aba5804', '2026-12-10 08:26:06.972503+00');
INSERT INTO public.audit_logs VALUES (296, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_2947aaf78568476ba510d8b1', '2026-12-10 08:23:24.616925+00');
INSERT INTO public.audit_logs VALUES (297, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_1afce3c5103349de9f502841', '2026-12-10 08:24:52.834201+00');
INSERT INTO public.audit_logs VALUES (298, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_71a67be12ca74a18b0b383c6', '2026-12-10 08:24:53.390881+00');
INSERT INTO public.audit_logs VALUES (299, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_19f8ccb8af4b4c8ab84f81c3', '2026-12-10 08:25:29.233978+00');
INSERT INTO public.audit_logs VALUES (300, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_6975f0ec606f4c268a49ffee', '2026-12-10 08:25:29.502913+00');
INSERT INTO public.audit_logs VALUES (301, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_35618f0a05664224a3325bea', '2026-12-10 08:25:40.95118+00');
INSERT INTO public.audit_logs VALUES (302, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_90e80a987c7f4290bde94d4d', '2026-12-10 08:25:41.012428+00');
INSERT INTO public.audit_logs VALUES (304, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_87ea7afb13fa4575a75218ea', '2026-12-10 08:26:06.970791+00');
INSERT INTO public.audit_logs VALUES (305, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_2e328cd9146d4eb090d1bbe7', '2026-12-10 08:26:36.84663+00');
INSERT INTO public.audit_logs VALUES (306, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_52a71752668641139e54000e', '2026-12-10 08:26:36.948689+00');
INSERT INTO public.audit_logs VALUES (307, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_dd44bd16ddf94018ac8f8167', '2026-12-10 08:27:04.377003+00');
INSERT INTO public.audit_logs VALUES (308, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_7ebe99259dc94ecbbfdcab82', '2026-12-10 08:27:04.607571+00');
INSERT INTO public.audit_logs VALUES (309, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_022aba5771854b719d65f667', '2026-12-10 08:27:26.068898+00');
INSERT INTO public.audit_logs VALUES (310, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_37b9f7d641b243ae834c483c', '2026-12-10 08:27:26.068711+00');
INSERT INTO public.audit_logs VALUES (311, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_e1430e6494f442ee83732a7e', '2026-12-10 08:29:40.52804+00');
INSERT INTO public.audit_logs VALUES (312, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_f47431c636934fb19ae856e3', '2026-12-10 08:29:41.01916+00');
INSERT INTO public.audit_logs VALUES (313, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_7d3480a6fd1f4d8d819fdc22', '2026-12-10 08:30:11.29162+00');
INSERT INTO public.audit_logs VALUES (314, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_baddf0f9f6c6418a8489753f', '2026-12-10 08:30:11.30276+00');
INSERT INTO public.audit_logs VALUES (315, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_9d828054ca5c4a6da55eaf8a', '2026-12-10 08:30:22.46052+00');
INSERT INTO public.audit_logs VALUES (316, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_1a381396de094e718a39d174', '2026-12-10 08:30:22.510676+00');
INSERT INTO public.audit_logs VALUES (317, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_37cc2a445133459da551439a', '2026-12-10 08:30:28.948999+00');
INSERT INTO public.audit_logs VALUES (318, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_2c333ecab50642aeaa6e3c5b', '2026-12-10 08:30:28.954419+00');
INSERT INTO public.audit_logs VALUES (319, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_512f65f88d6c4471b79ed9f4', '2026-12-10 08:30:54.123054+00');
INSERT INTO public.audit_logs VALUES (320, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_a84152b1988346e0957c3ce5', '2026-12-10 08:30:54.137823+00');
INSERT INTO public.audit_logs VALUES (321, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_c168fb72ba584f6f95ae25d2', '2026-12-10 08:31:40.692876+00');
INSERT INTO public.audit_logs VALUES (322, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_9555383441de4d8fb6fb7593', '2026-12-10 08:31:41.260145+00');
INSERT INTO public.audit_logs VALUES (323, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '36a1c329-153c-4353-bee5-1905723aeaad', 'null', 'null', NULL, 'req_82f91bd6487846298fee22f7', '2026-12-10 08:32:34.017631+00');
INSERT INTO public.audit_logs VALUES (324, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_7cb2ea8f7c7f4dd2957024e5', '2026-12-10 08:33:41.464456+00');
INSERT INTO public.audit_logs VALUES (325, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'AUTH_LOGIN_SUCCESS', 'user', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'null', 'null', '127.0.0.1', 'req_9bb05dc059ea4698b9db975a', '2026-12-10 08:36:56.756557+00');
INSERT INTO public.audit_logs VALUES (326, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_40c37c7a0c62406c917b58a5', '2026-12-10 08:36:56.883513+00');
INSERT INTO public.audit_logs VALUES (327, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_db9924afffbc4d2b93cb236f', '2026-12-10 08:36:58.391083+00');
INSERT INTO public.audit_logs VALUES (328, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', '2e741326-4e42-45b8-8de2-26303a9a1753', 'null', 'null', NULL, 'req_25f1405be1d74400afb93243', '2026-12-10 08:36:58.511546+00');
INSERT INTO public.audit_logs VALUES (329, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_UPLOADED', 'gallery_item', 'dd647d2b-0d9b-45f7-a0a7-cef6661e8a51', 'null', '{"caption": "Integration Test Photo", "category": "matches"}', NULL, 'req_5a16ea145fdf40fa85603e30', '2026-12-10 08:36:58.998246+00');
INSERT INTO public.audit_logs VALUES (330, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_DELETED', 'gallery_item', 'dd647d2b-0d9b-45f7-a0a7-cef6661e8a51', '{"caption": "Integration Test Photo"}', 'null', NULL, 'req_01b0596c62cf4573835c9f08', '2026-12-10 08:36:59.17373+00');
INSERT INTO public.audit_logs VALUES (333, 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'AUTH_LOGIN_SUCCESS', 'user', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'null', 'null', '127.0.0.1', 'req_909fadff3ea74006bd3f6d0e', '2026-12-10 08:48:09.032047+00');
INSERT INTO public.audit_logs VALUES (334, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_75383f46623a4d158e1268aa', '2026-12-10 08:48:09.161328+00');
INSERT INTO public.audit_logs VALUES (337, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_LOGIN_SUCCESS', 'user', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'null', 'null', '127.0.0.1', 'req_bbb9cd1dc99041e08125469f', '2026-12-10 08:48:10.094909+00');
INSERT INTO public.audit_logs VALUES (338, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'AUTH_REFRESH_REUSE_DETECTED', 'refresh_token_family', 'ced8f062-d955-4cd4-8bf4-3eaca40b7fa4', 'null', 'null', NULL, 'req_c726011116b94f89b937f168', '2026-12-10 08:48:10.259489+00');
INSERT INTO public.audit_logs VALUES (340, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_UPLOADED', 'gallery_item', '78f3e762-6268-4f82-9166-c97694ba8abe', 'null', '{"caption": "Integration Test Photo", "category": "matches"}', NULL, 'req_bf7e556172eb489b994747cb', '2026-12-10 08:48:10.861025+00');
INSERT INTO public.audit_logs VALUES (341, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'GALLERY_PHOTO_DELETED', 'gallery_item', '78f3e762-6268-4f82-9166-c97694ba8abe', '{"caption": "Integration Test Photo"}', 'null', NULL, 'req_0bfaa9114f1446348594cc29', '2026-12-10 08:48:10.99039+00');
INSERT INTO public.audit_logs VALUES (351, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "UPCOMING", "version": 29, "winner_team_id": null, "team1_score_display": null, "team2_score_display": null}', '{"status": "UPCOMING", "version": 30, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_596847cc2f0e408fad02c107', '2026-12-10 09:00:31.246739+00');
INSERT INTO public.audit_logs VALUES (352, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "UPCOMING", "version": 30, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "team1_score_display": null, "team2_score_display": null}', '{"status": "UPCOMING", "version": 31, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_c24e76f8064e43cea364e2df', '2026-12-10 09:01:32.466776+00');
INSERT INTO public.audit_logs VALUES (353, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "UPCOMING", "version": 31, "winner_team_id": null, "team1_score_display": null, "team2_score_display": null}', '{"status": "UPCOMING", "version": 32, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_3409677817c94d93bd751f62', '2026-12-10 09:01:41.346904+00');
INSERT INTO public.audit_logs VALUES (354, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "UPCOMING", "version": 32, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "team1_score_display": null, "team2_score_display": null}', '{"status": "UPCOMING", "version": 33, "winner_team_id": null, "advanced_downstream": [], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_7891d2313fc846878a36db77', '2026-12-10 09:03:30.859829+00');
INSERT INTO public.audit_logs VALUES (355, 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'MATCH_SCORE_UPDATED', 'match', '324e3c9a-c91f-4376-8f15-44101a9b054c', '{"status": "UPCOMING", "version": 33, "winner_team_id": null, "team1_score_display": null, "team2_score_display": null}', '{"status": "COMPLETED", "version": 34, "winner_team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "advanced_downstream": [{"slot": "team2", "team_id": "4b995bd3-8bf7-4962-843e-25f220bef7b4", "was_updated": true, "match_number": 27}], "team1_score_display": null, "team2_score_display": null}', NULL, 'req_a47d5a896dff4454b2692c5a', '2026-12-10 09:05:00.264367+00');


--
-- Data for Name: contacts; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: feedback_submissions; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.feedback_submissions VALUES ('b133df75-3776-4f26-aa4d-18bb1e798a59', 'premkumar', 'Team Manager', 'efenj', 'NEW', NULL, '94477e95e10f8f58a030779bfee07fd6', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '2026-12-09 16:59:59.58717+00', '2026-12-09 16:13:01.113997+00');
INSERT INTO public.feedback_submissions VALUES ('e10086b2-4b9c-423d-96bb-d9eb217a4a5d', 'Arjun Kumar', 'Player', 'Shuttle timing query', 'NEW', NULL, '94477e95e10f8f58a030779bfee07fd6', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '2026-12-09 17:00:18.924225+00', '2026-12-09 14:02:45.494396+00');
INSERT INTO public.feedback_submissions VALUES ('bf506908-ec5b-4dca-aad4-83a6739af32f', 'Arjun Kumar', 'Player', 'Shuttle timing query', 'NEW', NULL, '94477e95e10f8f58a030779bfee07fd6', NULL, NULL, '2026-12-09 17:02:14.446409+00');
INSERT INTO public.feedback_submissions VALUES ('047d99ff-92eb-42c0-b488-388669a83923', 'Arjun Kumar', 'Player', 'Shuttle timing query', 'NEW', NULL, '94477e95e10f8f58a030779bfee07fd6', NULL, NULL, '2026-12-10 06:12:17.309142+00');
INSERT INTO public.feedback_submissions VALUES ('4a28ebde-0a50-4220-adf0-f330ee387835', 'Arjun Kumar', 'Player', 'Shuttle timing query', 'NEW', NULL, '94477e95e10f8f58a030779bfee07fd6', NULL, NULL, '2026-12-10 06:16:12.095853+00');
INSERT INTO public.feedback_submissions VALUES ('869e3918-7bdc-4417-ad0c-55970c740d24', 'Arjun Kumar', 'Player', 'Shuttle timing query', 'NEW', NULL, '94477e95e10f8f58a030779bfee07fd6', NULL, NULL, '2026-12-10 08:36:59.334211+00');
INSERT INTO public.feedback_submissions VALUES ('21d52dc7-55d5-4ce3-8262-3de8d596eeb1', 'Arjun Kumar', 'Player', 'Shuttle timing query', 'NEW', NULL, '94477e95e10f8f58a030779bfee07fd6', NULL, NULL, '2026-12-10 08:48:11.06864+00');


--
-- Data for Name: food_spots; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: gallery_items; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: matches; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.matches VALUES ('a6fbce8d-22f0-49e2-99a9-6d2bf96ced5d', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 4, 'POOL', '2026-12-17', 'FN', '08:00:00', 20, NULL, '696972b0-f79e-42a0-83eb-4eaf8127c0e4', 'c508a32c-d06c-4c29-958b-2972ffc25f19', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 3, '2026-12-09 08:19:49.155547+00', '2026-12-10 05:04:53.418202+00');
INSERT INTO public.matches VALUES ('097add81-7471-4f3e-a846-6e9db1ce172c', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 5, 'POOL', '2026-12-17', 'FN', '08:00:00', 20, NULL, '6c2cc4da-a136-4b27-b435-f7aa9a3da041', '2dd2e2fb-6bae-4200-991e-3d2f218c5f28', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('41a14391-0c2f-47d4-8074-87b64b093030', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 6, 'POOL', '2026-12-17', 'FN', '08:00:00', 20, NULL, '2f57f9ee-1ded-479a-8b0a-8257127038fb', '0216058c-2973-4cf0-81c3-885310c1ed01', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('3f57c35d-8114-4435-a0f1-13a0f887a2de', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 7, 'POOL', '2026-12-17', 'FN', '08:00:00', 20, NULL, 'b4fa214f-82ee-4af3-9984-85e9a3366334', 'f466cedc-dc77-45e8-bd89-3b9ea253b1c9', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('a168974e-dc69-420c-8a63-13f674aa5894', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 8, 'POOL', '2026-12-17', 'FN', '08:00:00', 20, NULL, '61281c63-91ab-456f-9946-0955ee2d7234', '88dba604-53cd-4343-a9f1-c9248dab85d9', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('9c4465ec-c915-4312-bd26-e65b07902d8c', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 9, 'POOL', '2026-12-17', 'FN', '08:00:00', 20, NULL, '4d54b7e4-a50a-4ff7-8811-30b8604b9cad', 'ce929489-a916-49e0-aa49-fbfe63c05613', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('949a6a4b-219d-4679-84d6-073151752608', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 10, 'POOL', '2026-12-17', 'FN', '08:00:00', 20, NULL, '01a087ba-5f03-41ea-bd22-73a40e8bb7e6', '6a90c8f7-ad2f-4761-913d-c68520f8b27a', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('430fd78a-d4ac-4ee9-ac78-c8711122f599', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 11, 'POOL', '2026-12-17', 'FN', '08:00:00', 20, NULL, '2297e789-aafb-45e1-b18a-f88b4de54a92', '0e294b80-2e6b-4706-b0e3-f54fbc444573', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('84f74cda-1ca7-40be-b4ea-562e79a7585b', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 12, 'POOL', '2026-12-17', 'FN', '08:00:00', 20, NULL, '29a6d981-9b1c-4b31-9601-7419b2cdd28c', 'b2528583-c2f4-4882-96c8-8bf1ada4589f', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('943c0686-c0fa-4d24-83e1-1f3aa71498f2', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 13, 'POOL', '2026-12-17', 'FN', '08:00:00', 20, NULL, '71c5d7f2-3b12-4e18-8c09-2fddede328c3', '1cbd2a17-c472-4b8e-b562-7fc4cf9a28f7', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('4a0894c4-a63a-4b82-bd21-5d22d9e76806', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 14, 'POOL', '2026-12-17', 'AN', '13:00:00', 20, NULL, '12355784-bf8f-40b9-b615-2b25fbf6e882', 'ea299871-1da5-4c96-8221-c33e765cecf3', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('0d6d40fe-45b9-4087-aab1-260e8f281585', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 15, 'POOL', '2026-12-17', 'AN', '13:00:00', 20, NULL, '7dde245b-f35e-45c9-8ce8-501376e8f070', '4a562150-5f8c-457e-be72-06fd8e43f2e5', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('53c6b9a6-6bc2-4d64-b3be-6c396fc7d344', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 16, 'POOL', '2026-12-17', 'AN', '13:00:00', 20, NULL, 'a34ee55b-7ae2-4752-beb3-95f51011cd35', '6c3672e7-03b8-40ca-ad17-3096372330e1', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('b9b15738-6b54-415c-af8a-211fafd39b96', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 17, 'POOL', '2026-12-17', 'AN', '13:00:00', 20, NULL, 'd01c3917-9513-406d-8cfc-cf50ede713fd', '03be32b3-5e3a-4a9c-a87f-b20c215329b8', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('764c957f-9a54-45b0-82bf-e6b6768fe906', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 18, 'POOL', '2026-12-17', 'AN', '13:00:00', 20, NULL, '1393f822-a235-4c8b-939a-f7981b5f4e14', '9e9cb1dd-fcc7-4d17-bee8-ff2f484a2c78', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('17010636-8996-4316-92e3-381a26aedb2a', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 19, 'POOL', '2026-12-17', 'AN', '13:00:00', 20, NULL, '7af8cf13-85fb-4cf5-ad03-f7e5e3bb2c5f', '38165cc8-b5b6-4d19-92b6-1cacd0699585', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('643ed02a-b961-4e3a-b867-1c3725855b3f', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 20, 'POOL', '2026-12-17', 'AN', '13:00:00', 20, NULL, 'e45073b3-d3b8-4de1-b1cd-1989f3a88420', '7b967001-272d-4059-92c4-679e8ecf3477', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('06edf09d-2b70-4a88-b6e7-047d56a674af', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 21, 'POOL', '2026-12-17', 'AN', '13:00:00', 20, NULL, 'fbf23348-4fe5-4598-a57c-6d5b87d20a7e', '36cc7fdc-3ecf-4b0c-9a43-c0bc408e08d7', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('480f133b-fb4a-4d73-8114-4d1bfce606d0', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 22, 'POOL', '2026-12-17', 'AN', '13:00:00', 20, NULL, '22d46278-f7d1-4c4a-85d9-70f2f1691623', '2932f955-6bea-4718-9a18-935edf574641', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('bf81ca91-5526-4c0d-a809-f1e7e78fbcb1', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 23, 'POOL', '2026-12-17', 'AN', '13:00:00', 20, NULL, 'e136aa17-05d1-495e-bac0-ad945cd73f7f', '9d37d7af-4c73-42d1-b81f-64e87ff46a82', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('ddc59704-d532-4617-acc0-a577a7a9e767', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 24, 'POOL', '2026-12-17', 'AN', '13:00:00', 20, NULL, '0940c404-f734-4bea-97e6-ef94bede8ec2', '05dbf5cc-8e50-4937-9685-d52a8d1e667d', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('091ba3b2-6632-4ac1-99fe-b7887598b158', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 25, 'POOL', '2026-12-17', 'AN', '13:00:00', 20, NULL, 'e353e08c-1271-4e13-852d-e89fa85fdef3', '710850de-af6e-46dd-b924-0e7a0c8ea47b', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('3e276889-50e1-4f48-9d51-4aaa98ef2c97', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 26, 'POOL', '2026-12-17', 'AN', '13:00:00', 20, NULL, '449d6f4b-d5d2-43b5-a64b-c0f36dd337db', '0f5de909-9891-49cc-95bd-56fca5fe335c', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('c1bdc30c-27c1-4462-b601-d2fc504301f6', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 31, 'POOL', '2026-12-18', 'FN', '08:00:00', 20, NULL, 'a8e7436d-9bbc-45a3-8bf3-52ead6b0ea1b', '3670ade6-2be9-4621-8721-e5d301655d61', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('3a2121fa-51a6-4322-89eb-e0e6e64e7a20', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 32, 'POOL', '2026-12-18', 'FN', '08:00:00', 20, NULL, '9dd7eb49-a412-4e9c-8c3c-2ca39b6671ec', '5280825a-0ca3-4d3b-8dfa-9c5c9db9827a', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('f8af0e83-5485-4154-9b94-5d29c00c4445', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 33, 'POOL', '2026-12-18', 'FN', '08:00:00', 20, NULL, 'ca311eff-1337-4dc0-a50e-9683ebcaa614', '3b794feb-ea65-4660-933b-2964abf7aa2c', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('3a94dc14-c9a7-4875-874a-db1078f0877e', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 34, 'POOL', '2026-12-18', 'FN', '08:00:00', 20, NULL, '5e574952-af09-482d-9eda-c8e03bc08e7e', '1353a942-c283-415b-836f-95d731782803', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('c9e85b27-3696-45f5-a2e1-9fcbce70404d', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 35, 'POOL', '2026-12-18', 'FN', '08:00:00', 20, NULL, 'f11a89bd-f366-4cec-8c23-e93cd8a227fb', '1793f1a0-674a-4730-bbec-be548dff77d6', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('bd251b6c-0055-4225-b363-44cee04e8b2d', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 37, 'POOL', '2026-12-18', 'FN', '08:00:00', 20, NULL, '30517878-90d0-402c-b3b1-2ada3b598a04', 'becdea46-27ee-49a9-b847-c7ce44028d4e', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('dc13d3a1-6fa5-4ba1-a930-7508b9cebfaa', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 38, 'POOL', '2026-12-18', 'FN', '08:00:00', 20, NULL, 'fbc97e1a-10ed-4f6f-a806-b56174827289', '731fa76f-8c91-4b7f-b16f-ecdb55ce3eea', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('6b1a7206-e25e-4fa6-9fac-4ac204ca4882', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 39, 'POOL', '2026-12-18', 'FN', '08:00:00', 20, NULL, '50119605-370d-4872-8c2f-a6d8616f998b', 'b280c6c2-c64f-44a8-8149-5ef7d88d85cb', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('405b7f4f-ede7-4e20-9c43-3f6f2cff0b38', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 40, 'POOL', '2026-12-18', 'AN', '13:00:00', 20, NULL, '88c4b08b-2d6a-4384-85f0-944f4abdcb21', '7361c218-143f-4e06-bcf7-aa498b57a1c8', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('54f4d2f6-28f7-4f21-845a-196fa81f9d56', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 41, 'POOL', '2026-12-18', 'AN', '13:00:00', 20, NULL, '36938ad2-3eef-41ea-aa8e-d3099494b559', 'adc4a4c7-6636-4115-8f77-69f23b62bf78', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('6cd7d0ec-be60-43cb-90c6-935a5f1b6ddb', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 42, 'POOL', '2026-12-18', 'AN', '13:00:00', 20, NULL, 'f6bb5945-9797-41a9-a75e-bf5fe69a1573', 'f8ec6acf-c802-4748-9161-74a9b75acb16', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('47d1c407-dc1b-4664-9c7c-5309c7a51301', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 43, 'POOL', '2026-12-18', 'AN', '13:00:00', 20, NULL, '70a23247-e229-4fba-8333-5ee92806ead7', '1629ea5c-2188-47f0-98dc-c9b304ed1595', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('d26b375d-2ee3-4b6e-a0e7-35954671d2a1', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 45, 'POOL', '2026-12-18', 'AN', '13:00:00', 20, NULL, '286538a0-f4e5-4b11-9740-548eca2ab533', '7768c144-1ab6-4f79-929a-279c4bc629b5', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('ebea811a-9716-4dbf-8b2d-a17f3a443547', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 46, 'POOL', '2026-12-18', 'AN', '13:00:00', 20, NULL, 'f12c4c8d-fb08-4f40-8c11-d10c4eb98694', '441c5441-5635-413e-bd00-1ef36c6e9408', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('89f493a1-748d-4663-b620-64baa4b25683', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 47, 'POOL', '2026-12-18', 'AN', '13:00:00', 20, NULL, '1ad52e1d-845f-4808-bf3e-74cfb27acb2d', '1031e3dc-7fbd-4ef4-80de-9bc84f8992a5', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('7e141e38-ab2f-4d1f-a45f-a2523b5e2540', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 49, 'POOL', '2026-12-18', 'AN', '13:00:00', 20, NULL, '3b5ceb2d-68d7-4aa4-a4ca-a0fedf4c2d91', 'b2d09bd0-8b14-43f1-9436-ae56f71c2e37', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('0a214482-41a7-40d9-a199-73cb71443d2a', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 50, 'POOL', '2026-12-18', 'AN', '13:00:00', 20, NULL, '9f529dd0-6b38-42d8-bc88-e7142c124113', 'dc5d48ee-6506-46ff-b123-37ae2b534748', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('ed091ae4-9b6a-4be3-ba6a-3224ef101fc9', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 51, 'POOL', '2026-12-18', 'AN', '13:00:00', 20, NULL, '02f0fab4-2918-43a7-8b1c-b24e13d7b498', '1971e887-861d-4617-8741-84f82fc067f6', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('f1745329-2e25-47e3-8d6d-724a2cd242ea', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 2, 'POOL', '2026-12-17', 'FN', '08:00:00', 20, NULL, '2a696b9f-4080-40b2-96da-d5d2c6c022b7', 'ad598924-09af-4d68-af08-14a6755250cb', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 23, '2026-12-09 08:19:49.155547+00', '2026-12-10 04:14:17.993573+00');
INSERT INTO public.matches VALUES ('deec1048-5a73-446f-9469-df3fadfe0b79', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 3, 'POOL', '2026-12-17', 'FN', '08:00:00', 20, NULL, '89fef9f0-f956-442b-a890-f129d06fb2a8', 'dd12bcdf-9b30-448f-bb3c-4ff4cac8e94d', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 25, '2026-12-09 08:19:49.155547+00', '2026-12-10 04:14:18.477645+00');
INSERT INTO public.matches VALUES ('9aaf79fb-9fb5-40b2-af95-f09b9374f483', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 53, 'POOL', '2026-12-19', 'FN', '08:00:00', 20, NULL, '540a6180-8300-4b68-979a-ab348e38ad94', 'dfae9377-81a5-4a3d-bd95-748fb2d1507b', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('ef10f9ce-5965-4fee-a8aa-584a1f259bfb', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 54, 'POOL', '2026-12-19', 'FN', '08:00:00', 20, NULL, 'b53dda8d-0646-453a-9083-5115ff7321fb', '37951bd3-4cb1-48c0-8970-e7b51333e3b5', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('10dde120-369d-4306-ae46-757a707c1695', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 55, 'POOL', '2026-12-19', 'FN', '08:00:00', 20, NULL, '50add532-5eec-4272-a323-ceba3350506f', '4104c129-c5e8-42bf-b16e-ca04b3550977', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('585890a6-3d9e-4fba-9e05-c9dac6a9414c', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 56, 'POOL', '2026-12-19', 'FN', '08:00:00', 20, NULL, 'ae4fc8e2-ad74-42b8-a440-1b5fb2d9a8bb', '4369422f-2fd0-44d9-83d8-f629b1b4fea1', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('cfd94590-0c18-4df6-8739-42c288ac593b', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 57, 'POOL', '2026-12-19', 'FN', '08:00:00', 20, NULL, '978babf5-737f-42ef-9408-d0480b9d55de', 'ae10ae6f-9b91-44c4-9239-607bc6f3a845', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('80c6db45-b68a-4854-bf1e-c638b1e048cf', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 58, 'POOL', '2026-12-19', 'FN', '08:00:00', 20, NULL, '742827a5-2708-47b2-9606-e44aa7d5c84b', '56b6ee5c-fbfb-4d0a-a28e-edc1d3d7b579', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('3f6ca898-7316-4b30-b975-623cfc68edac', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 59, 'POOL', '2026-12-19', 'FN', '08:00:00', 20, NULL, '3ecbc316-55f7-4ae7-8c51-2a26d028c70d', '8baa9fe7-5aee-4521-b556-62bed12370c2', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('f5b5caf2-61a0-40af-a385-27d2ec0e4536', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 61, 'POOL', '2026-12-19', 'FN', '08:00:00', 20, NULL, 'a4863816-2a5c-4538-924f-4a0917f03581', 'ff6e2c6e-f69b-405e-96db-f019f7f078c5', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('c1a02da2-1e2c-4f3c-82cf-c9b4724c49b6', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 62, 'POOL', '2026-12-19', 'FN', '08:00:00', 20, NULL, '5784ac1a-d0d5-4eaa-8da8-5a371f1fd391', 'd5e7a569-de07-48cc-9d25-abd7c8c92c55', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('108db899-ee8d-41b7-addf-23485b16402c', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 63, 'POOL', '2026-12-19', 'FN', '08:00:00', 20, NULL, '54292f4b-fad2-4dc0-89d4-550f48e4bb70', 'd590ef4b-fd9a-47f9-b3b8-52f73e551006', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('6bf94136-cf2f-41f9-8829-d6ccd5b01785', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 64, 'POOL', '2026-12-19', 'AN', '13:00:00', 20, NULL, '4015fe30-ee59-4bb7-abfc-41d76c840c1f', '1bae8166-e169-40d0-a641-f166f07f3fa4', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('1cc3954c-b2f9-4539-88e1-e3a99e3fed72', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 65, 'POOL', '2026-12-19', 'AN', '13:00:00', 20, NULL, '448bab27-90a3-43b1-a6d6-a86fd8e68fb3', '9a0dce1c-8f32-4f0d-825d-b592589cfe4b', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('8c4b1e05-ca5a-4693-9bf2-0e6f18028bf2', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 66, 'POOL', '2026-12-19', 'AN', '13:00:00', 20, NULL, 'a080a92d-d43d-4b89-91ca-494daf909257', '92f54fcc-f438-4cf9-a583-b96abf15baf2', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('90b76897-81a7-44ec-b84e-bf4cbc0e641a', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 67, 'POOL', '2026-12-19', 'AN', '13:00:00', 20, NULL, 'd885d163-e579-4ed4-9c28-6ba6dbbb0980', '7a0b766f-5aca-4346-ac2b-7cbd8550c794', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('abb1866f-ce40-4db0-821e-c62b7e9fb896', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 69, 'POOL', '2026-12-19', 'AN', '13:00:00', 20, NULL, '321235d3-f703-433c-9554-08fc635fc427', 'f062892a-c36f-4e9a-ae54-38cc13e3ffa6', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('b4e64f6c-e813-436c-a467-390d5c47f4e3', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 70, 'POOL', '2026-12-19', 'AN', '13:00:00', 20, NULL, 'e210547f-4899-4c99-ab9e-4111d78b91c8', '91ab0565-825f-4a4f-9098-b6092c48f1f0', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('86841105-af87-45c1-9be2-26eb580356cc', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 71, 'POOL', '2026-12-19', 'AN', '13:00:00', 20, NULL, '90efac07-9b7a-45dc-a3fc-6aae2af3539e', '20326a81-025e-48a5-a2e4-1b3f2c167add', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('6dd7d6ba-b5e5-4533-b0de-8318ff433909', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 72, 'POOL', '2026-12-19', 'AN', '13:00:00', 20, NULL, '093af2d7-3a1c-47d6-b844-c2a366309ef7', 'd47e218a-472b-41fb-8a73-5ee605f3fbaa', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('b141f7e7-d399-4c6f-8b31-86fec7b85cfd', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 73, 'POOL', '2026-12-19', 'AN', '13:00:00', 20, NULL, 'ef225656-d727-43d7-b436-17eaa5a93278', '96e7b1c5-68a4-45b7-b393-65bc77f56608', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('187f3f6c-b548-45ca-99e4-8f13e359cc51', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 74, 'POOL', '2026-12-19', 'AN', '13:00:00', 20, NULL, '935242c5-a930-417b-b3f0-dceb3c625361', '265d54c9-5bc3-448d-8bcc-cde0b990b7ff', NULL, NULL, NULL, NULL, NULL, NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('0bebe416-d214-40aa-9ce6-da9a72486750', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 116, 'POOL', '2026-12-22', 'AN', '13:00:00', 20, NULL, NULL, NULL, '59a05bdf-a261-45d4-b5ec-00d0833395cd', 'WINNER', 'bc119d75-7044-4d1a-975e-fee5c8dfa0e4', 'WINNER', 'Winner of Match 93', 'Winner of Match 94', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('11d0ef5b-11c9-4aff-8eeb-9e567caa6170', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 128, 'POOL', '2026-12-23', 'AN', '13:00:00', 20, NULL, NULL, NULL, 'e78653c5-bbfa-4b0f-9e87-a668a66bf31a', 'WINNER', 'cbdf0263-7213-42e0-9704-343a428ee2d7', 'WINNER', 'Winner of Match 117', 'Winner of Match 118', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('13bc8584-e6f4-478c-8482-54b19832d197', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 102, 'POOL', '2026-12-21', 'AN', '13:00:00', 20, NULL, NULL, NULL, '1cc3954c-b2f9-4539-88e1-e3a99e3fed72', 'WINNER', '8c4b1e05-ca5a-4693-9bf2-0e6f18028bf2', 'WINNER', 'Winner of Match 65', 'Winner of Match 66', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('162300ae-b1ea-4d05-9380-6181567ee46c', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 97, 'POOL', '2026-12-21', 'FN', '08:00:00', 20, NULL, NULL, NULL, '10dde120-369d-4306-ae46-757a707c1695', 'WINNER', '585890a6-3d9e-4fba-9e05-c9dac6a9414c', 'WINNER', 'Winner of Match 55', 'Winner of Match 56', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('1689bcdd-1aed-4ac4-b8c1-3dceeba714e4', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 135, 'QF1', '2026-12-25', 'FN', '08:00:00', 30, NULL, '9bc1449e-17d9-4a1f-8d98-76db3e27a9cd', NULL, NULL, NULL, '45d054ec-1272-47c1-ad7a-ff7a4b03df14', 'WINNER', NULL, 'Winner of Match 131', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('2287dda8-1729-4ecf-89f7-c74218ba4ef4', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 120, 'POOL', '2026-12-22', 'AN', '13:00:00', 20, NULL, NULL, NULL, 'd929f466-2c5e-4727-9f99-6ac21847bb50', 'WINNER', '13bc8584-e6f4-478c-8482-54b19832d197', 'WINNER', 'Winner of Match 101', 'Winner of Match 102', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('2436110e-079f-4118-a911-3d76ff046cf5', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 132, 'PQ', '2026-12-24', 'FN', '08:00:00', 20, NULL, NULL, NULL, '5c19146f-1aea-45ed-a572-adfaa515ff8b', 'WINNER', 'f67c2e78-a7cd-48ed-a45b-9892e6967b92', 'WINNER', 'Winner of Match 125', 'Winner of Match 126', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('24be1ec9-bcc7-4bbf-bb8a-9b76d10f7ec6', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 78, 'POOL', '2026-12-20', 'FN', '08:00:00', 20, NULL, NULL, NULL, 'b9b15738-6b54-415c-af8a-211fafd39b96', 'WINNER', '764c957f-9a54-45b0-82bf-e6b6768fe906', 'WINNER', 'Winner of Match 17', 'Winner of Match 18', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('2ce48ae9-2116-44ae-b061-b8a1bca2a88c', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 52, 'POOL', '2026-12-18', 'AN', '13:00:00', 20, NULL, 'b69f3582-22f8-4f56-9197-7a1aeffc53cb', NULL, NULL, NULL, 'a168974e-dc69-420c-8a63-13f674aa5894', 'WINNER', NULL, 'Winner of Match 8', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('2d42f174-b82b-4542-b5ed-277e2d847eac', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 130, 'POOL', '2026-12-23', 'AN', '13:00:00', 20, NULL, NULL, NULL, '62bf34a9-73e6-47da-83b4-6540f13c0030', 'WINNER', 'cf74d001-f580-410e-aa9c-33f556961b38', 'WINNER', 'Winner of Match 121', 'Winner of Match 122', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('2e29049d-69c2-457d-869d-1b993cc362ea', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 113, 'POOL', '2026-12-22', 'FN', '08:00:00', 20, NULL, NULL, NULL, 'c292be24-6b48-45b8-914a-922165cfb87a', 'WINNER', 'b9c78d06-bc66-4b06-8d28-17a5dd970b95', 'WINNER', 'Winner of Match 87', 'Winner of Match 88', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('35223864-8c8a-410e-ba81-8a46d9f04078', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 115, 'POOL', '2026-12-22', 'AN', '13:00:00', 20, NULL, NULL, NULL, '94f23b22-8b31-4692-b5a1-daeeaabecae7', 'WINNER', '383e7713-f28a-4f68-924f-c6fcbbd911be', 'WINNER', 'Winner of Match 91', 'Winner of Match 92', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('383e7713-f28a-4f68-924f-c6fcbbd911be', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 92, 'POOL', '2026-12-21', 'FN', '08:00:00', 20, NULL, NULL, NULL, 'd26b375d-2ee3-4b6e-a0e7-35954671d2a1', 'WINNER', 'ebea811a-9716-4dbf-8b2d-a17f3a443547', 'WINNER', 'Winner of Match 45', 'Winner of Match 46', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('324e3c9a-c91f-4376-8f15-44101a9b054c', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 1, 'POOL', '2026-12-17', 'FN', '08:00:00', 20, NULL, '7e908d8d-cb1c-4f0f-be10-c0ff4454b324', '4b995bd3-8bf7-4962-843e-25f220bef7b4', NULL, NULL, NULL, NULL, NULL, NULL, 'COMPLETED', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '4b995bd3-8bf7-4962-843e-25f220bef7b4', 'NORMAL', NULL, NULL, 34, '2026-12-09 08:19:49.155547+00', '2026-12-10 09:05:00.264367+00');
INSERT INTO public.matches VALUES ('af1963e3-71bd-4017-9f73-215060cca68c', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 68, 'POOL', '2026-12-19', 'AN', '13:00:00', 20, NULL, '90c77312-5eff-4929-8091-e1bd9c53fa97', NULL, NULL, NULL, '949a6a4b-219d-4679-84d6-073151752608', 'WINNER', NULL, 'Winner of Match 10', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('3bde1495-373e-487d-a97a-2b4b490172ee', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 107, 'POOL', '2026-12-22', 'FN', '08:00:00', 20, NULL, NULL, NULL, 'c89ac3e8-5755-4b20-8cb6-d3208e12b12a', 'WINNER', 'a01825fc-9df1-498c-880c-787f7a778df3', 'WINNER', 'Winner of Match 75', 'Winner of Match 76', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('b17c5901-daff-49a1-badf-27b2b1211557', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 48, 'POOL', '2026-12-18', 'AN', '13:00:00', 20, NULL, '8b677549-cff7-410c-8fa8-58c3e2cb4416', NULL, NULL, NULL, '3f57c35d-8114-4435-a0f1-13a0f887a2de', 'WINNER', NULL, 'Winner of Match 7', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('3f2863e6-e55a-4540-989c-27654ce61765', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 110, 'POOL', '2026-12-22', 'FN', '08:00:00', 20, NULL, NULL, NULL, '87830f8a-7fc1-4f0e-8d85-e607b5ef63c7', 'WINNER', 'f67083f6-61ec-4e71-b655-a18e25efe347', 'WINNER', 'Winner of Match 81', 'Winner of Match 82', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('45d054ec-1272-47c1-ad7a-ff7a4b03df14', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 131, 'PQ', '2026-12-24', 'FN', '08:00:00', 20, NULL, NULL, NULL, 'bb1b6dbd-f5b8-4e1f-8773-55c22e3fb615', 'WINNER', '645506c3-2e98-49a4-bad2-66de0660ace6', 'WINNER', 'Winner of Match 123', 'Winner of Match 124', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('497e9403-a8db-42b3-973c-0af548013532', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 89, 'POOL', '2026-12-20', 'AN', '13:00:00', 20, NULL, NULL, NULL, '6b1a7206-e25e-4fa6-9fac-4ac204ca4882', 'WINNER', '405b7f4f-ede7-4e20-9c43-3f6f2cff0b38', 'WINNER', 'Winner of Match 39', 'Winner of Match 40', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('4b372932-ad2a-497e-9df8-aabdc311390e', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 28, 'POOL', '2026-12-18', 'FN', '08:00:00', 20, NULL, '13b55f78-fcee-4928-b918-3a7f0e2dffc5', NULL, NULL, NULL, 'a6fbce8d-22f0-49e2-99a9-6d2bf96ced5d', 'WINNER', NULL, 'Winner of Match 4', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('50c8f1e4-2052-4582-bb57-b92f776e3713', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 119, 'POOL', '2026-12-22', 'AN', '13:00:00', 20, NULL, NULL, NULL, 'b05d2a0f-4c1f-45f3-878d-d69775d50a50', 'WINNER', '8890ae3a-416e-4d4f-9037-36fb681b7b4e', 'WINNER', 'Winner of Match 99', 'Winner of Match 100', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('5842ee30-51a8-47bf-b354-c62a15440e88', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 109, 'POOL', '2026-12-22', 'FN', '08:00:00', 20, NULL, NULL, NULL, '5ef9f3f7-780d-412e-8580-fe8e87e52083', 'WINNER', '9cfea6fb-686c-4b1e-939d-0b072148e940', 'WINNER', 'Winner of Match 79', 'Winner of Match 80', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('59a05bdf-a261-45d4-b5ec-00d0833395cd', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 93, 'POOL', '2026-12-21', 'FN', '08:00:00', 20, NULL, NULL, NULL, '89f493a1-748d-4663-b620-64baa4b25683', 'WINNER', 'b17c5901-daff-49a1-badf-27b2b1211557', 'WINNER', 'Winner of Match 47', 'Winner of Match 48', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('5a7318d4-04fa-45a3-bafc-9158c3a6440a', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 133, 'PQ', '2026-12-24', 'AN', '13:00:00', 20, NULL, NULL, NULL, 'b013e092-40ed-4daa-9acf-747822c148e1', 'WINNER', '11d0ef5b-11c9-4aff-8eeb-9e567caa6170', 'WINNER', 'Winner of Match 127', 'Winner of Match 128', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('5c19146f-1aea-45ed-a572-adfaa515ff8b', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 125, 'POOL', '2026-12-23', 'FN', '08:00:00', 20, NULL, NULL, NULL, 'cbee5406-dabf-4a3e-9378-09fdf13fdd59', 'WINNER', 'e1c41a28-858a-45f1-afb2-d8c781df1071', 'WINNER', 'Winner of Match 111', 'Winner of Match 112', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('5ef9f3f7-780d-412e-8580-fe8e87e52083', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 79, 'POOL', '2026-12-20', 'FN', '08:00:00', 20, NULL, NULL, NULL, '17010636-8996-4316-92e3-381a26aedb2a', 'WINNER', 'b64e6772-110e-41a9-a46c-ec579052c316', 'WINNER', 'Winner of Match 19', 'Winner of Match 30', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('62bf34a9-73e6-47da-83b4-6540f13c0030', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 121, 'POOL', '2026-12-22', 'AN', '13:00:00', 20, NULL, NULL, NULL, 'b1a338ee-5914-4ef6-8d8e-4620b23ffb1f', 'WINNER', '9cd58246-7784-488c-bb0d-ff3a3958398e', 'WINNER', 'Winner of Match 103', 'Winner of Match 104', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('645506c3-2e98-49a4-bad2-66de0660ace6', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 124, 'POOL', '2026-12-23', 'FN', '08:00:00', 20, NULL, NULL, NULL, '5842ee30-51a8-47bf-b354-c62a15440e88', 'WINNER', '3f2863e6-e55a-4540-989c-27654ce61765', 'WINNER', 'Winner of Match 109', 'Winner of Match 110', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('68b866ab-c12b-4394-8f94-b787568489df', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 136, 'QF2', '2026-12-25', 'FN', '08:00:00', 30, NULL, NULL, '07d9b6de-76cf-4ca2-bc39-b8f2f2a1aea4', '2436110e-079f-4118-a911-3d76ff046cf5', 'WINNER', NULL, NULL, 'Winner of Match 132', NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('6a02fd5a-e512-4a45-96ef-c85e5d6436cf', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 95, 'POOL', '2026-12-21', 'FN', '08:00:00', 20, NULL, NULL, NULL, 'ed091ae4-9b6a-4be3-ba6a-3224ef101fc9', 'WINNER', '2ce48ae9-2116-44ae-b061-b8a1bca2a88c', 'WINNER', 'Winner of Match 51', 'Winner of Match 52', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('72c23db9-3673-407b-87d9-34a71319429b', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 83, 'POOL', '2026-12-20', 'AN', '13:00:00', 20, NULL, NULL, NULL, '84f74cda-1ca7-40be-b4ea-562e79a7585b', 'WINNER', '4b372932-ad2a-497e-9df8-aabdc311390e', 'WINNER', 'Winner of Match 12', 'Winner of Match 28', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('752611b7-41da-4ba4-bd48-ece23d36e4f8', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 29, 'POOL', '2026-12-18', 'FN', '08:00:00', 20, NULL, '2a1a8c65-acf4-4f76-9391-b21e11149945', NULL, NULL, NULL, 'f1745329-2e25-47e3-8d6d-724a2cd242ea', 'WINNER', NULL, 'Winner of Match 2', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('76b349f9-8f40-4578-8efa-0b076c501bc2', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 86, 'POOL', '2026-12-20', 'AN', '13:00:00', 20, NULL, NULL, NULL, 'f8af0e83-5485-4154-9b94-5d29c00c4445', 'WINNER', '3a94dc14-c9a7-4875-874a-db1078f0877e', 'WINNER', 'Winner of Match 33', 'Winner of Match 34', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('7d6a8c7e-442c-4608-8d8a-6c9566cee1f2', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 134, 'PQ', '2026-12-24', 'AN', '13:00:00', 20, NULL, NULL, NULL, 'b8405411-85a7-4747-89ab-6cace3cf65b2', 'WINNER', '2d42f174-b82b-4542-b5ed-277e2d847eac', 'WINNER', 'Winner of Match 129', 'Winner of Match 130', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('816f7750-c11c-4aa7-84ab-cb0bb7bc9920', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 106, 'POOL', '2026-12-21', 'AN', '13:00:00', 20, NULL, NULL, NULL, 'b141f7e7-d399-4c6f-8b31-86fec7b85cfd', 'WINNER', '187f3f6c-b548-45ca-99e4-8f13e359cc51', 'WINNER', 'Winner of Match 73', 'Winner of Match 74', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('85de910c-c581-44cb-bf76-871068ddb442', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 84, 'POOL', '2026-12-20', 'AN', '13:00:00', 20, NULL, NULL, NULL, '53c6b9a6-6bc2-4d64-b3be-6c396fc7d344', 'WINNER', '643ed02a-b961-4e3a-b867-1c3725855b3f', 'WINNER', 'Winner of Match 16', 'Winner of Match 20', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('87830f8a-7fc1-4f0e-8d85-e607b5ef63c7', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 81, 'POOL', '2026-12-20', 'FN', '08:00:00', 20, NULL, NULL, NULL, 'bf81ca91-5526-4c0d-a809-f1e7e78fbcb1', 'WINNER', 'ddc59704-d532-4617-acc0-a577a7a9e767', 'WINNER', 'Winner of Match 23', 'Winner of Match 24', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('8890ae3a-416e-4d4f-9037-36fb681b7b4e', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 100, 'POOL', '2026-12-21', 'AN', '13:00:00', 20, NULL, NULL, NULL, 'f5b5caf2-61a0-40af-a385-27d2ec0e4536', 'WINNER', 'c1a02da2-1e2c-4f3c-82cf-c9b4724c49b6', 'WINNER', 'Winner of Match 61', 'Winner of Match 62', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('91028ce7-fc13-495c-80a0-22db2ee6582c', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 108, 'POOL', '2026-12-22', 'FN', '08:00:00', 20, NULL, NULL, NULL, 'fa1e79f8-abe9-4233-b925-ef17856012cc', 'WINNER', '24be1ec9-bcc7-4bbf-bb8a-9b76d10f7ec6', 'WINNER', 'Winner of Match 77', 'Winner of Match 78', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('94f23b22-8b31-4692-b5a1-daeeaabecae7', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 91, 'POOL', '2026-12-21', 'FN', '08:00:00', 20, NULL, NULL, NULL, '47d1c407-dc1b-4664-9c7c-5309c7a51301', 'WINNER', 'f97dbe8a-d073-466a-b7c0-45581a981a5b', 'WINNER', 'Winner of Match 43', 'Winner of Match 44', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('9b89f3d0-a446-46c6-b602-3a0636ff55fd', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 96, 'POOL', '2026-12-21', 'FN', '08:00:00', 20, NULL, NULL, NULL, '9aaf79fb-9fb5-40b2-af95-f09b9374f483', 'WINNER', 'ef10f9ce-5965-4fee-a8aa-584a1f259bfb', 'WINNER', 'Winner of Match 53', 'Winner of Match 54', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('9cd58246-7784-488c-bb0d-ff3a3958398e', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 104, 'POOL', '2026-12-21', 'AN', '13:00:00', 20, NULL, NULL, NULL, 'abb1866f-ce40-4db0-821e-c62b7e9fb896', 'WINNER', 'b4e64f6c-e813-436c-a467-390d5c47f4e3', 'WINNER', 'Winner of Match 69', 'Winner of Match 70', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('9cfea6fb-686c-4b1e-939d-0b072148e940', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 80, 'POOL', '2026-12-20', 'FN', '08:00:00', 20, NULL, NULL, NULL, '06edf09d-2b70-4a88-b6e7-047d56a674af', 'WINNER', '480f133b-fb4a-4d73-8114-4d1bfce606d0', 'WINNER', 'Winner of Match 21', 'Winner of Match 22', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('a0170497-aab3-4fae-bfb1-41cb72716114', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 140, 'SF2', '2026-12-26', 'FN', '08:00:00', 50, NULL, NULL, NULL, 'fea2db0d-42e7-45f3-abe0-5f6c55c59183', 'WINNER', 'bad21b08-716a-4feb-a890-f61f9382d85c', 'WINNER', 'Winner of Match 137', 'Winner of Match 138', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('a01825fc-9df1-498c-880c-787f7a778df3', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 76, 'POOL', '2026-12-20', 'FN', '08:00:00', 20, NULL, NULL, NULL, '943c0686-c0fa-4d24-83e1-1f3aa71498f2', 'WINNER', '4a0894c4-a63a-4b82-bd21-5d22d9e76806', 'WINNER', 'Winner of Match 13', 'Winner of Match 14', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('a37dd19b-724b-497c-a7d4-266fc6f0268f', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 142, 'FINALS', '2026-12-27', 'FN', '08:00:00', 50, NULL, NULL, NULL, 'eb4510ac-2edd-4538-85a9-dd9227d97e7e', 'WINNER', 'a0170497-aab3-4fae-bfb1-41cb72716114', 'WINNER', 'Winner of Match 139', 'Winner of Match 140', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('a7d65d16-36ff-4992-b814-d80aeeb25e13', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 114, 'POOL', '2026-12-22', 'FN', '08:00:00', 20, NULL, NULL, NULL, '497e9403-a8db-42b3-973c-0af548013532', 'WINNER', 'ced50684-5517-4f5b-948f-5b37a027a05a', 'WINNER', 'Winner of Match 89', 'Winner of Match 90', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('b013e092-40ed-4daa-9acf-747822c148e1', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 127, 'POOL', '2026-12-23', 'AN', '13:00:00', 20, NULL, NULL, NULL, '35223864-8c8a-410e-ba81-8a46d9f04078', 'WINNER', '0bebe416-d214-40aa-9ce6-da9a72486750', 'WINNER', 'Winner of Match 115', 'Winner of Match 116', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('b05d2a0f-4c1f-45f3-878d-d69775d50a50', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 99, 'POOL', '2026-12-21', 'AN', '13:00:00', 20, NULL, NULL, NULL, '3f6ca898-7316-4b30-b975-623cfc68edac', 'WINNER', 'ffe0eb1e-4e7e-437a-b3f8-a6c4468d571f', 'WINNER', 'Winner of Match 59', 'Winner of Match 60', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('b1a338ee-5914-4ef6-8d8e-4620b23ffb1f', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 103, 'POOL', '2026-12-21', 'AN', '13:00:00', 20, NULL, NULL, NULL, '90b76897-81a7-44ec-b84e-bf4cbc0e641a', 'WINNER', 'af1963e3-71bd-4017-9f73-215060cca68c', 'WINNER', 'Winner of Match 67', 'Winner of Match 68', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('b64e6772-110e-41a9-a46c-ec579052c316', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 30, 'POOL', '2026-12-18', 'FN', '08:00:00', 20, NULL, '921a6f8e-d6ad-4a06-83a3-7cfd134459bc', NULL, NULL, NULL, 'deec1048-5a73-446f-9469-df3fadfe0b79', 'WINNER', NULL, 'Winner of Match 3', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('b8405411-85a7-4747-89ab-6cace3cf65b2', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 129, 'POOL', '2026-12-23', 'AN', '13:00:00', 20, NULL, NULL, NULL, '50c8f1e4-2052-4582-bb57-b92f776e3713', 'WINNER', '2287dda8-1729-4ecf-89f7-c74218ba4ef4', 'WINNER', 'Winner of Match 119', 'Winner of Match 120', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('b9c78d06-bc66-4b06-8d28-17a5dd970b95', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 88, 'POOL', '2026-12-20', 'AN', '13:00:00', 20, NULL, NULL, NULL, 'bd251b6c-0055-4225-b363-44cee04e8b2d', 'WINNER', 'dc13d3a1-6fa5-4ba1-a930-7508b9cebfaa', 'WINNER', 'Winner of Match 37', 'Winner of Match 38', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('bad21b08-716a-4feb-a890-f61f9382d85c', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 138, 'QF4', '2026-12-25', 'AN', '13:00:00', 30, NULL, NULL, '94843d36-3a68-4a93-815c-527407a58106', '7d6a8c7e-442c-4608-8d8a-6c9566cee1f2', 'WINNER', NULL, NULL, 'Winner of Match 134', NULL, 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('bb1b6dbd-f5b8-4e1f-8773-55c22e3fb615', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 123, 'POOL', '2026-12-23', 'FN', '08:00:00', 20, NULL, NULL, NULL, '3bde1495-373e-487d-a97a-2b4b490172ee', 'WINNER', '91028ce7-fc13-495c-80a0-22db2ee6582c', 'WINNER', 'Winner of Match 107', 'Winner of Match 108', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('bc119d75-7044-4d1a-975e-fee5c8dfa0e4', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 94, 'POOL', '2026-12-21', 'FN', '08:00:00', 20, NULL, NULL, NULL, '7e141e38-ab2f-4d1f-a45f-a2523b5e2540', 'WINNER', '0a214482-41a7-40d9-a199-73cb71443d2a', 'WINNER', 'Winner of Match 49', 'Winner of Match 50', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('c292be24-6b48-45b8-914a-922165cfb87a', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 87, 'POOL', '2026-12-20', 'AN', '13:00:00', 20, NULL, NULL, NULL, 'c9e85b27-3696-45f5-a2e1-9fcbce70404d', 'WINNER', 'cf3aafb0-777e-43d5-b3f9-a1e61ee01870', 'WINNER', 'Winner of Match 35', 'Winner of Match 36', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('c7dd2b50-0611-48c2-aac4-27ec03b8b3c5', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 141, 'LSF', '2026-12-27', 'FN', '08:00:00', 50, NULL, NULL, NULL, 'eb4510ac-2edd-4538-85a9-dd9227d97e7e', 'LOSER', 'a0170497-aab3-4fae-bfb1-41cb72716114', 'LOSER', 'Loser of Match 139', 'Loser of Match 140 (3rd Place)', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('c89ac3e8-5755-4b20-8cb6-d3208e12b12a', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 75, 'POOL', '2026-12-20', 'FN', '08:00:00', 20, NULL, NULL, NULL, '430fd78a-d4ac-4ee9-ac78-c8711122f599', 'WINNER', 'f1b57314-3c4b-49f0-a7e1-eaed1cb0387e', 'WINNER', 'Winner of Match 11', 'Winner of Match 27', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('cbdf0263-7213-42e0-9704-343a428ee2d7', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 118, 'POOL', '2026-12-22', 'AN', '13:00:00', 20, NULL, NULL, NULL, '162300ae-b1ea-4d05-9380-6181567ee46c', 'WINNER', 'f60a0df0-03fd-41df-a724-2024cd49a594', 'WINNER', 'Winner of Match 97', 'Winner of Match 98', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('cbee5406-dabf-4a3e-9378-09fdf13fdd59', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 111, 'POOL', '2026-12-22', 'FN', '08:00:00', 20, NULL, NULL, NULL, '72c23db9-3673-407b-87d9-34a71319429b', 'WINNER', '85de910c-c581-44cb-bf76-871068ddb442', 'WINNER', 'Winner of Match 83', 'Winner of Match 84', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('ced50684-5517-4f5b-948f-5b37a027a05a', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 90, 'POOL', '2026-12-20', 'AN', '13:00:00', 20, NULL, NULL, NULL, '54f4d2f6-28f7-4f21-845a-196fa81f9d56', 'WINNER', '6cd7d0ec-be60-43cb-90c6-935a5f1b6ddb', 'WINNER', 'Winner of Match 41', 'Winner of Match 42', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('cf3aafb0-777e-43d5-b3f9-a1e61ee01870', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 36, 'POOL', '2026-12-18', 'FN', '08:00:00', 20, NULL, '60aba274-ffa8-4ad0-b419-10c5cbe54381', NULL, NULL, NULL, '097add81-7471-4f3e-a846-6e9db1ce172c', 'WINNER', NULL, 'Winner of Match 5', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('cf74d001-f580-410e-aa9c-33f556961b38', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 122, 'POOL', '2026-12-22', 'AN', '13:00:00', 20, NULL, NULL, NULL, 'd4e646d5-d182-49c5-9930-1574ca6330c9', 'WINNER', '816f7750-c11c-4aa7-84ab-cb0bb7bc9920', 'WINNER', 'Winner of Match 105', 'Winner of Match 106', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('d4e646d5-d182-49c5-9930-1574ca6330c9', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 105, 'POOL', '2026-12-21', 'AN', '13:00:00', 20, NULL, NULL, NULL, '86841105-af87-45c1-9be2-26eb580356cc', 'WINNER', '6dd7d6ba-b5e5-4533-b0de-8318ff433909', 'WINNER', 'Winner of Match 71', 'Winner of Match 72', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('d929f466-2c5e-4727-9f99-6ac21847bb50', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 101, 'POOL', '2026-12-21', 'AN', '13:00:00', 20, NULL, NULL, NULL, '108db899-ee8d-41b7-addf-23485b16402c', 'WINNER', '6bf94136-cf2f-41f9-8829-d6ccd5b01785', 'WINNER', 'Winner of Match 63', 'Winner of Match 64', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('e1c41a28-858a-45f1-afb2-d8c781df1071', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 112, 'POOL', '2026-12-22', 'FN', '08:00:00', 20, NULL, NULL, NULL, 'e2cc302a-5207-45a5-a4f5-def17c25762f', 'WINNER', '76b349f9-8f40-4578-8efa-0b076c501bc2', 'WINNER', 'Winner of Match 85', 'Winner of Match 86', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('e2cc302a-5207-45a5-a4f5-def17c25762f', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 85, 'POOL', '2026-12-20', 'AN', '13:00:00', 20, NULL, NULL, NULL, 'c1bdc30c-27c1-4462-b601-d2fc504301f6', 'WINNER', '3a2121fa-51a6-4322-89eb-e0e6e64e7a20', 'WINNER', 'Winner of Match 31', 'Winner of Match 32', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('e78653c5-bbfa-4b0f-9e87-a668a66bf31a', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 117, 'POOL', '2026-12-22', 'AN', '13:00:00', 20, NULL, NULL, NULL, '6a02fd5a-e512-4a45-96ef-c85e5d6436cf', 'WINNER', '9b89f3d0-a446-46c6-b602-3a0636ff55fd', 'WINNER', 'Winner of Match 95', 'Winner of Match 96', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('eb4510ac-2edd-4538-85a9-dd9227d97e7e', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 139, 'SF1', '2026-12-26', 'FN', '08:00:00', 50, NULL, NULL, NULL, '1689bcdd-1aed-4ac4-b8c1-3dceeba714e4', 'WINNER', '68b866ab-c12b-4394-8f94-b787568489df', 'WINNER', 'Winner of Match 135', 'Winner of Match 136', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('f60a0df0-03fd-41df-a724-2024cd49a594', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 98, 'POOL', '2026-12-21', 'FN', '08:00:00', 20, NULL, NULL, NULL, 'cfd94590-0c18-4df6-8739-42c288ac593b', 'WINNER', '80c6db45-b68a-4854-bf1e-c638b1e048cf', 'WINNER', 'Winner of Match 57', 'Winner of Match 58', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('f67083f6-61ec-4e71-b655-a18e25efe347', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 82, 'POOL', '2026-12-20', 'FN', '08:00:00', 20, NULL, NULL, NULL, '091ba3b2-6632-4ac1-99fe-b7887598b158', 'WINNER', '3e276889-50e1-4f48-9d51-4aaa98ef2c97', 'WINNER', 'Winner of Match 25', 'Winner of Match 26', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('f67c2e78-a7cd-48ed-a45b-9892e6967b92', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 126, 'POOL', '2026-12-23', 'FN', '08:00:00', 20, NULL, NULL, NULL, '2e29049d-69c2-457d-869d-1b993cc362ea', 'WINNER', 'a7d65d16-36ff-4992-b814-d80aeeb25e13', 'WINNER', 'Winner of Match 113', 'Winner of Match 114', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('f97dbe8a-d073-466a-b7c0-45581a981a5b', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 44, 'POOL', '2026-12-18', 'AN', '13:00:00', 20, NULL, '86852ec0-1368-4e77-9abf-1dd46547a579', NULL, NULL, NULL, '41a14391-0c2f-47d4-8074-87b64b093030', 'WINNER', NULL, 'Winner of Match 6', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('fa1e79f8-abe9-4233-b925-ef17856012cc', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 77, 'POOL', '2026-12-20', 'FN', '08:00:00', 20, NULL, NULL, NULL, '0d6d40fe-45b9-4087-aab1-260e8f281585', 'WINNER', '752611b7-41da-4ba4-bd48-ece23d36e4f8', 'WINNER', 'Winner of Match 15', 'Winner of Match 29', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('fea2db0d-42e7-45f3-abe0-5f6c55c59183', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 137, 'QF3', '2026-12-25', 'AN', '13:00:00', 30, NULL, 'bbefcbbb-57da-431e-bb8b-8650ddd0c7bf', NULL, NULL, NULL, '5a7318d4-04fa-45a3-bafc-9158c3a6440a', 'WINNER', NULL, 'Winner of Match 133', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('ffe0eb1e-4e7e-437a-b3f8-a6c4468d571f', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 60, 'POOL', '2026-12-19', 'FN', '08:00:00', 20, NULL, 'a892e58a-8955-4412-8451-aac48e5cccb7', NULL, NULL, NULL, '9c4465ec-c915-4312-bd26-e65b07902d8c', 'WINNER', NULL, 'Winner of Match 9', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.matches VALUES ('f1b57314-3c4b-49f0-a7e1-eaed1cb0387e', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 27, 'POOL', '2026-12-18', 'FN', '08:00:00', 20, NULL, '7c8ef39c-3411-42a7-9f86-bd974cb73627', '4b995bd3-8bf7-4962-843e-25f220bef7b4', NULL, NULL, '324e3c9a-c91f-4376-8f15-44101a9b054c', 'WINNER', NULL, 'Winner of Match 1', 'UPCOMING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 22, '2026-12-09 08:19:49.155547+00', '2026-12-10 09:05:00.264367+00');


--
-- Data for Name: quick_links; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: refresh_tokens; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.refresh_tokens VALUES ('bbdd234f-acab-42fa-9e3a-b7417c9d1a5e', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '70f1e393-0c4b-4639-9f5a-55b9fa3d7af7', 'f91d58999245d1e6b954bc6562aed9c8ca13adbceddff07471570b991b797120', '2026-12-16 08:51:04.214373+00', '2026-12-09 08:51:04.283924+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 08:51:04.026731+00');
INSERT INTO public.refresh_tokens VALUES ('6a039dff-5feb-4d25-b727-674e1ed64451', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '70f1e393-0c4b-4639-9f5a-55b9fa3d7af7', '40067d2abf4e69f1a03550771aa0335eb9eedcf95609b26b3a714ffc5b193a67', '2026-12-16 08:51:04.283924+00', '2026-12-09 08:51:04.328005+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 08:51:04.275911+00');
INSERT INTO public.refresh_tokens VALUES ('453f9723-ddcc-4276-873c-dab03da31738', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'dd2ef80a-2936-47ca-b73b-7ec0fc85dd4a', '26de7e532cc8ddb8a4a6bd2fc7b13c7f473ee17ad5d2249165dbee9a7a572166', '2026-12-16 08:51:04.530675+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 08:51:04.36494+00');
INSERT INTO public.refresh_tokens VALUES ('61cac658-c03b-4941-b009-875b9d8fac4f', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '2bcef25e-3304-4eac-ad5b-65360bfa8c00', '614d8c2eba7e59cf377894bcd079306c1b49a168997988711e0cb55a2989c911', '2026-12-16 08:51:04.736589+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 08:51:04.561196+00');
INSERT INTO public.refresh_tokens VALUES ('8210af3b-9001-4810-b9e9-84e722ee0b3a', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', '8625decd-0ff0-4f6d-bf3f-ee924b84c866', 'c1f82e4f8c3d5118d9ab327a470f2bf098a337ba834204953c80e8c26325bebf', '2026-12-16 08:51:15.460221+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 08:51:15.351566+00');
INSERT INTO public.refresh_tokens VALUES ('87ff4952-0630-4bca-986a-1c822365c9fb', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '7f74bfbb-bb70-4449-8fb4-287724065a60', '853a04d4af8eea982cd25cd072c29ddddd4a5a7b475490ad04c1bf5f2f6d895e', '2026-12-16 08:51:15.59089+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 08:51:15.49254+00');
INSERT INTO public.refresh_tokens VALUES ('5a3788b0-cbba-4220-999c-34859c80bf10', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'fcdadf3c-708b-4aaa-a967-2d1329ac491b', 'd6f97c68383c36a32097178ea2606185f0e89f8bb8a2a25ebe8386abb946eeeb', '2026-12-16 08:51:24.901197+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 08:51:24.795926+00');
INSERT INTO public.refresh_tokens VALUES ('10ab93f5-a4c4-490a-8206-35ae4f053090', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'd89301c0-377e-4db9-a054-e3ad70a43b8d', '5200094581380d6082709588f9c1e93e174eda429082fc2c0c3a3d99838cea35', '2026-12-16 08:51:25.25516+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 08:51:25.009587+00');
INSERT INTO public.refresh_tokens VALUES ('74d88c69-9227-42d6-b22a-5f68d81bf4e7', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'ce1a9e86-d9ec-4a4a-a5c1-c203b2a8b417', '3aa945712abf28c8386acc72ffee4daba0884a95f444f06dbd575d540fedfc5a', '2026-12-16 08:56:22.618639+00', '2026-12-09 08:56:22.71435+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 08:56:22.37971+00');
INSERT INTO public.refresh_tokens VALUES ('a0f8f768-41ac-49b0-82f5-7054822beb72', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'ce1a9e86-d9ec-4a4a-a5c1-c203b2a8b417', '75e9eaf793edd86a2fba24087bb2eadeb70143fdf277c71b816e00683d882068', '2026-12-16 08:56:22.71435+00', '2026-12-09 08:56:22.795544+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 08:56:22.6995+00');
INSERT INTO public.refresh_tokens VALUES ('f2c220a1-f224-4ba6-a269-fd85267cf77e', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'a380e21b-04b8-4253-ac85-709608878df9', 'a884e45cc5be4a65579c61030999bba59046fc40a5b02e5f4bcd5de1b670d630', '2026-12-16 08:56:23.038054+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 08:56:22.847184+00');
INSERT INTO public.refresh_tokens VALUES ('75cb2287-62ca-4f8f-84fe-d943a91e3896', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'c826ae7a-ec06-4fed-a7f6-51facc3b5f89', 'e99c32e0f955035e366ae5bc5b063b1d7fbe02465b278b25eff2cf08e8bacfac', '2026-12-16 08:56:23.16129+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 08:56:23.059547+00');
INSERT INTO public.refresh_tokens VALUES ('8dd1f797-c646-4b29-8923-c21edde240c9', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', '9c8b7384-2629-4113-bb27-8c757640edea', 'feff47fdad898765f1118a69991e9ee152c39b9c458fdfc5b3ff8a8496e974d0', '2026-12-16 08:56:37.525321+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 08:56:37.38466+00');
INSERT INTO public.refresh_tokens VALUES ('08e759f8-9f85-4398-af86-45a35d8c38d0', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '375d1a2c-ec79-4d25-aa5d-0180af536e60', '41e901dddf7f331529e9cf6221b48a9d31737ff198489fe2d064294f67f6d508', '2026-12-16 08:56:37.690714+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 08:56:37.56373+00');
INSERT INTO public.refresh_tokens VALUES ('c85487b2-e4b1-4217-a54f-25fa543c77f0', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'ca004ccb-a3aa-4e0e-a0e0-ce9d439f1274', '2db619d74f53092f545f45ee8eccf1654763453d4aef94613f5391b9ba088f3b', '2026-12-16 08:57:54.266231+00', '2026-12-09 08:57:54.3181+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 08:57:54.0815+00');
INSERT INTO public.refresh_tokens VALUES ('a05edd0f-d253-4bdc-bf65-c0db59e0a379', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'ca004ccb-a3aa-4e0e-a0e0-ce9d439f1274', '9c93a74e896be41d89bcfa4c2d0fc1dc8caeb30bf439adc3ecd60a18ac163a68', '2026-12-16 08:57:54.3181+00', '2026-12-09 08:57:54.359246+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 08:57:54.311503+00');
INSERT INTO public.refresh_tokens VALUES ('7a3e5acb-6f50-4270-8b2a-5411ec0a9ed7', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'a14013b4-3de7-4923-b0b5-8f210bcbbb2f', '303f2319d4de4afff0547e91ca2bd7b0d250c37349399ff1d6de39380f1411da', '2026-12-16 08:57:54.57741+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 08:57:54.394906+00');
INSERT INTO public.refresh_tokens VALUES ('0dc4a506-fb4d-49e3-9799-3948257bf956', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '95922ce9-15f0-4446-b0c1-4290e0cd2296', '7d9959f61aad509c2a8a23efb70dd57189acd3e356e533844b70f4ad50948ddd', '2026-12-16 08:57:54.747637+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 08:57:54.603826+00');
INSERT INTO public.refresh_tokens VALUES ('f8510ab7-1ffc-491e-b887-71ccccd1cd19', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '859afc28-c8da-4ef5-93ff-a8fd790c585e', '195232da12af1a43322cc989367cfe9afa7b862bd69510c47a8cab232ea2ad98', '2026-12-16 08:58:56.992638+00', '2026-12-09 08:58:57.03444+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 08:58:56.860553+00');
INSERT INTO public.refresh_tokens VALUES ('c9b25a00-c6f8-4372-b834-51bfabfb3ed9', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '859afc28-c8da-4ef5-93ff-a8fd790c585e', '9d8b044340323cb4ed44893a4643a5046ec32b257dcaa900c9ad19958fb9d10e', '2026-12-16 08:58:57.03444+00', '2026-12-09 08:58:57.085001+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 08:58:57.027012+00');
INSERT INTO public.refresh_tokens VALUES ('c251c5ae-eb42-4b6e-8551-1a57a7a07fc7', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'aae2d779-2da7-43b9-8546-0b3be6629bed', 'b23d4df7be3bb09b4effb1ef370b634daf022d9bec35b0189f24f23673c35de5', '2026-12-16 08:58:57.382493+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 08:58:57.132765+00');
INSERT INTO public.refresh_tokens VALUES ('6c4771f5-2704-4c0a-a6d0-8202901a1354', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '6abc4802-2ad4-45da-bdad-59ab2471cf69', 'bfaa019425f3da5a8e92367e512f725fb72f3ae13b55d7a78cab40700bac6fd1', '2026-12-16 08:58:57.582195+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 08:58:57.400578+00');
INSERT INTO public.refresh_tokens VALUES ('263eb7cb-6f5d-4b6b-a75c-95aadb996d23', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '938dd288-83b6-4581-9f73-ea799bb879a5', '2bcbce2e0f9860831b05ed899b7f536dd829aa6346a205e9cf610bd9ac5e14e1', '2026-12-16 09:04:42.383874+00', '2026-12-09 09:04:42.424092+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 09:04:42.237729+00');
INSERT INTO public.refresh_tokens VALUES ('5d45582e-6b8d-431a-8bdd-fc7244335219', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '938dd288-83b6-4581-9f73-ea799bb879a5', '56f97210c0d25dee4e28b465a1806c67c776997f08c0ee3300d9d946d5ff3fb9', '2026-12-16 09:04:42.424092+00', '2026-12-09 09:04:42.459457+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 09:04:42.416696+00');
INSERT INTO public.refresh_tokens VALUES ('7313edf9-46dd-4e91-81a3-c441a78956da', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'c65faa06-5b71-4962-849d-b65059638327', 'd27b3c4fc094ccd1e736d4088831a35dee70dd4862e7a957e296bec71adbb0f2', '2026-12-16 09:04:42.620648+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 09:04:42.479633+00');
INSERT INTO public.refresh_tokens VALUES ('0246c158-74c3-454d-807f-59d78b402099', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'ed714e90-e06b-48ec-987b-35adbce52f5b', '0819d7d73eae2221537db5ab760269457e1480cd5cfe46e9e64ad3b8e8d71d1e', '2026-12-16 09:04:42.760776+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 09:04:42.637832+00');
INSERT INTO public.refresh_tokens VALUES ('cd8bdb5b-590d-42cb-9048-6bb2dbed2acd', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', '322a981a-f452-45a5-af07-0811d35130bc', '455e5e083f032764d1a9afa8f7593f02c5cd93b6d63ccc4a2c71c7bd4ae3c0ab', '2026-12-16 09:11:04.190105+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 09:11:03.861515+00');
INSERT INTO public.refresh_tokens VALUES ('8eab3519-da56-431e-9e32-db1e79f93401', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '28b67b3a-cc67-4f3b-88fa-02d912b56082', '48812cc07f547806f38987a8b3d07a5294c366d841c57b6976b7b67fc8303c48', '2026-12-16 09:11:04.392686+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 09:11:04.248598+00');
INSERT INTO public.refresh_tokens VALUES ('cfaa2839-b8b7-4e41-9e22-c1a51ba99037', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '4cf81ea8-7c9a-41a1-970f-4cee0f89db42', '3b861a0805f9ec59550d22fcd903963a4e45591825553551964ab6e33d7919b2', '2026-12-16 09:11:05.614785+00', '2026-12-09 09:11:05.643983+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 09:11:05.456457+00');
INSERT INTO public.refresh_tokens VALUES ('7898f5c9-32e1-49c4-86ef-27bc5857fffd', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '4cf81ea8-7c9a-41a1-970f-4cee0f89db42', '5725c47a9f3e140eeca64191e1cc0fbab93ae99e0efcda65c8e02c7317e0c065', '2026-12-16 09:11:05.643983+00', '2026-12-09 09:11:05.669218+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 09:11:05.626082+00');
INSERT INTO public.refresh_tokens VALUES ('c0b1e328-b303-4360-a793-eafe3e7afee6', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'dceb3583-b323-471a-a374-cc66d68c34a1', 'e60f74b9436aa9b1b0beccd16c9aeb6bb04dc93f3ada734de5d56e86bab8d15c', '2026-12-16 09:12:23.353221+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 09:12:23.178928+00');
INSERT INTO public.refresh_tokens VALUES ('e6eea041-e26d-48de-aaa1-fa5009a5c386', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'bd885a46-b8d7-4ba1-bb3c-647db612341a', '8d156aa48ebd654d6b0022aabd5b8d2228dd9f30ee37a3598dc25777617f9cfb', '2026-12-16 09:12:23.508685+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 09:12:23.375491+00');
INSERT INTO public.refresh_tokens VALUES ('193eaef8-401b-4ad9-b16a-c4c642d127fe', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '0fec5503-d28c-493d-9883-8cba4f4f2684', 'b9670f6c147ce9c55fb3a99dd7a92c39cbec2c47aa10b850b175d4bd6febecbf', '2026-12-16 09:12:24.685796+00', '2026-12-09 09:12:24.717895+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 09:12:24.554169+00');
INSERT INTO public.refresh_tokens VALUES ('1645b8dc-9654-40ec-a459-3f3d1e751f8a', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '0fec5503-d28c-493d-9883-8cba4f4f2684', 'b975a4c71b8ce56042e7e0f6de196eab5c348ca13f586af9cd60f8a8bcf37469', '2026-12-16 09:12:24.717895+00', '2026-12-09 09:12:24.745108+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 09:12:24.693409+00');
INSERT INTO public.refresh_tokens VALUES ('56ef3529-b11d-4e4b-a300-127142107bd6', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'ca1c770d-0320-49dd-9197-c202a99f3dfa', '92b0d0b38d92387c773c746c0f03989a54c70cb00c8de809844e6da69ea6400a', '2026-12-16 09:20:58.943729+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 09:20:58.776375+00');
INSERT INTO public.refresh_tokens VALUES ('4854eff9-5039-484e-96f4-4e94191a583f', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '4e40a984-2a33-48bb-b442-6dc3680fc696', 'bc4b2c69aa33b71eccc2cf2d13900259a660d29161e1ef3444289704d4efccbd', '2026-12-16 09:20:59.149896+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 09:20:58.972166+00');
INSERT INTO public.refresh_tokens VALUES ('cefbfe66-08f8-41d8-ae07-9511ffb46336', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'eb5508d2-805f-4b11-a33d-0d8f947f4c35', 'd6f1c7292fcb2a734131ea160247a05db33c7ab1eeb57a0fbcda8b7ae5cbb61b', '2026-12-16 09:20:59.998968+00', '2026-12-09 09:21:00.035717+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 09:20:59.832352+00');
INSERT INTO public.refresh_tokens VALUES ('33c144cc-4d97-4beb-a575-8e00c8943697', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'eb5508d2-805f-4b11-a33d-0d8f947f4c35', '801810ca6559d8ec0e22848b108986dd6f714ac472a164dabe4c865273fc9e66', '2026-12-16 09:21:00.035717+00', '2026-12-09 09:21:00.063154+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 09:21:00.007867+00');
INSERT INTO public.refresh_tokens VALUES ('b59a0723-9a07-4be0-948c-cb542317261a', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', '8f227f4b-1b33-4fb0-ae98-730175aa3001', '8ed2b459cc606102be1440e0f5cd08db5dafef23aecda69ea288266401e7bb03', '2026-12-16 09:46:02.6441+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 09:46:02.51067+00');
INSERT INTO public.refresh_tokens VALUES ('edab6962-f3b2-4fea-841e-5b433c49bb86', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '0e01da76-a448-49ef-a399-8447467aa430', '69574d5f1c9f8306d4e9e7918351609b625ec2c5cefc1fd9a3db646f543857ca', '2026-12-16 09:46:02.966543+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 09:46:02.710784+00');
INSERT INTO public.refresh_tokens VALUES ('6d1ee5bb-0610-49cb-bd70-c4b14c013764', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'a690b076-495c-4f3f-a475-67165815c63a', 'dec2418803fba5594b148ff0a838731f2d01ec2cb06a49864c76bfbc4682cc83', '2026-12-16 09:46:04.372223+00', '2026-12-09 09:46:04.443403+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 09:46:04.1232+00');
INSERT INTO public.refresh_tokens VALUES ('9f1a65f5-03b5-4202-96d1-d0ede562a224', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'a690b076-495c-4f3f-a475-67165815c63a', '26565984ef3e5cfb11b2606414e34edf2b3f38511162a4f571ddd0b34d67a0a1', '2026-12-16 09:46:04.443403+00', '2026-12-09 09:46:04.511127+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 09:46:04.428438+00');
INSERT INTO public.refresh_tokens VALUES ('952588c2-8ec4-4825-8329-d33424b1f96d', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', '61ac6a67-6f58-4dc8-9f88-d39a7f99794c', '9a9e2b3efcae0b6289bd8f47fb6285a7b4644c09a7b8b3b3c92aaeeb0f7bce50', '2026-12-16 10:42:34.824136+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 10:42:34.658826+00');
INSERT INTO public.refresh_tokens VALUES ('80ca11bf-5d1f-4b6c-9a03-40f1ce8b4fa9', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '2518ce59-6cb3-4572-ab9e-b1bec6637d6c', 'd5add805e14bac517d1f8be928a93edabe3e106bfd527f38e8de7ad994b9475e', '2026-12-16 10:42:35.032495+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 10:42:34.862413+00');
INSERT INTO public.refresh_tokens VALUES ('1923e8ea-5445-4755-8fa8-e259f0553d14', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'd36b3a34-1204-4487-a787-9bb506bdd959', 'ba3b4bdbd0611236e1fe84491a0d66dc63c606523b4ee58b4f438fb76e62abcb', '2026-12-16 10:42:36.152217+00', '2026-12-09 10:42:36.189065+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 10:42:35.977275+00');
INSERT INTO public.refresh_tokens VALUES ('94aeac1e-54c9-4dc9-864c-2128614c1651', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'd36b3a34-1204-4487-a787-9bb506bdd959', 'ff81494efb52c40c4969e6b457295aae5c5139ba2082bd38127933e53550347f', '2026-12-16 10:42:36.189065+00', '2026-12-09 10:42:36.222357+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 10:42:36.183228+00');
INSERT INTO public.refresh_tokens VALUES ('291768a6-224c-45ed-81f7-68858eef27a3', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'd772f8d7-6d31-4788-a15e-573f6caba081', '471a3441448dbe430d7040a2da5bcf688a64a92e3bc4d64c4a80615225cd480e', '2026-12-16 11:27:14.801959+00', '2026-12-09 13:11:17.802394+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 11:27:14.629668+00');
INSERT INTO public.refresh_tokens VALUES ('30d39f02-9574-433c-a8d9-42a52a867862', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'd772f8d7-6d31-4788-a15e-573f6caba081', '592f67f7f709a20021a0cc24310ac79aa47d4aade75abbf9508830aee0d092a8', '2026-12-16 13:11:17.802394+00', '2026-12-09 13:11:26.07997+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 13:11:17.761467+00');
INSERT INTO public.refresh_tokens VALUES ('9f08c598-c295-4166-8222-65d07c332b24', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'd772f8d7-6d31-4788-a15e-573f6caba081', '4f33aea6c173b1dad933e91eb760e4a9b8eb9bc0d169f135ec1a3293bdc9065c', '2026-12-16 13:11:26.07997+00', '2026-12-09 13:12:38.719526+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 13:11:26.058368+00');
INSERT INTO public.refresh_tokens VALUES ('1caa3cd2-616a-44d9-b93b-c5fc82001dd1', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'd772f8d7-6d31-4788-a15e-573f6caba081', '903834cf9b253b7585400f547b7079d5c33e83858d4ad114e3cf34f17a6f45f3', '2026-12-16 13:12:38.719526+00', '2026-12-09 13:13:02.045842+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 13:12:38.690544+00');
INSERT INTO public.refresh_tokens VALUES ('3d9e1cd1-2784-4ceb-9afd-6638374fae1d', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'd772f8d7-6d31-4788-a15e-573f6caba081', '8a7750b713210b7a3b307fee2f8fa37d44b5ffa6f2937a847096a2dfd8fad7d3', '2026-12-16 13:13:02.045842+00', '2026-12-09 13:17:41.492739+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 13:13:02.00963+00');
INSERT INTO public.refresh_tokens VALUES ('d03a6f2f-8b22-435b-9abe-e573b103d366', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'd772f8d7-6d31-4788-a15e-573f6caba081', '4efce465394a02834ba0334335ccc7a8115188286af47e2d113dc25051abd1b2', '2026-12-16 13:17:41.492739+00', '2026-12-09 13:18:26.57781+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 13:17:41.452904+00');
INSERT INTO public.refresh_tokens VALUES ('d9c5fd0d-81de-4825-ac95-976bbf10e6ff', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '8716d9fa-a9f5-4e55-9bf6-da5c4a50a648', '4a9fefe78bc9381d0bfebeac98fd3b46e29cc97d339a01006359449e4fa791cc', '2026-12-16 13:44:17.560293+00', '2026-12-09 13:50:16.31982+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 13:44:17.281053+00');
INSERT INTO public.refresh_tokens VALUES ('6d2017ec-534e-4961-b001-feb63c892601', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '8716d9fa-a9f5-4e55-9bf6-da5c4a50a648', '7e430c56f27a06ac8bb37229591a8fa026a823a219a9da5acfa0e331993d8f6e', '2026-12-16 13:50:16.31982+00', '2026-12-09 13:55:36.674692+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 13:50:16.30417+00');
INSERT INTO public.refresh_tokens VALUES ('117a1131-b32b-4b37-a538-548fdfa697bf', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '8716d9fa-a9f5-4e55-9bf6-da5c4a50a648', 'be3b082b344db062096ef9f775a981b46b92b8b8f75407578cee13a1b797a3ad', '2026-12-16 13:55:36.674692+00', '2026-12-09 13:56:15.647+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 13:55:36.656367+00');
INSERT INTO public.refresh_tokens VALUES ('f47db687-aa93-466a-8a93-75fdf6c16e3b', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '8716d9fa-a9f5-4e55-9bf6-da5c4a50a648', 'c755bb819889ee1f3900ce12056f5d45560a63df30fd38fb320521e6ac60278a', '2026-12-16 13:56:15.647+00', '2026-12-09 13:57:49.882309+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 13:56:15.604463+00');
INSERT INTO public.refresh_tokens VALUES ('dd63e065-972e-4a08-a3c2-3c08c7b587e2', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', '44922d52-4c41-44b2-a4fe-10aeeeb81d5d', '3dc8fdfa580486777c338974023a585ffba468571dc43bb2b5b91ab2c376f88b', '2026-12-16 14:02:42.569714+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 14:02:42.43351+00');
INSERT INTO public.refresh_tokens VALUES ('13e2ae1b-1d3c-4d40-870b-7fced85440af', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '55b4b69b-d02d-497e-9882-c8fcf808c5ff', '90cfbfe928e0d77253cbfdc6c4b1f40799bb4e804f7472ec3477c7724dbde537', '2026-12-16 14:02:42.811957+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 14:02:42.668577+00');
INSERT INTO public.refresh_tokens VALUES ('9b7e8ff2-2a1c-4dca-97e6-4d44f7fabadd', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '8c2b6df0-b225-47b5-9f11-01a1f40cefc8', '599e74de01eca7e90b70680b1898bd0c06754797705ec22ecf3cbc9ae52c81fd', '2026-12-16 14:02:44.303537+00', '2026-12-09 14:02:44.367957+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 14:02:44.061441+00');
INSERT INTO public.refresh_tokens VALUES ('5e4b06f9-4e59-43a4-a4ee-cd73a5fd4cc6', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '8c2b6df0-b225-47b5-9f11-01a1f40cefc8', '1240e1c4e08c6a09fe387ebf02c2c8348b29a94197ecb563be9ac2688c300cb7', '2026-12-16 14:02:44.367957+00', '2026-12-09 14:02:44.431248+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 14:02:44.35603+00');
INSERT INTO public.refresh_tokens VALUES ('9b0a46ed-718b-41f6-8880-ee4543b8382a', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '8716d9fa-a9f5-4e55-9bf6-da5c4a50a648', '6ad8631ea20b5ceebd1315df8d7d23153cb455c72d4a9dbb35d26a2d7e52b5e9', '2026-12-16 13:57:49.882309+00', '2026-12-09 14:47:39.727556+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 13:57:49.86452+00');
INSERT INTO public.refresh_tokens VALUES ('6b99fdcc-fd33-4276-90fe-2901abc296ff', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '8716d9fa-a9f5-4e55-9bf6-da5c4a50a648', '2bf767e1d0c6219cb05e8b1c1042ea0b9dbe713c777b41fd14d1e5eb65b759e7', '2026-12-16 14:47:39.727556+00', '2026-12-09 14:49:11.436054+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 14:47:39.705301+00');
INSERT INTO public.refresh_tokens VALUES ('f46b9ac7-f812-439c-88f0-f90512668fcd', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '8716d9fa-a9f5-4e55-9bf6-da5c4a50a648', '0c3d3f3553bea45384327ffb35ed14231c4f99f30601a02131566e1431745594', '2026-12-16 14:49:11.436054+00', '2026-12-09 15:47:19.661648+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 14:49:11.417017+00');
INSERT INTO public.refresh_tokens VALUES ('de8d676d-535d-4024-bde3-33737995db95', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '8716d9fa-a9f5-4e55-9bf6-da5c4a50a648', 'ca4d7f05649e335ed1927eafd1526e68d560a46891e36af83badb4f41b6c6d32', '2026-12-16 15:47:19.661648+00', '2026-12-09 15:55:24.377435+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 15:47:19.645272+00');
INSERT INTO public.refresh_tokens VALUES ('47ff769f-8bb6-4af6-909c-6fdb34af380c', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '8716d9fa-a9f5-4e55-9bf6-da5c4a50a648', '5989a13185c0d283d0df184c0fe7fde065c3f27c2f39276ea2ccda952d485af3', '2026-12-16 15:55:24.377435+00', '2026-12-09 16:01:38.733137+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 15:55:24.366115+00');
INSERT INTO public.refresh_tokens VALUES ('16314eeb-1315-443e-855b-a98f28720a17', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '8716d9fa-a9f5-4e55-9bf6-da5c4a50a648', 'd2bb0737b70a2b4c5dec5f3025a991ac236de1028a71d2cacf72a1ea79813414', '2026-12-16 16:01:38.733137+00', '2026-12-09 16:04:29.710162+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 16:01:38.719189+00');
INSERT INTO public.refresh_tokens VALUES ('730d5e6c-48b9-403e-857c-2a05d62f1fa0', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '8716d9fa-a9f5-4e55-9bf6-da5c4a50a648', '9b320271d330d98f65ec835fba1847325d0bd1fdcd58a7aaca363498ff3f4a14', '2026-12-16 16:04:29.710162+00', '2026-12-09 16:05:11.878288+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 16:04:29.686981+00');
INSERT INTO public.refresh_tokens VALUES ('93cd895b-5ccb-4133-ad5d-224962caca03', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '8716d9fa-a9f5-4e55-9bf6-da5c4a50a648', '41b89615728c0b20154631b56b6d2885fcf6452fc3f09e5bc187f386be8877a4', '2026-12-16 16:05:11.878288+00', '2026-12-09 16:06:30.629825+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 16:05:11.862058+00');
INSERT INTO public.refresh_tokens VALUES ('bc4e04ea-6264-4c74-86d1-f692633e8f68', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '45effd45-ed52-4c96-aea7-668ed4cae295', 'c36f6503c45b0dcc46dde7c4f56915117614e07a17f6955982c42d010c4ca6ec', '2026-12-17 04:14:17.43413+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-10 04:14:17.279257+00');
INSERT INTO public.refresh_tokens VALUES ('e478d1e1-73b7-409d-b14c-5b8a3f509d63', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '8716d9fa-a9f5-4e55-9bf6-da5c4a50a648', '267c97d146ec72d5fb4679989aac086e1b5a1e63d371708858f4929ee17d2b67', '2026-12-16 16:06:30.629825+00', '2026-12-09 16:09:26.317262+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 16:06:30.620459+00');
INSERT INTO public.refresh_tokens VALUES ('ef3919b9-2f92-498b-9f3d-c51e4da926bb', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '8716d9fa-a9f5-4e55-9bf6-da5c4a50a648', '92767f117731fb02aaf12315329d29bbfef08557438bee0e6102d1ddb2f4aecd', '2026-12-16 16:09:26.317262+00', '2026-12-09 16:10:26.86349+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 16:09:26.310904+00');
INSERT INTO public.refresh_tokens VALUES ('6fdf011f-57f1-448a-a388-55ac6f1e3507', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '8716d9fa-a9f5-4e55-9bf6-da5c4a50a648', '9640290907e7707930d7ba70f5339ef0439828f496e6772b398d44955500fc19', '2026-12-16 16:10:26.86349+00', NULL, '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 16:10:26.803074+00');
INSERT INTO public.refresh_tokens VALUES ('70173792-b31e-4166-8b42-db2cc25752fd', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'aafaacf6-ff44-4b7f-b3c7-ec1733ea3dbb', 'fd52620e1303fbe047517dd3d920a7b6390a75870f7e4b256f0e9dc78972e6da', '2026-12-16 16:13:48.060451+00', NULL, '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 16:13:47.909148+00');
INSERT INTO public.refresh_tokens VALUES ('c04e7bc2-e3a8-4d37-a2cc-2b8e03d4b4c8', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '908be277-3cb3-4b4e-af8d-7ac784c7d6fd', 'b202e39c140791366288b2d8c864151a422528f71a54da449bc8527bec335eaf', '2026-12-16 16:35:54.414124+00', NULL, '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 16:35:54.310428+00');
INSERT INTO public.refresh_tokens VALUES ('4ca080a5-a596-4820-9318-21d62a166591', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '6a7be00c-0d22-44e0-b85e-1d208a6de5cb', '76f944bf6aa9c6fff2bd41121bd1fb59b6de408a5620c63974c300af66f7848e', '2026-12-16 16:37:07.518787+00', '2026-12-09 16:37:22.190932+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 16:37:07.407487+00');
INSERT INTO public.refresh_tokens VALUES ('f64cf30c-9416-4df7-a355-c8a691d99200', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '6a7be00c-0d22-44e0-b85e-1d208a6de5cb', '0d275373d1ff6551426f15f6ac2c7da7e1d6826e13bd30300f62d84cab4c04a8', '2026-12-16 16:37:22.190932+00', '2026-12-09 16:37:28.87182+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 16:37:22.168397+00');
INSERT INTO public.refresh_tokens VALUES ('459d7df4-a0c1-4eb5-89c8-f47dfff6fa66', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '6a7be00c-0d22-44e0-b85e-1d208a6de5cb', '8491f089350e29558e4dfc3670940fb0b7845db8d89364ae166a03809093c042', '2026-12-16 16:37:28.87182+00', '2026-12-09 16:38:31.287593+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 16:37:28.860156+00');
INSERT INTO public.refresh_tokens VALUES ('8a13e4d9-c273-4e34-b239-2bae8558462d', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '6a7be00c-0d22-44e0-b85e-1d208a6de5cb', '4b184b359e15b117956acc539ae9229a2ce3a66b697fe1e9f548e67835471d76', '2026-12-16 16:38:31.287593+00', '2026-12-09 16:40:11.340959+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 16:38:31.267327+00');
INSERT INTO public.refresh_tokens VALUES ('fc298fd1-bc69-4831-bacf-fae5bb450014', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '08969867-5815-46fe-a63b-1676fda00670', '7ed04567194b223ab75846d9eeaa3c33ae3b8ffd7147e7bb1f7c17fa888cd8af', '2026-12-16 16:42:15.188198+00', '2026-12-09 16:42:51.070305+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 16:42:15.056282+00');
INSERT INTO public.refresh_tokens VALUES ('5f199969-d77b-4607-8752-e22408878b81', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '08969867-5815-46fe-a63b-1676fda00670', 'eb33db0ed9a6e6281e758ec8521075dbe677e59cee67168d05f2e4000c5d0771', '2026-12-16 16:42:51.070305+00', '2026-12-09 16:45:02.667313+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 16:42:51.059057+00');
INSERT INTO public.refresh_tokens VALUES ('d654d429-9f2d-4bb2-8431-13fd9ccd5759', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '08969867-5815-46fe-a63b-1676fda00670', 'f283788a0004a664be229549ce9c779903173714c3b1b102139107b3e1bd7e24', '2026-12-16 16:45:02.667313+00', '2026-12-09 16:45:20.538272+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 16:45:02.650829+00');
INSERT INTO public.refresh_tokens VALUES ('1dc81dd6-a0da-41ee-9a40-9b98549b82a7', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '08969867-5815-46fe-a63b-1676fda00670', '8eb360d36b37cef05ed2edd2e83aa7f4f33fd19ac5ac377840fd601adf577878', '2026-12-16 16:45:20.538272+00', '2026-12-09 16:58:06.062887+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 16:45:20.532287+00');
INSERT INTO public.refresh_tokens VALUES ('3307d848-86a7-4776-b39c-2846c2bd2714', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'de436626-c195-4e93-8d98-c85bf21bf9d5', '24a6bbcd91d65cc3283c0935ab8a374ec8e64e35ea1004daecd20247c593850c', '2026-12-16 16:58:12.191491+00', '2026-12-09 17:00:01.885558+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 16:58:12.06462+00');
INSERT INTO public.refresh_tokens VALUES ('45688ef0-8f16-4601-a9ba-2486bef184bf', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'af1dae3a-8e0f-4f7a-8c7b-e75021efdc93', 'bbf05f9e41d4f78588c69bd8e3b07dcad894968d12917a68802db62e8fd6a33c', '2026-12-16 17:02:13.339679+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 17:02:13.182939+00');
INSERT INTO public.refresh_tokens VALUES ('3552a510-dc85-46e1-8eac-f15a9291810b', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '6e6baae4-1070-49ee-a6f0-1ddfaff38034', 'cbc9350cedb19e30622007514063a9ab26b3b254e488e4f1116492474dc6d543', '2026-12-16 17:02:13.463567+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 17:02:13.368146+00');
INSERT INTO public.refresh_tokens VALUES ('65c4b90c-3e42-40a0-890b-980493e30d7d', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '915461c3-1ecc-4aac-9d97-63e2cf80ae50', 'c27273d8e12e3906f6c3a7eab14532e64b97cf46f739a75902ea63d2791e0746', '2026-12-16 17:02:14.020081+00', '2026-12-09 17:02:14.043692+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 17:02:13.939714+00');
INSERT INTO public.refresh_tokens VALUES ('39277f60-189e-400d-bab7-81789f96aaba', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '915461c3-1ecc-4aac-9d97-63e2cf80ae50', '37de1a5fc5a64b21fe5a548a2a3c79bab38a1f80cbc4c27886ed15262ccdc6e4', '2026-12-16 17:02:14.043692+00', '2026-12-09 17:02:14.061024+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-09 17:02:14.039726+00');
INSERT INTO public.refresh_tokens VALUES ('fe03dfc0-5149-4309-9ee8-ec2986def794', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'de436626-c195-4e93-8d98-c85bf21bf9d5', '3e1a89f8556ab7b3adbeed6556fd7bac8b268b4f23d9e29a3b26f73092039e6a', '2026-12-16 17:00:01.885558+00', '2026-12-09 17:57:51.746683+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 17:00:01.867725+00');
INSERT INTO public.refresh_tokens VALUES ('f8f55120-2886-4b1f-b926-0de472b563a4', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'de436626-c195-4e93-8d98-c85bf21bf9d5', 'd8ca6f2ebbe0a32320e372ae978299e1b1d6450ff9fac6f92e3e69a4f09cc710', '2026-12-16 17:57:51.746683+00', '2026-12-09 17:57:51.771641+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 17:57:51.722601+00');
INSERT INTO public.refresh_tokens VALUES ('d6807eb1-7941-43ad-85da-e5eccd246466', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '5416c58d-ac43-46c3-9fda-ace28cf88736', '89e54c90369d24dc6ac9a1b66590ead605674c30b77087ae6b5ce803dcdc4635', '2026-12-16 18:27:48.487493+00', '2026-12-09 18:28:02.716168+00', '127.0.0.1', 'oppoA54', '2026-12-09 18:27:48.34451+00');
INSERT INTO public.refresh_tokens VALUES ('318c4ead-4cbc-4eb9-b7d5-fd7f5e13ac61', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '5416c58d-ac43-46c3-9fda-ace28cf88736', 'c076118ad403b5ece46da00b4ecfe366530b8b3ddf56ee49b7f35d9a69b2be52', '2026-12-16 18:28:02.716168+00', '2026-12-09 18:28:29.89166+00', '127.0.0.1', 'oppoA54', '2026-12-09 18:28:02.696922+00');
INSERT INTO public.refresh_tokens VALUES ('4c85356f-ab9b-4d3a-9cba-58730fc2f167', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '5416c58d-ac43-46c3-9fda-ace28cf88736', 'a1047efb35ae899c20e9758cf40cbf73cd67f0834132c024894b60c5b78a4bc7', '2026-12-16 18:28:29.89166+00', '2026-12-09 18:31:28.940828+00', '127.0.0.1', 'oppoA54', '2026-12-09 18:28:29.86813+00');
INSERT INTO public.refresh_tokens VALUES ('5355d66a-b4aa-4102-a284-e55cc391839c', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '5416c58d-ac43-46c3-9fda-ace28cf88736', '3eeb39d3d0dca85efaaafe1d35ac622340562fc66a6746b01bc473b4944cc895', '2026-12-16 18:31:28.940828+00', NULL, '127.0.0.1', 'oppoA54', '2026-12-09 18:31:28.933079+00');
INSERT INTO public.refresh_tokens VALUES ('88a8a85b-5dec-4565-8d12-0dca95afaf7f', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '46a75aa5-e521-44a9-a014-e77da395ec85', '50b15a2cb485cd199add15be900f01aa8089ffd72be7b87789b94ea4ae4b392c', '2026-12-16 18:31:43.510172+00', '2026-12-09 18:32:32.791129+00', '127.0.0.1', 'oppoA54', '2026-12-09 18:31:43.401961+00');
INSERT INTO public.refresh_tokens VALUES ('dfc169d6-3434-4dea-a984-3e95856018de', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '46a75aa5-e521-44a9-a014-e77da395ec85', '46e5596513e6edbd79e904f13d4ed921c9875d5d1eec3b2e5a2402282ae16ef5', '2026-12-16 18:32:32.791129+00', '2026-12-09 18:32:43.873789+00', '127.0.0.1', 'oppoA54', '2026-12-09 18:32:32.786831+00');
INSERT INTO public.refresh_tokens VALUES ('18051fde-ab70-4d63-9192-b2cd1018c79f', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '46a75aa5-e521-44a9-a014-e77da395ec85', 'c711a2e2975a87277f918e353c70f20e7537e5b06ea1c6cdd46b213278398af5', '2026-12-16 18:32:43.873789+00', '2026-12-09 18:33:37.122419+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 18:32:43.862384+00');
INSERT INTO public.refresh_tokens VALUES ('4806f05c-f9d7-4cce-8911-e5e2f8ea3770', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '46a75aa5-e521-44a9-a014-e77da395ec85', '13d34a7e461776ab0b24f54ebeb65e24bf375bb8800ea118f23bf4d6d560d9a2', '2026-12-16 18:33:37.122419+00', NULL, '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 18:33:37.103345+00');
INSERT INTO public.refresh_tokens VALUES ('53643cdf-5abb-42d0-a2bb-472397f5e58a', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '8cdda39b-b29f-4f55-ad43-daf6fcd79c26', '9a0fbf976ffe21195854de85892add0fff95634d739e9869d2bc7a84ddb44417', '2026-12-16 18:39:53.561939+00', '2026-12-09 18:42:39.273411+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-09 18:39:53.403834+00');
INSERT INTO public.refresh_tokens VALUES ('9a4d80b7-c728-4490-9e05-9b46bf69dbc4', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '8cdda39b-b29f-4f55-ad43-daf6fcd79c26', '67ca69b7190110190b7e104e5eb1f12072e0d260fe3c309f1cd218c97c59a6fd', '2026-12-16 18:42:39.273411+00', '2026-12-09 18:43:26.093764+00', '127.0.0.1', 'oppoA54', '2026-12-09 18:42:39.268136+00');
INSERT INTO public.refresh_tokens VALUES ('ae5026c2-fc6f-4d61-8e8f-65e818eedd76', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'ca2d666a-ef47-4b0a-aa7c-772a43ea038c', '0f4fca6513f366f995693d504fbde16317ab46ec8772369a3258de65359ea2ae', '2026-12-17 04:14:17.227033+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-10 04:14:17.110149+00');
INSERT INTO public.refresh_tokens VALUES ('d6508c62-170b-49ad-8962-c9df88c71cda', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '59132592-3c79-4c12-a085-3e1e791ee8ef', 'd9c63a1c593ee758c67f4833202fa60d8ce4a43559a384a519f4231d0871b498', '2026-12-17 04:14:19.243774+00', '2026-12-10 04:14:19.303647+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-10 04:14:18.928764+00');
INSERT INTO public.refresh_tokens VALUES ('112cac7e-160f-48d0-beae-8a1c3eb240f8', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '59132592-3c79-4c12-a085-3e1e791ee8ef', '36182d0854b72ecb38f084e5cf8e6b1b6cb28a9cfa4e2391754f6a8375a2adc4', '2026-12-17 04:14:19.303647+00', '2026-12-10 04:14:19.368116+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-10 04:14:19.279061+00');
INSERT INTO public.refresh_tokens VALUES ('c0bab71d-d3cd-448c-a0ea-c5a7181022ae', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'c52ba825-ad1a-451a-af3f-837320beb9ec', 'fe69bf3512cb41931c8984292430b93a23a6fb10e59ab97c32216bd9c7ed89d8', '2026-12-17 04:14:51.768173+00', '2026-12-10 04:17:03.710696+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 04:14:51.500353+00');
INSERT INTO public.refresh_tokens VALUES ('a403f250-0e9c-470d-9b24-1171e29c8c16', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '55ffef98-63f4-484c-b28f-5a5afefb6887', '5356ad79b960143aea052b5cb9c090e14146528dec3c982038a537212d6ba99e', '2026-12-17 04:25:02.152423+00', '2026-12-10 04:28:16.340065+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 04:25:01.908889+00');
INSERT INTO public.refresh_tokens VALUES ('69ce6047-71e8-465b-9241-fde57f4737eb', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '55ffef98-63f4-484c-b28f-5a5afefb6887', 'cb8bf48a704557ebd8d465e82e306c6226a1fa19ae280e916d09739009f29f07', '2026-12-17 04:28:16.340065+00', '2026-12-10 04:34:30.203686+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 04:28:16.305392+00');
INSERT INTO public.refresh_tokens VALUES ('9bb8e128-da2c-4ca4-9587-65e8bb4c2951', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '55ffef98-63f4-484c-b28f-5a5afefb6887', '14a54db1563a1c5f17989e724130abb05b92a42bad296848042c862e6dfc7976', '2026-12-17 04:34:30.203686+00', '2026-12-10 04:40:28.856874+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 04:34:30.192473+00');
INSERT INTO public.refresh_tokens VALUES ('2dd27704-d3db-4025-a379-bc6637fd1ec4', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '55ffef98-63f4-484c-b28f-5a5afefb6887', 'ed74f4df58153e6ed2d8c6a5640a858bdcee224e93b2cf60e6cc16afcf5ef03c', '2026-12-17 04:40:28.856874+00', '2026-12-10 04:40:29.187608+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 04:40:28.843342+00');
INSERT INTO public.refresh_tokens VALUES ('11b40bcb-eb42-4f1b-a4a2-74b6ce042396', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '55ffef98-63f4-484c-b28f-5a5afefb6887', '91c320eda58c81ff35aa96690c8a7891555ab4efa8461cd77a8e0e3cb337b8a0', '2026-12-17 04:40:29.187608+00', '2026-12-10 04:42:06.675228+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 04:40:29.173876+00');
INSERT INTO public.refresh_tokens VALUES ('b51723fc-0d80-4925-a861-ac8f3a123dfa', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '55ffef98-63f4-484c-b28f-5a5afefb6887', 'f8ba1da100d2688460e296374b999a419d266975c23fe30e52f7da37f0227467', '2026-12-17 04:42:06.675228+00', '2026-12-10 04:42:12.17992+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 04:42:06.660926+00');
INSERT INTO public.refresh_tokens VALUES ('f17716db-c33a-4621-b996-a4f59c6e727a', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '55ffef98-63f4-484c-b28f-5a5afefb6887', 'e1bee5b2809cb9cb763572025991f8027d84ba3b972c52d1e8330fb74e467d94', '2026-12-17 04:42:12.17992+00', '2026-12-10 04:42:36.970006+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 04:42:12.17277+00');
INSERT INTO public.refresh_tokens VALUES ('e9dc556a-1a83-44a0-ba0d-ea4d768ba7a4', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '55ffef98-63f4-484c-b28f-5a5afefb6887', '35371f72abf15c47a136c6d3b21fa708d6a17666040fc543a28d3ce994d8f79e', '2026-12-17 04:42:36.970006+00', '2026-12-10 04:44:24.289081+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 04:42:36.945025+00');
INSERT INTO public.refresh_tokens VALUES ('7854223d-c61d-402b-9b7f-342a51b34f8e', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '55ffef98-63f4-484c-b28f-5a5afefb6887', '3bf16165c8429bc72bb4b255e554bf7dad3b0ac4ac8405b17123642e59dcb9df', '2026-12-17 04:44:24.289081+00', '2026-12-10 04:50:05.849879+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 04:44:24.279987+00');
INSERT INTO public.refresh_tokens VALUES ('2fb6d677-dbc1-451b-a839-3cb1e071d771', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '55ffef98-63f4-484c-b28f-5a5afefb6887', 'a20ab5a6f4312279eafb676040121bb5b18478f0114e5c0ed0283b882969cb02', '2026-12-17 04:50:05.849879+00', '2026-12-10 04:50:06.515383+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 04:50:05.845753+00');
INSERT INTO public.refresh_tokens VALUES ('8e428dc7-e459-4181-91a3-fbc18e04a76b', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '55ffef98-63f4-484c-b28f-5a5afefb6887', 'eb4fb25f5ef2821db122474183908e9a165b4570c95f30b75d03878d18fed156', '2026-12-17 04:50:06.515383+00', '2026-12-10 04:50:22.796081+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 04:50:06.500758+00');
INSERT INTO public.refresh_tokens VALUES ('beb87043-6191-41a7-8ec7-a916e35c7a25', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '55ffef98-63f4-484c-b28f-5a5afefb6887', '3150468bcebb422ea0649dc70a8949eee5fce9721dcbaf294f4346ea82bb138c', '2026-12-17 04:50:22.796081+00', '2026-12-10 04:50:23.355237+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 04:50:22.790024+00');
INSERT INTO public.refresh_tokens VALUES ('ea7682d4-68da-4291-a745-fef9c6c01ab3', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '55ffef98-63f4-484c-b28f-5a5afefb6887', 'b0e85da5fb550ef07f0572fa46b4d0e8f0bf309cae48702f5fc437f55571cbdc', '2026-12-17 04:50:23.355237+00', '2026-12-10 04:52:24.078516+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 04:50:23.350434+00');
INSERT INTO public.refresh_tokens VALUES ('6ae97095-5876-4413-ab63-c21de5c4761f', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '55ffef98-63f4-484c-b28f-5a5afefb6887', 'f39d25d81a9481cb0df0c9a6c2fe6f604182b7b53130e61862ffb8dbef0d7d69', '2026-12-17 04:52:24.078516+00', '2026-12-10 04:52:24.528796+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 04:52:24.028365+00');
INSERT INTO public.refresh_tokens VALUES ('02720754-327d-4a0c-8e49-57f0fd12af01', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '55ffef98-63f4-484c-b28f-5a5afefb6887', 'c80923908bcfc4c619a1fb694758b9ba852b7e9b056db258fe0589e9c42c106d', '2026-12-17 04:52:24.528796+00', '2026-12-10 05:02:39.855801+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 04:52:24.523125+00');
INSERT INTO public.refresh_tokens VALUES ('d7d520ee-5db4-4def-ab3a-6df433708385', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '55ffef98-63f4-484c-b28f-5a5afefb6887', '3d2eee60dae90965ce48a893c799a727668161ecf47c8318a34ba132f3981c70', '2026-12-17 05:02:39.855801+00', '2026-12-10 05:03:49.6084+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 05:02:39.8047+00');
INSERT INTO public.refresh_tokens VALUES ('315b50d8-c005-4573-a383-aab5215a2c62', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '55ffef98-63f4-484c-b28f-5a5afefb6887', '0d6d6bca63bb1cd83705ae78f5b8b8e0bead8b0c8cbd98776c2ac955798f4607', '2026-12-17 05:03:49.6084+00', '2026-12-10 05:04:30.512308+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 05:03:49.592864+00');
INSERT INTO public.refresh_tokens VALUES ('21d6dff0-1675-4c8d-b763-52076bd9e02c', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '55ffef98-63f4-484c-b28f-5a5afefb6887', 'b51ed3c63d63a9277fe6a35ebcfd0d98bbea954a29480981767220aecf27f236', '2026-12-17 05:04:30.512308+00', '2026-12-10 05:04:58.274232+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 05:04:30.503717+00');
INSERT INTO public.refresh_tokens VALUES ('44965bbe-d2ee-4d13-87f6-05fb5c7c7af1', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '55ffef98-63f4-484c-b28f-5a5afefb6887', 'aab8711e6ae286c49caaaccfb196e3c4a2da1c735627e28cc4fa3dedfd51562b', '2026-12-17 05:04:58.274232+00', '2026-12-10 05:05:39.400871+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 05:04:58.265884+00');
INSERT INTO public.refresh_tokens VALUES ('1916b579-9e1f-4294-aa3f-8f304ea522c5', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '55ffef98-63f4-484c-b28f-5a5afefb6887', '41d4a7d5a05b5e5275df618cabc7ff6a1875c6e2cd442799a9020686cb464bae', '2026-12-17 05:05:39.400871+00', '2026-12-10 05:10:20.30434+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 05:05:39.394832+00');
INSERT INTO public.refresh_tokens VALUES ('d90ce165-d34c-41fc-8c5b-b3d067e410fa', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '55ffef98-63f4-484c-b28f-5a5afefb6887', '4e0b6996478657dfbb6152ab6faefa16810a16cd53227611b12f843b55c759fb', '2026-12-17 05:10:20.30434+00', '2026-12-10 05:19:42.767751+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 05:10:20.296922+00');
INSERT INTO public.refresh_tokens VALUES ('bfff41f9-7aa6-4cd6-903e-55d7a9d6503b', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '36a1c329-153c-4353-bee5-1905723aeaad', '3e65dab148e88e8b4bf5609d630d0d363de83a7cc005859759d72d741bedc187', '2026-12-17 05:19:48.295591+00', '2026-12-10 05:52:18.520919+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 05:19:47.995348+00');
INSERT INTO public.refresh_tokens VALUES ('9661884e-8fdb-400a-af7b-d3037a5a515a', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '36a1c329-153c-4353-bee5-1905723aeaad', '6aa1598addbe7cb18f1623c090ff5763f2b4d801a22cab88770199dbc8af1376', '2026-12-17 05:52:18.520919+00', '2026-12-10 05:52:26.666444+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 05:52:18.48079+00');
INSERT INTO public.refresh_tokens VALUES ('664003d1-2e60-4c63-b0b2-d56eb6e1dbde', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'da4f8c49-48a0-4efd-976a-7d8837da6eec', '1a120ccc5dea0114dcfe9ebcba980ff2e27f35b032736995a2487b2a7df1a71c', '2026-12-17 06:12:15.076272+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-10 06:12:14.981369+00');
INSERT INTO public.refresh_tokens VALUES ('ccfd7845-503b-463c-a45b-6f947b280383', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'cc608185-45a8-4144-b6f5-9fa152541c02', '855c7e6ea332ff44e11a572a4976153334eccd0449184255fdfa058ad40a9515', '2026-12-17 06:12:15.183314+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-10 06:12:15.101094+00');
INSERT INTO public.refresh_tokens VALUES ('d264c033-ca8f-43a1-a879-69d9d05d23f5', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '36a1c329-153c-4353-bee5-1905723aeaad', '2d3a329e5fa1c05a30b3520dec276e88e2623b0b42d5c38f8cc390ca5c652992', '2026-12-17 05:52:26.666444+00', '2026-12-10 06:15:39.378146+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 05:52:26.628843+00');
INSERT INTO public.refresh_tokens VALUES ('9aa27b0d-e7aa-450c-b3ff-7a800ff91b12', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '858142ff-4581-4108-b900-345544d620bd', 'abb80481dba43add1d7a2e38971d68277e2f7bd3a09fa7ceb5c924241f7c8819', '2026-12-17 06:12:16.663317+00', '2026-12-10 06:12:16.683263+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-10 06:12:16.58256+00');
INSERT INTO public.refresh_tokens VALUES ('d0f5c32f-45f4-4749-9ed9-2ee9ccec58d1', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '858142ff-4581-4108-b900-345544d620bd', '51aea9f97091afff577db05f321504b92bd05af9ff34a80a95527a6b6bac9574', '2026-12-17 06:12:16.683263+00', '2026-12-10 06:12:16.700787+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-10 06:12:16.675941+00');
INSERT INTO public.refresh_tokens VALUES ('9a5556d6-232f-4de5-b464-e32a47367f8e', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '36a1c329-153c-4353-bee5-1905723aeaad', '409afc2132e73d5a6103cf587aa79298f89e9e3f7fe44d9c51772eba12f4ec55', '2026-12-17 06:15:39.378146+00', '2026-12-10 06:15:43.887386+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 06:15:39.35797+00');
INSERT INTO public.refresh_tokens VALUES ('4ac4ffe9-260f-49c6-be2e-3be495713fdc', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', '237786a7-21da-416b-bd98-b9e76767e770', 'a1ef2c738f1d860d227d6037d047ad74662cd742a9a1883b1db8b1348dc7d5a3', '2026-12-17 06:16:08.426139+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-10 06:16:08.281172+00');
INSERT INTO public.refresh_tokens VALUES ('d46525c4-9cbd-4690-94be-2b987527d3fc', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '757d5fd7-2afb-4c5f-9bd4-d7f81721e313', '508f0f0c4303e5e2cf369aa7e5dfbe09fff9311d15343a49831f42dc55fc7031', '2026-12-17 06:16:08.583203+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-10 06:16:08.4589+00');
INSERT INTO public.refresh_tokens VALUES ('75048049-0baa-416d-893b-8c075d3050e6', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'f4e21db4-1906-40c2-b601-9a416fe2661d', 'e0582fad7a956f3877ea329d47370627c799ca9ebff59ddf1bcf094aab5dc818', '2026-12-17 06:16:11.049693+00', '2026-12-10 06:16:11.078878+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-10 06:16:10.917882+00');
INSERT INTO public.refresh_tokens VALUES ('8b91bdb0-dc01-47cb-92e4-eaa363c3becf', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'f4e21db4-1906-40c2-b601-9a416fe2661d', 'f38f584fadd45822a8ff236a2feec8e85d10bd36209458bbad60cf0671d6dbca', '2026-12-17 06:16:11.078878+00', '2026-12-10 06:16:11.103892+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-10 06:16:11.069429+00');
INSERT INTO public.refresh_tokens VALUES ('bdcff4d3-90cd-41fd-9214-de975438a263', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '36a1c329-153c-4353-bee5-1905723aeaad', 'aa6ace73ffaea7eb37d774f0f5978ab10e524b33a210c1414cd040e9d70221de', '2026-12-17 06:15:43.887386+00', '2026-12-10 06:23:06.604342+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 06:15:43.867602+00');
INSERT INTO public.refresh_tokens VALUES ('19d6e621-8be4-4503-82b1-a689a69defb0', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '36a1c329-153c-4353-bee5-1905723aeaad', 'c4a997bb88fcf883efa287efe509add7c4b647e2838fa56d2935bfca0d793d7a', '2026-12-17 06:23:06.604342+00', '2026-12-10 06:23:09.134838+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 06:23:06.52983+00');
INSERT INTO public.refresh_tokens VALUES ('ba377f90-bcbd-42a2-b848-9ed944f0a20a', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '36a1c329-153c-4353-bee5-1905723aeaad', 'c518a3fc286f31a77833a9b0a5a264ad3126333667e9bf0ed4dd388fc3466872', '2026-12-17 06:23:09.134838+00', '2026-12-10 06:24:01.461495+00', '127.0.0.1', 'oppoA54', '2026-12-10 06:23:09.108869+00');
INSERT INTO public.refresh_tokens VALUES ('6fc025a5-e39c-4c78-beef-43de9bb612fa', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '36a1c329-153c-4353-bee5-1905723aeaad', 'fb1838690ff73b16ca23255148773468b96be79a10470af3317e1521fe4d2536', '2026-12-17 06:24:01.461495+00', '2026-12-10 08:13:54.513901+00', '127.0.0.1', 'oppoA54', '2026-12-10 06:24:01.398896+00');
INSERT INTO public.refresh_tokens VALUES ('ef885f46-9c28-436e-9e37-4365201cd6f6', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '36a1c329-153c-4353-bee5-1905723aeaad', '53d9d4daca0535f134ed20b80e50aee6b615ec93fac06b0361ce9fb88add868c', '2026-12-17 08:13:54.513901+00', '2026-12-10 08:13:54.776968+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 08:13:54.480917+00');
INSERT INTO public.refresh_tokens VALUES ('0770e7d6-b9d3-4b7e-b8f2-66ee1c428ebc', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', '1795aaa4-012c-4c6e-babc-25c2bbcbb35c', '3dbdde47fe3efd0f576456b5e4348c03e6384cb3ffb643503d34ef0bf4461dbc', '2026-12-17 08:36:56.845316+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-10 08:36:56.756557+00');
INSERT INTO public.refresh_tokens VALUES ('03248418-c525-4e56-b3cc-85289d815072', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'dd76d9bf-100a-4dfb-813f-0d5291a30b8f', 'd994348ff613576cedaf4f9bf8b4ecb134ef4eb742b29ceac2e2c1c6dafb7295', '2026-12-17 08:36:56.963799+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-10 08:36:56.883513+00');
INSERT INTO public.refresh_tokens VALUES ('4e9a13c7-19b7-4ddc-bdef-fb5d5fd97440', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '2e741326-4e42-45b8-8de2-26303a9a1753', 'e2a9c3c7ff0d24c6b376f9c5757101613d0a8d6e79f2e65c8bebdc05ffc4851b', '2026-12-17 08:36:58.464338+00', '2026-12-10 08:36:58.498308+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-10 08:36:58.391083+00');
INSERT INTO public.refresh_tokens VALUES ('3f019e0d-b3b0-46fc-8212-69ae0aaeff97', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', '2e741326-4e42-45b8-8de2-26303a9a1753', '9c1e153d19957c0f9ac7a62d8956b3144bc861d6ce0d0d3d4cd19a825d6c33fe', '2026-12-17 08:36:58.498308+00', '2026-12-10 08:36:58.51428+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-10 08:36:58.494604+00');
INSERT INTO public.refresh_tokens VALUES ('3f40d45d-54ca-4eca-8b00-01a061d3bccf', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'dc6ca2d0-736c-4f5e-bb48-aa18dc6cd103', 'b1eccd48ff3000b9f135c76e8dc7c99ecbf9b36286b6ad7b6df5fbd31900b4e1', '2026-12-17 08:33:41.640839+00', '2026-12-10 08:38:33.0349+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 08:33:41.464456+00');
INSERT INTO public.refresh_tokens VALUES ('ea4b9eeb-4694-4e3d-8966-d83a9311dec4', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'dc6ca2d0-736c-4f5e-bb48-aa18dc6cd103', '7e10f0400a1f23c48383ca8226141fef8cb5417824d3b743dd7065175064f622', '2026-12-17 08:38:33.0349+00', '2026-12-10 08:40:17.156696+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 08:38:32.955129+00');
INSERT INTO public.refresh_tokens VALUES ('50e7232a-31b9-4521-ba07-3fcf5cc53660', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'dc6ca2d0-736c-4f5e-bb48-aa18dc6cd103', '72a41c99ed938a11de71fbfe7b96e0ad4e517d9cc46387433e3183788fa70d13', '2026-12-17 08:40:17.156696+00', '2026-12-10 08:41:15.626207+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 08:40:17.128895+00');
INSERT INTO public.refresh_tokens VALUES ('4a717506-c171-44bb-95c8-e9ccb792fc06', 'e2001102-a8f4-4be2-a076-fcf6c5a4236d', '67af932d-e507-4909-856a-c1f8358bf4a0', '8c34ebdb59c2429de50f0d527c609d472e3e57751b196aa3632048095cd7a1a8', '2026-12-17 08:48:09.131765+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-10 08:48:09.032047+00');
INSERT INTO public.refresh_tokens VALUES ('a466bfae-3983-44a6-9ea5-6fbcb77d3613', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'd8e9c80e-f2b4-4108-900e-cea49b79e9fa', 'ef705207b26e3f855b74254964460a725b930aee16a412249e072b813b0ec5cf', '2026-12-17 08:48:09.252453+00', NULL, '127.0.0.1', 'python-httpx/0.29.0', '2026-12-10 08:48:09.161328+00');
INSERT INTO public.refresh_tokens VALUES ('67c11c07-98f5-4563-96ba-cd7b96722398', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'ced8f062-d955-4cd4-8bf4-3eaca40b7fa4', '843ed936fc62d7b00e728d33cc210af509a72f164df4553f9cbd973769b97fdb', '2026-12-17 08:48:10.213299+00', '2026-12-10 08:48:10.245383+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-10 08:48:10.094909+00');
INSERT INTO public.refresh_tokens VALUES ('0338eee4-39cc-428d-9889-0ff14e3103f3', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'ced8f062-d955-4cd4-8bf4-3eaca40b7fa4', 'dfc5cdc56d4e4eb4d2ae53eb734f3950d92a321a31a2f5462c76f3380eeb6ccd', '2026-12-17 08:48:10.245383+00', '2026-12-10 08:48:10.264463+00', '127.0.0.1', 'python-httpx/0.29.0', '2026-12-10 08:48:10.238183+00');
INSERT INTO public.refresh_tokens VALUES ('31a0156d-320d-4e6c-b193-c15524cd6b0a', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'dc6ca2d0-736c-4f5e-bb48-aa18dc6cd103', 'ed4e9045416f5b697cd6a0e803d5eb1bee1292ebed742d6b7efcab81b9a0ea15', '2026-12-17 08:41:15.626207+00', '2026-12-10 08:48:42.672331+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 08:41:15.621947+00');
INSERT INTO public.refresh_tokens VALUES ('f57198bc-17f1-43bf-8884-c221a3f8ef17', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'dc6ca2d0-736c-4f5e-bb48-aa18dc6cd103', '835ce4c44f2b158c0aee9a02bef29378de60d5e8214b38667d03a97da40c3df3', '2026-12-17 08:48:42.672331+00', '2026-12-10 08:54:12.047324+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 08:48:42.655879+00');
INSERT INTO public.refresh_tokens VALUES ('6211b21c-b3fa-479f-863d-1312d25c7772', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'dc6ca2d0-736c-4f5e-bb48-aa18dc6cd103', '01a1fe178e0ef9ed5bf8c31412872fc7bfbb14625d7d00b932d3605111c8ee1a', '2026-12-17 08:54:12.047324+00', '2026-12-10 09:01:09.773137+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 08:54:12.031756+00');
INSERT INTO public.refresh_tokens VALUES ('dd22755a-b4ba-4dd3-be17-f8b18ff16f6b', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'dc6ca2d0-736c-4f5e-bb48-aa18dc6cd103', '97d496da3fe63bee5c82cabebb2a2f442864108edcdf211f85384fe31e28fb42', '2026-12-17 09:01:09.773137+00', '2026-12-10 09:01:25.328213+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 09:01:09.761042+00');
INSERT INTO public.refresh_tokens VALUES ('3f8292c4-ed80-44e7-b1da-04cbd85a0cf1', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'dc6ca2d0-736c-4f5e-bb48-aa18dc6cd103', 'f17f4926eda3201009e6152ad7bd9c215a45c188d6d8390f47737b5c2d7dee76', '2026-12-17 09:01:25.328213+00', '2026-12-10 09:01:50.230522+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 09:01:25.317638+00');
INSERT INTO public.refresh_tokens VALUES ('cd099020-2b86-499d-a951-45d60f68800a', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'dc6ca2d0-736c-4f5e-bb48-aa18dc6cd103', 'c43a8f9ebc3732852e4fd5f591925cbcfb70d0354aa09e0c82dbaa29597f444a', '2026-12-17 09:01:50.230522+00', '2026-12-10 09:03:35.130944+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 09:01:50.22646+00');
INSERT INTO public.refresh_tokens VALUES ('e233ba7e-b827-43e4-8905-18269a081d97', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'dc6ca2d0-736c-4f5e-bb48-aa18dc6cd103', '6e027dec18cc81d73e733d48cfddb6cd5f67fe02bb5d224c17a2ad21400dce5f', '2026-12-17 09:03:35.130944+00', '2026-12-10 09:05:05.546848+00', '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 09:03:35.124969+00');
INSERT INTO public.refresh_tokens VALUES ('aff9567a-060c-405f-9de7-4002fa13b9b7', 'be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'dc6ca2d0-736c-4f5e-bb48-aa18dc6cd103', '0892061f4e11f987f394a33ae5e07d1a74cbbb5ae599e7f0b78650a36c8de513', '2026-12-17 09:05:05.546848+00', NULL, '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-12-10 09:05:05.5417+00');


--
-- Data for Name: rule_sections; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: team_standings; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.team_standings VALUES ('83ab84df-6ec0-4e07-b286-f789db5138c1', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', '4b995bd3-8bf7-4962-843e-25f220bef7b4', 1, 1, 0, 0, 0, 2, 0, 0.00, 0, 0.00, 0.000, '2026-12-10 09:05:00.264367+00');
INSERT INTO public.team_standings VALUES ('a7831061-5379-46d3-b9ed-baad31b7abeb', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', '7e908d8d-cb1c-4f0f-be10-c0ff4454b324', 1, 0, 1, 0, 0, 0, 0, 0.00, 0, 0.00, 0.000, '2026-12-10 09:05:00.264367+00');


--
-- Data for Name: teams; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.teams VALUES ('9bc1449e-17d9-4a1f-8d98-76db3e27a9cd', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 1, 'VTU, BELGAM', 'VB', 'A', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('2297e789-aafb-45e1-b18a-f88b4de54a92', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 2, 'CENTRAL UNIVERSITY OF TAMIL NADU', 'CUTN', 'A', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('0e294b80-2e6b-4706-b0e3-f54fbc444573', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 3, 'MALLA REDDY UNIVERSITY', 'MRU', 'A', 'Telangana', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('7c8ef39c-3411-42a7-9f86-bd974cb73627', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 4, 'SREE SHANKARACHARYA UNIVERSITY OF SANSKRIT', 'SSUS', 'A', 'Keralam', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('7e908d8d-cb1c-4f0f-be10-c0ff4454b324', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 5, 'MANDYA UNIVERSITY KARNATAKA', 'MUK', 'A', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('4b995bd3-8bf7-4962-843e-25f220bef7b4', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 6, 'ANNAMALAI UNIVERSITY', 'AU', 'A', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('71c5d7f2-3b12-4e18-8c09-2fddede328c3', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 7, 'CENTRAL UNIVERSITY OF ANDHRA PRADESH', 'CUAP', 'A', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('1cbd2a17-c472-4b8e-b562-7fc4cf9a28f7', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 8, 'GARDEN CITY UNIVERSITY', 'GCU', 'A', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('12355784-bf8f-40b9-b615-2b25fbf6e882', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 9, 'GANDHI INSTITUTE OF TECHNOLOGY AND MANAGEMENT(GITAM)', 'GITM', 'A', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('ea299871-1da5-4c96-8221-c33e765cecf3', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 10, 'PERIYAR MANIAMMAI INSTITUTE OF SCIENCE & TECHNOLOGY', 'PMIS', 'A', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('7dde245b-f35e-45c9-8ce8-501376e8f070', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 11, 'MAHATMA GANDHI UNIVERSITY, KOTTAYAM', 'MGUK', 'A', 'Keralam', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('4a562150-5f8c-457e-be72-06fd8e43f2e5', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 12, 'BENGALURU NORTH UNIVERSITY', 'BNU', 'A', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('2a1a8c65-acf4-4f76-9391-b21e11149945', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 13, 'BAGALKOT UNIVERSITY', 'BU', 'A', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('2a696b9f-4080-40b2-96da-d5d2c6c022b7', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 14, 'THE APOLLO UNIVERSITY, ANDHRA PRADESH', 'AUAP', 'A', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('ad598924-09af-4d68-af08-14a6755250cb', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 15, 'BANGALORE UNIVERSITY', 'BU', 'A', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('d01c3917-9513-406d-8cfc-cf50ede713fd', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 16, 'KLE TECHNOLOGICAL UNIVERSITY', 'KTU', 'A', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('03be32b3-5e3a-4a9c-a87f-b20c215329b8', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 17, 'SRI VENKATESWARA UNIVERSITY', 'SVU', 'A', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('1393f822-a235-4c8b-939a-f7981b5f4e14', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 18, 'KRISTU JAYANTI (DEEMED TO BE UNIVERSITY)', 'KJ', 'A', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('9e9cb1dd-fcc7-4d17-bee8-ff2f484a2c78', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 19, 'S R M INSTITUTE OF SCIENCE & TECHNOLOGY,TN', 'SRMI', 'A', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('7af8cf13-85fb-4cf5-ad03-f7e5e3bb2c5f', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 20, 'PES UNIVERSITY', 'PU', 'A', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('38165cc8-b5b6-4d19-92b6-1cacd0699585', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 21, 'KISHKINDA UNIVERSITY, KARNATAKA', 'KUK', 'A', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('921a6f8e-d6ad-4a06-83a3-7cfd134459bc', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 22, 'CENTRAL UNIVERSITY OF KARNATAKA', 'CUK', 'A', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('89fef9f0-f956-442b-a890-f129d06fb2a8', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 23, 'DAVANGERE UNIVERSITY', 'DU', 'A', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('dd12bcdf-9b30-448f-bb3c-4ff4cac8e94d', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 24, 'DR. NTR UNIVERSITY OF HEALTH SCIENCES', 'DNUH', 'A', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('fbf23348-4fe5-4598-a57c-6d5b87d20a7e', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 25, 'SATAVAHANA UNIVERSITY', 'SU', 'A', 'Telangana', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('36cc7fdc-3ecf-4b0c-9a43-c0bc408e08d7', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 26, 'KOPPAL UNIVERSITY', 'KU', 'A', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('22d46278-f7d1-4c4a-85d9-70f2f1691623', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 27, 'ANURAG UNIVERSITY', 'AU', 'A', 'Telangana', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('2932f955-6bea-4718-9a18-935edf574641', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 28, 'B S ABDUR RAHMAN CRESCENT INSTITUTE OF SCIENCE & TECH', 'BSAR', 'A', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('e136aa17-05d1-495e-bac0-ad945cd73f7f', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 29, 'MAHATMA GANDHI UNIVERSITY, TELANGANA', 'MGUT', 'A', 'Telangana', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('9d37d7af-4c73-42d1-b81f-64e87ff46a82', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 30, 'DAYANANDA SAGAR UNIVERSITY', 'DSU', 'A', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('0940c404-f734-4bea-97e6-ef94bede8ec2', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 31, 'UNIVERSITY OF HYDERABAD', 'UH', 'A', 'Telangana', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('05dbf5cc-8e50-4937-9685-d52a8d1e667d', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 32, 'VIJAYANAGARA SRI KRISHNADEVARAYA UNIVERSITY', 'VSKU', 'A', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('e353e08c-1271-4e13-852d-e89fa85fdef3', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 33, 'SR UNIVERSITY, WARANGAL', 'SUW', 'A', 'Telangana', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('710850de-af6e-46dd-b924-0e7a0c8ea47b', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 34, 'THIRUVALLUVAR UNIVERSITY', 'TU', 'A', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('449d6f4b-d5d2-43b5-a64b-c0f36dd337db', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 35, 'NATIONAL INSTITUTE OF FOOD TECHNOLOGY', 'NIFT', 'A', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('0f5de909-9891-49cc-95bd-56fca5fe335c', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 36, 'ST PETER’S INSTITUTE OF HIGHER EDUCATION AND RESEARCH', 'SPIH', 'A', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('29a6d981-9b1c-4b31-9601-7419b2cdd28c', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 37, 'SRI KRISHNADEVARAYA UNIVERSITY', 'SKU', 'B', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('b2528583-c2f4-4882-96c8-8bf1ada4589f', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 38, 'CHETTINAD ACADEMY OF RESEARCH & EDUCATION', 'CARE', 'B', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('13b55f78-fcee-4928-b918-3a7f0e2dffc5', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 39, 'MOHAN BABU UNIVERSITY', 'MBU', 'B', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('696972b0-f79e-42a0-83eb-4eaf8127c0e4', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 40, 'CENTURION UNIVERSITY OF TECH & MANAGEMENT', 'CUTM', 'B', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('c508a32c-d06c-4c29-958b-2972ffc25f19', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 41, 'JAWAHARLAL NEHRU TECHNOLOGICAL UNIVERSITY , ANANTAPUR', 'JNTU', 'B', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('a34ee55b-7ae2-4752-beb3-95f51011cd35', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 42, 'ACHARYA NAGARJUNA UNIVERSITY', 'ANU', 'B', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('6c3672e7-03b8-40ca-ad17-3096372330e1', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 43, 'CENTRAL UNIVERSITY OF KERALA', 'CUK', 'B', 'Keralam', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('e45073b3-d3b8-4de1-b1cd-1989f3a88420', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 44, 'SRI CHANDRASEKHARENDRA SARASWATHI VISWA MAHAVIDYALAYA', 'SCSV', 'B', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('7b967001-272d-4059-92c4-679e8ecf3477', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 45, 'KUVEMPU UNIVERSITY', 'KU', 'B', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('a8e7436d-9bbc-45a3-8bf3-52ead6b0ea1b', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 46, 'KAKATIYA UNIVERSITY', 'KU', 'B', 'Telangana', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('3670ade6-2be9-4621-8721-e5d301655d61', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 47, 'JSS ACADEMY OF HIGHER EDUCATION & RESEARCH', 'JAHE', 'B', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('9dd7eb49-a412-4e9c-8c3c-2ca39b6671ec', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 48, 'JSS SCIENCE AND TECHNOLOGY UNIVERSITY', 'JSTU', 'B', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('5280825a-0ca3-4d3b-8dfa-9c5c9db9827a', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 49, 'TUMKUR UNIVERSITY', 'TU', 'B', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('ca311eff-1337-4dc0-a50e-9683ebcaa614', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 50, 'MADURAI KAMARAJ UNIVERSITY', 'MKU', 'B', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('3b794feb-ea65-4660-933b-2964abf7aa2c', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 51, 'ANDHRA UNIVERSITY', 'AU', 'B', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('5e574952-af09-482d-9eda-c8e03bc08e7e', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 52, 'UNIVERSITY OF MADRAS', 'UM', 'B', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('1353a942-c283-415b-836f-95d731782803', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 53, 'VIT-AP UNIVERSITY', 'VAU', 'B', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('f11a89bd-f366-4cec-8c23-e93cd8a227fb', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 54, 'JAIN (DEEMED TO BE UNIVERSITY)', 'J', 'B', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('1793f1a0-674a-4730-bbec-be548dff77d6', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 55, 'JAWAHARLAL NEHRU TECHNOLOGICAL UNIVERSITY, KAKINADA', 'JNTU', 'B', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('60aba274-ffa8-4ad0-b419-10c5cbe54381', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 56, 'SHIV NADAR UNIVERSITY, CHENNAI', 'SNUC', 'B', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('6c2cc4da-a136-4b27-b435-f7aa9a3da041', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 57, 'KARNATAKA STATE LAW UNIVERSITY', 'KSLU', 'B', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('2dd2e2fb-6bae-4200-991e-3d2f218c5f28', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 58, 'JAWAHARLAL NEHRU TECHNOLOGICAL UNIVERSITY, HYDERABAD', 'JNTU', 'B', 'Telangana', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('30517878-90d0-402c-b3b1-2ada3b598a04', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 59, 'ALAGAPPA UNIVERSITY', 'AU', 'B', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('becdea46-27ee-49a9-b847-c7ce44028d4e', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 60, 'DR. MANMOHAN SINGH BENGALURU CITY UNIVERSITY', 'DMSB', 'B', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('fbc97e1a-10ed-4f6f-a806-b56174827289', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 61, 'HASSAN UNIVERSITY', 'HU', 'B', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('731fa76f-8c91-4b7f-b16f-ecdb55ce3eea', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 62, 'RAJIV GANDHI UNIVERSITY OF HEALTH SCIENCES', 'RGUH', 'B', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('50119605-370d-4872-8c2f-a6d8616f998b', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 63, 'KANNUR UNIVERSITY', 'KU', 'B', 'Keralam', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('b280c6c2-c64f-44a8-8149-5ef7d88d85cb', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 64, 'KITTURU RANI CHANNAMMA UNIVERSITY', 'KRCU', 'B', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('88c4b08b-2d6a-4384-85f0-944f4abdcb21', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 65, 'DR B R AMBEDKAR UNIVERSITY, SRIKAKULAM', 'DBRA', 'B', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('7361c218-143f-4e06-bcf7-aa498b57a1c8', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 66, 'HINDUSTAN INSTITUTE OF TECHNOLOGY & SCIENCE', 'HITS', 'B', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('36938ad2-3eef-41ea-aa8e-d3099494b559', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 67, 'VELLORE INSTITUTE OF TECHNOLOGY, VELLORE', 'VITV', 'B', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('adc4a4c7-6636-4115-8f77-69f23b62bf78', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 68, 'KRISHNA UNIVERSITY', 'KU', 'B', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('f6bb5945-9797-41a9-a75e-bf5fe69a1573', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 69, 'MADANAPALLE INSTITUTE OF TECHNOLOGY & SCIENCE', 'MITS', 'B', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('f8ec6acf-c802-4748-9161-74a9b75acb16', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 70, 'ST ALOYSIUS (DEEMED TO BE UNIVERSITY)', 'SA', 'B', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('07d9b6de-76cf-4ca2-bc39-b8f2f2a1aea4', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 71, 'REVA UNIVERSITY', 'RU', 'B', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('bbefcbbb-57da-431e-bb8b-8650ddd0c7bf', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 72, 'ANNA UNIVERSITY, CHENNAI', 'AUC', 'C', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('70a23247-e229-4fba-8333-5ee92806ead7', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 73, 'JEPPIAAR UNIVERSITY', 'JU', 'C', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('1629ea5c-2188-47f0-98dc-c9b304ed1595', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 74, 'KERALA AGRICULTURAL UNIVERSITY', 'KAU', 'C', 'Keralam', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('86852ec0-1368-4e77-9abf-1dd46547a579', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 75, 'A P J ABDUL KALAM TECHNOLOGICAL UNIVERSITY', 'APJA', 'C', 'Keralam', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('2f57f9ee-1ded-479a-8b0a-8257127038fb', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 76, 'CHANAKYA UNIVERSITY', 'CU', 'C', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('0216058c-2973-4cf0-81c3-885310c1ed01', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 77, 'VIKRAMA SIMHAPURI UNIVERSITY', 'VSU', 'C', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('286538a0-f4e5-4b11-9740-548eca2ab533', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 78, 'SRI VENKATESWARA INSTITUTE OF MEDICAL SCIENCES UNIVERSITY', 'SVIM', 'C', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('7768c144-1ab6-4f79-929a-279c4bc629b5', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 79, 'VEL TECH DR. RANGARAJAN & DR. SAGUNTHALA R&D INST OF SCIENCE & TECH', 'VTDR', 'C', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('f12c4c8d-fb08-4f40-8c11-d10c4eb98694', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 80, 'PRESIDENCY UNIVERSITY', 'PU', 'C', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('441c5441-5635-413e-bd00-1ef36c6e9408', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 81, 'NITTE (DEEMED TO BE UNIVERSITY)', 'N', 'C', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('1ad52e1d-845f-4808-bf3e-74cfb27acb2d', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 82, 'KERALA UNIVERSITY OF FISHERIES AND OCEAN STUDIES', 'KUFO', 'C', 'Keralam', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('1031e3dc-7fbd-4ef4-80de-9bc84f8992a5', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 83, 'UNIVERSITY OF AGRICULTURAL SCIENCES, DHARWAD', 'UASD', 'C', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('8b677549-cff7-410c-8fa8-58c3e2cb4416', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 84, 'CLUSTER UNIVERSITY, AP', 'CUA', 'C', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('b4fa214f-82ee-4af3-9984-85e9a3366334', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 85, 'UNIVERSITY OF AGRICULTURAL SCIENCES, BANGALORE', 'UASB', 'C', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('f466cedc-dc77-45e8-bd89-3b9ea253b1c9', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 86, 'UNIVERSITY OF MYSORE', 'UM', 'C', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('3b5ceb2d-68d7-4aa4-a4ca-a0fedf4c2d91', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 87, 'ST. JOSEPH''S UNIVERSITY, KARNATAKA', 'SJSU', 'C', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('b2d09bd0-8b14-43f1-9436-ae56f71c2e37', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 88, 'SATHYABAMA INSTITUTE OF SCIENCE & TECHNOLOGY', 'SIST', 'C', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('9f529dd0-6b38-42d8-bc88-e7142c124113', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 89, 'ALLIANCE UNIVERSITY', 'AU', 'C', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('dc5d48ee-6506-46ff-b123-37ae2b534748', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 90, 'RAMAKRISHNA MISSION VIVEKANANDA EDUCATIONAL AND RESEARCH INST', 'RMVE', 'C', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('02f0fab4-2918-43a7-8b1c-b24e13d7b498', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 91, 'GODAVARI GLOBAL UNIVERSITY, AP', 'GGUA', 'C', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('1971e887-861d-4617-8741-84f82fc067f6', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 92, 'COCHIN UNIVERSITY OF SCIENCE & TECHNOLOGY', 'CUST', 'C', 'Keralam', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('b69f3582-22f8-4f56-9197-7a1aeffc53cb', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 93, 'VELS INSTITUTE OF SCIENCE', 'VIS', 'C', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('61281c63-91ab-456f-9946-0955ee2d7234', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 94, 'MANONMANIAM SUNDARANAR UNIVERSITY', 'MSU', 'C', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('88dba604-53cd-4343-a9f1-c9248dab85d9', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 95, 'DHANALAKSHMI SRINIVASAN UNIVERSITY', 'DSU', 'C', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('540a6180-8300-4b68-979a-ab348e38ad94', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 96, 'BHARATHIDASAN UNIVERSITY', 'BU', 'C', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('dfae9377-81a5-4a3d-bd95-748fb2d1507b', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 97, 'AMRITA VISHWA VIDYAPEETHAM', 'AVV', 'C', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('b53dda8d-0646-453a-9083-5115ff7321fb', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 98, 'UNIVERSITY OF KERALA', 'UK', 'C', 'Keralam', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('37951bd3-4cb1-48c0-8970-e7b51333e3b5', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 99, 'KALASALINGAM ACADEMY OF RESEARCH & EDUCATION', 'KARE', 'C', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('50add532-5eec-4272-a323-ceba3350506f', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 100, 'ADIKAVI SRI MAHARSHI VALMIKI UNIVERSITY', 'ASMV', 'C', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('4104c129-c5e8-42bf-b16e-ca04b3550977', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 101, 'VIGNAN’S DEEMED TO BE UNIVERSITY', 'VDBU', 'C', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('ae4fc8e2-ad74-42b8-a440-1b5fb2d9a8bb', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 102, 'RAYALASEEMA UNIVERSITY', 'RU', 'C', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('4369422f-2fd0-44d9-83d8-f629b1b4fea1', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 103, 'BHARATHIAR UNIVERSITY', 'BU', 'C', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('978babf5-737f-42ef-9408-d0480b9d55de', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 104, 'ST. JOSEPH UNIVERSITY', 'SJU', 'C', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('ae10ae6f-9b91-44c4-9239-607bc6f3a845', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 105, 'KARNATAK UNIVERSITY DHARWAD', 'KUD', 'C', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('742827a5-2708-47b2-9606-e44aa7d5c84b', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 106, 'SRI RAMACHANDRA INSTITUTE OF HIGHER EDUCATION AND RESEARCH', 'SRIH', 'C', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('56b6ee5c-fbfb-4d0a-a28e-edc1d3d7b579', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 107, 'TAMIL NADU PHYSICAL EDUCATION AND SPORTS UNIVERSITY', 'TNPE', 'C', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('3ecbc316-55f7-4ae7-8c51-2a26d028c70d', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 108, 'CHRIST (DEEMED TO BE UNIVERSITY)', 'C', 'D', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('8baa9fe7-5aee-4521-b556-62bed12370c2', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 109, 'TELANGANA UNIVERSITY', 'TU', 'D', 'Telangana', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('a892e58a-8955-4412-8451-aac48e5cccb7', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 110, 'PERIYAR UNIVERSITY', 'PU', 'D', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('4d54b7e4-a50a-4ff7-8811-30b8604b9cad', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 111, 'CMR UNIVERSITY', 'CU', 'D', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('ce929489-a916-49e0-aa49-fbfe63c05613', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 112, 'GURU NANAK UNIVERSITY', 'GNU', 'D', 'Telangana', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('a4863816-2a5c-4538-924f-4a0917f03581', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 113, 'KARUNYA INSTITUTE OF TECHNOLOGY & SCIENCES', 'KITS', 'D', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('ff6e2c6e-f69b-405e-96db-f019f7f078c5', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 114, 'SASTRA DEEMED UNIVERSITY', 'SDU', 'D', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('5784ac1a-d0d5-4eaa-8da8-5a371f1fd391', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 115, 'DR M G R EDUCATIONAL AND RESEARCH INSTITUTE', 'DMGR', 'D', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('d5e7a569-de07-48cc-9d25-abd7c8c92c55', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 116, 'MANGALORE UNIVERSITY', 'MU', 'D', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('54292f4b-fad2-4dc0-89d4-550f48e4bb70', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 117, 'UNIVERSITY OF CALICUT', 'UC', 'D', 'Keralam', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('d590ef4b-fd9a-47f9-b3b8-52f73e551006', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 118, 'SAVEETHA INSTITUTE OF MEDICAL &TECHNICAL SCIENCES', 'SIMT', 'D', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('4015fe30-ee59-4bb7-abfc-41d76c840c1f', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 119, 'K L UNIVERSITY', 'KLU', 'D', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('1bae8166-e169-40d0-a641-f166f07f3fa4', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 120, 'JAWAHARLAL NEHRU TECHNOLOGICAL UNIVERSITY GURAJADA VIZIANAGARAM', 'JNTU', 'D', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('448bab27-90a3-43b1-a6d6-a86fd8e68fb3', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 121, 'PONDICHERRY UNIVERSITY', 'PU', 'D', 'Puducherry', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('9a0dce1c-8f32-4f0d-825d-b592589cfe4b', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 122, 'MANIPAL ACADEMY OF HIGHER EDUCATION', 'MAHE', 'D', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('a080a92d-d43d-4b89-91ca-494daf909257', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 123, 'CHAITANYA UNIVERSITY', 'CU', 'D', 'Telangana', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('92f54fcc-f438-4cf9-a583-b96abf15baf2', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 124, 'SHRI DHARMASTHALA MANJUNATHESHWARA UNIVERSITY', 'SDMU', 'D', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('d885d163-e579-4ed4-9c28-6ba6dbbb0980', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 125, 'KARPAGAM ACADEMY OF HIGHER', 'KAH', 'D', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('7a0b766f-5aca-4346-ac2b-7cbd8550c794', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 126, 'THE TAMIL NADU DR. AMBEDKAR LAW UNIVERSITY', 'TNDA', 'D', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('90c77312-5eff-4929-8091-e1bd9c53fa97', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 127, 'ADITYA UNIVERSITY', 'AU', 'D', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('01a087ba-5f03-41ea-bd22-73a40e8bb7e6', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 128, 'SIDDHARTHA ACADEMY OF HIGHER EDUCATION', 'SAHE', 'D', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('6a90c8f7-ad2f-4761-913d-c68520f8b27a', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 129, 'TAKSHASHILA UNIVERSITY, TAMIL NADU', 'TUTN', 'D', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('321235d3-f703-433c-9554-08fc635fc427', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 130, 'RAJIV GANDHI UNIVERSITY OF KNOWLEDGE TECHNOLOGIES', 'RGUK', 'D', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('f062892a-c36f-4e9a-ae54-38cc13e3ffa6', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 131, 'RV UNIVERSITY', 'RU', 'D', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('e210547f-4899-4c99-ab9e-4111d78b91c8', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 132, 'S R M UNIVERSITY - AP', 'SRMU', 'D', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('91ab0565-825f-4a4f-9098-b6092c48f1f0', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 133, 'ACADEMY OF MARITIME EDUCATION AND TRAINING', 'AMET', 'D', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('90efac07-9b7a-45dc-a3fc-6aae2af3539e', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 134, 'CHINMAYA VISHWAVIDYAPEETH', 'CV', 'D', 'Keralam', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('20326a81-025e-48a5-a2e4-1b3f2c167add', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 135, 'MAULANA AZAD NATIONAL URDU UNIVERSITY', 'MANU', 'D', 'Telangana', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('093af2d7-3a1c-47d6-b844-c2a366309ef7', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 136, 'VINAYAKA MISSION’S RESEARCH FOUNDATION', 'VMRF', 'D', 'Tamil Nadu', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('d47e218a-472b-41fb-8a73-5ee605f3fbaa', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 137, 'KSNUAHS, KARNATAKA', 'KK', 'D', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('ef225656-d727-43d7-b436-17eaa5a93278', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 138, 'GULBARGA UNIVERSITY', 'GU', 'D', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('96e7b1c5-68a4-45b7-b393-65bc77f56608', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 139, 'PALAMURU UNIVERSITY', 'PU', 'D', 'Telangana', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('935242c5-a930-417b-b3f0-dceb3c625361', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 140, 'ADIKAVI NANNAYA UNIVERSITY', 'ANU', 'D', 'Andhra Pradesh', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('265d54c9-5bc3-448d-8bcc-cde0b990b7ff', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 141, 'SAPTHAGIRI NPS UNIVERSITY', 'SNU', 'D', 'Karnataka', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.teams VALUES ('94843d36-3a68-4a93-815c-527407a58106', 'c21e0530-80d9-4456-a28c-806ad9b1cf98', 142, 'OSMANIA UNIVERSITY', 'OU', 'D', 'Telangana', NULL, NULL, NULL, NULL, NULL, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');


--
-- Data for Name: tourist_places; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: tournaments; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.tournaments VALUES ('c21e0530-80d9-4456-a28c-806ad9b1cf98', 'south-zone-inter-university-womens-cricket-2026', 'South Zone Inter-University Women''s Cricket Tournament 2026', 'Anna University, Chennai', 'K.S. Rangasamy College of Technology (KSRCT), Tiruchengode', 'Tiruchengode, Tamil Nadu', '2026-12-17', '2026-12-23', '2026-12-17 02:30:00+00', NULL, '{"QF": 20, "SF": 20, "POOL": 20, "FINAL": 20}', true, '2026-12-10 09:00:22.461526+00', '2026-12-10 09:00:22.461526+00');


--
-- Data for Name: transport_routes; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.users VALUES ('e2001102-a8f4-4be2-a076-fcf6c5a4236d', 'scorer@ksrct.ac.in', 'TNCA Official Scorer', '$argon2id$v=19$m=65536,t=3,p=4$R9B+DPjPYGiJOO2zN/CvXg$N6aLpXw/Ts6OuhIAiXBUz+gD10eDBFzVz+h3MNH+40Q', 'SCORER', NULL, 0, NULL, true, '2026-12-09 08:19:49.155547+00', '2026-12-09 08:19:49.155547+00');
INSERT INTO public.users VALUES ('be6b05d1-b1f1-4d93-8d3e-f5ccd5e02634', 'admin@ksrct.ac.in', 'KSRCT Tournament Admin', '$argon2id$v=19$m=65536,t=3,p=4$9B0EBO489ZlBm3RCknOlBg$+BzT2Ya9GRCyNCyQmvsDnu4gz8EnC78bF3VBQpXtmRg', 'SUPER_ADMIN', NULL, 0, NULL, true, '2026-12-09 08:19:49.155547+00', '2026-12-09 16:35:54.310428+00');


--
-- Data for Name: venues; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Name: audit_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.audit_logs_id_seq', 355, true);


--
-- Name: accommodations accommodations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.accommodations
    ADD CONSTRAINT accommodations_pkey PRIMARY KEY (id);


--
-- Name: alembic_version alembic_version_pkc; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alembic_version
    ADD CONSTRAINT alembic_version_pkc PRIMARY KEY (version_num);


--
-- Name: announcements announcements_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.announcements
    ADD CONSTRAINT announcements_pkey PRIMARY KEY (id);


--
-- Name: audit_logs audit_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_pkey PRIMARY KEY (id);


--
-- Name: contacts contacts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.contacts
    ADD CONSTRAINT contacts_pkey PRIMARY KEY (id);


--
-- Name: feedback_submissions feedback_submissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.feedback_submissions
    ADD CONSTRAINT feedback_submissions_pkey PRIMARY KEY (id);


--
-- Name: food_spots food_spots_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.food_spots
    ADD CONSTRAINT food_spots_pkey PRIMARY KEY (id);


--
-- Name: gallery_items gallery_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gallery_items
    ADD CONSTRAINT gallery_items_pkey PRIMARY KEY (id);


--
-- Name: matches matches_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.matches
    ADD CONSTRAINT matches_pkey PRIMARY KEY (id);


--
-- Name: quick_links quick_links_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quick_links
    ADD CONSTRAINT quick_links_pkey PRIMARY KEY (id);


--
-- Name: refresh_tokens refresh_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_pkey PRIMARY KEY (id);


--
-- Name: refresh_tokens refresh_tokens_token_hash_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_hash_key UNIQUE (token_hash);


--
-- Name: rule_sections rule_sections_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rule_sections
    ADD CONSTRAINT rule_sections_pkey PRIMARY KEY (id);


--
-- Name: team_standings team_standings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.team_standings
    ADD CONSTRAINT team_standings_pkey PRIMARY KEY (id);


--
-- Name: team_standings team_standings_team_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.team_standings
    ADD CONSTRAINT team_standings_team_id_key UNIQUE (team_id);


--
-- Name: teams teams_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.teams
    ADD CONSTRAINT teams_pkey PRIMARY KEY (id);


--
-- Name: tourist_places tourist_places_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tourist_places
    ADD CONSTRAINT tourist_places_pkey PRIMARY KEY (id);


--
-- Name: tournaments tournaments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tournaments
    ADD CONSTRAINT tournaments_pkey PRIMARY KEY (id);


--
-- Name: transport_routes transport_routes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.transport_routes
    ADD CONSTRAINT transport_routes_pkey PRIMARY KEY (id);


--
-- Name: matches uq_matches_tournament_number; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.matches
    ADD CONSTRAINT uq_matches_tournament_number UNIQUE (tournament_id, match_number);


--
-- Name: team_standings uq_standings_tournament_team; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.team_standings
    ADD CONSTRAINT uq_standings_tournament_team UNIQUE (tournament_id, team_id);


--
-- Name: teams uq_teams_tournament_name; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.teams
    ADD CONSTRAINT uq_teams_tournament_name UNIQUE (tournament_id, name);


--
-- Name: teams uq_teams_tournament_seed; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.teams
    ADD CONSTRAINT uq_teams_tournament_seed UNIQUE (tournament_id, seed_number);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: venues venues_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.venues
    ADD CONSTRAINT venues_pkey PRIMARY KEY (id);


--
-- Name: ix_announcements_feed; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_announcements_feed ON public.announcements USING btree (is_published, is_pinned, published_at);


--
-- Name: ix_audit_logs_action; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_audit_logs_action ON public.audit_logs USING btree (action);


--
-- Name: ix_audit_logs_entity_time; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_audit_logs_entity_time ON public.audit_logs USING btree (entity_type, entity_id, created_at);


--
-- Name: ix_contacts_category_order; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_contacts_category_order ON public.contacts USING btree (category, display_order);


--
-- Name: ix_feedback_status_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_feedback_status_created ON public.feedback_submissions USING btree (status, created_at);


--
-- Name: ix_food_spots_category; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_food_spots_category ON public.food_spots USING btree (category, display_order);


--
-- Name: ix_gallery_category_order; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_gallery_category_order ON public.gallery_items USING btree (category, display_order, created_at);


--
-- Name: ix_matches_schedule_lookup; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_matches_schedule_lookup ON public.matches USING btree (tournament_id, scheduled_date, session, match_number);


--
-- Name: ix_matches_source1; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_matches_source1 ON public.matches USING btree (source_match1_id);


--
-- Name: ix_matches_source2; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_matches_source2 ON public.matches USING btree (source_match2_id);


--
-- Name: ix_matches_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_matches_status ON public.matches USING btree (tournament_id, status, scheduled_date);


--
-- Name: ix_refresh_tokens_family; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_refresh_tokens_family ON public.refresh_tokens USING btree (family_id);


--
-- Name: ix_refresh_tokens_user_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_refresh_tokens_user_active ON public.refresh_tokens USING btree (user_id);


--
-- Name: ix_rule_sections_slug; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ix_rule_sections_slug ON public.rule_sections USING btree (slug);


--
-- Name: ix_standings_leaderboard; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_standings_leaderboard ON public.team_standings USING btree (tournament_id, points, nrr, won);


--
-- Name: ix_teams_pool_seed; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_teams_pool_seed ON public.teams USING btree (tournament_id, pool, seed_number);


--
-- Name: ix_tournaments_slug; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ix_tournaments_slug ON public.tournaments USING btree (slug);


--
-- Name: ix_users_email; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ix_users_email ON public.users USING btree (email);


--
-- Name: ix_venues_code; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ix_venues_code ON public.venues USING btree (code);


--
-- Name: uq_matches_active_venue_slot; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_matches_active_venue_slot ON public.matches USING btree (venue_id, scheduled_date, session) WHERE ((venue_id IS NOT NULL) AND ((status)::text <> ALL ((ARRAY['ABANDONED'::character varying, 'SCRATCHED'::character varying])::text[])));


--
-- Name: announcements announcements_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.announcements
    ADD CONSTRAINT announcements_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: audit_logs audit_logs_actor_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_actor_user_id_fkey FOREIGN KEY (actor_user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: feedback_submissions feedback_submissions_resolved_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.feedback_submissions
    ADD CONSTRAINT feedback_submissions_resolved_by_fkey FOREIGN KEY (resolved_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: gallery_items gallery_items_match_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gallery_items
    ADD CONSTRAINT gallery_items_match_id_fkey FOREIGN KEY (match_id) REFERENCES public.matches(id) ON DELETE SET NULL;


--
-- Name: gallery_items gallery_items_uploaded_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gallery_items
    ADD CONSTRAINT gallery_items_uploaded_by_fkey FOREIGN KEY (uploaded_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: matches matches_source_match1_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.matches
    ADD CONSTRAINT matches_source_match1_id_fkey FOREIGN KEY (source_match1_id) REFERENCES public.matches(id) ON DELETE RESTRICT;


--
-- Name: matches matches_source_match2_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.matches
    ADD CONSTRAINT matches_source_match2_id_fkey FOREIGN KEY (source_match2_id) REFERENCES public.matches(id) ON DELETE RESTRICT;


--
-- Name: matches matches_team1_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.matches
    ADD CONSTRAINT matches_team1_id_fkey FOREIGN KEY (team1_id) REFERENCES public.teams(id) ON DELETE RESTRICT;


--
-- Name: matches matches_team2_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.matches
    ADD CONSTRAINT matches_team2_id_fkey FOREIGN KEY (team2_id) REFERENCES public.teams(id) ON DELETE RESTRICT;


--
-- Name: matches matches_winner_team_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.matches
    ADD CONSTRAINT matches_winner_team_id_fkey FOREIGN KEY (winner_team_id) REFERENCES public.teams(id) ON DELETE RESTRICT;


--
-- Name: refresh_tokens refresh_tokens_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: team_standings team_standings_team_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.team_standings
    ADD CONSTRAINT team_standings_team_id_fkey FOREIGN KEY (team_id) REFERENCES public.teams(id) ON DELETE CASCADE;


--
-- Name: team_standings team_standings_tournament_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.team_standings
    ADD CONSTRAINT team_standings_tournament_id_fkey FOREIGN KEY (tournament_id) REFERENCES public.tournaments(id) ON DELETE RESTRICT;


--
-- PostgreSQL database dump complete
--

\unrestrict QEF9bihd9cvQwlU898D335j3REQCP5kgun2SmdResp5mqmQKpG7CMdiUXidjFJd

