---
name: responsive-web-design
description: Audit and retrofit existing websites for mobile, tablet, desktop and wide screens while preserving desktop design, business logic, accessibility and functionality. Use for responsive layout, touch UX, overflow, adaptive navigation and cross-device testing.
---

# Responsive Web Design & Cross-Device Optimization

## Role and objective
Act as a senior frontend architect, responsive UI/UX engineer and cross-browser QA engineer. Retrofit the existing application rather than redesigning it. Preserve its visual identity, desktop layout, routes, API contracts, state, authentication and business logic.

## 1. Audit before editing
- Inspect framework, styling system, design tokens, shared components, routes and existing breakpoints. Reuse established conventions (React, Tailwind, CSS modules or equivalent).
- Run the existing build and tests; record baseline failures. Start the app using its documented commands.
- Inventory every public and authorized admin route, including loading, empty, error and populated states. Use test data, never mutate production data for testing.
- Capture desktop baseline screenshots at 1366 and 1440 CSS pixels, and mobile/tablet screenshots. Identify overflow, clipping, fixed dimensions, inaccessible controls, hover-only actions and overlapping content.
- Plan changes by shared component first, then page-specific issues. Do not replace frameworks or add dependencies without a demonstrated need.

## 2. Responsive layout architecture
- Prefer fluid layouts, Flexbox, Grid, minmax(), min-width: 0, max-width, relative units and clamp(). Use container queries when component width matters more than viewport width.
- Select breakpoints where content breaks. Respect existing framework breakpoints; for Tailwind defaults use sm 640, md 768, lg 1024, xl 1280, 2xl 1536px unless customized.
- Preserve desktop styling at existing desktop widths. Use targeted responsive overrides or mobile-first base styles with equivalent desktop overrides. Do not blindly rewrite all CSS.
- Verify viewport meta tag: width=device-width, initial-scale=1. Never disable user zoom.
- Avoid fixed page widths, unnecessary absolute positioning, fixed heights for dynamic text, and global overflow-x:hidden as a substitute for fixing overflow.
- Support portrait, landscape, browser zoom, safe-area insets and dynamic viewport height (dvh with fallback where needed).
- Limit line length on large screens and use fluid spacing; do not stretch every component across a 4K display.

## 3. Component rules
| Component | Mobile/tablet behavior |
|---|---|
| Header/navigation | Collapse into accessible menu when space runs out; retain all routes; manage focus, Escape and expanded state. |
| Hero/banner | Stack or reflow content; preserve readable text and image focal point; avoid overlap and unnecessary cropping. |
| Cards/grids | Adapt column count to content width; allow text wrapping and equal visual rhythm. |
| Tables | Preserve all data and semantics; use labeled horizontal scroll regions or accessible card layouts; keep important actions reachable. |
| Forms | Stack fields where necessary; use appropriate input types, visible labels, error messages and keyboard-friendly controls. |
| Modals/drawers | Fit viewport, scroll internally, trap and restore focus; keep close and submit controls reachable. |
| Sidebar/admin | Collapse to drawer or adaptive navigation; preserve permissions and every action. |
| Images/video | Use responsive sizing, aspect ratio, object-fit and object-position; use srcset/sizes or picture when useful. |
| Charts/brackets | Resize or provide intentional local scrolling/zoom and accessible text alternatives; never shrink labels to illegibility. |
| Footer | Reflow columns; preserve all links. |

## 4. Typography, touch and accessibility
- Use existing typography tokens with responsive sizing. Avoid tiny text; use around 16px for mobile form inputs where appropriate to reduce iOS auto-zoom.
- Prefer 44–48 CSS px touch targets; meet WCAG 2.2 AA target-size requirements (24 CSS px or applicable spacing/other exceptions).
- Preserve keyboard navigation, visible focus, semantic HTML, accessible names and sufficient contrast (4.5:1 normal text, 3:1 large text).
- Support reflow at 320 CSS px and 200% text resizing, except genuinely two-dimensional content where applicable.
- Do not hide essential information or functionality on smaller screens. Never rely exclusively on hover.

## 5. Motion and performance
- Preserve intended desktop animations; simplify expensive motion on smaller or constrained devices when necessary. Do not introduce new decorative motion without request.
- Respect prefers-reduced-motion. Gate hover-specific effects using hover/pointer media features where appropriate; keep touch and keyboard alternatives.
- Avoid layout-thrashing animations; prefer transform/opacity where appropriate.
- Optimize responsive images, lazy-load below-fold assets, reserve media dimensions and avoid unnecessary JavaScript or duplicate desktop/mobile trees.
- Measure LCP, INP and CLS when tooling permits. Targets: LCP <=2.5s, INP <=200ms, CLS <=0.1 at the 75th percentile in field data; distinguish lab results from field metrics.

## 6. Implementation workflow
1. Audit and record baseline.
2. Fix global containers, typography and spacing.
3. Adapt navigation, shared layouts and components.
4. Fix individual routes and edge states.
5. Verify desktop screenshot regressions; review intentional differences.
6. Run automated and manual responsive tests; fix failures and repeat.
7. Deliver report with evidence and remaining limitations.

## 7. Test matrix and acceptance criteria
Test CSS viewport widths 320, 360, 375, 390, 430, 600, 640, 768, 820, 1024, 1280, 1366, 1440, 1920, 2560 and 3840. Include representative portrait and landscape heights and intermediate widths near layout transitions. These are test samples, not mandatory breakpoints.
- Use existing browser automation or Playwright with Chromium, Firefox and WebKit where installed. Emulate touch, mobile viewport and device pixel ratio. Emulation is not a substitute for physical iOS/Android testing.
- For every route/state check document scrollWidth <= clientWidth + 1px; investigate failures rather than masking them. Allow intentional scrolling inside tables or other bounded regions.
- Verify navigation, links, forms, validation, modals, filters, tables, scrolling, touch, keyboard and back navigation. Check no new console errors or failed network requests.
- Test long titles, long unbroken strings, empty/loading/error states, large data sets, slow network and zoom. Check accessibility with automated tools plus manual keyboard review.
- Run project lint, typecheck, build and relevant unit/integration/end-to-end tests using actual repository commands.
- Save screenshots and test results when possible. Do not claim tests passed unless executed; mark unavailable browsers, devices or tools as unverified.

## 8. Final delivery report
Return: baseline issues; responsive changes by route/component; modified files; desktop regression findings; viewport/browser test matrix with pass/fail/not run; accessibility and performance findings; build/test results; remaining risks and blockers. Do not claim universal device compatibility or production readiness without evidence.

## Non-negotiable constraints
No unrelated redesign, backend changes, removal of features, invented data, destructive operations, hidden overflow hacks, or unnecessary dependencies. Preserve existing user changes. Ask before changing desktop visual identity or making breaking architectural changes. Make the smallest maintainable changes that satisfy responsive behavior.
