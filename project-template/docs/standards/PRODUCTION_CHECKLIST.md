# Master Production Readiness & Launch Checklist

> **Auditor Gate:** Complete pre-launch verification scorecard for web and SaaS applications.  
> **Rule:** Every applicable item must be independently verified and checked `[x]` prior to live production deployment.  

---

## 1. Security & Protection Gates
- [ ] **Authentication Verified:** Login, registration, session persistence, and password reset verified end-to-end.
- [ ] **Authorization & IDOR Protection:** Multi-tenant boundary checks verified; users cannot access other users' records by tampering with IDs.
- [ ] **Input Validation:** Server-side schema validation active on all mutations; raw strings neutralized.
- [ ] **Rate Limiting:** Public and sensitive endpoints protected against credential stuffing and DoS attacks.
- [ ] **CSRF Protection:** Anti-CSRF tokens or `SameSite=Lax/Strict` cookies configured on state-changing endpoints.
- [ ] **XSS Sanitization:** User-generated content properly encoded/sanitized; Content Security Policy (CSP) header active.
- [ ] **SQL Injection Defense:** All database queries parameterized or executed via vetted ORM.
- [ ] **Secure HTTP Headers:** HSTS, X-Content-Type-Options, X-Frame-Options, and Referrer-Policy verified.
- [ ] **CORS Configuration:** Explicitly restricted to trusted origins; no wildcard `*` on authenticated endpoints.
- [ ] **Secrets & Key Audit:** Repository git history and logs audited for leaked credentials; `.env` excluded from version control.
- [ ] **Database Access Rules:** Row Level Security (RLS) active and verified on Supabase/PostgreSQL.

---

## 2. Infrastructure, Reliability & Recovery
- [ ] **Automated Backups:** Daily automated database snapshots with point-in-time recovery tested.
- [ ] **Uptime & Health Probes:** Public `/api/health` endpoint monitored by external uptime service.
- [ ] **Centralized Exception Logging:** Sentry / Datadog configured with PII redaction.
- [ ] **Zero-Downtime Deployment:** Health probe gate active; automatic rollback triggered on container failure.
- [ ] **Documented Rollback Plan:** Reversible migrations and rollback runbook recorded in `docs/DEPLOYMENT.md`.
- [ ] **Incident Response SLA:** On-call alerts and escalation contact published in `docs/SECURITY.md`.

---

## 3. Performance & Web Vitals
- [ ] **LCP (Largest Contentful Paint):** Measured mobile LCP ≤ 2.5s on throttled 4G network.
- [ ] **CLS (Cumulative Layout Shift):** Measured CLS ≤ 0.1; all images and embeds have explicit dimensions.
- [ ] **INP (Interaction to Next Paint):** Measured INP ≤ 200ms during interactive operations.
- [ ] **Hero Image Optimization:** Hero image loads eagerly (`loading="eager"`, `fetchPriority="high"`), compressed modern format (WebP/AVIF).
- [ ] **Font Optimization:** Fonts self-hosted and preloaded; zero render-blocking third-party font calls.

---

## 4. Accessibility (WCAG 2.2 AA)
- [ ] **Keyboard Navigability:** Entire site operable using Tab, Enter, Space, and Escape keys alone.
- [ ] **Focus Visibility:** Highly visible focus outline (3:1 contrast minimum) on all interactive elements.
- [ ] **Color Contrast:** Body copy ≥ 4.5:1 contrast against canvas; large text and UI components ≥ 3:1.
- [ ] **Semantic Structure:** Exactly one H1 per page; no skipped heading levels; `<header>`, `<nav>`, `<main>`, `<footer>` landmarks.
- [ ] **Alternative Text:** Meaningful alt text on informational images; decorative images marked `alt=""`.

---

## 5. 42-Page Production Completeness Verification

### 5.1 Legal Pages (15 Pages)
- [ ] Privacy Policy
- [ ] Terms of Service
- [ ] Cookie Policy
- [ ] Cookie Preferences
- [ ] Refund Policy
- [ ] Cancellation Policy
- [ ] Shipping Policy (if physical goods)
- [ ] Return / Exchange Policy (if physical goods)
- [ ] Disclaimer
- [ ] Accessibility Statement
- [ ] Data Processing Agreement (DPA)
- [ ] Acceptable Use Policy
- [ ] Security Policy
- [ ] Responsible Disclosure
- [ ] Community Guidelines

### 5.2 Customer Lifecycle Pages (16 Pages)
- [ ] Login
- [ ] Register
- [ ] Email Verification
- [ ] Forgot Password
- [ ] Reset Password
- [ ] Onboarding Walkthrough
- [ ] Account Settings
- [ ] Billing & Invoices
- [ ] Plan Upgrade
- [ ] Plan Downgrade
- [ ] Cancel Subscription
- [ ] Payment Success
- [ ] Payment Failed
- [ ] Payment Pending
- [ ] Support Request
- [ ] Help Center / Knowledge Base

### 5.3 UX States (11 States)
- [ ] 404 Not Found Page
- [ ] 403 Forbidden Page
- [ ] 500 Internal Server Error Page
- [ ] Maintenance Mode Screen
- [ ] Offline Indicator
- [ ] Empty State View
- [ ] No Search Results State
- [ ] Skeleton / Loading State
- [ ] Inline Error State
- [ ] Action Success Toast / State
- [ ] Session Expired Dialog

*Legal Disclaimer:* Legal templates and policy checklists are provided for software completeness and technical audit purposes only. They do not constitute formal legal counsel and must be reviewed by qualified legal counsel in your operating jurisdiction.

