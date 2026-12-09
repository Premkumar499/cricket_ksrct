# 01 — Existing Project Analysis

## 1. Executive Summary

The existing repository (`kscrt-cricket-app`) is a **client-only Single-Page Application (SPA) and Capacitor Android hybrid app** built for the **South Zone Inter-University Men's Cricket Tournament 2026–27** (17 December – 27 December 2026), organized by the **Anna University Sports Board (AUSB), Chennai** and hosted by **K.S. Rangasamy College of Technology (KSRCT), Tiruchengode**.

Currently, the application operates with **zero active backend server**. All dynamic actions—including administrator authentication, match scheduling, live/post-match score updates, knockout bracket winner selection, venue management, announcements, photo gallery uploads, quick-access configuration, and user feedback submissions—are executed exclusively inside the user's browser via `localStorage` and `sessionStorage`. Consequently:

1. **Multi-user synchronization does not exist:** Any update made by an administrator on one device is invisible to players, team managers, officials, and spectators on other devices.
2. **User-submitted data is lost to organizers:** Feedback submitted on a participant's phone is written only to that phone's `localStorage`.
3. **Authentication is client-side and bypassable:** Admin verification compares a SHA-256 hash embedded in the client bundle (`VITE_ADMIN_PASSWORD_HASH`) and stores a boolean flag in `sessionStorage`.
4. **Data sources are fragmented ("split-brain" state):** Several Admin views mutate `DataContext` keys in `localStorage`, while the corresponding public pages ignore `DataContext` and render separate hardcoded arrays or distinct `localStorage` keys.

This document establishes a verified baseline of the current repository, distinguishes verified codebase facts from operational assumptions, and defines the exact functional and non-functional requirements for the FastAPI + PostgreSQL backend.

---

## 2. Repository & Folder Structure Analysis

### 2.1 Current Directory Layout

```text
cricket-ksr/new 1/
├── android/                         # Capacitor 8 native Android project (com.kscrt.cricket, v1.6)
│   ├── app/
│   │   ├── build.gradle             # Android build config (versionCode 7, versionName "1.6")
│   │   ├── release.keystore         # [SECURITY ISSUE] Production signing keystore present in repo
│   │   └── src/                     # Native Android wrapper sources
│   └── .gitignore                   # Has *.keystore commented out
├── docs/
│   └── backend/                     # Backend architecture & engineering blueprint (this suite)
├── public/                          # Static assets served at web root
│   ├── images/                      # Institutional & footer imagery
│   ├── logos/                       # KSRCT, Anna University, AUSB, banner logos
│   └── *.webp / *.jpg / *.png       # Tourist attraction & campus photos
├── source/                          # Authoritative tournament source documents
│   ├── TOURNAMENT_SOURCE_DATA.md    # Consolidated master specification (142 teams, 142 matches)
│   ├── scraped_fixtures_2026_27.json# Structured JSON of 142 seeded teams & fixtures
│   ├── general_entries_30.11.2026.xlsx
│   ├── SZ Fixtures (M) 2026-27 *.pdf# Official AUSB fixtures, schedule & accommodation PDFs
│   ├── SZ IU - CRICKET MEN INTIMATION 2026-2027 Final 01.12.2026.docx
│   └── md folder/
│       └── SCHEDULE_MIGRATION_ANALYSIS.md # Notes from Women's -> Men's 2026-27 migration
├── src/
│   ├── App.tsx                      # Root router, QueryClientProvider, DataProvider, WhatsApp toast
│   ├── main.tsx                     # React 19 DOM entry point
│   ├── assets/                      # Bundled hero banners & South Zone maps
│   ├── components/
│   │   ├── common/ContactCard.tsx   # Phone/email contact card
│   │   ├── home/                    # HeroBanner, AboutSection, TournamentStats, QuickLinks, etc.
│   │   ├── layout/                  # AppLayout, Header, Footer, BottomNav, PremiumBackground
│   │   ├── matches/MatchCard.tsx    # Score/result display card
│   │   ├── schedule/                # FixturesView, MatchScheduleTable, MatchTimeView
│   │   ├── teams/TeamCard.tsx       # Participating university card
│   │   └── ui/                      # 49 shadcn/ui (Radix UI + Tailwind) primitives
│   ├── context/DataContext.tsx      # Global React Context backed by browser localStorage
│   ├── data/
│   │   ├── mockData.ts              # 142 teams + legacy mock matches, venues, logistics
│   │   ├── scheduleData.ts          # 142 knockout fixtures (17–27 Dec 2026) & session timings
│   │   └── teamsData.ts             # TEAM_POOLS dictionary (142 teams across Pools A, B, C, D)
│   ├── hooks/
│   │   ├── useAnnouncements.ts      # localStorage-backed announcements CRUD hook
│   │   ├── use-mobile.tsx           # Viewport breakpoint hook
│   │   └── use-toast.ts             # Toast state hook
│   ├── integrations/supabase/       # Unused auto-generated Supabase client with empty Database type
│   ├── layouts/AdminLayout.tsx      # Protected admin shell with sidebar & sessionStorage check
│   ├── lib/
│   │   ├── adminAuth.ts             # Client-side SHA-256 password check & sessionStorage token
│   │   ├── storage.ts               # Safe JSON localStorage wrapper (safeGetJSON / safeSetJSON)
│   │   └── utils.ts                 # Tailwind class merger (cn)
│   ├── pages/                       # 21 public page components + 9 admin page components
│   └── test/                        # Vitest setup with single placeholder example.test.ts
├── extract_teams.js                 # Node utility to extract unique teams from scheduleData.ts
├── generate_teams_data.js           # Node utility to generate teamsData.ts pool mapping
├── capacitor.config.ts              # Capacitor config (appId: com.kscrt.cricket, webDir: dist)
├── netlify.toml                     # Static hosting headers & SPA redirect rules
├── vercel.json                      # Static hosting security headers & SPA rewrite rules
├── vite.config.ts                   # Vite 5 build config with vendor chunk splitting
└── package.json                     # Dependencies & scripts
```

---

## 3. Frontend Architecture & Technology Stack

| Layer | Current Technology | Version | Usage Status |
|---|---|---|---|
| UI Library | React + TypeScript | `19.2.0` / `~5.9.3` | Active across all views |
| Build Tool | Vite (`@vitejs/plugin-react`) | `^5.4.11` | Active (`manualChunks` configured) |
| Routing | `react-router-dom` | `^6.30.3` | Active (`BrowserRouter` + `React.lazy` code splitting) |
| Styling & Components | Tailwind CSS + `shadcn/ui` (Radix UI) + `framer-motion` | `^3.4.17` / `^12.27.1` | Active (mobile-first glassmorphism UI + bottom nav) |
| Server State Library | `@tanstack/react-query` | `^5.90.19` | **Installed & `QueryClientProvider` mounted in `App.tsx`, but 0 queries/mutations implemented** |
| Forms & Validation | `react-hook-form` + `zod` | `^7.71.1` / `^4.3.5` | **Installed in `package.json`, but forms currently use raw `useState` without Zod validation** |
| Mobile Packaging | Capacitor (`@capacitor/core`, `@capacitor/android`) | `^8.0.1` | Active (`android/` project builds hybrid APK wrapping `dist/`) |
| Legacy Backend SDK | `@supabase/supabase-js` | `^2.78.0` | **Unused dead code** (`types.ts` has empty `Tables: {}`, never imported by any page/hook) |
| Testing | Vitest + Testing Library | `^3.2.4` | Configured, but only contains `expect(true).toBe(true)` |

---

## 4. Complete Inventory of Pages, Components & Workflows

### 4.1 Public User Pages & Workflows

| Route | Component | Purpose & User Workflow | Current Data Source |
|---|---|---|---|
| `/` | `src/pages/Index.tsx` | Landing page: Hero banner, tournament overview (Dec 17–27, 2026, 142 universities), quick links, state-wise stats (KA 47, TN 41, AP 28, TG 13, KL 12, PY 1), tourist promo, spirit section, welcome alert, WhatsApp CTA toast. | Hardcoded JSX constants in `src/components/home/*` |
| `/schedule` | `src/pages/Schedule.tsx` | 3-tab tournament center: **Match Time** (`MatchScheduleTable` matrix + date/session filter + recursive `"Winner of Match X"` resolver), **Upcoming** (full match list + inline admin edit/add/delete), **Pools** (`FixturesView` showing Pools A–D & AIU rules). | `localStorage['schedule_matches_v4']` seeded from `scheduleData.ts` + `TEAM_POOLS` (`teamsData.ts`) |
| `/match/:id` | `src/pages/MatchDetails.tsx` | Individual match detail view (match number, ground, date, session timing, team 1 vs team 2). | Static `MATCHES` import from `scheduleData.ts` (ignores `localStorage` edits) |
| `/results` | `src/pages/Results.tsx` | 2-tab standings center: **Points Table** (`#`, Team, P, W, L, Pts, NRR) and **Match Results** (`MatchCard` list with scores, winner, Player of the Match). | Hardcoded legacy Women's Cricket constants inside `Results.tsx` |
| `/teams` | `src/pages/Teams.tsx` | Searchable directory of all 142 participating universities (`TeamCard` with short code, name, manager, player count). | `DataContext.teams` (`localStorage['teams_v2']` seeded from `mockData.ts`) |
| `/venue` | `src/pages/Venue.tsx` | Directory of 9 match/reserve grounds across Tiruchengode, Pallipalayam, Sankari, Erode, Perundurai with distances, Google Maps links, matting-wicket instructions, and inline admin CRUD + photo upload. | `localStorage['venues_data']` + broken `localStorage['venue_images']` |
| `/accommodation` | `src/pages/Accommodation.tsx` | Managers accommodation (`Tanjore House`), players hostels (`Trichy`, `Madurai`, `Nilgiri`, `Teachers House`), fee/deposit rules (Rs. 200 bedding, Rs. 5,000 caution deposit), hostel contacts, and 11-day accommodation strength table (peak 1,152 residents on Dec 20). | Hardcoded arrays inside `Accommodation.tsx` |
| `/food` | `src/pages/Food.tsx` | 2-tab dining guide: **Official Meals** (token rates Rs. 100/150/100, timings, Food Committee roster) and **Nearby Places** (6 campus/nearby cafes & bakeries with map links). | Hardcoded arrays inside `Food.tsx` |
| `/transport` | `src/pages/Transport.tsx` | Erode/Tiruchengode pickup info (Rs. 2,000 one-way), optional Salem pickup, free hostel-to-ground match transport, and Transport Committee phone numbers. | Hardcoded arrays inside `Transport.tsx` |
| `/contacts` | `src/pages/Contacts.tsx` | Official WhatsApp group link, Organizing Committee contacts (AUSB Secretary, Accommodation & Transport coordinators), and Support Services phones. | Hardcoded arrays inside `Contacts.tsx` |
| `/emergency` | `src/pages/Emergency.tsx` | One-tap emergency dialer, first-aid notice, 24/7 campus & 108 ambulance numbers, and 5 local hospitals (KSR, Tiruchengode GH, KMCH, Soorya, MM Hospital) with map directions. | Hardcoded arrays inside `Emergency.tsx` |
| `/rules` | `src/pages/Rules.tsx` | 8-section accordion covering AIU rules, reporting (16 Dec Managers' Meeting), accommodation, transport, food, match formats (20/30/50 overs), officiating/ball fees (Rs. 2,500 + Rs. 1,000), 9 mandatory player eligibility documents, protests (Rs. 2,000 within 30 mins), plus inline admin text editing. | `localStorage['rules_data_v2']` seeded from `INITIAL_RULES` |
| `/gallery` | `src/pages/Gallery.tsx` | 3-tab photo gallery (`Opening`, `Matches`, `Awards`). | Hardcoded `placeholderImages` (`"Photo coming soon"`) |
| `/feedback` | `src/pages/Feedback.tsx` | Participant support/complaint submission form (`Name`, `Role` [Player, Team Manager, Coach, Match Official, Student/Spectator, Other], `Message`). | Appends to `DataContext.feedback` (`localStorage['feedback']`) |
| `/notifications` | `src/pages/Notifications.tsx` | Tournament alerts & notifications feed (linked from Header bell icon). | Hardcoded 1-item `notifications` array inside `Notifications.tsx` |
| `/committee` | `src/pages/Committee.tsx` | Patrons, AUSB Organizing Leadership, KSRCT Local Leadership, AUSB Members, and Functional Committees roster. | Hardcoded JSX inside `Committee.tsx` |
| `/discover` | `src/pages/Discover.tsx` | 9 regional tourist spots (Ardhanareeswarar Temple, Kodiveri Dam, Yercaud, Bhavani Kooduthurai, Namakkal Anjaneyar, VOC Park, Vellode Bird Sanctuary, Sathyamangalam, Bhavanisagar Dam). | Hardcoded `places` array inside `Discover.tsx` |
| `/anna-university` | `src/pages/AnnaUniversity.tsx` | Institutional profile & contact info for Anna University, Chennai. | Static JSX |
| `/ksrct` | `src/pages/KsrctPage.tsx` | Institutional profile & contact info for host KSRCT, Tiruchengode. | Static JSX |
| `/more` | `src/pages/More.tsx` | Mobile bottom-nav overflow menu linking to `/about`, `/rules`, `/gallery`, `/feedback`. | Hardcoded `menuItems` array |
| *(Unmounted)* | `src/pages/PrivacyPolicy.tsx` | App privacy policy page (referenced at `/privacy-policy` in `Header.tsx` and `Footer.tsx`, **but missing `<Route>` in `App.tsx`** -> hits 404 `NotFound.tsx`). | Static JSX |

### 4.2 Admin Panel Pages & Workflows

| Route | Component | Intended Admin Workflow | Current Target Storage |
|---|---|---|---|
| `/admin/login` | `src/pages/admin/Login.tsx` | Password login form verifying against `VITE_ADMIN_PASSWORD_HASH`. | `sessionStorage['admin_session_v1']` & `sessionStorage['admin_login_attempts_v1']` |
| `/admin/dashboard` | `src/pages/admin/Dashboard.tsx` | Summary cards showing total teams count and shortcut to announcements. | Reads `DataContext.teams` |
| `/admin/matches` | `src/pages/admin/ManageMatches.tsx` | Schedule new match, delete match, and update match status (`upcoming`/`live`/`completed`), winner, Player of the Match, result summary, and Team A/B scores. | `DataContext.matches` (`localStorage['matches']`) — **Update Save button is currently a broken no-op** |
| `/admin/teams` | `src/pages/admin/ManageTeams.tsx` | Add, edit, delete teams (name, shortName, captain, coach, manager, newline-delimited player roster). | `DataContext.teams` (`localStorage['teams_v2']`) |
| `/admin/venues` | `src/pages/admin/ManageVenues.tsx` | Add and delete venues (name, address, image URL, map link). | `DataContext.venues` (`localStorage['venues']`) |
| `/admin/announcements` | `src/pages/admin/ManageAnnouncements.tsx` | Post and delete announcements (`title`, `message`, `type`: `info` \| `important` \| `update`). | `useAnnouncements` (`localStorage['announcements']`) |
| `/admin/gallery` | `src/pages/admin/ManageGallery.tsx` | Drag-and-drop photo upload (<= 500 KB image converted to Base64 data URL) with caption, plus delete. | `DataContext.galleryImages` (`localStorage['galleryImages']`) |
| `/admin/quick-links` | `src/pages/admin/ManageQuickLinks.tsx` + `ContentManagers.tsx` | Edit home shortcut labels/paths and open slide-over CRUD drawers for Accommodation, Food Spots, and Transport routes. | `DataContext` (`quickLinks`, `accommodation`, `foodSpots`, `transport`) |
| `/admin/feedback` | `src/pages/admin/ManageFeedback.tsx` | Tabular inbox displaying submitted participant feedback (`date`, `name`, `role`, `message`). | Reads `DataContext.feedback` (`localStorage['feedback']`) |

---

## 5. Audit of Static Data, LocalStorage Usage & "Split-Brain" Bugs

### 5.1 Browser Storage Keys Inventory

| Storage Engine | Key Name | Reader / Writer | Critical Issue |
|---|---|---|---|
| `localStorage` | `teams_v2` | `DataContext.tsx` (`Teams.tsx`, `ManageTeams.tsx`) | Per-browser only; disconnected from `TEAM_POOLS` in `teamsData.ts`. |
| `localStorage` | `matches` | `DataContext.tsx` (`ManageMatches.tsx`) | **Orphaned:** Only contains 3 mock matches (`2027-01-22`); never displayed on `/schedule` or `/results`. |
| `localStorage` | `schedule_matches_v4` | `Schedule.tsx`, `MatchTimeView.tsx` | Separate 142-match dataset (`17–27 Dec 2026`); ignored by `/admin/matches` and `/match/:id`. |
| `localStorage` | `pointsTable` | `DataContext.tsx` | **Orphaned:** Never read by `Results.tsx` (which uses a local constant) and has no admin editor. |
| `localStorage` | `venues` | `DataContext.tsx` (`ManageVenues.tsx`) | **Orphaned:** `/admin/venues` edits this key, while `/venue` reads `venues_data`. |
| `localStorage` | `venues_data` | `Venue.tsx` | Separate 9-ground list; disconnected from `/admin/venues`. |
| `localStorage` | `venue_images` | `Venue.tsx` | **Bug (Data Loss):** `Venue.tsx` initializes `useState({})` and immediately overwrites `localStorage['venue_images']` with `{}` on mount. |
| `localStorage` | `accommodation` | `DataContext.tsx` (`AccommodationManager`) | **Orphaned:** `Accommodation.tsx` renders its own hardcoded `accommodations` constant. |
| `localStorage` | `foodSpots` | `DataContext.tsx` (`FoodManager`) | **Orphaned:** `Food.tsx` renders its own hardcoded `mealTimings` & `nearbyRestaurants` constants. |
| `localStorage` | `transport` | `DataContext.tsx` (`TransportManager`) | **Orphaned:** `Transport.tsx` renders its own hardcoded `transportArrangements` constant. |
| `localStorage` | `contacts` | `DataContext.tsx` | **Orphaned:** `Contacts.tsx` and `Emergency.tsx` use local constants; admin UI says `"Coming Soon"`. |
| `localStorage` | `galleryImages` | `DataContext.tsx` (`ManageGallery.tsx`) | **Orphaned & Quota Hazard:** Stores raw Base64 images in `localStorage`, while `Gallery.tsx` ignores it and renders `"Photo coming soon"`. |
| `localStorage` | `rules` | `DataContext.tsx` | **Orphaned:** `Rules.tsx` uses `rules_data_v2` instead. |
| `localStorage` | `rules_data_v2` | `Rules.tsx` | Local browser edits only; not shared across users. |
| `localStorage` | `quickLinks` / `quickLinksVersion` | `DataContext.tsx` (`ManageQuickLinks.tsx`) | **Orphaned:** `TournamentQuickLinks.tsx` on `/` renders a separate hardcoded 12-item array. |
| `localStorage` | `announcements` | `useAnnouncements.ts` (`ManageAnnouncements.tsx`) | **Orphaned:** Neither `AnnouncementCard.tsx` (Home) nor `Notifications.tsx` calls `useAnnouncements()`. |
| `localStorage` | `feedback` | `DataContext.tsx` (`Feedback.tsx`, `ManageFeedback.tsx`) | **Broken Workflow:** Participant submissions stay on the participant's device; admins never receive them. |
| `sessionStorage` | `admin_session_v1` | `adminAuth.ts` (`AdminLayout.tsx`, `Schedule.tsx`, `Venue.tsx`, `Rules.tsx`) | **Critical Vulnerability:** Setting `{"authenticated":true,"expiresAt":9999999999999}` in DevTools grants full admin UI access. |
| `sessionStorage` | `admin_login_attempts_v1` | `adminAuth.ts` | **Bypassable Rate Limit:** Clearing `sessionStorage` resets failed login attempts immediately. |

### 5.2 Additional Verified Code Defects

1. **No-Op Save Handler in `ManageMatches.tsx` (lines 254–278):** Inside the Update Match `<Dialog>`, both `<Button>` handlers contain only developer comments noting `updateMatch` scoping issues and execute zero state updates.
2. **Broken Logo `<img>` Tags in `ManageTeams.tsx` (line 187):** `mockData.ts` defines `logo: '🏏'` for all 142 seeded teams, while `ManageTeams.tsx` passes `src={team.logo}` to an `<img>` element, producing 142 broken image requests.
3. **Dead Navigation Links (`App.tsx` vs `Header.tsx` / `Footer.tsx` / `More.tsx`):**
   - `/privacy-policy` -> Component `src/pages/PrivacyPolicy.tsx` exists, linked in Header & Footer, unmounted in `App.tsx` (404).
   - `/about` -> Linked in `More.tsx`, unmounted in `App.tsx` (404).
   - `/terms` -> Linked in `Footer.tsx`, unmounted in `App.tsx` (404).
4. **Non-Unique Team Short Names (`mockData.ts`):** Abbreviations collide heavily across the 142 teams (e.g., `AU` is shared by 6 universities, `KU` and `PU` by 5 each, `BU` and `JNTU` by 4 each). Backend schemas must **not** enforce uniqueness on `short_name`.

---

## 6. Features Requiring Backend APIs

| Domain Module | Required Backend Capabilities | Real-Time Need |
|---|---|---|
| **Authentication & RBAC** | Server-side login, Argon2id password verification, short-lived JWT access tokens, rotating refresh tokens, server-side brute-force lockout, role-based access enforcement. | No |
| **Matches & Bracket Engine** | Unified 142-match fixture store, daily ground (`G1`–`G13`) & time assignment, live score updates, status transitions (`UPCOMING` -> `LIVE` -> `COMPLETED`), atomic knockout progression (`Winner of Match X` / `Loser of Match X` auto-populating downstream matches), and standings/NRR recalculation. | **Yes** (Live scores & bracket updates) |
| **Teams & Rosters** | Read/search/filter 142 seeded teams by pool/state/query; admin CRUD for captain, manager, coach, logo, and 16-player AIU rosters. | Low |
| **Venues & Grounds** | Unified directory of match & reserve grounds (up to 13 active grounds required on Dec 17–18), map coordinates/links, facilities, ground rules, and server-hosted ground photos. | Low |
| **Announcements & Notifications** | Admin publish/pin/delete alerts (`info`, `important`, `update`); public feed powering both Home `AnnouncementCard` and `/notifications` bell feed with unread badge support. | **Yes** (Urgent rain/venue alerts) |
| **Photo Gallery & Media** | Multipart image upload, MIME/magic-byte validation, automatic WebP compression & thumbnail generation, object storage persistence, categorized public pagination (`opening`, `matches`, `awards`). | No |
| **Logistics & Directory** | Unified read/admin-update APIs for Accommodations, Official Meals & Nearby Food Spots, Transport Routes, Contacts & Functional Committees, Emergency/Hospital directory, Rules sections, Tourist Places, and Quick Links. | No |
| **Feedback & Support** | Public rate-limited feedback submission persisted to PostgreSQL; admin inbox with status triage (`NEW`, `IN_REVIEW`, `RESOLVED`, `SPAM`) and audit notes. | No |

---

## 7. User Roles and Access Permissions

In accordance with `source/TOURNAMENT_SOURCE_DATA.md`, `PrivacyPolicy.tsx` (which explicitly states the app is privacy-first and does **not** require general users/players to register personal accounts), and operational tournament needs, we do **not** invent unnecessary login walls for spectators or players. Access is structured into **4 pragmatic roles**:

| Role | Who Uses It | Authentication | Permitted Operations |
|---|---|---|---|
| **`PUBLIC` (Anonymous)** | Players, Team Managers, Coaches, Spectators, Students | None required | Read all schedules, live scores, results, standings, teams, venues, accommodations, food, transport, contacts, emergency numbers, rules, gallery, announcements, tourist places; submit rate-limited feedback. |
| **`SCORER` (Match Official)** | TNCA / KSRCT Ground Scorers & Match Liaisons (up to 13 concurrent grounds) | JWT + Refresh Token | Update live scores, overs, status (`LIVE` / `COMPLETED`), result summary, winner, and Player of the Match for matches (optionally scoped to assigned ground/date). Cannot delete teams, alter rules, or manage users. |
| **`TOURNAMENT_ADMIN`** | AUSB & KSRCT Organizing Secretaries / Functional Committee Leads | JWT + Refresh Token | Full CRUD across matches, daily venue assignments, teams/rosters, venues, announcements, gallery uploads, accommodations, food, transport, contacts, rules, quick links, and feedback triage. |
| **`SUPER_ADMIN`** | System Administrator / Registration & App Committee Lead | JWT + Refresh Token | All `TOURNAMENT_ADMIN` permissions + user account provisioning, role assignment, password resets, tournament configuration, and read access to immutable security/audit logs. |

---

## 8. Security, Performance & Architectural Issues Summary

### 8.1 Security Issues (Verified)
1. **Exposed Credential Hash & Unsalted Fast Hash (`src/lib/adminAuth.ts`):** `VITE_ADMIN_PASSWORD_HASH` is bundled into client JS and uses raw unsalted SHA-256 (vulnerable to instant GPU rainbow/dictionary cracking).
2. **Client-Side Authorization Bypass (`src/layouts/AdminLayout.tsx`, `Schedule.tsx`, `Venue.tsx`, `Rules.tsx`):** `isAdminAuthenticated()` only checks `sessionStorage`. Even with a backend, every write endpoint must enforce server-side JWT + RBAC verification.
3. **Keystore & `.env` Exposure Risk (`.gitignore`, `android/.gitignore`):** `android/app/release.keystore` exists in the workspace while `*.keystore` is commented out in `android/.gitignore`, and root `.gitignore` only ignores `*.local` (not `.env`).
4. **Unvalidated Base64 Image Storage (`ManageGallery.tsx`, `Venue.tsx`):** Client-side `accept="image/*"` can be bypassed; SVG uploads rendered directly or unsafe URLs in `mapLink` (`javascript:` URI injection if unvalidated) create Stored XSS vectors.

### 8.2 Performance & Mobile Issues (Verified)
1. **LocalStorage Synchronous Serialization Bottleneck:** Every state change in `DataContext` synchronously `JSON.stringify`s entire arrays (142 teams, gallery Base64 blobs) on the main UI thread.
2. **Large Unoptimized Public Assets:** Several images in `public/` and `src/assets/` exceed optimal mobile sizes, and `Gallery` / `Venue` lack server-generated thumbnails.
3. **Capacitor Hybrid Origin Constraints:** Because the app also ships as an Android APK (`com.kscrt.cricket`), relative `/api/v1` paths fail inside Capacitor WebView (`https://localhost` or `capacitor://localhost`). The frontend requires an explicit `VITE_API_BASE_URL` and backend CORS support for Capacitor origins.

---

## 9. Verified Findings vs. Assumptions

| Item | Classification | Evidence / Rationale |
|---|---|---|
| Tournament has 142 universities in 4 pools (A–D) and 142 matches across Dec 17–27, 2026 | **Verified Finding** | Confirmed in `source/TOURNAMENT_SOURCE_DATA.md`, `src/data/scheduleData.ts`, and `src/data/teamsData.ts`. |
| Days 1–2 (Dec 17–18) run 13 concurrent matches per session (`FN` & `AN`), requiring up to 13 grounds | **Verified Finding** | Confirmed in `TOURNAMENT_SOURCE_DATA.md` Section 4 & 7 (`Matches 1–13` FN, `14–26` AN) whereas `Venue.tsx` currently lists 8 main + 1 reserve ground. |
| Public visitors (players/spectators) do not log in; only staff/admins authenticate | **Verified Finding** | Confirmed in `src/pages/PrivacyPolicy.tsx` Section 2 & absence of public user auth UI. |
| React Query (`@tanstack/react-query` v5) and Zod (`v4`) are already installed in `package.json` | **Verified Finding** | Confirmed in `package.json` lines 46 & 68 and `src/App.tsx` lines 4, 47–56, 86. |
| Introducing `SCORER` role alongside `TOURNAMENT_ADMIN` and `SUPER_ADMIN` | **Architectural Proposal / Assumption** | With 13 simultaneous matches across grounds up to 38 km apart, ground scorers need score-entry access without full destructive admin privileges. |
| Match scores require summary totals (`runs/wickets (overs)`) rather than ball-by-ball wagon wheels | **Verified Finding** | Confirmed in `New Text Document.txt` line 50 (`Scores (total score only)`), `MatchCard.tsx`, and `ManageMatches.tsx`. |
| Peak organic traffic occurs during match completion windows & knockout days (Dec 24–27) | **Capacity Assumption** | Modeled across 100, 1,000, 10,000, and 50,000 concurrent-user tiers in `08-scalability-plan.md`. |
