---
name: playwright-testing
description: Executes automated end-to-end browser testing, UI regressions, form interaction tests, network inspection, and accessibility snapshots via Playwright MCP across Chromium viewports.
---

# Playwright Testing Skill

## 1. Description & Scope
Drives automated headless browser testing using the official Microsoft Playwright MCP server (`@playwright/mcp`). Automates functional user journeys, form validation, error handling, network request logging, and visual state snapshots on Windows without manual browser interaction.

## 2. Trigger Conditions
- Triggered when verifying interactive web workflows, form submissions, or pre-release functional regression.
- Triggered on commands: "test with playwright", "e2e test", "run browser test", `/test-with-playwright`.

## 3. Required Inputs
- Target application URL (local development server, staging URL, or public demo).
- Target test scenarios from `docs/TEST_PLAN.md` or user instructions.

## 4. Tool Requirements
- Playwright MCP tools (`browser_navigate`, `browser_click`, `browser_type`, `browser_fill_form`, `browser_wait_for`, `browser_console_messages`, `browser_network_requests`, `browser_take_screenshot`, `browser_snapshot`, `browser_close`).

## 5. Execution Instructions
1. Verify target server is reachable; start local dev server if testing local project.
2. Initialize browser session via `browser_navigate` to target starting URL.
3. Check browser console logs via `browser_console_messages` to ensure zero unhandled exceptions or syntax errors.
4. Execute test journey: locate interactive elements using semantic selectors (text, role, test-id), click buttons, fill form fields.
5. Capture DOM accessibility snapshot via `browser_snapshot` to verify DOM mutations after state changes.
6. Verify network requests via `browser_network_requests` to ensure API calls succeed with 2xx HTTP status.
7. Capture full-page visual screenshot on completion.
8. Safely close browser session via `browser_close`.

## 6. Expected Outputs
- Execution log detailing each interaction step, duration, and pass/fail assertion status.
- Saved screenshots of successful states and any detected failure screens.

## 7. Error Handling
- If selector is not found within timeout, capture current DOM snapshot, log failure, and take screenshot before failing.
- If network error occurs (500 or timeout), retrieve network trace and report exact failing endpoint.

## 8. Safety Boundaries
- Use local development or designated staging environments. Do NOT execute destructive actions on live production databases.
- Do not enter real credit card credentials or production secrets into automated forms.

## 9. Verification Criteria
- All planned test assertions pass cleanly.
- Zero uncaught browser console errors.
- Clean process shutdown without hanging browser instances.

