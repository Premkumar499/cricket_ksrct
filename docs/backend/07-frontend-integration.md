# 07 — Frontend Integration Strategy

## 1. Integration Objectives & Zero-UI-Disruption Principle

The existing frontend already ships with **`@tanstack/react-query` (`^5.90.19`)**, **`zod` (`^4.3.5`)**, **`react-hook-form` (`^7.71.1`)**, and **`sonner` (`^2.0.7`)** installed in `package.json`, and `App.tsx` already wraps the component tree in `<QueryClientProvider>`.

Our integration strategy replaces the broken client-only `localStorage` / `sessionStorage` data layer with **PostgreSQL-backed FastAPI endpoints** while:
1. **Preserving 100% of existing visual design**, glassmorphism cards, Framer Motion animations, mobile `BottomNav`, and page URLs.
2. **Eliminating all 8 split-brain data disconnects** so edits made in `/admin/*` immediately reflect on `/`, `/schedule`, `/match/:id`, `/results`, `/venue`, `/accommodation`, `/food`, `/transport`, `/rules`, `/gallery`, and `/notifications` across every user's device.
3. **Supporting both Web Browsers and the Capacitor Android APK (`com.kscrt.cricket`)**, including offline read fallback for previously fetched schedules and rules (honoring `PrivacyPolicy.tsx` Section 6).

---

## 2. Environment Configuration (Web & Capacitor Mobile)

Replace `VITE_ADMIN_PASSWORD_HASH`, `VITE_SUPABASE_URL`, and `VITE_SUPABASE_PUBLISHABLE_KEY` in `.env.example` with clean, non-secret API endpoints:

```dotenv
# Frontend .env.example (Safe public runtime URLs only — ZERO secrets!)
VITE_API_BASE_URL=http://localhost:8000/api/v1
VITE_SSE_STREAM_URL=http://localhost:8000/api/v1/events/stream
VITE_MEDIA_BASE_URL=http://localhost:8000/media
```

| Environment | `VITE_API_BASE_URL` | Notes |
|---|---|---|
| **Local Development** | `http://localhost:8000/api/v1` (or `/api/v1` via Vite `server.proxy`) | Vite proxies `/api` and `/media` to local Docker FastAPI container. |
| **Staging** | `https://api-staging.sziu-cricket.ksrct.ac.in/api/v1` | Isolated staging DB & media bucket. |
| **Production (Web SPA)** | `https://api.sziu-cricket.ksrct.ac.in/api/v1` (or `/api/v1` same-origin behind Nginx) | Same-origin `/api/v1` eliminates CORS preflight `OPTIONS` latency completely for web browsers! |
| **Production (Capacitor APK)** | `https://api.sziu-cricket.ksrct.ac.in/api/v1` | Explicit HTTPS origin required because Capacitor Android WebView runs on `https://localhost`. |

---

## 3. Centralized API Client & Authentication Lifecycle

Create `src/lib/apiClient.ts` using native `fetch` + `AbortSignal` (zero extra Axios bundle bloat) wrapped in typed helper methods:

```mermaid
flowchart LR
    Hook["React Query Hook (useMatches, useUpdateScore)"] --> Client["apiClient.request(path, options)"]
    Client --> Token["Attach In-Memory Bearer Access Token + X-Request-ID + AbortSignal"]
    Token --> Fetch["HTTP Request (10s Timeout)"]
    Fetch --> Status{"HTTP 401 TOKEN_EXPIRED?"}
    Status -->|No| Parse["Unwrap { data, meta } or Throw Typed ApiError"]
    Status -->|Yes| Mutex["Single-Flight Refresh Mutex (POST /auth/refresh)"]
    Mutex -->|Refresh OK| Retry["Retry Original Request Once with New JWT"]
    Mutex -->|Refresh Failed| Logout["Clear AuthContext & Redirect to /admin/login"]
```

### Key Client Engineering Controls
1. **In-Memory Access Token + Secure Refresh:**
   - Replace `src/lib/adminAuth.ts` (`sessionStorage['admin_session_v1']` and `VITE_ADMIN_PASSWORD_HASH`) with `src/context/AuthContext.tsx`.
   - The 15-minute `access_token` is held **exclusively in JavaScript memory** (never written to `localStorage` or `sessionStorage`, neutralizing XSS token exfiltration).
   - On page reload (`F5`), `AuthProvider` calls `POST /api/v1/auth/refresh` once using the `HttpOnly; Secure; SameSite=Strict` refresh cookie (or Capacitor native preferences token on Android) to silently rehydrate `user` (`id, email, full_name, role, assigned_venue_id`).
   - **Single-Flight Refresh Mutex:** If 4 concurrent React Query requests receive `401 TOKEN_EXPIRED` simultaneously, only **one** `POST /api/v1/auth/refresh` request fires; the other 3 await the same `Promise<string>`.
2. **Request Timeouts & Cancellation:**
   - Every `GET` request forwards React Query's `{ signal }` (`AbortSignal`) and combines it via `AbortSignal.any([signal, AbortSignal.timeout(10_000)])` (30s timeout for `multipart/form-data` image uploads). Navigating away cancels in-flight HTTP requests immediately.
3. **Controlled Retries:**
   - Configure `QueryClient` `retry`: retry idempotent `GET` requests at most `2` times (`300ms`, `1000ms` jittered backoff) **only** on network errors or HTTP `502`/`503`/`504`. Never auto-retry `400`/`401`/`403`/`404`/`409`/`422`/`429`.
4. **Duplicate Submission Prevention:**
   - All mutation buttons bind `disabled={mutation.isPending}` (`isSubmitting` lock).
   - `apiClient.post()` automatically generates a UUIDv4 `Idempotency-Key` per user form submission attempt and reuses that key if a transient network timeout triggers a single retry.

---

## 4. Systematic Migration of Hardcoded & `localStorage` Data

To avoid rewriting 30 page components from scratch, we introduce **domain React Query hooks** (`src/hooks/api/useMatches.ts`, `useTeams.ts`, `useVenues.ts`, `useAnnouncements.ts`, `useGallery.ts`, `useLogistics.ts`, `useContent.ts`, `useFeedback.ts`) and keep `useData()` in `DataContext.tsx` as a thin backward-compatible facade during transition:

| Existing Component / File | What Gets Removed | What Replaces It |
|---|---|---|
| `src/lib/adminAuth.ts` & `src/pages/admin/Login.tsx` | SHA-256 `VITE_ADMIN_PASSWORD_HASH` check & `sessionStorage` flags | `useAuth()` (`POST /api/v1/auth/login` with email + password, server-enforced RBAC & lockout) |
| `src/pages/Schedule.tsx`, `MatchTimeView.tsx`, `MatchDetails.tsx`, `Results.tsx`, `ManageMatches.tsx` | 4 disconnected sources (`schedule_matches_v4`, `DataContext.matches`, static `scheduleData.ts`, Women's mock `Results.tsx`) + broken `ManageMatches` Save button | Unified `useMatches(filters)` & `useStandings()` hooks + `useUpdateMatchScore()` (`PATCH /api/v1/matches/{id}/score` with `version` optimistic lock) |
| `src/pages/Teams.tsx`, `FixturesView.tsx`, `ManageTeams.tsx` | `localStorage['teams_v2']`, static `TEAM_POOLS`, and broken emoji `<img src="🏏">` | `useTeams({ q, pool })` + fallback avatar component rendering emoji/shortName cleanly when `logo_url` is null |
| `src/pages/Venue.tsx` & `ManageVenues.tsx` | Split `venues` vs `venues_data` + `venue_images` mount-wipe bug | Unified `useVenues()` + `useUploadVenueImage()` (`POST /api/v1/venues/{id}/image`) |
| `AnnouncementCard.tsx`, `Notifications.tsx`, `ManageAnnouncements.tsx` | Static `"Welcome to KSRCT"` JSX & isolated `localStorage['announcements']` | Unified `useAnnouncements()` (`GET /api/v1/announcements`) powering Home banner, Bell feed, and Admin panel |
| `Gallery.tsx` & `ManageGallery.tsx` | Static `"Photo coming soon"` & 500 KB Base64 `localStorage['galleryImages']` | `useGallery({ category })` + `Multipart` upload (`POST /api/v1/gallery`) rendering WebP thumbnails (`loading="lazy"`) |
| `Accommodation.tsx`, `Food.tsx`, `Transport.tsx`, `Contacts.tsx`, `Emergency.tsx`, `Committee.tsx` | Page-local hardcoded arrays disconnected from `ContentManagers.tsx` | `useAccommodations()`, `useFoodSpots()`, `useTransportRoutes()`, `useContacts(category)` |
| `Rules.tsx`, `Discover.tsx`, `TournamentQuickLinks.tsx` | `localStorage['rules_data_v2']` & hardcoded arrays | `useRules()`, `useTouristPlaces()`, `useQuickLinks()` |
| `Feedback.tsx` & `ManageFeedback.tsx` | Device-trapped `localStorage['feedback']` | `useSubmitFeedback()` (`POST /api/v1/feedback`) & `useAdminFeedbackList()` (`GET /api/v1/feedback`) |
| `src/integrations/supabase/*` | Dead unused `@supabase/supabase-js` client & dependency | Remove dead package & directory cleanly after verification |
| `src/App.tsx` | Missing route for `PrivacyPolicy.tsx` (`/privacy-policy`) and broken `/about` link in `More.tsx` | Mount `<Route path="/privacy-policy" element={<PrivacyPolicy />} />` and point `/about` to `/committee` (or `/#about`) |

### Offline Persistence for Capacitor Mobile Users
Instead of using `localStorage` as a mutable database, configure `@tanstack/query-sync-storage-persister` (read-only cache hydration for `['matches']`, `['teams']`, `['venues']`, `['rules']`, `['contacts']` with max age `24h`). If a player opens the Android app inside a stadium dead-zone with zero cellular signal, the last synced schedule, rules, and emergency phone numbers render instantly while showing an unobtrusive `"Offline — showing last synced data"` badge.

---

## 5. UI State Standards (Loading, Success, Empty, Error)

Every data-driven view must handle all four deterministic states without layout shift (CLS):
- **Loading State:** Use existing `src/components/ui/skeleton.tsx` matching card heights (`MatchCardSkeleton`, `TeamCardSkeleton`) on initial cold cache load; show subtle background spinner on refetch (`isFetching && !isLoading`).
- **Empty State:** Explicit contextual guidance (e.g., `"No live matches in this session"`, `"No completed results recorded yet"`, `"No photos in Awards category yet"`).
- **Error State:** Non-crashing inline `Alert` card with human-readable `error.message`, correlation `request_id` in muted text for support, and a `"Retry"` button calling `refetch()`. On `409 CONCURRENT_MODIFICATION` in `ManageMatches`, display a toast prompting the scorer to review the refreshed score before re-saving.
- **Success State:** Optimistic or post-commit `toast.success(...)` via `sonner` + targeted React Query key invalidation (`queryClient.invalidateQueries({ queryKey: ['matches'] })`).

---

## 6. Real-Time Transport Evaluation: Polling vs. SSE vs. WebSockets

| Criterion | Short-Interval HTTP Polling | **Server-Sent Events (SSE) [SELECTED]** | WebSockets |
|---|---|---|---|
| **Traffic Direction** | Client pulls repeatedly (`GET` every 5–10s) | **Unidirectional Server -> Client Push over HTTP** | Full-duplex Bidirectional TCP |
| **Fit for Cricket Tournament** | Wastes 95%+ requests when scores haven't changed; drains player phone batteries | **Exact match:** 13 scorers write via REST `PATCH`; thousands of spectators passively receive instant updates | Overkill: spectators do not stream high-frequency upstream frames (no live chat/multiplayer game) |
| **Nginx / CDN / Firewall Compatibility** | Universal | **Universal standard HTTP/1.1 & HTTP/2** (`text/event-stream`) | Requires `Upgrade: websocket` handshake; frequently dropped by campus/enterprise proxies |
| **Auto-Reconnect & Backfill** | Manual timer | **Built into browser `EventSource` (`Last-Event-ID`)** | Requires custom heartbeat, ping/pong, and exponential backoff code |
| **Backend Complexity** | Lowest | **Low (~60 lines FastAPI `StreamingResponse` + Redis Pub/Sub)** | Medium-High (connection registry, auth renewal over socket frames, backpressure framing) |

### Chosen Real-Time Design (`useTournamentLiveStream` Hook)
1. When the app is in the foreground (`document.visibilityState === "visible"`), open a single shared `EventSource(VITE_SSE_STREAM_URL)`.
2. When an event arrives:
   - `event: match.updated` / `match.completed` -> Update or invalidate `['matches']`, `['match', matchNumber]`, and `['standings']` in `queryClient`.
   - `event: announcement.published` -> Invalidate `['announcements']` and trigger an instant `sonner` toast alert for `type === "important"` (e.g., rain delay or ground change!).
3. When the mobile browser tab/app goes to background (`visibilitychange`), close the `EventSource` after 30s to save battery and open connections; upon returning to foreground, reconnect and run a cheap `If-None-Match` (`304 Not Modified`) revalidation.
4. **Automatic Degraded Fallback:** If `EventSource` fails 3 consecutive times (e.g., restrictive proxy buffering), React Query automatically activates a gentle `30_000 ms` (`30s`) `refetchInterval` using `ETag` conditional requests until SSE recovers.

---

## 7. CORS Configuration Matrix

Configured via `CORSMiddleware` in FastAPI (strictly environment-driven, **never** `allow_origins=["*"]` with `allow_credentials=True`):

- **Allowed Origins (`CORS_ORIGINS`):**
  - Local Dev: `http://localhost:5173`, `http://localhost:4173`, `capacitor://localhost`, `http://localhost`
  - Production: `https://sziu-cricket.ksrct.ac.in` (official web domain), `https://localhost`, `capacitor://localhost` (Capacitor Android WebView origins)
- **Allowed Methods:** `GET, POST, PATCH, DELETE, OPTIONS`
- **Allowed Headers:** `Authorization, Content-Type, Idempotency-Key, If-None-Match, X-Request-ID, X-CSRF-Token`
- **Exposed Headers:** `ETag, Retry-After, X-Request-ID`
- **Allow Credentials:** `True` (for `HttpOnly` refresh cookie on Web), `max_age=3600` (caches preflight `OPTIONS` for 1 hour).
