# 06 — REST & Real-Time API Specification (`/api/v1`)

## 1. API Design Standards & Response Envelopes

All business endpoints are versioned under `/api/v1`. Infrastructure probes live at `/health/live` and `/health/ready`.

### 1.1 Standard Success Envelope
```json
{
  "data": { "...": "resource or array of resources" },
  "meta": {
    "request_id": "req_01JEY9K2M3Q4R5S6T7V8W9X0YZ",
    "pagination": {
      "total": 142,
      "limit": 50,
      "offset": 0,
      "has_more": true
    }
  }
}
```
*(For non-paginated single-resource responses, `meta.pagination` is omitted.)*

### 1.2 Centralized Error Envelope
Every `4xx` and `5xx` error (including FastAPI `RequestValidationError`, HTTP exceptions, and database constraint conflicts) is normalized by centralized exception handlers in `app/core/exceptions.py`:
```json
{
  "error": {
    "code": "CONCURRENT_MODIFICATION",
    "message": "Match #14 was modified by another official. Refresh and retry.",
    "details": {
      "expected_version": 2,
      "current_version": 3
    },
    "request_id": "req_01JEY9K2M3Q4R5S6T7V8W9X0YZ"
  }
}
```

### 1.3 Standard HTTP Status Codes & Error Codes

| HTTP Status | Standard `error.code` | When Returned |
|---|---|---|
| `200 OK` | — | Successful `GET`, `PATCH`, `POST /auth/login`, `POST /auth/refresh`. |
| `201 Created` | — | Successful resource creation (`POST`). |
| `204 No Content` | — | Successful `DELETE` or `POST /auth/logout`. |
| `304 Not Modified` | — | Client `If-None-Match` matches current resource `ETag`. |
| `400 Bad Request` | `MALFORMED_REQUEST` | Corrupt JSON, invalid query syntax, or unsupported multipart boundary. |
| `401 Unauthorized` | `AUTH_REQUIRED` / `TOKEN_EXPIRED` / `INVALID_CREDENTIALS` | Missing/expired JWT or invalid login/refresh credentials. |
| `403 Forbidden` | `INSUFFICIENT_PERMISSIONS` / `GROUND_SCOPE_VIOLATION` | Authenticated user lacks required role (`SCORER` attempting team deletion or wrong ground). |
| `404 Not Found` | `RESOURCE_NOT_FOUND` | Requested UUID or match number does not exist. |
| `409 Conflict` | `CONCURRENT_MODIFICATION` / `VENUE_SLOT_OCCUPIED` / `DOWNSTREAM_MATCH_LOCKED` / `DUPLICATE_RESOURCE` | Optimistic lock mismatch, ground double-booking, or editing completed upstream match after next round began. |
| `413 Payload Too Large` | `FILE_TOO_LARGE` | Uploaded photo exceeds `5 MB`. |
| `415 Unsupported Media Type` | `UNSUPPORTED_IMAGE_FORMAT` | Uploaded file magic bytes are not `image/jpeg`, `image/png`, or `image/webp`. |
| `422 Unprocessable Entity` | `VALIDATION_ERROR` | Pydantic field validation failure (e.g., invalid overs `19.7`, wickets `> 10`, `team1 == team2`). |
| `423 Locked` | `ACCOUNT_LOCKED` | 5 consecutive failed logins (15-minute server-side cooldown). |
| `429 Too Many Requests` | `RATE_LIMIT_EXCEEDED` | IP or user exceeded endpoint rate limit (includes `Retry-After` header). |
| `500 Internal Server Error` | `INTERNAL_ERROR` | Unhandled server error (stack trace logged internally, **never** exposed to client). |
| `503 Service Unavailable` | `DEPENDENCY_UNAVAILABLE` | Database unreachable or query exceeded `statement_timeout`. |

---

## 2. Complete Endpoint Catalog

### 2.1 Health & Real-Time Stream Endpoints

| Method & Path | Auth | Rate Limit | Purpose & DB Operations |
|---|---|---|---|
| `GET /health/live` | Public | Exempt (Internal/LB) | Shallow liveness check verifying Uvicorn event loop responsiveness (`200 {"status":"alive"}`). Zero DB queries. |
| `GET /health/ready` | Public | `60/min` | Deep readiness check executing `SELECT 1` on PostgreSQL and `PING` on Redis (`200` or `503`). |
| `GET /api/v1/events/stream` | Public | `20 conn/min/IP` | **Server-Sent Events (`text/event-stream`)** stream pushing `match.updated`, `match.completed`, `bracket.advanced`, and `announcement.published` events with `15s` keep-alive heartbeats. |

---

### 2.2 Authentication & Staff User Management (`/api/v1/auth`, `/api/v1/users`)

| Method & Path | Auth / Role | Rate Limit | Request / Query Schema | Response (`2xx`) | DB Operations & Validation |
|---|---|---|---|---|---|
| `POST /api/v1/auth/login` | Public | `5/min/IP` | `{ email: EmailStr, password: str (8..128) }` | `200`: `{ access_token, token_type: "bearer", expires_in: 900, user: UserDTO }` + `HttpOnly` refresh cookie | Reads `users`; checks `locked_until`; verifies Argon2id in threadpool; inserts `refresh_tokens` + `audit_logs`. |
| `POST /api/v1/auth/refresh` | Refresh Cookie / Header | `15/min/IP` | Cookie `sziu_refresh_token` (or `{ refresh_token }` header for Capacitor mobile) | `200`: `{ access_token, expires_in: 900 }` + rotated cookie | `SELECT ... FOR UPDATE` on `refresh_tokens`; revokes entire `family_id` on reuse; issues rotated token. |
| `POST /api/v1/auth/logout` | Authenticated (or Cookie) | `30/min` | Cookie / Bearer JWT | `204 No Content` (clears cookie) | Sets `revoked_at = now()` on active token family; writes `audit_logs`. |
| `GET /api/v1/users/me` | Any Staff Role | `60/min` | — | `200`: `UserDTO` (`id, email, full_name, role, assigned_venue_id`) | Reads current authenticated user profile. |
| `GET /api/v1/users` | `SUPER_ADMIN` | `60/min` | `?role=&is_active=&limit=50&offset=0` | `200`: Paginated `UserDTO[]` | Lists scorer & admin accounts. |
| `POST /api/v1/users` | `SUPER_ADMIN` | `20/min` | `{ email, full_name, password, role, assigned_venue_id? }` | `201`: `UserDTO` | Enforces strong password policy (>=12 chars); hashes via Argon2id; inserts `users` + `audit_logs`. |
| `PATCH /api/v1/users/{id}` | `SUPER_ADMIN` | `20/min` | `{ full_name?, role?, assigned_venue_id?, is_active?, password? }` | `200`: `UserDTO` | Updates user; revokes active `refresh_tokens` if deactivated or password changed. |

---

### 2.3 Tournament Metadata, Teams & Rosters (`/api/v1/tournament`, `/api/v1/teams`)

| Method & Path | Auth / Role | Rate Limit | Request / Query Schema | Response (`2xx`) | DB Operations & Validation |
|---|---|---|---|---|---|
| `GET /api/v1/tournament/current` | Public | `120/min/IP` | — | `200`: `TournamentSummaryDTO` (dates, countdown, total_teams: 142, state_breakdown, whatsapp_url, overs_by_stage) | Cached `300s`; aggregates `teams` state counts + active `tournaments` row. Consumed by `Index.tsx`, `AboutSection.tsx`, `CountdownTimer.tsx`, `TournamentStats.tsx`. |
| `GET /api/v1/teams` | Public | `120/min/IP` | `?q=&pool=A\|B\|C\|D&state=&limit=200&offset=0&sort=seed_number` | `200`: Paginated `TeamSummaryDTO[]` (includes `player_count`) | Uses `ix_teams_pool_seed` or `pg_trgm` `ILIKE` search; supports `ETag`. Consumed by `Teams.tsx`, `FixturesView.tsx`, `ManageTeams.tsx`, `ManageMatches.tsx`. |
| `GET /api/v1/teams/{id}` | Public | `120/min/IP` | — | `200`: `TeamDetailDTO` (includes `players[]` & `standing`) | `SELECT` with `selectinload(Team.players)` and `joinedload(Team.standing)`. |
| `POST /api/v1/teams` | `TOURNAMENT_ADMIN`+ | `30/min` | `{ seed_number, name, short_name, pool, state_name?, captain_name?, manager_name?, manager_phone?, coach_name?, logo_url?, players?: PlayerInput[] }` | `201`: `TeamDetailDTO` | Inserts `teams`, `team_players`, and zeroed `team_standings` atomically + `audit_logs`. |
| `PATCH /api/v1/teams/{id}` | `TOURNAMENT_ADMIN`+ | `30/min` | Partial team fields + optional `players?: PlayerInput[]` | `200`: `TeamDetailDTO` | Updates team metadata and syncs `team_players` roster atomically + `audit_logs`. |
| `DELETE /api/v1/teams/{id}` | `SUPER_ADMIN` | `10/min` | — | `204 No Content` | `ON DELETE RESTRICT` blocks deletion with `409 Conflict` if team is referenced by any scheduled match. |

---

### 2.4 Matches, Live Scoring, Bracket & Standings (`/api/v1/matches`, `/api/v1/standings`)

| Method & Path | Auth / Role | Rate Limit | Request / Query Schema | Response (`2xx`) | DB Operations & Validation |
|---|---|---|---|---|---|
| `GET /api/v1/matches` | Public | `180/min/IP` | `?date=2026-12-17&session=FN\|AN&status=UPCOMING\|LIVE\|COMPLETED&pool=A..D&stage=&team_id=&venue_id=&limit=200&offset=0` | `200`: Paginated `MatchDTO[]` (with resolved team names, pool badges, venue name/map_link, scores, `version`) | Eager-loads `team1`, `team2`, `venue`; cached `10s` + `ETag`. Consumed by `Schedule.tsx`, `MatchTimeView.tsx`, `MatchScheduleTable.tsx`, `Results.tsx`, `ManageMatches.tsx`. |
| `GET /api/v1/matches/{id_or_number}` | Public | `180/min/IP` | Path accepts UUID or integer `match_number` (`1..142`) | `200`: `MatchDetailDTO` | Supports `/match/1` URL structure in `MatchDetails.tsx` directly without breaking existing links! |
| `POST /api/v1/matches` | `TOURNAMENT_ADMIN`+ | `30/min` | `{ match_number, stage, scheduled_date, session, scheduled_time?, overs_per_side, venue_id?, team1_id?, team2_id?, source_match1_id?, source_match1_outcome?, source_match2_id?, source_match2_outcome? }` | `201`: `MatchDetailDTO` | Enforces `team1_id != team2_id` and partial unique ground slot index. |
| `PATCH /api/v1/matches/{id}` | `TOURNAMENT_ADMIN`+ | `60/min` | `{ scheduled_date?, session?, scheduled_time?, venue_id?, overs_per_side?, team1_id?, team2_id?, version: int }` | `200`: `MatchDetailDTO` | Daily ground (`G1`–`G13`) & schedule assignment with optimistic `version` check; emits `match.updated` SSE. |
| `PATCH /api/v1/matches/{id}/score` | `SCORER`, `TOURNAMENT_ADMIN`+ | `60/min` | `{ status: "UPCOMING"\|"LIVE"\|"COMPLETED"\|"ABANDONED"\|"SCRATCHED", team1_runs?, team1_wickets?, team1_overs?, team2_runs?, team2_wickets?, team2_overs?, winner_team_id?, result_type?, result_summary?, player_of_match?, version: int }` | `200`: `MatchScoreUpdateResponseDTO` (updated match + list of advanced downstream matches) | Verifies ground scope for `SCORER`; validates overs/wickets/winner; executes atomic `FOR UPDATE` bracket advancement + `team_standings` NRR recomputation + `audit_logs` + SSE broadcast. |
| `DELETE /api/v1/matches/{id}` | `SUPER_ADMIN` | `10/min` | — | `204 No Content` | Blocked (`409`) if referenced by downstream matches or `COMPLETED`. |
| `GET /api/v1/standings` | Public | `120/min/IP` | `?pool=A\|B\|C\|D` | `200`: `StandingRowDTO[]` (`position, team, pool, played, won, lost, tied, no_result, points, nrr`) | Indexed read from `team_standings` (`ORDER BY points DESC, nrr DESC`). Consumed by `Results.tsx`. |

---

### 2.5 Venues, Announcements & Gallery (`/api/v1/venues`, `/api/v1/announcements`, `/api/v1/gallery`)

| Method & Path | Auth / Role | Rate Limit | Request / Query Schema | Response (`2xx`) | Consuming Component |
|---|---|---|---|---|---|
| `GET /api/v1/venues` | Public | `120/min/IP` | `?include_reserve=true` | `200`: `VenueDTO[]` | `Venue.tsx`, `ManageVenues.tsx`, `ManageMatches.tsx` |
| `POST /api/v1/venues` | `TOURNAMENT_ADMIN`+ | `20/min` | `{ code, name, address, description?, distance_km?, map_link?, facilities?, rules?, is_reserve? }` | `201`: `VenueDTO` | `Venue.tsx` (inline admin), `ManageVenues.tsx` |
| `PATCH /api/v1/venues/{id}` | `TOURNAMENT_ADMIN`+ | `30/min` | Partial `VenueUpdateInput` | `200`: `VenueDTO` | `Venue.tsx`, `ManageVenues.tsx` |
| `POST /api/v1/venues/{id}/image` | `TOURNAMENT_ADMIN`+ | `15/min` | `multipart/form-data` (`file` <= 5 MB) | `200`: `VenueDTO` (new `image_url`) | `Venue.tsx` photo upload (fixes `venue_images` reset bug!) |
| `DELETE /api/v1/venues/{id}` | `TOURNAMENT_ADMIN`+ | `10/min` | — | `204 No Content` | `Venue.tsx`, `ManageVenues.tsx` |
| `GET /api/v1/announcements` | Public | `120/min/IP` | `?type=info\|important\|update&limit=20&offset=0` | `200`: Paginated `AnnouncementDTO[]` | `AnnouncementCard.tsx` (`/`), `Notifications.tsx`, `ManageAnnouncements.tsx` |
| `POST /api/v1/announcements` | `TOURNAMENT_ADMIN`+ | `20/min` | `{ title, message, announcement_type, is_pinned? }` | `201`: `AnnouncementDTO` (pushes SSE `announcement.published`) | `ManageAnnouncements.tsx` |
| `PATCH /api/v1/announcements/{id}` | `TOURNAMENT_ADMIN`+ | `20/min` | `{ title?, message?, announcement_type?, is_pinned?, is_published? }` | `200`: `AnnouncementDTO` | `ManageAnnouncements.tsx` |
| `DELETE /api/v1/announcements/{id}` | `TOURNAMENT_ADMIN`+ | `20/min` | — | `204 No Content` | `ManageAnnouncements.tsx` |
| `GET /api/v1/gallery` | Public | `120/min/IP` | `?category=opening\|matches\|awards&limit=24&offset=0` | `200`: Paginated `GalleryItemDTO[]` | `Gallery.tsx`, `ManageGallery.tsx` |
| `POST /api/v1/gallery` | `TOURNAMENT_ADMIN`+ | `15/min` | `multipart/form-data` (`file`, `category`, `caption`, `match_id?`) | `201`: `GalleryItemDTO` (`image_url`, `thumbnail_url`) | `ManageGallery.tsx` |
| `DELETE /api/v1/gallery/{id}` | `TOURNAMENT_ADMIN`+ | `20/min` | — | `204 No Content` (removes DB row + schedules media cleanup) | `ManageGallery.tsx` |

---

### 2.6 Logistics, Content, Feedback & Audit (`/api/v1/logistics/*`, `/api/v1/content/*`, `/api/v1/feedback`, `/api/v1/audit-logs`)

| Method & Path | Auth / Role | Rate Limit | Purpose | Consuming Component |
|---|---|---|---|---|
| `GET /api/v1/logistics/accommodations` | Public | `120/min/IP` | List hostels & manager accommodations (+ CRUD `POST`, `PATCH /{id}`, `DELETE /{id}` for `TOURNAMENT_ADMIN`+). | `Accommodation.tsx`, `AccommodationManager` (`ContentManagers.tsx`) |
| `GET /api/v1/logistics/food-spots` | Public | `120/min/IP` | List official meals & nearby cafes (`?category=OFFICIAL_MEAL\|NEARBY_RESTAURANT`) (+ Admin CRUD). | `Food.tsx`, `FoodManager` (`ContentManagers.tsx`) |
| `GET /api/v1/logistics/transport` | Public | `120/min/IP` | List station pickups & campus shuttle info (+ Admin CRUD). | `Transport.tsx`, `TransportManager` (`ContentManagers.tsx`) |
| `GET /api/v1/logistics/contacts` | Public | `120/min/IP` | List contacts filtered by `?category=` (`PATRON`, `ORGANIZING_COMMITTEE`, `FUNCTIONAL_COMMITTEE`, `SUPPORT`, `EMERGENCY`, `AMBULANCE`, `HOSPITAL`) (+ Admin CRUD). | `Contacts.tsx`, `Emergency.tsx`, `Committee.tsx`, `Accommodation.tsx`, `Transport.tsx` |
| `GET /api/v1/content/rules` | Public | `120/min/IP` | List ordered AIU rule accordion sections (+ `PATCH /api/v1/content/rules/{slug}` for `TOURNAMENT_ADMIN`+). | `Rules.tsx` |
| `GET /api/v1/content/quick-links` | Public | `120/min/IP` | List ordered Home quick links & organizer cards (+ `PATCH /api/v1/content/quick-links/{id}` for `TOURNAMENT_ADMIN`+). | `TournamentQuickLinks.tsx`, `ManageQuickLinks.tsx` |
| `GET /api/v1/content/places` | Public | `120/min/IP` | List tourist attractions around Tiruchengode/Erode/Salem/Namakkal (+ Admin CRUD). | `Discover.tsx` |
| `POST /api/v1/feedback` | **Public** | **`5/10min/IP`** | Submit participant feedback/support inquiry (`name`, `role`, `message`) with `Idempotency-Key`. | `Feedback.tsx` |
| `GET /api/v1/feedback` | `TOURNAMENT_ADMIN`+ | `60/min` | Paginated admin inbox (`?status=NEW\|IN_REVIEW\|RESOLVED\|SPAM&role=&limit=50&offset=0`). | `ManageFeedback.tsx` |
| `PATCH /api/v1/feedback/{id}` | `TOURNAMENT_ADMIN`+ | `30/min` | Update feedback triage `status` & `admin_notes`. | `ManageFeedback.tsx` |
| `GET /api/v1/audit-logs` | `SUPER_ADMIN` | `30/min` | Filterable immutable audit trail (`?entity_type=&actor_user_id=&limit=50&offset=0`). | Admin Dashboard / Security Audit |

---

## 3. Complete API Integration Matrix

| Frontend Feature / View | API Endpoint | Method | Database Table(s) | Permission |
|---|---|---|---|---|
| Home Tournament Stats & Countdown | `/api/v1/tournament/current` | `GET` | `tournaments`, `teams` | `PUBLIC` |
| Home Quick Access Grid | `/api/v1/content/quick-links` | `GET` | `quick_links` | `PUBLIC` |
| Home Alert Banner & `/notifications` | `/api/v1/announcements` | `GET` | `announcements` | `PUBLIC` |
| Live Score & Alert Stream | `/api/v1/events/stream` | `GET` (SSE) | Redis Pub/Sub (`matches`, `announcements`) | `PUBLIC` |
| Schedule Matrix, Match Time & Upcoming | `/api/v1/matches` | `GET` | `matches`, `teams`, `venues` | `PUBLIC` |
| Pools A–D Seeded Team View | `/api/v1/teams?pool=...` | `GET` | `teams` | `PUBLIC` |
| Match Detail Page (`/match/:id`) | `/api/v1/matches/{id_or_number}` | `GET` | `matches`, `teams`, `venues` | `PUBLIC` |
| Results Tab (Completed Matches) | `/api/v1/matches?status=COMPLETED` | `GET` | `matches`, `teams`, `venues` | `PUBLIC` |
| Points Table Tab | `/api/v1/standings` | `GET` | `team_standings`, `teams` | `PUBLIC` |
| Participating Teams Search (`/teams`) | `/api/v1/teams?q=...` | `GET` | `teams`, `team_players` | `PUBLIC` |
| Venue Directory (`/venue`) | `/api/v1/venues` | `GET` | `venues` | `PUBLIC` |
| Accommodation Guide (`/accommodation`) | `/api/v1/logistics/accommodations` | `GET` | `accommodations` | `PUBLIC` |
| Food & Dining Guide (`/food`) | `/api/v1/logistics/food-spots` | `GET` | `food_spots` | `PUBLIC` |
| Transport Guide (`/transport`) | `/api/v1/logistics/transport` | `GET` | `transport_routes` | `PUBLIC` |
| Contacts, Committee & Emergency | `/api/v1/logistics/contacts` | `GET` | `contacts` | `PUBLIC` |
| Rules & Guidelines (`/rules`) | `/api/v1/content/rules` | `GET` | `rule_sections` | `PUBLIC` |
| Tourist Spots (`/discover`) | `/api/v1/content/places` | `GET` | `tourist_places` | `PUBLIC` |
| Photo Gallery (`/gallery`) | `/api/v1/gallery?category=...` | `GET` | `gallery_items` | `PUBLIC` |
| Participant Feedback Form (`/feedback`) | `/api/v1/feedback` | `POST` | `feedback_submissions` | `PUBLIC` (Rate-limited) |
| Staff Login (`/admin/login`) | `/api/v1/auth/login` | `POST` | `users`, `refresh_tokens`, `audit_logs` | `PUBLIC` (Rate-limited) |
| Silent Token Refresh | `/api/v1/auth/refresh` | `POST` | `refresh_tokens`, `users` | Refresh Token |
| Admin / Scorer Live Score Entry | `/api/v1/matches/{id}/score` | `PATCH` | `matches`, `team_standings`, `audit_logs` | `SCORER`, `TOURNAMENT_ADMIN`, `SUPER_ADMIN` |
| Admin Schedule / Ground Assignment | `/api/v1/matches`, `/api/v1/matches/{id}` | `POST`, `PATCH` | `matches`, `audit_logs` | `TOURNAMENT_ADMIN`, `SUPER_ADMIN` |
| Admin Team & Roster Editor | `/api/v1/teams`, `/api/v1/teams/{id}` | `POST`, `PATCH`, `DELETE` | `teams`, `team_players`, `audit_logs` | `TOURNAMENT_ADMIN`, `SUPER_ADMIN` |
| Admin Venue & Ground Photo Editor | `/api/v1/venues*` | `POST`, `PATCH`, `DELETE` | `venues`, `audit_logs` | `TOURNAMENT_ADMIN`, `SUPER_ADMIN` |
| Admin Announcements Manager | `/api/v1/announcements*` | `POST`, `PATCH`, `DELETE` | `announcements`, `audit_logs` | `TOURNAMENT_ADMIN`, `SUPER_ADMIN` |
| Admin Photo Gallery Upload | `/api/v1/gallery*` | `POST`, `DELETE` | `gallery_items`, `audit_logs` | `TOURNAMENT_ADMIN`, `SUPER_ADMIN` |
| Admin Rules Inline Editor | `/api/v1/content/rules/{slug}` | `PATCH` | `rule_sections`, `audit_logs` | `TOURNAMENT_ADMIN`, `SUPER_ADMIN` |
| Admin Quick Links & Logistics Drawers | `/api/v1/content/quick-links/*`, `/api/v1/logistics/*` | `POST`, `PATCH`, `DELETE` | `quick_links`, `accommodations`, `food_spots`, `transport_routes`, `audit_logs` | `TOURNAMENT_ADMIN`, `SUPER_ADMIN` |
| Admin Feedback Triage Inbox | `/api/v1/feedback`, `/api/v1/feedback/{id}` | `GET`, `PATCH` | `feedback_submissions`, `audit_logs` | `TOURNAMENT_ADMIN`, `SUPER_ADMIN` |

---

## 4. OpenAPI 3.1 Configuration & Concrete Payload Examples

- **OpenAPI Docs Security:** FastAPI auto-generates OpenAPI 3.1 JSON (`/api/v1/openapi.json`) and Swagger UI (`/api/v1/docs`). In `ENVIRONMENT=production`, `/docs` and `/redoc` are disabled by default (or gated behind `SUPER_ADMIN` auth) while committed OpenAPI snapshots generate TypeScript types for the frontend.

### Example: `PATCH /api/v1/matches/1/score`

**Request:**
```http
PATCH /api/v1/matches/0193a8f0-4b2c-7e10-9a11-001122334455/score HTTP/1.1
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: application/json

{
  "status": "COMPLETED",
  "team1_runs": 148,
  "team1_wickets": 7,
  "team1_overs": "20.0",
  "team2_runs": 152,
  "team2_wickets": 4,
  "team2_overs": "18.4",
  "winner_team_id": "0193a8e9-1111-7000-8000-000000000006",
  "result_type": "NORMAL",
  "result_summary": "ANNAMALAI UNIVERSITY won by 6 wickets",
  "player_of_match": "R. Karthikeyan",
  "version": 2
}
```

**Response (`200 OK`):**
```json
{
  "data": {
    "match": {
      "id": "0193a8f0-4b2c-7e10-9a11-001122334455",
      "match_number": 1,
      "stage": "POOL",
      "scheduled_date": "2026-12-17",
      "session": "FN",
      "session_label": "Morning",
      "session_time": "8:00 AM - 11:00 AM",
      "overs_per_side": 20,
      "venue": {
        "id": "0193a8e0-0000-7000-8000-000000000001",
        "code": "G1",
        "name": "Ground 1 (The Wonderland)"
      },
      "team1": {
        "id": "0193a8e9-1111-7000-8000-000000000005",
        "seed_number": 5,
        "name": "MANDYA UNIVERSITY KARNATAKA",
        "short_name": "MUK",
        "pool": "A"
      },
      "team2": {
        "id": "0193a8e9-1111-7000-8000-000000000006",
        "seed_number": 6,
        "name": "ANNAMALAI UNIVERSITY",
        "short_name": "AU",
        "pool": "A"
      },
      "status": "COMPLETED",
      "team1_score_display": "148/7 (20.0)",
      "team2_score_display": "152/4 (18.4)",
      "winner_team_id": "0193a8e9-1111-7000-8000-000000000006",
      "result_summary": "ANNAMALAI UNIVERSITY won by 6 wickets",
      "player_of_match": "R. Karthikeyan",
      "version": 3
    },
    "advanced_downstream_matches": [
      {
        "match_number": 27,
        "slot_updated": "team2",
        "resolved_team_name": "ANNAMALAI UNIVERSITY"
      }
    ]
  },
  "meta": {
    "request_id": "req_01JEY9K2M3Q4R5S6T7V8W9X0YZ"
  }
}
```
