# 10 — Testing and Quality Assurance Strategy

## 1. Test Pyramid & Engineering Philosophy

To guarantee correctness under real tournament concurrency (13 simultaneous matches finishing across Erode/Namakkal districts while thousands of viewers watch live scores), **we never mock PostgreSQL with SQLite**. Every integration, transaction, migration, and concurrency test executes against a **real PostgreSQL 16 instance** (via Docker service container / `testcontainers-python`) so partial unique indexes, `SELECT ... FOR UPDATE`, `pg_trgm`, `JSONB`, and constraint checks behave identically to production.

```mermaid
flowchart TD
    E2E["End-to-End & Browser Tests (Playwright: Critical Admin, Scorer & Public Flows — ~10%)"]
    PerfSec["Performance (k6 Load/Spike/Stress/Soak) & Security / Chaos Suites"]
    Integ["API, PostgreSQL, Transaction & Concurrency Integration Tests (Pytest + HTTPX + Real PG16 — ~35%)"]
    Unit["Fast Isolated Domain Unit Tests (Bracket Engine, NRR Math, Validators, Auth Crypto — ~55%)"]

    Unit --> Integ
    Integ --> E2E
    Integ --> PerfSec
```

---

## 2. Comprehensive 15-Discipline Testing Matrix

### 2.1 Functional & Correctness Testing

| Testing Discipline | Tooling & Scope | Specific Tournament Scenarios Verified |
|---|---|---|
| **1. Unit Testing** | `pytest` (`tests/unit/`) | Cricket overs conversion (`19.3 -> 19.5`, rejecting `19.6`); AIU all-out NRR rule (10 wickets lost counts as full 20/30/50 overs); knockout DAG resolution (`Winner of Match 139` -> `FINALS`, `Loser of Match 139` -> `LSF`); Argon2id & JWT claim expiry; Pillow EXIF stripping. |
| **2. API Integration Testing** | `pytest-asyncio` + `httpx.AsyncClient(ASGITransport)` | Full request/response contract verification across all `/api/v1/*` endpoints, standard `{ data, meta }` and `{ error }` envelopes, `ETag` `304 Not Modified` caching, pagination (`limit`, `offset`, `has_more`), and filtering. |
| **3. PostgreSQL Integration Testing** | Ephemeral PostgreSQL 16 + Alembic (`tests/integration/`) | Verifies `alembic upgrade head` -> `downgrade base` -> `upgrade head` clean round-trip, `uq_matches_active_venue_slot` ground double-booking rejection, `ck_matches_distinct_teams`, `ck_standings_math`, and `seed_tournament_2026.py` idempotency (`142` teams, `142` matches). |
| **4. End-to-End (E2E) Testing** | Playwright (`e2e/`) | Full browser workflows: (a) Admin logs in -> assigns Ground G1 to Match #1 -> public `/schedule` immediately reflects G1; (b) Scorer completes Match #1 -> Match #27 auto-displays winner & `/results` updates standings; (c) Visitor submits `/feedback` -> Admin sees and resolves it in `/admin/feedback`; (d) Admin uploads photo -> `/gallery` renders WebP thumbnail. |
| **5. Auth & Authorization (RBAC) Testing** | Parameterized RBAC matrix (`tests/security/test_rbac_matrix.py`) | Automated Cartesian matrix testing every `(endpoint, HTTP verb)` against `[Anonymous, SCORER (Ground G1), SCORER (Ground G2), TOURNAMENT_ADMIN, SUPER_ADMIN, Expired JWT, Tampered JWT]`. Verifies Ground G1 scorer gets `403 GROUND_SCOPE_VIOLATION` on Ground G2 match. |
| **6. Database Transaction & Rollback Testing** | Fault-injected repository tests | Injects an exception mid-transaction (after updating Match #139 but before inserting `audit_logs`) and asserts Match #139, downstream Match #141/#142, and `team_standings` remain 100% unchanged (zero partial commits). |
| **7. Concurrent Update & Race Testing** | `asyncio.gather` parallel coroutines (`tests/concurrency/`) | (a) Two scorers send simultaneous `PATCH /matches/1/score` with `version=1` -> asserts **exactly one returns `200 OK` (`version=2`) and one returns `409 CONCURRENT_MODIFICATION`**; (b) Matches #139 (`SF1`) and #140 (`SF2`) complete simultaneously in parallel transactions -> asserts zero deadlocks and both `team1_id` and `team2_id` populate on Match #142 (`FINALS`) and Match #141 (`LSF`); (c) Parallel identical `Idempotency-Key` `POST /feedback` calls insert exactly 1 row. |
| **8. Data Validation & Boundary Testing** | `pytest` + `hypothesis` property-based tests | Rejects unknown JSON fields (`extra="forbid"` -> `422`), negative runs, wickets `11`, overs `20.6`, 5,000-char strings, null bytes `\x00`, `team1_id == team2_id`, and `winner_team_id` not belonging to the match. |
| **9. Regression Testing** | GitHub Actions PR gate + Vitest + Pytest | Every bug discovered (including all 8 legacy split-brain disconnects and the broken `ManageMatches` Save dialog) gets a dedicated regression test guarding against reintroduction. |

---

### 2.2 Security, Performance & Resilience Testing

| Testing Discipline | Tooling & Methodology | Workload / Attack Profile |
|---|---|---|
| **10. Security Testing** | Pytest security suite + OWASP ZAP baseline + `pip-audit` + `Trivy` | Brute-force login lockout after 5 attempts (`423 Locked`); refresh-token replay revoking entire token family; SVG/HTML/polyglot file upload blocked (`415`); `javascript:alert(1)` in `map_link` rejected (`422`); SQLi payloads in `?q=` team search treated safely as literals; verification that `sziu_app_runtime` DB role fails on `DELETE FROM audit_logs`. |
| **11. Load Testing** | `k6` (`tests/performance/load_1k_10k.js`) | Ramp to target CCU (`1,000` for initial deploy; `10,000` for scaled tier) over 5 min, hold steady for 15 min with realistic mix: `98%` public reads (`GET /matches`, `/standings`, `/teams`, `/announcements` with `If-None-Match` headers + SSE listeners) and `2%` scorer/feedback writes. |
| **12. Stress Testing** | `k6` (`tests/performance/stress_breakpoint.js`) | Step-ramp concurrent users (`1k -> 3k -> 6k -> 12k -> 20k`) every 3 minutes until P99 latency breaches `500 ms` or `503` backpressure activates, identifying exact saturation ceiling and confirming clean recovery once load drops. |
| **13. Spike Testing** | `k6` (`tests/performance/spike_match_end.js`) | Simulates 13 morning-session matches finishing at 11:00 AM: traffic jumps from `100 CCU` to `5,000 CCU` inside **15 seconds**, verifying single-flight cache lock prevents PostgreSQL connection exhaustion. |
| **14. Soak (Endurance) Testing** | `k6` (`tests/performance/soak_matchday.js`) | Sustained `1,000 CCU` + continuous SSE broadcasts + periodic photo uploads for **8–12 continuous hours** (full tournament day) checking for Python memory leaks, unclosed `AsyncSession` leaks, SSE zombie coroutines, or file-descriptor creep. |
| **15. Failure Recovery (Chaos) Testing** | Docker fault injection (`docker pause` / `tc netem`) | (a) Stop Redis container mid-load -> verify public APIs degrade gracefully to PostgreSQL (`200 OK`, zero `500` errors) and auto-recover when Redis restarts; (b) Restart PostgreSQL -> verify `/health/ready` flips `503` during outage and `pool_pre_ping` restores `200 OK` within 3s of DB recovery without restarting FastAPI. |

---

## 3. Core Metrics Measured & Acceptance Criteria

During CI integration gates and pre-tournament staging validation, all 9 operational metrics below must meet their Pass/Fail acceptance thresholds:

| Metric | Measurement Source | Target Acceptance Criteria (Pass Threshold) |
|---|---|---|
| **1. Sustained Throughput (RPS)** | `k6` (`http_reqs`) & Prometheus | >= `250 RPS` sustained on Low-Cost 4-vCPU topology (`1,000+ CCU`); >= `2,000 RPS` on Scaled 4-node topology (`10,000 CCU`). |
| **2. API Latency (P50 / P95 / P99)** | `k6` (`http_req_duration`) & OTel Histograms | Cached Reads: **P50 < 15 ms, P95 < 50 ms, P99 < 120 ms**.<br>Uncached DB Reads: **P95 < 120 ms, P99 < 250 ms**.<br>Score/Bracket Writes: **P95 < 180 ms, P99 < 350 ms**.<br>Photo Upload (`<=5 MB` WebP): **P95 < 1,200 ms**. |
| **3. HTTP 5xx Error Rate** | `k6` (`http_req_failed`) & Nginx/FastAPI logs | **`0.00%`** under normal/load/soak tests; **`< 0.1%`** under extreme spike tests (graceful `429`/`503` backpressure permitted only beyond rated stress ceiling, zero unhandled `500` crashes). |
| **4. CPU Utilization** | `node_exporter` / `docker stats` | Steady-state Load Test average **< 70%** across FastAPI & PostgreSQL cores (preserving 30% headroom for spikes). |
| **5. Memory Utilization** | `node_exporter` / `cAdvisor` | Steady-state **< 75%** container limit; **< 3% RSS drift** over 8-hour soak test (zero memory leaks). |
| **6. Database Connection Utilization** | `pg_stat_activity` & SQLAlchemy pool metrics | Peak active + idle-in-pool connections **<= 80% of `max_connections`**; `0` `TimeoutError` pool checkout failures; `0` idle-in-transaction sessions > `5s`. |
| **7. Slow Queries** | `pg_stat_statements` | **`0` production read/write queries averaging > `50 ms`**; `EXPLAIN (ANALYZE, BUFFERS)` confirms `Index Scan` / `Index Only Scan` (zero unintended `Seq Scan` on growing tables). |
| **8. Cache Hit Ratio** | Redis `INFO stats` (`keyspace_hits / total`) | **>= `90%`** on `/api/v1/matches`, `/api/v1/teams`, `/api/v1/standings`, and `/api/v1/announcements` during steady tournament load. |
| **9. Database Lock Contention** | `pg_locks` & `pg_stat_database` (`deadlocks`) | **`0` deadlocks** across 1,000 concurrent simulated score/bracket updates; P99 row-lock wait time **< `25 ms`**. |
| **Code & Security Quality Gates** | Pytest coverage + Security Scanners | Backend line coverage **>= `85%`** (`matches` & `auth` modules **>= `95%`**); `0` Critical/High CVEs in `pip-audit`, `npm audit`, and `Trivy`. |
