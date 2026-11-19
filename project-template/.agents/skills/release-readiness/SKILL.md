---
name: release-readiness
description: Validates overall production readiness against the master 42-page checklist (15 legal, 16 customer lifecycle, 11 UX states) and pre-launch quality gates before customer handover.
---

# Release Readiness Skill

## 1. Description & Scope
Performs the definitive pre-launch release gate audit for software projects and AI-built websites. Evaluates the codebase against the 8 Quality Gates in `checklist-ai-website-launch.txt` and the master 42-Page Completeness Checklist in `docs/standards/PRODUCTION_CHECKLIST.md`.

## 2. Trigger Conditions
- Triggered before customer handover, staging promotion, or production cutover.
- Triggered on commands: "release readiness", "pre-launch audit", "check release gates", `/pre-launch-audit`.

## 3. Required Inputs
- Target project repository and live staging/production deployment URL.
- Master Production Checklist (`docs/standards/PRODUCTION_CHECKLIST.md`).

## 4. Tool Requirements
- Codebase inspection tools (`read_file`, `search_code`).
- Browser automation (Playwright MCP) and HTTP verification tools.

## 5. Execution Instructions
1. **Gate 1 (Security):** Verify zero secrets committed, `.env` excluded from version control, server-side auth/permissions verified, RLS rules active.
2. **Gate 2 (Real Functionality):** Verify all primary user journeys end-to-end; confirm form submissions reach destination service.
3. **Gate 3 (Content & Placeholders):** Search repository for `lorem ipsum`, `example.com`, placeholder phone numbers, and unverified AI claims.
4. **Gate 4 (Mobile & A11y):** Verify mobile responsiveness, tap targets, and WCAG 2.2 AA contrast.
5. **Gate 5 (SEO Readiness):** Verify unique metadata, H1 tags, sitemap.xml, robots.txt, and canonical URLs.
6. **Gate 6 (The 42-Page Verification):**
   - Verify 15 Legal Pages: Privacy Policy, Terms of Service, Cookie Policy, Cookie Preferences, Refund, Cancellation, Shipping, Return/Exchange, Disclaimer, Accessibility Statement, DPA, Acceptable Use, Security Policy, Responsible Disclosure, Community Guidelines.
   - Verify 16 Customer Lifecycle Pages: Login, Register, Email Verify, Forgot Password, Reset Password, Onboarding, Account Settings, Billing, Upgrade, Downgrade, Cancel Subscription, Payment Success, Payment Failed, Payment Pending, Support, Help Center.
   - Verify 11 UX States: 404, 403, 500, Maintenance, Offline, Empty State, No Search Results, Loading, Error, Success Toast, Session Expired.
7. **Gate 7 (Legal & Ownership):** Verify custom domain connected, SSL active, analytics configured, and hosting ownership ready for handover.
8. **Gate 8 (Disaster Recovery):** Confirm database backup automation is active and verified.

## 6. Expected Outputs
- Comprehensive Release Readiness Report with explicit PASS, FAIL, or BLOCKED status per gate.
- Final release sign-off recommendation (APPROVED FOR RELEASE or NOT APPROVED with remediation items).

## 7. Error Handling
- Never manufacturer a 100% score. If an item cannot be tested without credentials or third-party access, classify as BLOCKED or NOT VERIFIED with explanation.

## 8. Safety Boundaries
- Do not deploy to production or hand over project if security gates fail or credentials remain exposed.

## 9. Verification Criteria
- 100% of applicable mandatory gates pass with documented empirical evidence.

