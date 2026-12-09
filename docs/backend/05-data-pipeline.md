# 05 — Data Pipeline and Data Workflow

## 1. End-to-End Data Lifecycle Overview

Every piece of tournament data follows a deterministic, observable lifecycle from initial ingestion (static seeding or administrative input) through multi-tier validation, ACID storage, read-through caching, real-time SSE fan-out, and client state hydration.

---

## 2. Write Pipeline Architecture

```mermaid
flowchart TD
    UI["Frontend Action (Scorer / Admin / Feedback Form)"] --> Req["HTTP POST / PATCH / DELETE (+ Authorization & Idempotency-Key)"]
    Req --> MW["Middleware: Correlation ID + IP/User Rate Limit + Body Size Guard"]
    MW --> Idemp{"Idempotency-Key Seen in Redis?"}
    Idemp -->|Yes| Replay["Replay Cached HTTP Response"]
    Idemp -->|No| Auth["JWT Signature & RBAC / Ground Scope Check"]
    Auth --> SchemaVal["Pydantic v2 Input Validation & Normalization"]
    SchemaVal --> BizVal["Service Layer: Domain Rules (State Machine, Bracket Lock, Overs/Wickets)"]
    BizVal --> TxBegin["Begin AsyncSession Transaction"]
    TxBegin --> LockAndWrite["Repository: Optimistic Version Check / SELECT FOR UPDATE + Insert/Update + AuditLog"]
    LockAndWrite --> Integrity{"DB Constraints & Version Match?"}
    Integrity -->|Failure| Rollback["await session.rollback() -> Structured 409 / 422 Error"]
    Integrity -->|Success| Commit["await session.commit()"]
    Commit --> PostCommit["Post-Commit: Delete Stale Redis Keys + Store Idempotency Result + Publish SSE Event"]
    PostCommit --> Resp["Return 200 / 201 JSON Envelope + Updated ETag"]
    Resp --> ClientSync["React Query Mutation onSuccess + SSE Listeners Auto-Refresh"]
```

### Detailed Write Pipeline Stages
1. **Data Ingestion & Perimeter Guards:**
   - Nginx caps payloads (`6 MB` for `/api/v1/gallery` multipart uploads; `64 KB` for JSON API routes).
   - Rate-limit middleware checks sliding-window quotas (e.g., `5 req/10 min` per IP on public `/api/v1/feedback`; `5 attempts/min` on `/api/v1/auth/login`).
2. **Pydantic v2 Syntactic & Structural Validation:**
   - All request models set `model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)`.
   - Validates types, string lengths, enum membership, Cricket overs notation (`Decimal` where fractional balls `.0` to `.5` are valid—rejecting `.6` or `.7`!), URL scheme whitelisting (`https://` only for `map_link`), and numeric ranges.
3. **Domain Business Logic Transformation & Validation:**
   - **Cricket Overs Conversion:** Converts display overs `19.3` (19 overs, 3 balls) into exact mathematical overs `19 + 3/6 = 19.5` for accurate AIU/ICC Net Run Rate calculation, and enforces all-out rule (`if wickets == 10: effective_overs = match.overs_per_side`).
   - **Match State Machine Guard:** Enforces valid transitions (`UPCOMING -> LIVE -> COMPLETED`, `UPCOMING -> SCRATCHED/ABANDONED`, `LIVE -> ABANDONED`) and blocks editing upstream winners if a downstream knockout match has already started.
   - **Image Transformation (`Gallery` / `Venue`):** Verifies magic bytes (`JPEG`, `PNG`, `WEBP` — **explicitly blocking `SVG` to prevent Stored XSS**), strips GPS/EXIF metadata, re-encodes via Pillow in a worker threadpool to max `1600px` WebP + `400px` WebP thumbnail.
4. **Transactional Persistence & Rollback Guarantees:**
   - Domain table writes, downstream bracket updates, standings recalculations, and `audit_logs` rows execute inside a single `AsyncSession` transaction.
   - Any unhandled exception, `IntegrityError`, or optimistic version mismatch triggers `await session.rollback()`, guaranteeing **zero partial writes** (for media uploads, an orphaned storage object cleanup hook deletes the uploaded file if the DB commit fails).

---

## 3. Read Pipeline & Cache Consistency Architecture

```mermaid
flowchart TD
    Client["Frontend React Query / Capacitor App"] --> ReadReq["GET /api/v1/matches (+ If-None-Match: W/'etag')"]
    ReadReq --> CacheLookup["Redis Cache Lookup (e.g. tournament:active:matches:v)"]
    CacheLookup -->|Cache Hit| ETagCheck{"Matches Client If-None-Match?"}
    ETagCheck -->|Yes| NotMod["Return 304 Not Modified (0 Byte Body)"]
    ETagCheck -->|No| FastResp["Return 200 OK Cached JSON (<2 ms)"]
    CacheLookup -->|Cache Miss| SingleFlight["Acquire Per-Key Async Lock (Stampede Prevention)"]
    SingleFlight --> PGQuery["PostgreSQL Parameterized Query (Eager JOINs, Indexed Sort)"]
    PGQuery --> Serialize["Pydantic DTO Serialization + Compute ETag Hash"]
    Serialize --> CacheSet["Populate Redis Cache with Domain TTL"]
    CacheSet --> FullResp["Return 200 OK JSON + Cache-Control + ETag"]
```

### Cache TTL & Invalidation Policy

| Dataset | Redis Key Namespace | TTL | Invalidation Trigger |
|---|---|---|---|
| **Live & Scheduled Matches** | `cache:v1:matches:list:{hash}` | `10s` (Live) / `60s` (Idle) | Deleted immediately upon any `POST`/`PATCH`/`DELETE` on `/api/v1/matches*`. |
| **Single Match Detail** | `cache:v1:matches:detail:{id}` | `10s` | Deleted on match update or upstream bracket advancement affecting `{id}`. |
| **Points Table / Standings** | `cache:v1:standings:{tournament_id}` | `60s` | Deleted whenever a match transitions to/from `COMPLETED`. |
| **Teams, Venues, Rules, Logistics** | `cache:v1:{module}:list` | `300s` (5 min) | Deleted immediately upon admin CRUD in the corresponding module. |
| **Announcements Feed** | `cache:v1:announcements:active` | `30s` | Deleted immediately when an announcement is published, pinned, or deleted. |

- **Cache Consistency Pattern:** **Cache-Aside (Lazy Loading) + Explicit Write-Invalidate + Short Safety TTL**. Never use dual-write cache updates (which suffer from out-of-order write races); instead, **delete** the cache key *after* PostgreSQL `COMMIT` succeeds and let the next reader populate fresh state under an `asyncio.Lock` single-flight guard (preventing cache stampedes at 10k–50k CCU).

---

## 4. Retry Mechanisms, Idempotency & Background Processing

### 4.1 Client & Server Retry Policy
- **Safe Reads (`GET`):** Client retries up to `2` times with exponential backoff + jitter (`300ms`, `900ms`) on network timeout or `502`/`503`/`504`. Never retry `4xx` responses (except `401` after single token refresh).
- **Idempotent Mutations (`POST` / `PATCH`):**
  - `POST /api/v1/feedback`, `POST /api/v1/announcements`, `POST /api/v1/matches`: Client attaches `Idempotency-Key: <uuid-v4>`. Server stores `(user_or_ip, key) -> {request_hash, status_code, body}` in Redis for `24h`. Safe to retry once on network drop.
  - `PATCH /api/v1/matches/{id}/score`: Naturally guarded by `version: int` optimistic concurrency control—a duplicate retry with the old `version` either matches the idempotency key or cleanly returns `409 Conflict` with the already-applied state.

### 4.2 Background Processing Scope
- **In-Process `run_in_threadpool` (Synchronous to Request):** Argon2id verify (~50 ms) and Pillow WebP thumbnail creation (~80 ms for <=5 MB upload) complete before returning `201 Created` so the admin immediately sees the live thumbnail URL.
- **FastAPI `BackgroundTasks` (Post-Response Non-Critical Work):** Pruning expired `refresh_tokens`, cleaning up superseded media files on object storage after a venue photo replacement, and emitting optional webhook/WhatsApp summary notifications.

---

## 5. Static Source Data Migration Pipeline (`scripts/seed_tournament_2026.py`)

To unify the fragmented repository data without losing a single verified record, an **idempotent Python seeding script** (`UPSET` via PostgreSQL `INSERT ... ON CONFLICT DO UPDATE`) migrates all static sources into PostgreSQL in topological dependency order:

1. **`tournaments`:** Creates `"sziu-men-2026-27"` (*South Zone Inter-University Men's Cricket Tournament 2026–27*, `2026-12-17` to `2026-12-27`, countdown `2026-12-17T08:00:00+05:30`, overs `{ "POOL": 20, "PQ": 20, "QF": 30, "SF": 50, "LSF": 50, "FINALS": 50 }`).
2. **`venues`:** Seeds all 9 verified grounds from `src/pages/Venue.tsx` (`G1` Wonderland KSRCT through `G8` Kongu Engineering College + `RG1` Erode Sengunthar) plus placeholder ground slots `G9`–`G13` (required for Dec 17–18 13-match sessions per `TOURNAMENT_SOURCE_DATA.md`) ready for daily organizer updates.
3. **`teams` & `team_standings`:** Reads `source/scraped_fixtures_2026_27.json` + `src/data/mockData.ts` + state mappings to insert all **142 seeded universities** (`seed_number 1..142`, Pools `A`–`D`) and initializes 142 zeroed `team_standings` rows (eliminating the legacy Women's Cricket mock rows in `Results.tsx`).
4. **`matches` (Two-Pass DAG Seed):**
   - *Pass 1:* Inserts all **142 matches** from `src/data/scheduleData.ts` (`17 Dec 2026` to `27 Dec 2026`, `FN`/`AN`, stages `POOL`, `PQ`, `QF1..4`, `SF1..2`, `LSF`, `FINALS`), resolving concrete university names (`team1_id`, `team2_id`) for Round 1 & Quarter-Final seeded byes (`VTU, BELGAM`, `REVA UNIVERSITY`, `ANNA UNIVERSITY, CHENNAI`, `OSMANIA UNIVERSITY`).
   - *Pass 2:* Parses `"Winner of Match (\d+)"` and `"Loser of Match (\d+)"` strings to populate `source_match1_id`, `source_match1_outcome`, `source_match2_id`, `source_match2_outcome` foreign keys while retaining human-readable `team1_placeholder`/`team2_placeholder` labels!
5. **Logistics & Content Tables:** Seeds `accommodations` (5 houses from `Accommodation.tsx`), `food_spots` (4 official meals + 6 nearby cafes from `Food.tsx`), `transport_routes` (3 arrangements from `Transport.tsx`), `contacts` (patrons, organizing/functional committees, support, emergency, 2 ambulances, 5 hospitals from `Committee.tsx`, `Contacts.tsx`, `Emergency.tsx`), `rule_sections` (8 AIU rule sections from `Rules.tsx`), `tourist_places` (9 attractions from `Discover.tsx`), `quick_links` (12 primary + 3 organizer links from `TournamentQuickLinks.tsx`), and welcome `announcements`.

---

## 6. Critical Workflow Sequence Diagrams

### 6.1 Admin / Scorer Authentication & Rotating Token Refresh

```mermaid
sequenceDiagram
    actor Staff as Admin / Ground Scorer
    participant SPA as React SPA / Android App
    participant API as FastAPI Auth Module
    participant Redis as Redis Rate Limiter
    participant DB as PostgreSQL 16

    Staff->>SPA: Enter Email & Password
    SPA->>API: POST /api/v1/auth/login
    API->>Redis: Check IP sliding-window rate limit (5/min)
    API->>DB: SELECT user WHERE email = $1
    alt Account locked_until > now()
        API-->>SPA: 423 Locked (Retry-After)
    else Active account
        API->>API: run_in_threadpool(Argon2id.verify)
        alt Invalid password
            API->>DB: UPDATE users SET failed_login_attempts + 1 (lock if >= 5)
            API-->>SPA: 401 Unauthorized (INVALID_CREDENTIALS)
        else Valid password
            API->>DB: Reset failed_login_attempts, INSERT refresh_tokens (family_id) + audit_logs
            API-->>SPA: 200 OK (JWT access_token 15m + HttpOnly refresh_token cookie 7d)
        end
    end

    Note over SPA,API: 15 minutes later (Access Token Expired)
    SPA->>API: POST /api/v1/auth/refresh (HttpOnly Refresh Cookie)
    API->>DB: SELECT refresh_token WHERE token_hash = $1 FOR UPDATE
    alt Token already revoked (Replay / Theft Detected!)
        API->>DB: UPDATE refresh_tokens SET revoked_at = now() WHERE family_id = $2
        API-->>SPA: 401 Unauthorized ( Clear Session )
    else Valid unrevoked token
        API->>DB: Revoke current token, INSERT rotated refresh_token in same family_id
        API-->>SPA: 200 OK (New JWT access_token + Rotated HttpOnly Cookie)
    end
```

### 6.2 Live Match Completion, Atomic Knockout Bracket Advancement & SSE Push

```mermaid
sequenceDiagram
    actor Scorer as Ground Scorer
    participant AdminUI as Admin / Scorer UI
    participant API as FastAPI MatchService
    participant DB as PostgreSQL 16
    participant Redis as Redis Cache & Pub/Sub
    participant Viewers as Connected Spectators (SSE)

    Scorer->>AdminUI: Submit Final Score (Match #1, Winner: Annamalai Univ, version: 2)
    AdminUI->>API: PATCH /api/v1/matches/{id}/score (JWT + version=2)
    API->>API: Validate JWT Role (SCORER/ADMIN) & Cricket Score/Overs Rules
    API->>DB: BEGIN TRANSACTION
    API->>DB: SELECT Match #1 & Downstream Match #27 FOR UPDATE (ordered by match_number)
    alt Match #1.version != 2
        API->>DB: ROLLBACK
        API-->>AdminUI: 409 Conflict (CONCURRENT_MODIFICATION + latest state)
    else Version matches
        API->>DB: UPDATE Match #1 (status=COMPLETED, scores, winner_team_id, version=3)
        API->>DB: UPDATE Match #27 (SET team2_id = Annamalai Univ, version = version + 1)
        API->>DB: UPSERT team_standings for Mandya Univ & Annamalai Univ (Points + NRR)
        API->>DB: INSERT audit_logs (MATCH_COMPLETED & BRACKET_ADVANCED)
        API->>DB: COMMIT
        API->>Redis: DEL cache:v1:matches:* & cache:v1:standings:*
        API->>Redis: PUBLISH tournament:events {"type":"match.completed","matchNumber":1,"downstream":[27]}
        API-->>AdminUI: 200 OK (Updated Match #1 DTO, version=3)
        Redis-->>Viewers: SSE event: match.completed (Match #1 & #27)
        Viewers->>API: React Query auto-refetches / updates Schedule & Results cache
    end
```

### 6.3 Sanitized Gallery Photo Upload Workflow

```mermaid
sequenceDiagram
    actor Admin as Tournament Admin
    participant SPA as ManageGallery UI
    participant API as FastAPI GalleryService
    participant Pool as ThreadPool (Pillow)
    participant Store as Media Storage (Volume / S3)
    participant DB as PostgreSQL 16

    Admin->>SPA: Select Photo (JPG/PNG/WebP <= 5 MB) + Category + Caption
    SPA->>API: POST /api/v1/gallery (multipart/form-data, Bearer JWT)
    API->>API: Verify Role (TOURNAMENT_ADMIN) & Inspect Magic Bytes (Reject SVG/EXE)
    API->>Pool: Decode image, strip EXIF/GPS, encode 1600px WebP + 400px Thumb WebP
    Pool-->>API: Sanitized image bytes & dimensions
    API->>Store: Write full/{uuid}.webp & thumb/{uuid}.webp
    API->>DB: BEGIN -> INSERT gallery_items + INSERT audit_logs -> COMMIT
    alt DB Commit Fails
        API->>Store: Delete orphaned full/{uuid}.webp & thumb/{uuid}.webp
        API-->>SPA: 500 Internal Error (Safe Generic Code)
    else DB Commit Succeeds
        API-->>SPA: 201 Created (GalleryItem DTO with CDN/Media URLs)
    end
```

### 6.4 Public Feedback Submission with Rate Limiting & Idempotency

```mermaid
sequenceDiagram
    actor User as Player / Team Manager
    participant SPA as Feedback Page
    participant API as FastAPI FeedbackService
    participant Redis as Redis (Rate Limit & Idempotency)
    participant DB as PostgreSQL 16

    User->>SPA: Fill Name, Role, Message & Tap Submit
    SPA->>API: POST /api/v1/feedback (Idempotency-Key: uuid)
    API->>Redis: Check IP Rate Limit (Max 5 per 10 mins)
    alt Rate Limit Exceeded
        API-->>SPA: 429 Too Many Requests (Retry-After: 600)
    else Allowed
        API->>Redis: Check Idempotency-Key
        alt Duplicate Retry
            Redis-->>API: Cached 201 Payload
            API-->>SPA: 201 Created (Replayed, Zero Duplicate Row)
        else First Submission
            API->>API: Validate & Strip Control Chars, Hash Client IP (SHA-256 + Daily Salt)
            API->>DB: INSERT INTO feedback_submissions (status='NEW')
            API->>Redis: Cache Idempotency Response (TTL 24h)
            API-->>SPA: 201 Created (Confirmation ID & Timestamp)
        end
    end
```
