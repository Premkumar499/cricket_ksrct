# 03 — Backend System Architecture

## 1. High-Level System Topology

The backend follows a **strictly layered, stateless, asynchronous modular monolith architecture**. Every client request (from the web SPA or the Capacitor Android APK) enters through an edge TLS reverse proxy and traverses well-defined boundaries where security, validation, business invariants, and data persistence are isolated.

```mermaid
flowchart TD
    subgraph Clients["Client Applications"]
        WebSPA["React + Vite Web SPA"]
        AndroidAPK["Capacitor Android App (com.kscrt.cricket)"]
    end

    subgraph Edge["Edge & Reverse Proxy Layer"]
        CDN["Cloudflare CDN / DNS (Static Assets & DDoS Shield)"]
        Nginx["Nginx Reverse Proxy (TLS 1.3, Gzip/Brotli, Rate Limit, /media)"]
    end

    subgraph AppTier["Stateless Application Tier (Docker Containers)"]
        API1["FastAPI Instance 1 (Uvicorn Workers)"]
        API2["FastAPI Instance N (Horizontal Scale)"]
    end

    subgraph DataTier["Persistence, Cache & Storage Tier"]
        Redis["Redis 7 (Read Cache, Rate Limits, SSE Pub/Sub)"]
        Pooler["SQLAlchemy Async Pool / PgBouncer (Transaction Mode)"]
        PGPrimary[("PostgreSQL 16 Primary (ACID Source of Truth)")]
        ObjStore[("Media Storage: Local Volume or S3/R2")]
    end

    subgraph ObsTier["Observability & Operations Tier"]
        Prom["Prometheus + Alertmanager"]
        Grafana["Grafana Dashboards"]
        OTel["OpenTelemetry Collector / Structured JSON Logs"]
    end

    WebSPA -->|HTTPS REST + SSE| CDN
    AndroidAPK -->|HTTPS REST + SSE| CDN
    CDN --> Nginx
    Nginx -->|/api/v1/* & /health/*| API1
    Nginx -->|/api/v1/* & /health/*| API2
    Nginx -->|Static /media/*| ObjStore

    API1 <-->|Cache & Pub/Sub| Redis
    API2 <-->|Cache & Pub/Sub| Redis
    API1 -->|Image Write| ObjStore
    API2 -->|Image Write| ObjStore
    API1 -->|asyncpg| Pooler
    API2 -->|asyncpg| Pooler
    Pooler --> PGPrimary

    API1 -.->|Metrics & Traces| Prom
    API2 -.->|Metrics & Traces| Prom
    API1 -.->|OTLP / JSON stdout| OTel
    PGPrimary -.->|postgres_exporter| Prom
    Prom --> Grafana
```

---

## 2. Layered Architecture & Responsibilities

Within each FastAPI worker process, request processing flows downward through five strictly separated internal layers. **Upper layers may depend on lower layers; lower layers must never import from upper layers.**

```mermaid
flowchart TD
    Req["Incoming HTTP / SSE Request"] --> MW["1. Middleware Layer (Correlation ID, CORS, Security Headers, Rate Limit, Access Log)"]
    MW --> Router["2. API Router Layer (FastAPI Endpoints, Auth/RBAC Guards, Pydantic Request/Response Schemas, ETag)"]
    Router --> Service["3. Service / Business Logic Layer (Domain Rules, Bracket Engine, NRR Math, Cache Orchestration, Audit Trigger)"]
    Service --> Repo["4. Repository / Data Access Layer (Parameterized SQLAlchemy 2.0 Queries, Eager Loading, Optimistic/Row Locks)"]
    Repo --> Pool["5. Database Session & Connection Pool (AsyncSession Unit-of-Work, asyncpg Driver)"]
    Pool --> DB[("PostgreSQL 16")]
    Service <--> Cache[("Redis Cache & SSE Pub/Sub")]
    Service --> Media[("Object / Media Storage")]
```

### Layer-by-Layer Responsibilities

| Layer | Directory | Core Responsibilities | Prohibited Actions |
|---|---|---|---|
| **1. Edge / Reverse Proxy** | `deploy/nginx/` | TLS 1.2/1.3 termination, HTTP/2 multiplexing, request body size cap (`client_max_body_size 6m`), Gzip/Brotli compression, coarse IP flood protection, `proxy_buffering off` for SSE streams, direct static `/media/` serving. | Zero business logic or payload mutation. |
| **2. Middleware Layer** | `app/middleware/` | Assign/propagate `X-Request-ID`, enforce strict CORS allowlist (Web domain + Capacitor origins), attach security headers, record Prometheus latency histograms, apply sliding-window IP rate limits, catch unhandled exceptions without leaking stack traces. | Never query domain tables directly or parse business rules. |
| **3. API Router Layer** | `app/modules/*/router.py` & `app/api/` | Declare HTTP verbs/paths under `/api/v1/`, validate path/query/body inputs via Pydantic v2 schemas, invoke `Depends()` auth/RBAC guards, compute HTTP status codes & `ETag` headers, serialize DTO responses. | Never construct SQLAlchemy `select()`/`update()` queries or manage DB commits directly. |
| **4. Service / Business Logic Layer** | `app/modules/*/service.py` | Enforce tournament domain invariants (e.g., match state machine transitions, knockout bracket winner/loser propagation, Net Run Rate calculation, ground/session conflict validation, Argon2id verification, image sanitization via threadpool, cache invalidation, SSE event emission, audit log creation) within a single atomic unit-of-work transaction. | Never reference `fastapi.Request`, `fastapi.Response`, or raw HTTP headers directly (keeps services testable in isolation and reusable from CLI scripts). |
| **5. Repository / Data Access Layer** | `app/modules/*/repository.py` | Encapsulate SQLAlchemy 2.0 `AsyncSession` operations (`select`, `insert`, `update`, `delete`), apply `selectinload`/`joinedload` to prevent N+1 queries, enforce `SELECT ... FOR UPDATE` or optimistic `version` predicates, translate DB integrity errors (`UniqueViolationError`) into typed domain exceptions. | Never commit/close transactions unilaterally when participating in a multi-repository service workflow; never leak ORM entities directly to external JSON responses without Pydantic mapping. |
| **6. Connection Pool & Database** | `app/db/session.py` & PostgreSQL 16 | Maintain bounded `asyncpg` TCP connections (`pool_pre_ping=True`, `pool_recycle=1800`), enforce foreign keys, `CHECK` constraints, partial unique indexes, and ACID durability. | Business orchestration outside declarative integrity constraints. |

---

## 3. Component Communication & Dependency Injection

FastAPI's native `Depends()` graph wires request-scoped collaborators cleanly without global mutable singletons:

```mermaid
flowchart LR
    Settings["get_settings() (Cached BaseSettings)"] --> Engine["AsyncEngine & RedisClient (App Lifespan State)"]
    Engine --> DBSession["get_db_session() (Yields AsyncSession per request)"]
    Engine --> CacheDep["get_cache() (CacheBackend)"]
    Engine --> StorageDep["get_storage() (StorageBackend)"]
    DBSession --> Repos["Repositories (MatchRepository, StandingsRepository, AuditRepository)"]
    Repos --> Services["MatchService(match_repo, standings_repo, audit_repo, cache, event_broker)"]
    CacheDep --> Services
    AuthGuard["require_roles(SCORER, TOURNAMENT_ADMIN)"] --> Endpoint["PATCH /api/v1/matches/{id}/score"]
    Services --> Endpoint
```

### Transaction Boundary Discipline (Unit of Work)
- `get_db_session()` yields a single `AsyncSession` per HTTP request (`expire_on_commit=False`).
- All repositories injected into a service during that request **share the exact same `AsyncSession`**.
- Example: When `MatchService.record_match_result()` updates Match #139 (`SF1`), advances the winner into Match #142 (`FINALS`), advances the loser into Match #141 (`LSF`), updates `team_standings`, and inserts an `audit_logs` record, **all five writes succeed or roll back atomically** in a single `await session.commit()`.
- Cache invalidation and SSE pub/sub notification run **strictly after** `await session.commit()` succeeds, preventing phantom cache/SSE updates if a database transaction rolls back.

---

## 4. Asynchronous Request Processing & Event Loop Discipline

Asynchronous Python (`asyncio` + `uvloop`) maximizes I/O concurrency per worker process, **but a single blocking CPU call freezes the entire worker's event loop for all concurrent requests**. Our architecture enforces strict event-loop hygiene:

1. **100% Non-Blocking Network & DB I/O:**
   - Database queries use `SQLAlchemy[asyncio]` + `asyncpg`.
   - Redis operations use `redis.asyncio`.
   - S3/R2 uploads (when configured) use async HTTP streaming or offloaded threads.
2. **Threadpool Offloading for CPU-Bound Operations (`starlette.concurrency.run_in_threadpool`):**
   - **Argon2id Password Hashing & Verification (~40–80 ms CPU):** Executed inside `await run_in_threadpool(password_hasher.verify, password, hash)` so concurrent public `/schedule` requests are never stalled during an admin login.
   - **Image Decoding, EXIF Stripping & WebP Thumbnailing (`Pillow`):** Executed inside `await run_in_threadpool(process_gallery_image, raw_bytes)` with a bounded `asyncio.Semaphore(4)` per worker to cap peak memory usage.
3. **Zero Implicit Lazy-Loading I/O:**
   - All SQLAlchemy relationships use `lazy="raise"` by default so accidental synchronous attribute access in templates/serializers fails immediately during unit tests rather than triggering `MissingGreenlet` errors in production.

---

## 5. Stateless Application Design

Every FastAPI container is **100% stateless**:
- **No local session state:** Access tokens are cryptographically verified via public/secret key; refresh state lives in PostgreSQL; rate-limit counters and read caches live in Redis.
- **No sticky sessions required:** Even for SSE (`/api/v1/events/stream`), any API replica can hold open an `EventSource` connection because score updates published to Redis Pub/Sub channel `tournament:events` are received and fanned out by every FastAPI worker across every replica.
- **No container-local ephemeral uploads:** Uploaded gallery/venue photos write either to a shared persistent mount (single-node deployment) or S3-compatible object storage (multi-node deployment).
- **Disposable instances:** Any container can be killed, restarted, or scaled from 1 to $N$ replicas behind Nginx or a cloud load balancer with zero session drops or data loss.

---

## 6. Failure Handling & Resilience Patterns

| Failure Scenario | Detection Mechanism | Architectural Response & Graceful Degradation |
|---|---|---|
| **Redis Cache / Pub-Sub Outage** | `redis.exceptions.ConnectionError` / `TimeoutError` (200 ms socket timeout) | **Fail-Open for Cache:** `CacheBackend` logs a warning, increments `cache_errors_total`, and falls back directly to PostgreSQL queries so the tournament site stays 100% available. **Rate Limiter Fallback:** Falls back to per-worker in-memory token bucket. |
| **PostgreSQL Transient Connection Drop** | `pool_pre_ping=True` or `asyncpg.InterfaceError` | SQLAlchemy discards stale pooled socket and transparently establishes a fresh connection before executing the request query. |
| **PostgreSQL Overload / Slow Query** | Per-connection `statement_timeout = '5000ms'` & `lock_timeout = '2000ms'` | Queries exceeding 5s or lock waits exceeding 2s abort cleanly with HTTP `503 Service Unavailable` + `Retry-After: 3` header rather than exhausting the connection pool and causing a cascading outage. |
| **Concurrent Conflicting Admin/Scorer Edit** | Optimistic lock `version` mismatch (`rowcount == 0`) | Transaction rolls back cleanly and returns HTTP `409 Conflict` with error code `CONCURRENT_MODIFICATION` and the current match state so the scorer UI refreshes cleanly. |
| **Container `SIGTERM` During Deployment** | Uvicorn lifespan shutdown hook | `/health/ready` immediately returns `503` so Nginx drains new traffic; active HTTP transactions get up to `timeout_graceful_shutdown=15s` to finish; SSE connections receive a clean close (triggering automatic browser `EventSource` reconnect to healthy replicas); DB & Redis pools close cleanly. |
| **Client Network Drop on Stadium Mobile Data** | Browser `AbortController` / Capacitor HTTP timeout | `Idempotency-Key` header on `POST` mutations ensures client retries return the original stored result without creating duplicate feedback items, announcements, or gallery entries. |

---

## 7. Horizontal vs. Vertical Scaling Strategy

- **Vertical Scaling (First Lever — Lowest Operational Cost):**
  - Moving a single VM from `2 vCPU / 4 GB RAM` to `4 vCPU / 8 GB RAM` allows scaling Uvicorn workers (`--workers 4`) and giving PostgreSQL `shared_buffers = 2GB` + `effective_cache_size = 6GB`. Because the entire active tournament dataset (142 teams, 142 matches, ~500 announcements/feedback rows, metadata) fits in **< 50 MB of RAM**, PostgreSQL serves 99%+ of index/table pages straight from OS/buffer RAM cache with sub-millisecond execution!
- **Horizontal Scaling (Second Lever — High Availability & 10k–50k CCU):**
  - Add stateless FastAPI containers behind Nginx / Cloud Load Balancer.
  - Introduce **PgBouncer** (`transaction` pooling mode) in front of PostgreSQL so $N$ FastAPI containers × $W$ workers never breach PostgreSQL's connection ceiling.
  - Offload static SPA assets (`dist/`) and `/media/` images to **Cloudflare CDN**, removing 85–90% of bandwidth and connection load from origin servers.
  - Add a **PostgreSQL Read Replica** *only* if sustained uncached read QPS exceeds ~3,000 QPS on the primary (rarely needed when Redis + CDN caching absorb 95%+ of public schedule/results reads).

---

## 8. Architectural Trade-Offs Matrix

| Architectural Choice | Benefit Gained | Trade-Off Accepted | Mitigation |
|---|---|---|---|
| **Modular Monolith over Microservices** | Single ACID database, zero internal RPC latency, simple Docker Compose operations, low hosting cost. | All modules share one deployment artifact and Python runtime. | Strict module import linting, fast CI suite (<3 min), rolling zero-downtime container restarts. |
| **SSE over WebSockets** | Standard HTTP/2, native browser auto-reconnect, simple Nginx/CDN compatibility, zero custom socket state. | Server-to-client push only (client writes use normal HTTP `POST`/`PATCH`). | Ideal fit: scorers write infrequently via REST with full Pydantic validation + idempotency. |
| **Redis Read-Through Cache (3–15s TTL on live matches)** | Protects PostgreSQL from thundering herds at 10k–50k concurrent viewers. | Non-SSE polling clients might see a score up to 3 seconds old on cache hit. | SSE pushes instant invalidation/deltas to active viewers; admin mutations explicitly delete affected Redis keys immediately on commit. |
| **PostgreSQL over NoSQL / Document DB** | Referential integrity for 142-match knockout DAG, atomic bracket + standings updates, zero orphan records. | Schema changes require explicit Alembic migrations. | Expand-and-contract migration pattern ensures zero-downtime forward/backward compatibility. |
