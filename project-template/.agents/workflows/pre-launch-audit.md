---
description: Pre-launch and client-handover audit (security, function, content, missing pages, SEO, speed, accessibility)
---

# Pre-Launch Audit

Run against the real project and, where possible, the deployed preview. Mark an item PASS only with evidence (a command result, a file/line, a test). Otherwise mark it FAIL or NOT VERIFIED. Do not modify files in this workflow; report only.

1. **Security (release blocker).** Search the repo and git history for API keys, tokens, passwords. Confirm `.env` is not committed and env vars are set in hosting. Check authorization (users cannot read other users' data by changing an ID), database access rules (e.g. Supabase RLS), server-side validation, `npm audit`, HTTPS and security headers.
2. **Does it work.** List every button, link and form and check each has a real handler. Look for placeholder buttons and fake success messages. Contact form, payment, booking and login flows must be verified at the receiving end, not only by a success message. Check error states (empty fields, invalid input, 404).
3. **Content and placeholders.** Search for `lorem ipsum`, `your company`, `example.com`, demo phone numbers, stock captions, `[placeholders]`. Flag every claim, testimonial, statistic and price that is not confirmed by me. Confirm business name, address, hours and social links are consistent everywhere.
4. **Missing pages and states.** Check which of these exist and which apply to this site type:
   - Legal: Privacy Policy, Terms of Service, Cookie Policy, Cookie Preferences, Refund, Cancellation, Shipping, Return/Exchange, Disclaimer, Accessibility Statement, Data Processing Agreement, Acceptable Use, Security Policy, Responsible Disclosure, Community Guidelines.
   - Customer lifecycle: Login, Register, Email Verification, Forgot/Reset Password, Onboarding, Account Settings, Billing, Upgrade, Downgrade, Cancel Subscription, Payment Success/Failed/Pending, Support, Help Center.
   - UX states: 404, 403, 500, Maintenance, Offline, Empty State, No Search Results, Loading, Error, Success, Session Expired.
   Report missing ones as "needed" or "not applicable" with a reason. Do not copy template policies blindly; policies must be confirmed by the client.
5. **SEO technical.** Walk the "Check before going live" lists in `seo-rules/SEO-TECHNICAL.md`, `RENDERING.md` and `SCHEMA.md`. Verify with real output (built HTML, route table, `/robots.txt`, `/sitemap.xml`, JSON-LD in page source).
6. **Performance.** Walk `seo-rules/PERFORMANCE.md` section 11. Identify the LCP element per page template. If Lighthouse/PageSpeed cannot be run here, say NOT VERIFIED and tell me what to run.
7. **Accessibility.** Walk `seo-rules/ACCESSIBILITY.md` section 14. Automated checks are not enough; list what needs a manual keyboard/zoom/screen-reader pass.
8. **Handover.** Confirm what must be owned by the client (domain, hosting, repo, analytics, accounts), that deploy/env/update instructions are documented, backups exist, and support terms are agreed. List anything you cannot verify from code.
9. **Report.** Produce a table: area, item, PASS/FAIL/NOT VERIFIED, evidence. Put release blockers first. If credentials may have been exposed or authorization/database rules are unverified, state clearly that the site must not be handed over.
