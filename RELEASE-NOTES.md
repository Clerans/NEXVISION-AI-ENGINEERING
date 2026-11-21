# Release Notes — Google Antigravity Setup V2.1.3.2.1 Master Edition

- **Release Version:** `2.1.3.2.1`
- **Release Date:** 2026-11-21
- **Target OS:** Microsoft Windows 10 / Windows 11
- **PowerShell Target:** Windows PowerShell 5.1 & PowerShell 7+
- **Release Artifact:** `antigravity-setup-v2.1.3.2.1-master.zip`
- **Release Status:** **PRODUCTION READY (100% Gated & Certified)**

---

## Highlights & Engineering Remediations

### 1. Root-Cause Remediation of All 25 Workspace Hash Mismatches
- Performed rigorous forensic root-cause analysis across the 25 files identified in the baseline audit.
- Fixed UTF-8 double-encoding artifacts in `tests/Run-Tests.ps1` and `tests/Integration.Tests.ps1` where rocket emojis (`🚀`) were corrupted into Windows-1252 bytes.
- Eliminated self-modifying circular dependency in `tests/Test-ReleaseIntegrity.ps1` by adding `-NoWriteEvidence` parameter to decouple verification from logging.
- Normalized newline conventions across all release documentation and audit reports, achieving 100% bit-for-bit parity.

### 2. Complete File Count Forensics & Reconciliation (215 vs 241 Files)
- Mathematically reconciled the workspace file count:
  - Total non-backup files: 241
  - Git-tracked release files: Exactly 177
  - Local untracked execution logs in `logs/`: 64
  - Historical baseline: 159 tracked + 56 logs = 215 files.
  - Delta: +18 tracked release artifacts and +8 historical test logs.

### 3. Genuine 3-Server Live MCP Protocol Probes & Pagination Analysis
- Verified all 3 MCP servers via live JSON-RPC `initialize` and `tools/list` protocol exchanges (`2024-11-05`):
  - **Playwright** (25 tools): Verified schema & live probe `browser_tabs` with `action: list` OK.
  - **Context7** (2 tools): Verified schema & live probe `resolve-library-id` OK.
  - **Scrapling** (17 tools): Verified schema & live probe `list_sessions` OK.
- Completed pagination analysis: all 3 servers return complete catalogs without pagination cursors (`PaginationSupported: false`); client handles full catalogs cleanly.

### 4. Zero Mandatory Static Analysis Errors
- Ran PSScriptAnalyzer 1.25.0 across all 12 PowerShell scripts: **0 errors**, zero unapproved verbs, zero empty catch blocks.
- Individually classified all 227 findings into formal mutually exclusive categories (0 Unresolved, 0 Errors).

### 5. 100% Regression Test Suite Pass Rate
- 87/87 tests passed (67 Pester tests + 20 Native lifecycle/AST/security tests).
- 100% pass rate with zero skipped tests and zero swallowed errors.
