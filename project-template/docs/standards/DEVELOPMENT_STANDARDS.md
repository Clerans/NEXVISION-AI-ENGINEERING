# Development Standards & Engineering Guidelines

> **Target Quality Standard:** Production-grade, zero-technical-debt engineering contract.  
> **Applicability:** All software projects managed under Google Antigravity Setup.  

---

## 1. Type Safety & Code Quality

* **Strict Compilation:** Enable strict typing flags (`"strict": true` in TypeScript, strict type hinting in Python, `go vet` in Go).
* **Prohibit Escape Hatches:** Banned usage of `any` types or blanket `@ts-ignore` without documented justification and lead developer sign-off.
* **Deterministic Linting:** Code formatters (Prettier, Black, gofmt) and linters (ESLint, Ruff) enforced in pre-commit hooks and CI.

---

## 2. Input Validation & Defense

* **Server-Side Validation:** All external input (query parameters, request bodies, headers, file uploads) must be validated using schema validators (Zod, Joi, Pydantic) at the system perimeter.
* **Parameterized Queries:** Zero raw string concatenation for SQL, NoSQL, or shell command invocations.
* **Sanitization:** Sanitize rich text inputs before persisting or rendering to prevent Cross-Site Scripting (XSS).

---

## 3. Configuration & Secrets Management

* **The Twelve-Factor App:** Configuration that varies between deployments (credentials, hostnames, ports) must be stored in environment variables.
* **Template `.env.example`:** Maintain an up-to-date `.env.example` file containing every required variable name with dummy/explanatory values.
* **Git Boundary:** `.env*` files must be strictly listed in `.gitignore`. Never commit real secrets, private keys, or API credentials to version control.

---

## 4. Database Migrations

* **Expand and Contract:** Never alter or drop a column in a single breaking deployment. First add the new column (nullable), deploy application code that writes to both, backfill legacy data, switch reads to new column, and finally drop legacy column in a subsequent release.
* **Reversibility:** Every migration must include a tested down-migration script.

---

## 5. API Versioning

* **URI or Header Versioning:** Expose versioned endpoints (e.g. `/api/v1/resource`) to allow additive evolution without breaking legacy clients.
* **Deprecation Notice:** Deprecated endpoints must return `Sunset` and `Deprecation` HTTP headers with at least 90 days notice before decommissioning.

---

## 6. Testing Rigor

* **Red-Green-Refactor:** Write failing automated tests before implementing bug fixes or new features.
* **Deterministic Tests:** Eliminate flaky tests that rely on arbitrary sleep timers or shared mutable test databases.
* **Coverage Standards:** Minimum 80% branch coverage on core business logic and zero regression failures in CI.

---

## 7. Git Workflow & Atomic Commits

* **Conventional Commits:** Commit messages must follow structured format: `feat:`, `fix:`, `refactor:`, `test:`, `docs:`, `chore:`.
* **Atomic Slices:** Keep commits small, self-contained, and focused on a single change.
* **Review Gate:** Pull requests require at least one approved code review and green CI checks before merging into `main`.

