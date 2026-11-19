# Master Quality Assurance & Test Plan

> **Document Status:** SKELETON / READY FOR QA DEFINITION  
> **Last Updated:** [TODO: Date]  
> **Coverage Target:** ≥ 80% line coverage for critical business logic  

---

## 1. Testing Pyramid & Strategy

| Test Tier | Focus & Scope | Target Runner / Tool | Target Execution Frequency |
|---|---|---|---|
| **Unit Tests** | Pure domain logic, validation schemas, utility functions | Vitest / Jest / Pytest | On every code change / pre-commit |
| **Integration Tests** | Database repositories, API routes, middleware, auth rules | Supertest / Testcontainers | On every Pull Request / CI |
| **End-to-End (E2E)** | Critical user journeys, browser rendering, UI state flows | Playwright MCP / Native Playwright | Staging deploy / Pre-release |
| **Accessibility Tests** | WCAG 2.2 AA automated scans and keyboard traps | Axe-core / Playwright A11y | Pre-release audit gate |
| **Security Tests** | Dependency vulnerabilities, secret scanning, SAST | npm audit / Trivy / Trufflehog | CI quality gate |

---

## 2. Critical Test Scenarios

### 2.1 Authentication & Authorization
- [ ] User cannot access `/dashboard` without valid session.
- [ ] User A cannot read, update, or delete User B's resources (IDOR check).
- [ ] Expired tokens return 401 with redirect to login.

### 2.2 Data Integrity & Validation
- [ ] Malformed payload returns 422 with descriptive validation errors without crashing server.
- [ ] SQL injection payloads in query strings or request body are safely neutralized by parameterized queries.
- [ ] Concurrent operations do not cause race conditions or duplicate primary records.

### 2.3 Browser & Mobile Compatibility
- [ ] Form submission succeeds on mobile viewport (390px).
- [ ] Interactive menus, dropdowns, and modals close on `Escape` key press.
- [ ] Hero image loads eagerly without layout shift (CLS < 0.1).

