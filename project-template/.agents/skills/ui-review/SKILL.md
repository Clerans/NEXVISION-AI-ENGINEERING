---
name: ui-review
description: Audits web user interfaces against design specifications, responsive viewports (mobile/desktop), WCAG 2.2 AA accessibility, visual hierarchy, and the 42 required production pages checklist.
---

# UI/UX Review Skill

## 1. Description & Scope
Performs comprehensive multi-viewport visual, structural, and behavioral auditing of web interfaces. Verifies compliance with `docs/UI_UX_DESIGN.md`, audits touch targets, color contrast, typography hierarchy, and checks for all 42 essential production pages and states.

## 2. Trigger Conditions
- Triggered when reviewing new screens, components, or pre-release UI changes.
- Triggered on commands: "ui review", "audit design", "check responsive layout", `/ui-review`.

## 3. Required Inputs
- Target screen URL or component source code.
- Target viewports: Mobile (390px / 412px width) and Desktop (1280px / 1440px width).
- Design tokens from `docs/UI_UX_DESIGN.md`.

## 4. Tool Requirements
- Playwright MCP (`browser_navigate`, `browser_screenshot`, `browser_snapshot`, `browser_resize`).
- Source inspection tools (`read_file`, `search_code`).

## 5. Execution Instructions
1. Inspect design tokens in `docs/UI_UX_DESIGN.md` (colors, typography, spacing).
2. Launch Playwright MCP and navigate to target route in mobile viewport (390×844).
3. Capture DOM snapshot and visual screenshot; verify no horizontal scroll at 320px width.
4. Verify touch targets are at least 44×44px with adequate spacing.
5. Resize to desktop viewport (1440×900) and verify grid layout and navigation behavior.
6. Verify WCAG 2.2 AA color contrast ratios (≥ 4.5:1 body copy, ≥ 3:1 large text and UI elements).
7. Cross-reference active routes against the 42-page production checklist (15 legal, 16 lifecycle, 11 UX states).
8. Report identified defects, visual regressions, and missing states.

## 6. Expected Outputs
- Structured UI/UX audit report listing verified viewports, contrast checks, and layout findings.
- Screenshots of verified mobile and desktop layouts saved to audit artifacts.

## 7. Error Handling
- If local server is not running, instruct user or start local dev server before probing.
- If page returns 500 or 404, log error details and record as a critical UI defect.

## 8. Safety Boundaries
- Do not submit mutating forms on production environments. Use staging or demo mock data.
- Read-only visual inspection; do not alter production database state.

## 9. Verification Criteria
- Zero horizontal overflow on mobile viewports.
- All interactive controls have visible focus rings and accessible labels.
- Verified presence of essential UX states (Empty, Loading, Error).

