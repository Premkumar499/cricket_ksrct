# South Zone Men's Cricket 2026–27 — PDF Analysis & Schedule Migration Guide

**Source PDF:** `source/SZ Fixtures (M) 2026-27 F.pdf`  
**Scraped Data Output:** `source/scraped_fixtures_2026_27.json` (142 teams, 138 matches)

---

## 1. PDF Data Analysis

### Tournament Overview
- **Tournament:** South Zone Inter-University Men's Cricket 2026–27
- **Format:** Single-elimination knockout across **4 Pools (A, B, C, D)**
- **Total Teams:** **142** universities
  - **Pool A:** 36 teams (Seeds `1–36`) → 35 matches (Pool Final: **Match 135**)
  - **Pool B:** 35 teams (Seeds `37–71`) → 34 matches (Pool Final: **Match 136**)
  - **Pool C:** 36 teams (Seeds `72–107`) → 35 matches (Pool Final: **Match 137**)
  - **Pool D:** 35 teams (Seeds `108–142`) → 34 matches (Pool Final: **Match 138**)
- **Total Matches in PDF:** **138 matches** (`Match 1` to `Match 138`)
- **Dates:** **17.12.2026 to 25.12.2026** (9 days)
- **Sessions:** `FN` (Forenoon / Morning) and `AN` (Afternoon)

### Match Volume by Date & Session

| Date | Forenoon (`FN`) | Afternoon (`AN`) | Total / Day |
| :--- | :---: | :---: | :---: |
| **17.12.2026** | 13 | 13 | **26** |
| **18.12.2026** | 13 | 13 | **26** |
| **19.12.2026** | 11 | 11 | **22** |
| **20.12.2026** | 8 | 8 | **16** |
| **21.12.2026** | 8 | 8 | **16** |
| **22.12.2026** | 8 | 8 | **16** |
| **23.12.2026** | 4 | 4 | **8** |
| **24.12.2026** | 2 | 2 | **4** |
| **25.12.2026** | 2 | 2 | **4** |
| **Total** | **69** | **69** | **138** |

### Key Observations & Gaps in the PDF
1. **No Venues / Grounds Listed:** The PDF only specifies Match No., Date, and Session (`FN` / `AN`). Notice that **17.12.2026** and **18.12.2026** have **13 concurrent matches per session**, whereas the current app's schedule matrix only has **8 grounds** (`KSRCT G1` – `KONGU G8`).
2. **Post-Pool Knockout Matches Not Included:** Matches `135–138` on `25.12.2026` crown the 4 Pool Winners. Semi-Finals (Pool A vs B, Pool C vs D), 3rd Place, and Final are not in this PDF.
3. **Top-Seed Byes:** Each pool has 35 or 36 teams (not 32), so Matches `1–10` on `17.12.2026 FN` are preliminary play-in matches, and several higher seeds receive byes into Round 2 (`17.12.2026`–`19.12.2026`) or Round 3 (`20.12.2026`–`21.12.2026`).

---

## 2. Current App vs. New PDF Comparison

| Aspect | Current App | New PDF (`SZ Fixtures (M) 2026-27 F.pdf`) |
| :--- | :--- | :--- |
| **Category** | Women's Cricket 2026 | Men's Cricket 2026–27 |
| **Dates** | 27 Jan – 01 Feb 2026 | 17 Dec – 25 Dec 2026 (+ Finals if added) |
| **Teams** | 47 teams | 142 teams |
| **Matches** | 47 matches (incl. SF & Final) | 138 pool matches (Pool Finals 135–138) |
| **Grounds** | 8 grounds (`G1`–`G8`) | Not specified (needs up to 13 grounds/slots on Dec 17–18) |

---

## 3. How We Will Change the Schedule Info in the Codebase

To cleanly migrate the app to the new schedule, here are the exact files that need to be updated:

### A. Core Schedule & Team Data (Required)
1. **`src/data/scheduleData.ts`**
   - Replace the 47 `MATCHES` entries with the **138 scraped matches** from `source/scraped_fixtures_2026_27.json` (plus SF/Final if desired).
   - Keep `id`, `date` (e.g., `"17 Dec 2026"`), `session` (`"Morning"` for `FN`, `"Afternoon"` for `AN`), `venue`, `team1`, `team2` (using `"Winner of Match X"` so `MatchTimeView` auto-resolves winners).
   - Verify `SESSIONS` (`Morning` / `Afternoon` start times).

2. **`src/data/teamsData.ts`**
   - Replace `TEAM_POOLS` with all **142 teams** mapped to `"Pool A"`, `"Pool B"`, `"Pool C"`, or `"Pool D"`.

3. **`src/components/schedule/FixturesView.tsx`**
   - Currently hardcodes `poolATeams`, `poolBTeams`, `poolCTeams`, `poolDTeams` (lines 43–74).
   - **Recommended:** Derive the 4 pool lists dynamically from `TEAM_POOLS` in `src/data/teamsData.ts` so team names never go out of sync.

4. **`src/components/schedule/MatchScheduleTable.tsx`**
   - Currently hardcodes an 8-ground matrix for `27.01.2026`–`01.02.2026`.
   - Update to render the `17.12.2026`–`25.12.2026` matrix dynamically from `MATCHES` (or update columns/rows once venue assignments are confirmed).

5. **Cache-Bust `localStorage` Key in `src/pages/Schedule.tsx` & `src/components/schedule/MatchTimeView.tsx`**
   - Both files read `localStorage.getItem('schedule_matches_v2')`.
   - **Important:** Bump the key to `'schedule_matches_v3'` so browsers that already visited the old schedule do not stay stuck on cached Jan 2026 data.

### B. Secondary Data & Home Page Copy (Optional / Recommended)
6. **`src/data/mockData.ts`** — Update `TEAMS` and `MATCHES` if used by `Results`, `Teams`, or `Admin` (`ManageMatches.tsx`).
7. **Home & Tournament Branding** (currently says *Women's Cricket* and *Jan 26 - Feb 02, 2026*):
   - `src/components/home/HeroBanner.tsx`
   - `src/components/home/AboutSection.tsx`
   - `src/components/home/CountdownTimer.tsx` (currently `2026-02-15T09:00:00`)
   - `src/components/home/SpiritSection.tsx`
   - `src/components/home/AnnouncementCard.tsx` & `src/hooks/useAnnouncements.ts`

---

## 4. Decisions Needed Before Applying Changes

1. **Venues / Grounds:** Since Dec 17 & Dec 18 have **13 matches per session**, how should grounds be assigned? (e.g., list 13 grounds, mark as `"TBD"`, or split into additional time slots?)
2. **Semi-Finals & Final:** Should we add SF1 (`Winner of Match 135` vs `Winner of Match 136`), SF2 (`Winner of Match 137` vs `Winner of Match 138`), 3rd Place, and Final after Dec 25?
3. **Date Format:** Prefer `"17 Dec 2026"` (matching current app style) or `"17.12.2026"` (matching PDF)?
4. **Branding Update:** Should we also update the Home page text from "Women's Cricket / Jan 26 - Feb 02, 2026" to "Men's Cricket / Dec 17 - Dec 25, 2026"?
