# 08 — Scalability and High-Concurrency Architecture

> **Engineering Disclaimer:** All numbers below are **quantitative capacity-planning models** derived from explicit workload assumptions, payload sizes, and connection-pool budgets. Actual production throughput limits must be empirically verified using the `k6` benchmark suite defined in `10-testing-strategy.md` before claiming guaranteed SLAs.

---

## 1. Workload Assumptions & Traffic Profile

1. **Active Dataset Footprint:** 142 teams (~120 KB JSON uncompressed, ~18 KB Brotli/Gzip), 142 matches (~95 KB JSON uncompressed, ~14 KB compressed), ~20 venues, ~50 announcements, ~500 gallery metadata rows. The **entire hot relational working set in PostgreSQL is < 50 MB**, meaning 100% of table and B-Tree index pages reside in PostgreSQL `shared_buffers` RAM.
2. **User Behavior Mix:**
   - **99.0%–99.7% Public Readers** (Players checking morning ground assignments at 7:00 AM, spectators tracking live scores, Semi-Finals/Finals followers on Dec 26–27).
   - **0.3%–1.0% Authenticated Writers & Feedback Submitters** (Up to 13 concurrent ground scorers updating scores every 2–5 minutes + admin announcements + occasional participant feedback).
3. **Request Frequency Model (With SSE + React Query `staleTime: 60s` + ETag):**
   - Average active concurrent user navigates 3–4 views per minute (`~0.06 req/s/user`) while holding 1 idle SSE connection (or polling every 30s if SSE is unavailable, `~0.033 req/s/user`).
   - **Peak Burst Factor (`2.5x`):** Occurs at 7:30 AM (ground assignment check) and 11:00 AM / 4:00 PM (simultaneous completion of 13 matches).
4. **Average Compressed API Response Size:** `~8 KB` for full JSON response; `~0.4 KB` for `304 Not Modified` / SSE delta event (`~3.5 KB` weighted average per request).

---

## 2. Capacity-Planning Matrix (100 to 50,000 Concurrent Users)

| Metric / Dimension | Scenario A: **100 CCU** (Routine Off-Peak / Night) | Scenario B: **1,000 CCU** (Typical Tournament Match Day) | Scenario C: **10,000 CCU** (Regional Knockout / Viral Peak) | Scenario D: **50,000 CCU** (Extreme Zone-Wide Broadcast Peak) |
|---|---|---|---|---|
| **Avg / Peak Burst RPS** | `8 RPS` / `25 RPS` | `75 RPS` / `200 RPS` | `750 RPS` / `2,000 RPS` | `3,750 RPS` / `9,500 RPS` |
| **Read : Write Ratio** | `98 : 2` | `99 : 1` | `99.5 : 0.5` | `99.8 : 0.2` |
| **Concurrent SSE Streams** | `~70` | `~750` | `~7,500` | `~35,000` (Split onto dedicated SSE worker pool or edge cache polling) |
| **FastAPI Topology** | `1 Instance` × `2 Uvicorn Workers` | `1–2 Instances` × `4 Uvicorn Workers` | `4 Instances` × `4 Workers` (`16 workers` total) | `12 Instances` × `4 Workers` (`48 workers` total; separate API & SSE pools) |
| **API Tier CPU & RAM** | `1–2 vCPU`, `2 GB RAM` | `2–4 vCPU`, `4–8 GB RAM` | `16 vCPU` total (`4× 4 vCPU`), `32 GB RAM` total | `48 vCPU` total (`12× 4 vCPU`), `96 GB RAM` total |
| **PostgreSQL Tier CPU & RAM** | Shared / `1 vCPU`, `2 GB RAM` | `2 vCPU`, `4 GB RAM` | `4 vCPU`, `16 GB RAM` (Primary) | `8 vCPU`, `32 GB RAM` Primary + `1× 4 vCPU` Read Replica |
| **Connection Pool Architecture** | Direct SQLAlchemy Pool (`2 workers × 5 = 10 conns`) | Direct SQLAlchemy Pool (`8 workers × 6 = 48 conns`, PG `max=100`) | **PgBouncer (`transaction` mode)**: `16 workers × 10 = 160 client conns` -> **`40` physical PG conns** | **PgBouncer (`transaction` mode)**: `48 workers × 10 = 480 client conns` -> **`80` physical PG conns** (PG `max=200`) |
| **DB Query Load (With Redis 95% Hit Ratio)** | `~8 QPS` (Cache optional) | `~15–25 QPS` | `~100–140 QPS` | `~450–600 QPS` |
| **DB Query Load (Uncached Worst Case)** | `~25 QPS` | `~200 QPS` | `~2,000 QPS` (Manageable in-RAM, high lock risk without cache) | `~9,500 QPS` (**Saturates single primary CPU without Redis/CDN**) |
| **Redis Cache & Pub/Sub** | Optional (`128 MB`) | `1 Node` (`256 MB RAM`, `~200 ops/s`) | `1 HA Pair` (`1 GB RAM`, `~2,500 ops/s`) | `1 HA Pair / Sentinel` (`4 GB RAM`, `~12,000 ops/s`) |
| **Origin Network Egress** (with Cloudflare CDN offloading static/media) | `~0.7 Mbps` (`<100 KB/s`) | `~6 Mbps` (`~0.7 MB/s`) | `~55 Mbps` (`~7 MB/s`) | `~270 Mbps` (`~34 MB/s` JSON + SSE heartbeats) |
| **Est. Monthly Infra Cost** *(Prorated ~50% lower for 2-week tournament window)* | **~\$12–\$25 / mo** (Single VPS + Cloudflare Free) | **~\$35–\$75 / mo** (4 vCPU/8 GB VPS or 2 small nodes + Managed DB) | **~\$220–\$380 / mo** (LB + 4 App VMs + Managed HA PG + Redis + R2) | **~\$850–\$1,400 / mo** (Cloud LB + Auto-scaled App/SSE nodes + HA PG + Replica + Cloudflare Pro) |
| **Primary Expected Bottleneck** | None (Idle resources) | Single-host SPOF during container deploy if only 1 instance | Linux ephemeral file descriptors (`ulimit -n`) for 7,500 SSE sockets & un-pooled DB conns without PgBouncer | Python GIL JSON serialization CPU + Nginx/OS socket memory (`net.core.somaxconn`) for 35k concurrent SSE streams |

---

## 3. Database Connection Budget Mathematics

A classic failure mode in async FastAPI deployments is **connection exhaustion**: spinning up too many containers/workers whose combined SQLAlchemy pools exceed PostgreSQL's `max_connections`.

We enforce the strict invariant:
$$\text{Instances} \times \text{Workers}_{\text{per instance}} \times (\text{pool\_size} + \text{max\_overflow}) + \text{Reserved}_{\text{admin/migrations}} \le \text{Pooler / PostgreSQL Budget}$$

### Concrete Pool Settings by Deployment Tier

1. **Single-Host / Low-Cost Production (1–2 Instances, No PgBouncer, PG `max_connections = 100`):**
   - `2 instances × 4 workers = 8 worker processes`
   - Each worker: `pool_size = 5`, `max_overflow = 4` (max `9` per worker)
   - Peak app connections: `8 × 9 = 72` connections + `10` reserved for Alembic/monitoring/superuser = **`82 <= 100` (Safe!)**
2. **Horizontally Scaled Production (4–12 Instances, With PgBouncer Transaction Mode, PG `max_connections = 200`):**
   - FastAPI SQLAlchemy uses `pool_size = 5, max_overflow = 5` connecting to **PgBouncer** (`max_client_conn = 2000`, `default_pool_size = 60`, `reserve_pool_size = 15`).
   - Crucially, when running behind PgBouncer in `transaction` mode, `asyncpg` statement caching must be disabled (`connect_args={"statement_cache_size": 0}`) so prepared statements do not collide across multiplexed backend sessions.
   - **SSE Stream Rule:** `GET /api/v1/events/stream` **MUST NEVER hold an `AsyncSession` dependency!** If an SSE endpoint injected `Depends(get_db_session)`, 7,500 idle SSE listeners would hold 7,500 DB connections indefinitely and crash the system in seconds. SSE handlers authenticate/connect using zero DB sessions and subscribe strictly to the in-process/Redis async event queue.

---

## 4. High-Concurrency Engineering Controls

### 4.1 Non-Blocking I/O & CPU Isolation
- All DB (`asyncpg`) and cache (`redis.asyncio`) calls are non-blocking.
- Use `orjson` (`ORJSONResponse` in FastAPI) for JSON serialization at >=10,000 CCU: Rust-based `orjson` serializes 142-match arrays **4x–6x faster** than stdlib `json`, directly cutting Python CPU utilization under heavy read load.
- Offload Argon2id and Pillow image processing via `run_in_threadpool` bounded by a per-worker semaphore.

### 4.2 Cache Stampede (Thundering Herd) Prevention
- When Match #139 (`SF1`) finishes and invalidates `cache:v1:matches:list`, 500 concurrent requests might hit a cache miss simultaneously within 20 ms.
- `CacheService.get_or_set(key, loader_fn)` uses a **per-key in-process `asyncio.Lock` (Single-Flight Coalescing)**: only the *first* coroutine queries PostgreSQL and populates Redis; the remaining 499 waiting coroutines read the freshly populated result from memory without touching PostgreSQL!

### 4.3 HTTP Compression, ETag & Edge Offloading
- **Static & Media Offload:** Vite's fingerprinted JS/CSS bundles (`/assets/*`, `Cache-Control: public, max-age=31536000, immutable`) and uploaded WebP gallery/venue images (`/media/*`, `Cache-Control: public, max-age=86400`) are served by Cloudflare CDN + Nginx, never hitting Python/Uvicorn.
- **Conditional `ETag` (`304 Not Modified`):** Public `GET` endpoints emit weak ETags (`W/"matches-v{max_version}-{count}"`). Clients revalidating unchanged schedules receive a 0-byte `304` response.
- **Gzip / Brotli Compression:** Enabled at Nginx (`gzip_min_length 1024; gzip_comp_level 5`) for `application/json` (excluded on `text/event-stream` so SSE chunks flush immediately without compression buffer delay).

### 4.4 Backpressure, Timeouts & Load Shedding
- **Uvicorn Concurrency Cap:** `--limit-concurrency 1000 --backlog 2048` per container prevents unbounded memory growth; excess burst traffic receives immediate HTTP `503 Service Unavailable` + `Retry-After: 2` rather than OOM-killing the worker.
- **Layered Timeouts:**
  - Nginx `proxy_read_timeout`: `15s` for REST APIs; `3600s` solely on `/api/v1/events/stream`.
  - FastAPI / PostgreSQL `statement_timeout`: `5000ms` (`2000ms` `lock_timeout`).
  - Frontend `AbortSignal.timeout`: `10000ms`.

### 4.5 OS & Nginx Tuning for High SSE Concurrency (10k–50k CCU)
For tiers >=10,000 CCU holding thousands of open SSE sockets:
- Raise container/host open file descriptors: `nofile = 65535` (`worker_rlimit_nofile 65535;` and `worker_connections 16384;` in `nginx.conf`).
- At 50,000 CCU, optionally set `Cache-Control: public, s-maxage=3, stale-while-revalidate=5` on `GET /api/v1/matches` at Cloudflare Edge and switch anonymous spectators from persistent SSE to 10s CDN-cached polling—collapsing 50,000 spectator polls into **1 origin request every 3 seconds (~0.33 RPS at FastAPI)**!

### 4.6 Graceful Shutdown & Read Replicas
- **Graceful Shutdown:** Uvicorn handles `SIGTERM` by flipping readiness to `503`, draining in-flight HTTP writes (`timeout_graceful_shutdown=15`), sending SSE `retry: 3000` close frames so browsers seamlessly reconnect to sibling containers, and closing DB/Redis pools.
- **Read Replica Threshold:** Do **not** provision a PostgreSQL read replica for 100–10,000 CCU (adds replication-lag consistency complexity and doubles DB cost unnecessarily). Introduce 1 async streaming replica routed via a read-only `AsyncEngine` (`get_read_db_session`) *only* at the 50,000 CCU tier or for analytical reporting/backup isolation.
