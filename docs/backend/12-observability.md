# 12 — Observability, Monitoring & Incident Response

## 1. Three-Pillar Observability Architecture

To diagnose any issue during live tournament hours (7:00 AM – 6:00 PM IST across 13 grounds) in seconds rather than guesswork, the platform integrates **Structured Logs**, **Prometheus Metrics**, and **OpenTelemetry Distributed Tracing** unified by a single request correlation ID.

```mermaid
flowchart LR
    Req["Client Request"] -->|X-Request-ID / traceparent| Nginx["Nginx Proxy"]
    Nginx --> FastAPI["FastAPI + OTel Middleware + structlog"]
    FastAPI --> PG["PostgreSQL 16 (pg_stat_statements)"]
    FastAPI --> Redis["Redis 7"]

    FastAPI -->|JSON stdout| LogShipper["Docker JSON Logs / Promtail -> Loki"]
    FastAPI -->|/metrics| Prom["Prometheus Server"]
    PG -->|postgres_exporter| Prom
    Redis -->|redis_exporter| Prom
    FastAPI -->|OTLP Spans| Tempo["OTel Collector / Grafana Tempo"]

    Prom --> AlertMgr["Alertmanager (Email / Telegram / Slack / Webhook)"]
    Prom --> Grafana["Grafana Unified Dashboards"]
    LogShipper --> Grafana
    Tempo --> Grafana
```

---

## 2. Structured Logging, Correlation IDs & PII Redaction

### 2.1 Structured JSON Logging (`structlog`)
Plain-text unstructured `print()` statements are banned. Every log entry is emitted to `stdout` as single-line JSON enriched automatically via `contextvars`:

```json
{
  "timestamp": "2026-12-17T05:32:14.418Z",
  "level": "info",
  "event": "match_score_updated",
  "request_id": "req_01JEY9K2M3Q4R5S6T7V8W9X0YZ",
  "trace_id": "4bf92f3577b34da6a3ce929d0e0e4736",
  "method": "PATCH",
  "path": "/api/v1/matches/1/score",
  "status_code": 200,
  "duration_ms": 18.4,
  "actor_user_id": "0193a8c0-0000-7000-8000-000000000012",
  "actor_role": "SCORER",
  "match_number": 1,
  "new_version": 3
}
```

### 2.2 Correlation ID Propagation (`X-Request-ID`)
1. Nginx checks for an incoming `X-Request-ID` header (validated as safe alphanumeric `<= 64` chars) or generates `$request_id`.
2. FastAPI `CorrelationIdMiddleware` binds `request_id` into Python `contextvars` so every service, repository, and background log line includes it automatically.
3. The exact same `X-Request-ID` is returned in every HTTP response header **and** inside `error.request_id` so if a ground scorer sees an error toast on their phone, quoting that ID locates the exact trace and SQL query in < 5 seconds.

### 2.3 Mandatory Sensitive Information Redaction
A mandatory `structlog` processor inspects event dictionaries before serialization and replaces values matching sensitive keys (`password`, `password_hash`, `token`, `access_token`, `refresh_token`, `authorization`, `cookie`, `set-cookie`, `secret`, `api_key`) with `"[REDACTED]"`. Raw client IP addresses in public feedback records are hashed with a rotating salt (`ip_hash`), while security audit logs restrict raw `ip_address` access strictly to `SUPER_ADMIN`.

---

## 3. Distributed Tracing & Metrics Catalog

### 3.1 OpenTelemetry Instrumentation
- `opentelemetry-instrumentation-fastapi`, `opentelemetry-instrumentation-sqlalchemy`, and `opentelemetry-instrumentation-redis` trace every request end-to-end:
  - `HTTP PATCH /api/v1/matches/{id}/score` (`18.4 ms`)
    - `db.query SELECT matches FOR UPDATE` (`2.1 ms`)
    - `db.query UPDATE matches` (`1.4 ms`)
    - `db.query INSERT INTO team_standings ... ON CONFLICT` (`1.8 ms`)
    - `db.commit` (`3.2 ms`)
    - `redis.DEL` & `redis.PUBLISH` (`0.9 ms`)
- **Sampling Policy:** `100%` sampling for all error responses (`status >= 400`), slow requests (`> 250 ms`), and write mutations (`POST`/`PATCH`/`DELETE`); `10%` parent-based head sampling for high-volume `200`/`304` public `GET` reads.

### 3.2 Key Prometheus Metrics & Grafana Dashboards

| Category | Metric Name | Purpose |
|---|---|---|
| **API RED Metrics** | `http_requests_total{method, route, status}`<br>`http_request_duration_seconds_bucket{method, route}`<br>`http_requests_in_progress` | Route-level RPS, `4xx`/`5xx` error rates, and P50/P95/P99 latency histograms (using normalized route templates `/matches/{id}`, never high-cardinality raw UUIDs!). |
| **Database & Pool** | `db_pool_checked_out_connections`<br>`db_pool_checkout_wait_seconds`<br>`pg_stat_activity_count{state}`<br>`pg_stat_database_deadlocks` | Detects connection leaks, pool saturation, idle-in-transaction bugs, and lock contention before outage occurs. |
| **Slow SQL Diagnostics** | `pg_stat_statements` (`mean_exec_time > 50ms`, `total_exec_time`) + SQLAlchemy slow-query logger (`> 100ms` logs query template + duration) | Pinpoints missing index scans or bloated queries immediately. |
| **Cache & Real-Time** | `cache_operations_total{result="hit\|miss\|error"}`<br>`sse_active_connections`<br>`tournament_score_updates_total` | Tracks Redis cache hit ratio, active live spectators, and match scoring activity across all 13 grounds. |
| **Host / Container USE** | CPU %, RSS Memory %, Disk IOPS & Free % (`/var/lib/postgresql`, `/media`), Network TX/RX, Open FDs | Prevents disk-full crashes during photo uploads or WAL accumulation. |

---

## 4. Alerting Thresholds (Symptom-Driven, Low Noise)

| Severity | Alert Name | Trigger Condition | Notification Channel & SLA |
|---|---|---|---|
| **P1 — Critical** | `APIDownOrUnready` | `/health/ready` != `200` for `> 1 minute` | Instant Phone/Telegram/Slack Page (Ack `< 5m`) |
| **P1 — Critical** | `High5xxErrorRate` | `sum(rate(http_requests_total{status=~"5.."}[3m])) / sum(rate(http_requests_total[3m])) > 0.01` (`> 1%`) | Instant Page (Ack `< 5m`) |
| **P1 — Critical** | `DatabasePoolExhaustion` | `db_pool_checked_out / db_pool_max > 0.85` for `> 2 minutes` or any `PoolTimeout` | Instant Page (Ack `< 5m`) |
| **P1 — Critical** | `DiskSpaceCritical` | PostgreSQL or `/media` volume free space `< 15%` | Instant Page (Prevents Postgres WAL panic halt) |
| **P2 — Warning** | `HighAPILatencyP95` | Public Read P95 `> 250 ms` or Write P95 `> 600 ms` for `> 5 minutes` | Slack / Telegram Ops Channel (Investigate `< 30m`) |
| **P2 — Warning** | `RedisUnavailableDegraded` | `rate(cache_operations_total{result="error"}[2m]) > 0` | Ops Channel (App still up via DB fallback; restore Redis) |
| **P2 — Security** | `BruteForceOrTokenReuseSpike` | `> 25` `AUTH_LOGIN_FAILED` in 5m or `>= 1` `AUTH_REFRESH_REUSE_DETECTED` | Security & Super-Admin Alert |
| **P3 — Info** | `BackupJobMissedOrFailed` | No successful verified backup metric within last `2 hours` (tournament window) | Ops Channel |

---

## 5. Production Incident Detection, Investigation & Resolution Playbook

1. **Detect (< 1 min):** Alertmanager fires a P1/P2 alert containing direct deep-links to the Grafana Overview Dashboard, filtered Loki error logs, and this runbook.
2. **Triage & Stabilize (< 3 mins):**
   - Check `/health/ready` output (`db: ok/fail`, `redis: ok/fail`).
   - If caused by a deployment within the last 30 minutes -> **Roll back first, debug second** (execute 1-command image digest rollback from `11-deployment-plan.md`).
   - If caused by abusive IP flood bypassing CDN -> Enable Cloudflare "Under Attack" / WAF rate rule at the edge immediately.
3. **Investigate Root Cause (< 10 mins):**
   - Extract `request_id` / `trace_id` from failing `5xx` structured logs in Loki/Docker logs.
   - Inspect OTel trace spans to identify whether latency/failure sits in Python code, `asyncpg` pool checkout wait, a locked PostgreSQL row (`SELECT pid, wait_event_type, state, query FROM pg_stat_activity WHERE state <> 'idle'`), or Redis timeout.
   - Check `pg_stat_statements` top 5 queries by `mean_exec_time` and `total_exec_time`.
4. **Resolve & Verify:** Apply hotfix or capacity scale-up through the standard CI test gate, confirm P95 latency and `0%` `5xx` recovery on Grafana for 15 minutes, and record a brief blameless postmortem + regression test in `tests/`.
