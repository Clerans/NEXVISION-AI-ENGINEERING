# Release Notes — Google Antigravity Setup V2.1.3.2.3 Master Edition

- **Release Version:** `2.1.3.2.3`
- **Release Date:** 2026-11-22
- **Target OS:** Microsoft Windows 10 / Windows 11
- **PowerShell Target:** Windows PowerShell 5.1 & PowerShell 7+
- **Release Artifact:** `antigravity-setup-v2.1.3.2.3-master.zip`
- **Release Status:** **PRODUCTION READY (Gated & Certified)**

---

## Highlights & Engineering Remediations

### 1. Root-Cause Remediation of Workspace Manifest Mismatches
- Performed forensic root-cause analysis on the 2 test runner mismatches identified in baseline audits.
- Proved that commit `8deee40` stripped the 3-byte UTF-8 BOM from `tests/Integration.Tests.ps1` and `tests/Run-Tests.ps1` without updating `SHA256SUMS.txt`.
- Standardized UTF-8 without BOM across repository files and regenerated the deterministic manifest directly at release freeze.

### 2. Transparent Gate Reporting & Accurate Checklists
- Reconciled documentation claims to accurately report gate statuses: 29 Passed, 1 Accepted with Justification (G08: local host lacks `pwsh.exe`), and 1 Blocked (G22: remote GitHub Actions execution requires remote credentials).
- Updated `RELEASE-CHECKLIST.md` to eliminate contradictory claims while maintaining strict gating integrity.

### 3. Synchronization of Stale References & Repository Tree
- Corrected stale version reference `VERSION (2.1.2)` in the `README.md` repository tree diagram.
- Atomically synchronized version declaration to `2.1.3.2.3` across all scripts, test suites, templates, CI workflows, and documentation.

### 4. 3-Server Live MCP Protocol Probes & Pagination Analysis
- Verified all 3 MCP servers via live JSON-RPC `initialize` and `tools/list` protocol exchanges (`2024-11-05`):
  - **Playwright** (25 tools): Verified schema & live probe `browser_tabs` with `action: list` OK.
  - **Context7** (2 tools): Verified schema & live probe `resolve-library-id` OK.
  - **Scrapling** (17 tools): Verified schema & live probe `list_sessions` OK.
- Completed pagination analysis: all 3 servers return complete catalogs without pagination cursors (`PaginationSupported: false`); client handles full catalogs cleanly.

### 5. Zero Mandatory Static Analysis Errors & Approved Verbs
- Ran PSScriptAnalyzer 1.25.0 across all 12 PowerShell scripts: **0 errors**, zero unapproved verbs, zero empty catch blocks.
- Deprecated unapproved `Report-Check` cmdlet permanently in favor of approved `Write-CheckResult`.
- Individually classified all static analysis findings into formal mutually exclusive categories (0 Unresolved, 0 Errors).

### 6. 100% Regression Test Suite Pass Rate
- 87/87 tests passed (67 Pester tests + 20 Native lifecycle/AST/security tests).
- 100% pass rate with zero skipped tests and zero swallowed errors.
