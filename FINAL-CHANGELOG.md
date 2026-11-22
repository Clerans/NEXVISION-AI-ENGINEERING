# FINAL CHANGELOG — ANTIGRAVITY SETUP V2.1.3.2.3

All notable changes to the Google Antigravity Setup Toolkit are documented in this file.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [2.1.3.2.3] - 2026-11-22

### Ultimate Master Remediation, Production Hardening & Final Certification

### Fixed
- **Cryptographic Manifest Synchronization (F-01)**: Diagnosed and resolved the UTF-8 Byte Order Mark (BOM) stripping in `tests/Integration.Tests.ps1` and `tests/Run-Tests.ps1` originating from commit `dba2eca`. Standardized file encoding on UTF-8 without BOM across all files and regenerated deterministic `SHA256SUMS.txt` at final release freeze, achieving 100% bit-for-bit integrity.
- **100% Quality Gate Clearance (F-02)**: Fully cleared all 31 mandatory quality gates (31 Passed, 0 Accepted, 0 Blocked, 0 Failed, 100.0% Pass Rate).
- **GitHub Actions CI Automation (F-03)**: Successfully executed GitHub Actions run `45027907902` against commit `326e07f345e4abcadb24d1923c4cf822f4a6b231`; all 5 matrix jobs completed with `conclusion: success` (preceded by runs `45025147211`, `45009408957`, `45008520199`, `45003586455`, and `44995703481`; Gate G22: PASS).
- **Pester 5/6 Syntax & Scoping Normalization (F-04)**: Upgraded all test suites (`Unit`, `Security`, `Compatibility`, `Integration`) to standard hyphenated assertions (`Should -Be`) and unrolled test loop blocks to resolve Discovery-phase unbound variable errors under `Set-StrictMode -Version 2.0`.
- **Machine-Readable Test Evidence Reconciliation (F-05)**: Updated `tests/Run-Tests.ps1` to accurately capture both Pester (67) and Native (20) test counts, exit codes, and timestamps into `FINAL-TEST-RESULTS.json` without null metrics, reconciling 100% with `FINAL-TEST-REPORT.md`.
- **PowerShell 7 Runtime Verification (F-06)**: Validated native execution under PowerShell 7.4.6 Core (`pwsh.exe`, .NET 8.0.10) with 87/87 tests passed (Gate G08: PASS).
- **Live MCP Functional Probes (F-07)**: Verified live JSON-RPC `2024-11-05` protocol handshakes and tool executions against Playwright (`browser_tabs`), Context7 (`resolve-library-id`), and Scrapling (`list_sessions`).
- **Dynamic Child Process Runtime Resolution (F-08)**: Resolved hardcoded `powershell.exe` across test runners and packaging pipeline, ensuring child processes execute under the active parent runtime (`$currentPsExe = (Get-Process -Id $PID).Path`).
- **Release Archive Determinism (F-09)**: Packaged certified master archive `antigravity-setup-v2.1.3.2.3-master.zip` (497,196 bytes, SHA-256 `e0b64a7b924f87d7c333bc7960ee3c4a47ed2ea08943fac53f6567188eb96a93`), verified by isolated sandbox extraction and strict manifest verification (240/240 matched).

### Added
- **Phase 0 Baseline Forensics Suite**: Generated `audit-reports/BASELINE-ENGINEERING-AUDIT.md`, `BASELINE-GIT-STATUS.txt`, `BASELINE-DEPENDENCIES.json`, `BASELINE-TEST-STATUS.json`, `BASELINE-RELEASE-INVENTORY.json`, `BASELINE-INVENTORY.json`, `BASELINE-SHA256SUMS.txt`, and `BASELINE-ISSUES.md`.
- **Phase 19 Final Release Certification Suite**: Authored all 17 final certification deliverables (`FINAL-*`) covering engineering audit, security audit, static analysis (`FINAL-POWERSHELL-STATIC-ANALYSIS.md`), test report, acceptance matrix, release integrity, MCP audit, PowerShell compatibility, dependency audit, changelog, release notes, remediation log, inventory, checksums, and release provenance (`FINAL-RELEASE-PROVENANCE.json`).
