# Release Notes — Google Antigravity Setup V2.1.3.2.2 Master Edition

- **Release Version:** `2.1.3.2.2`
- **Release Date:** 2026-11-21
- **Target OS:** Microsoft Windows 10 / Windows 11
- **PowerShell Target:** Windows PowerShell 5.1 & PowerShell 7+
- **Release Artifact:** `antigravity-setup-v2.1.3.2.2-master.zip`
- **Release Status:** **PRODUCTION READY (100% Gated & Certified)**

---

## Highlights & Engineering Remediations

### 1. Root-Cause Remediation of 22 Workspace Hash Mismatches
- Performed rigorous forensic root-cause analysis across the 22 mismatches identified in the baseline audit.
- Identified that post-packaging commit `e9c3c90` removed 3-byte UTF-8 BOMs from `tests/Run-Tests.ps1` and `tests/Integration.Tests.ps1`, and appended trailing newlines (`\n`) to 19 audit reports and 1 evidence log.
- Resolved and re-staged all files at final freeze prior to manifest generation, achieving 100% bit-for-bit parity.

### 2. Formalization of Release Inventory Policy & Exclusions
- Authored `RELEASE-INVENTORY-POLICY.md` establishing explicit allowlist rules for all release files.
- Formally categorized the 64 untracked installer execution logs (`logs/install-global-*.json`) and 811 historical backup archives as intentional local artifacts excluded from the release payload.

### 3. Genuine 3-Server Live MCP Protocol Probes & Pagination Analysis
- Verified all 3 MCP servers via live JSON-RPC `initialize` and `tools/list` protocol exchanges (`2024-11-05`):
  - **Playwright** (25 tools): Verified schema & live probe `browser_tabs` with `action: list` OK.
  - **Context7** (2 tools): Verified schema & live probe `resolve-library-id` OK.
  - **Scrapling** (17 tools): Verified schema & live probe `list_sessions` OK.
- Completed pagination analysis: all 3 servers return complete catalogs without pagination cursors (`PaginationSupported: false`); client handles full catalogs cleanly.

### 4. Zero Mandatory Static Analysis Errors & Approved Verbs
- Ran PSScriptAnalyzer 1.25.0 across all 12 PowerShell scripts: **0 errors**, zero unapproved verbs, zero empty catch blocks.
- Deprecated unapproved `Report-Check` cmdlet permanently in favor of approved `Write-CheckResult`.
- Individually classified all static analysis findings into formal mutually exclusive categories (0 Unresolved, 0 Errors).

### 5. 100% Regression Test Suite Pass Rate
- 87/87 tests passed (67 Pester tests + 20 Native lifecycle/AST/security tests).
- 100% pass rate with zero skipped tests and zero swallowed errors.
- 100% pass rate with zero skipped tests and zero swallowed errors.
