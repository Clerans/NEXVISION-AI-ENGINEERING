# V2.1 Source Inventory and Baseline Audit Report

**Target Project:** Google Antigravity Setup Toolkit  
**Baseline Version:** `v2.0.0-hardened`  
**Target Release Version:** `v2.1.0-master`  
**Execution Timestamp:** 2026-11-19T18:52:00+05:30  
**Auditor:** Principal Software Architect, Senior PowerShell Engineer, DevSecOps & Security Engineering Team  

---

## 1. Full Directory Tree (Baseline V2.0)

```
C:\Users\micha\Music\setup\antigravity-setup 2\
├── .github\
│   └── workflows\
│       └── ci.yml
├── audit-reports\
│   ├── 01_INITIAL_AUDIT.md
│   ├── 02_REMEDIATION_CHANGELOG.md
│   ├── 03_STATIC_ANALYSIS.md
│   ├── 04_LIVE_TEST_RESULTS.md
│   ├── 05_MCP_INTEGRATION_REPORT.md
│   ├── 06_SECURITY_AUDIT.md
│   ├── 07_WINDOWS_COMPATIBILITY.md
│   ├── 08_INSTALL_UNINSTALL_REPORT.md
│   ├── 09_PRODUCTION_READINESS.md
│   ├── 10_REMAINING_ISSUES.md
│   ├── 11_FINAL_SUMMARY.md
│   └── INITIAL_AUDIT.md
├── logs\
│   ├── install-global-*.json (historical run logs)
│   └── test-run-evidence.json
├── project-template\
│   ├── .agents\
│   │   ├── rules\
│   │   │   ├── mcp-and-tool-safety.md
│   │   │   ├── project-workflow.md
│   │   │   └── seo-website-rules.md
│   │   └── workflows\
│   │       ├── architecture-diagram.md
│   │       ├── post-launch-seo.md
│   │       ├── pre-launch-audit.md
│   │       ├── security-audit.md
│   │       ├── start-project-docs.md
│   │       ├── test-with-playwright.md
│   │       └── ui-review.md
│   ├── docs\
│   │   └── reference\
│   │       ├── checklist-ai-website-launch.txt
│   │       ├── checklist-missing-pages.txt
│   │       ├── guide-6-project-documents.txt
│   │       ├── guide-agent-skills.txt
│   │       ├── guide-archify.txt
│   │       ├── guide-cloudflare-security-audit.txt
│   │       ├── guide-context7.txt
│   │       ├── guide-mcp.txt
│   │       ├── guide-playwright-mcp.txt
│   │       ├── guide-scrapling.txt
│   │       ├── guide-superseo-plugin.txt
│   │       ├── guide-vibe-coding.txt
│   │       ├── list-github-tools.txt
│   │       ├── playbook-post-launch-seo.txt
│   │       └── ui-ux-100-slash-prompts.txt
│   └── seo-rules\
│       ├── ACCESSIBILITY.md
│       ├── PERFORMANCE.md
│       ├── RENDERING.md
│       ├── SCHEMA.md
│       ├── SEO-TECHNICAL.md
│       └── START-HERE.md
├── tests\
│   ├── Integration.Tests.ps1
│   ├── Run-Tests.ps1
│   └── Unit.Tests.ps1
├── .gitignore
├── 1-install-global.ps1
├── 2-apply-to-project.ps1
├── 3-uninstall.ps1
├── README.md
└── verify-setup.ps1
```

---

## 2. File Count & Statistics

* **Total Project Files (excluding .backups and git):** 64 files.
* **Breakdown by Functional Group:**
  * Root PowerShell Scripts: 4 (`1-install-global.ps1`, `2-apply-to-project.ps1`, `3-uninstall.ps1`, `verify-setup.ps1`).
  * Root Meta/Documentation: 2 (`README.md`, `.gitignore`).
  * CI/CD Workflows: 1 (`.github/workflows/ci.yml`).
  * Test Suites & Runner: 3 (`tests/Unit.Tests.ps1`, `tests/Integration.Tests.ps1`, `tests/Run-Tests.ps1`).
  * Audit Reports: 12 (Historical audit logs from V2.0 hardening).
  * Historical Execution Logs: 11 (`logs/*.json`).
  * Project Template Files: **31 files** total:
    * Agent Rules: 3 markdown files in `project-template/.agents/rules/`.
    * Agent Workflows: 7 markdown files in `project-template/.agents/workflows/`.
    * Reference Knowledge: 15 text guides in `project-template/docs/reference/`.
    * SEO Standards: 6 markdown files in `project-template/seo-rules/`.

---

## 3. File Classification

| Path | Format | Size (Bytes) | Category | Mutability |
|---|---|---:|---|---|
| `1-install-global.ps1` | PowerShell | 36,448 | Core Global Installer | Editable / Target for V2.1 Remediation |
| `2-apply-to-project.ps1` | PowerShell | 12,284 | Core Project Installer | Editable / Target for V2.1 Remediation |
| `3-uninstall.ps1` | PowerShell | 10,344 | Core Uninstaller | Editable / Target for V2.1 Remediation |
| `verify-setup.ps1` | PowerShell | 9,253 | Diagnostic Harness | Editable / Target for V2.1 Remediation |
| `README.md` | Markdown | 8,959 | User Documentation | Editable / Update to V2.1 |
| `.gitignore` | Config | 96 | Git Ignore Config | Editable |
| `.github/workflows/ci.yml` | YAML | 2,961 | CI/CD Quality Gates | Editable / Expand for V2.1 Multi-Job Gates |
| `tests/Unit.Tests.ps1` | Pester | 4,167 | Unit Tests | Editable / Expand for V2.1 |
| `tests/Integration.Tests.ps1` | Pester | 5,375 | Integration Tests | Editable / Expand for V2.1 |
| `tests/Run-Tests.ps1` | PowerShell | 9,516 | Master Test Runner | Editable / Expand for V2.1 |
| `project-template/.agents/rules/*.md` | Markdown | 6,314 | Agent Rules | Editable / Validated Against Antigravity Docs |
| `project-template/.agents/workflows/*.md` | Markdown | 14,242 | Agent Workflows | Preserved / Modernized to Skills in V2.1 |
| `project-template/docs/reference/*.txt` | Plain Text | 103,428 | Reference Knowledge | Preserved (All 15 reference guides accounted for) |
| `project-template/seo-rules/*.md` | Markdown | 32,665 | Technical SEO Rules | Preserved & Remediated (All 6 accounted for) |

---

## 4. Existing Features in V2.0

1. **Safe Process Execution:** `Invoke-SafeProcess` eliminates `Invoke-Expression` and wraps `System.Diagnostics.Process` with argument escaping and timeout guards.
2. **Transactional MCP Server Management:** `Add-TransactionalMcpServer` and `Remove-TransactionalMcpServer` safely modify `mcp_config.json` via in-memory validation, temporary staging file, and Win32 `[System.IO.File]::Replace`.
3. **Multi-Root Skill Synchronization:** Propagates installed global skills between `~/.gemini/config/skills/`, `~/.gemini/antigravity/skills/`, and `~/.agents/skills/`.
4. **Manifest-Driven Project Application:** `2-apply-to-project.ps1` tracks file paths, timestamps, and SHA-256 hashes in `.agents/manifest.json`.
5. **Idempotent Application & Tamper Detection:** Detects user modifications and preserves modified files by default.
6. **Automatic Backup Before Overwrite:** `Force` mode backs up modified files to `.agents/.backups/<timestamp>/`.
7. **Clean Uninstallation:** `3-uninstall.ps1` removes tracked project files while protecting user-modified files, prunes empty directories, and deregisters global MCP entries.
8. **Automated Regression Suite:** Pester unit and integration tests with self-contained fallback runner in `tests/Run-Tests.ps1`.

---

## 5. Existing Dependencies

* **Windows OS:** Windows 10/11 (PowerShell 5.1 & PowerShell 7+).
* **Node.js Ecosystem:** Node.js (v18+ minimum, v24 verified on host), npm, npx (`@playwright/mcp@latest`, `@upstash/context7-mcp`, `skills`).
* **Python Ecosystem:** Python 3.10+ (Python 3.13.0rc2 verified on host), `py` launcher, isolated virtual environment at `~/scrapling-mcp/.venv` running `scrapling[ai]` and `scrapling-mcp`.
* **Git:** Git for Windows (v2.45.2 verified on host).

---

## 6. Existing Integrations

* **Playwright MCP:** Registered under `playwright` with `npx -y @playwright/mcp@latest`.
* **Context7 MCP:** Registered under `context7` with `npx -y @upstash/context7-mcp`.
* **Scrapling MCP:** Registered under `ScraplingServer` pointing directly to virtual environment executable `~/scrapling-mcp/.venv/Scripts/scrapling-mcp.exe`.
* **Addy Osmani Agent Skills:** 25 skills synchronized across all 3 discovery roots.
* **Archify Skill:** Visual architecture diagramming skill synchronized globally.
* **Cloudflare Security Audit Skill:** 6-phase source security audit skill synchronized globally.
* **Scrapling Official Skill:** Official scraping workflow skill synchronized globally.

---

## 7. Existing Tests

* **Pester Suite (`tests/Unit.Tests.ps1`):** 11 unit test assertions covering AST parsing, absence of `Invoke-Expression`, template file counts, character limits, atomic MCP replacement, and system drive path rejection.
* **Pester Suite (`tests/Integration.Tests.ps1`):** 13 integration test assertions covering fresh project application, idempotency, status hash checking, tamper detection, force backup, uninstallation, space/Unicode path support, and dry-run flags.
* **Native Regression Runner (`tests/Run-Tests.ps1`):** 17 standalone native assertions verifying all operations independently of Pester module presence.

---

## 8. Missing Components Identified for V2.1

1. **Junction / Reparse Point Security & Path Traversal Guards:** `2-apply-to-project.ps1` checks drive roots and system directories, but does not inspect NTFS directory junctions, symbolic links, or reparse points that attempt to traverse outside the target project boundary.
2. **Missing Native Agent Skills in Template:** Antigravity 2.0 uses modular Agent Skills with `SKILL.md` frontmatter. The repository has legacy workflows in `.agents/workflows/`, but does not provide ready-to-use local project skills in `.agents/skills/`.
3. **Missing Reusable Engineering Templates (15 Documents):** `PRD.md`, `TRD.md`, `ARCHITECTURE.md`, `APP_FLOW.md`, `UI_UX_DESIGN.md`, `BACKEND_SCHEMA.md`, `API_SPECIFICATION.md`, `IMPLEMENTATION_PLAN.md`, `SECURITY.md`, `TEST_PLAN.md`, `DEPLOYMENT.md`, `DECISIONS.md`, `MEMORY.md`, `TASKS.md`, `CHANGELOG.md` are referenced in rules and workflows, but no standardized, non-hallucinated templates with `[TODO]` / `[UNKNOWN]` markers exist in the template folder.
4. **Missing Reusable Architecture, Development, & Production Checklists:** Standards documents for multi-stack development (architecture, development guidelines, 42-page checklist) are not packaged as reusable modules.
5. **Floating Dependency Management:** `1-install-global.ps1` specifies `@latest` for `@playwright/mcp` and lacks a pinned dependency version catalog or upgrade strategy.
6. **Preview / Staging SEO Conflict:** `SEO-TECHNICAL.md` line 44 instructs disallowing robots.txt on staging while simultaneously specifying `noindex`. This conflicts with search engine discovery of `noindex` and requires clarification between private staging (auth/firewall) and public preview (`noindex` with allowed crawling).
7. **Discrepancy in Checklist Page Count:** `checklist-missing-pages.txt` refers to "34 pages" in headings, but lists 15 legal + 16 customer lifecycle + 11 UX states = 42 pages.
8. **Missing Specialized Test Suites:** No dedicated `tests/Security.Tests.ps1` or `tests/Compatibility.Tests.ps1`.
9. **CI/CD Quality Gates Single Job:** `.github/workflows/ci.yml` runs a single monolithic job without multi-stage quality gates, release packaging, or PowerShell 7 matrix validation.
10. **Missing MCP Detailed Audit Reports:** Individual server verification reports (`audit-reports/mcp/*.md`) are missing.

---

## 9. Critical & High Defects Summary

| Defect ID | Severity | File | Description | Remediation in V2.1 |
|---|---|---|---|---|
| **V21-SEC-01** | **HIGH** | `2-apply-to-project.ps1`, `3-uninstall.ps1` | Reparse Point & Junction Path Traversal. `Resolve-CanonicalPath` relies on `[System.IO.Path]::GetFullPath()`, which resolves string dots but does not prevent writing or deleting through an NTFS junction pointing outside the target project boundary. | Implement Win32 reparse-point detection, resolve real device targets, and fail closed if a junction escapes the project boundary. Add automated test coverage. |
| **V21-SEC-02** | **MEDIUM** | `1-install-global.ps1` | Floating `@latest` dependency pinning for `@playwright/mcp`. | Pin known-compatible versions with a documented upgrade strategy (`PINNED_DEPENDENCIES.json` / catalog). |
| **V21-CON-01** | **MEDIUM** | `SEO-TECHNICAL.md`, `seo-website-rules.md` | Robots.txt Disallow vs `noindex` conflict on preview/staging sites. | Clarify distinction: Private staging uses HTTP auth/IP allowlist; Public preview allows crawling but serves `noindex, nofollow` headers/meta tags so search engines discover and honor the directive. |
| **V21-DOC-01** | **LOW** | `checklist-missing-pages.txt` | 34 vs 42 pages discrepancy in legacy audit checklist. | Correct header to accurately state 42 production-grade pages (15 legal, 16 lifecycle, 11 UX states). |
| **V21-TMP-01** | **HIGH** | `project-template/` | Missing concrete 15 markdown engineering templates and architecture/dev standards. | Add `docs/templates/` with all 15 clean markdown files using explicit `[TODO]` / `[UNKNOWN]` markers and `docs/standards/` containing architecture, development, and production checklists. |
| **V21-SKL-01** | **HIGH** | `project-template/.agents/` | Modern Agent Skills not packaged in project template. | Create validated `project-template/.agents/skills/` containing modern `SKILL.md` definitions for all 12 key engineering domains while preserving legacy workflows. |

---

## 10. Recommended Implementation Sequence

1. **Stage 1 (Complete):** Discover baseline, backup repository, record baseline SHA-256 inventory.
2. **Stage 2 (Complete):** Produce `audit-reports/V21_SOURCE_INVENTORY.md` and `audit-reports/V21_REFERENCE_IMPLEMENTATION_MATRIX.md`.
3. **Stage 3 — PowerShell & Security Remediation:**
   - Update `2-apply-to-project.ps1` and `3-uninstall.ps1` with NTFS junction / reparse point boundary validation.
   - Update `1-install-global.ps1` with controlled dependency pinning, explicit upgrade flags, and secret redaction.
   - Update `verify-setup.ps1` to validate junction safety, pinned dependencies, and expanded templates.
4. **Stage 4 — MCP Master Integration & Reports:**
   - Generate `audit-reports/mcp/PLAYWRIGHT_VERIFICATION.md`.
   - Generate `audit-reports/mcp/CONTEXT7_VERIFICATION.md`.
   - Generate `audit-reports/mcp/SCRAPLING_VERIFICATION.md`.
5. **Stage 5 — Antigravity Rules, Workflows & Skills Modernization:**
   - Verify rules against Antigravity documentation.
   - Implement modern Agent Skills (`.agents/skills/*`) while preserving all 7 legacy workflows.
   - Build slash command index separating native commands, skills, workflows, and the 100-prompt library.
6. **Stage 6 — Master Project Engineering Template:**
   - Implement the 15 project documentation templates in `project-template/docs/templates/`.
   - Implement Architecture Standards, Development Standards, and Production Readiness Checklist in `project-template/docs/standards/`.
   - Remediate SEO rules (preview vs staging protection, 42 pages correction).
7. **Stage 7 — Automated Testing Expansion:**
   - Create `tests/Security.Tests.ps1` (junction traversal, argument injection, path boundary).
   - Create `tests/Compatibility.Tests.ps1` (PS 5.1 & PS 7 compatibility).
   - Expand `tests/Unit.Tests.ps1`, `tests/Integration.Tests.ps1`, and `tests/Run-Tests.ps1`.
8. **Stage 8 — CI/CD Master Quality Gates:**
   - Upgrade `.github/workflows/ci.yml` with separate stages for lint, security, unit, integration, compatibility, and release packaging.
9. **Stage 9 — Master Security Audit & Independent Review:**
   - Produce `audit-reports/V21_SECURITY_MASTER_AUDIT.md`.
   - Produce `audit-reports/V21_FINAL_INDEPENDENT_AUDIT.md`.
10. **Stage 10 — Release Packaging:**
    - Generate SHA-256 release manifest and versioned release package `antigravity-setup-v2.1.0-master.zip`.

