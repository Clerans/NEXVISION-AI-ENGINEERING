---
name: accessibility-audit
description: Audits web accessibility against WCAG 2.2 AA standards, verifying semantic HTML landmarks, 4.5:1 / 3:1 color contrast, full keyboard operability, visible focus rings, ARIA states, and touch targets.
---

# Accessibility Audit Skill

## 1. Description & Scope
Performs thorough accessibility auditing against the W3C Web Content Accessibility Guidelines (WCAG 2.2 Level AA) as codified in `seo-rules/ACCESSIBILITY.md`. Combines automated DOM inspection with behavioral keyboard navigation checks to ensure barrier-free usability for assistive technologies.

## 2. Trigger Conditions
- Triggered when auditing accessibility compliance, reviewing forms/modals, or preparing release gates.
- Triggered on commands: "accessibility audit", "audit wcag", "check contrast", "keyboard audit".

## 3. Required Inputs
- Target screen URL or component template.
- WCAG 2.2 AA rules from `seo-rules/ACCESSIBILITY.md`.

## 4. Tool Requirements
- Playwright MCP / browser DOM inspector (`browser_navigate`, `browser_snapshot`, `browser_press_key`, `browser_evaluate`).
- Contrast evaluation scripts.

## 5. Execution Instructions
1. **Semantic Structure & Landmarks:**
   - Confirm presence of landmark elements: `<header>`, `<nav>`, `<main>` (exactly one per page), and `<footer>`.
   - Confirm "Skip to main content" link exists as the first focusable element.
   - Confirm `<html lang="...">` is set correctly.
2. **Keyboard Operability & Focus:**
   - Tab through the entire page. Verify all interactive elements (buttons, links, inputs, dropdowns) are focusable in logical visual order.
   - Verify every focused element displays a high-visibility focus ring (contrast ≥ 3:1).
   - Test modal dialogs and slide-over menus: confirm focus is trapped inside while open, closes on `Escape` key, and returns focus to the trigger button upon closing.
3. **Color Contrast Analysis:**
   - Audit text contrast: body text must be ≥ 4.5:1 against canvas; large text (≥ 24px, or ≥ 18.66px bold) and UI borders/focus rings must be ≥ 3:1.
   - Check all states: hover, focus, error, and placeholder.
   - Verify color is never used as the sole conveyor of information (e.g. error states have accompanying text or icons).
4. **Forms & Interactive Widgets:**
   - Verify every form `<input>` is explicitly associated with a visible `<label>`. (Placeholder text is not a label).
   - Verify error messages are programmatically tied to inputs via `aria-describedby` and announced to screen readers.
5. **Alternative Text & Images:**
   - Verify all informational images have concise, meaningful `alt` text.
   - Verify purely decorative images or icons have `alt=""` or `aria-hidden="true"`.
6. **Touch Targets & Zoom:**
   - Verify interactive tap targets are at least 44×44px on mobile viewports.
   - Verify zoom is never disabled (`maximum-scale=1` or `user-scalable=no` banned).

## 6. Expected Outputs
- Detailed WCAG 2.2 AA audit scorecard listing tested criteria, passing elements, and flagged violations with CSS selectors.
- Remediation guidance for contrast failures, missing labels, or keyboard traps.

## 7. Error Handling
- Automated tools alone cannot certify full WCAG compliance. Clearly state that automated checks must be supplemented with manual screen reader verification (NVDA, VoiceOver).

## 8. Safety Boundaries
- Read-only DOM and visual inspection; do not alter live database records.

## 9. Verification Criteria
- Zero critical or serious accessibility violations detected in automated DOM scan.
- 100% keyboard operability verified with zero focus traps.

