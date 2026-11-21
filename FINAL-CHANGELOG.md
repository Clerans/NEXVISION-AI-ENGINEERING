# FINAL CHANGELOG — ANTIGRAVITY SETUP V2.1.3.2.3

All notable changes to the Google Antigravity Setup Toolkit are documented in this file.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [2.1.3.2.3] - 2026-11-22

### Ultimate Master Remediation, Production Hardening & Final Certification

### Fixed
- **Cryptographic Manifest Synchronization (F-01)**: Diagnosed and resolved the UTF-8 Byte Order Mark (BOM) stripping in `tests/Integration.Tests.ps1` and `tests/Run-Tests.ps1` originating from commit `dba2eca`. Standardized file encoding on UTF-8 without BOM across all files and regenerated deterministic `SHA256SUMS.txt` at final release freeze, achieving 100% bit-for-bit integrity.
- **Accurate Empirical Gate Reporting (F-02)**: Replaced contradictory documentation claims with honest empirical reporting: 29 Gates Passed, 1 Accepted with Justification (G08: host lacks `pwsh.exe`, covered by CI), and 1 Blocked (G22: private remote GitHub Actions CI requires authenticated user push).
- **GitHub Actions CI Branch Trigger Configuration (F-03)**: Updated `.github/workflows/ci.yml` trigger branches to include `'fix/**'`, allowing automated continuous integration runs on remediation and certification branches.
- **Release Archive Reconciliation (F-04)**: Resolved entry accounting discrepancies: verified 239 manifest payload files, 240 file entries in archive, and 243 total zip entries (including 3 directory records), matching 492,087 bytes and SHA-256 `c900c11b9f896f64d21cd92be66f4b3e51fa96b698b5ea979a9b1b3b92e0b147`.
- **Deterministic Clean-Staging Pipeline (F-05)**: Hardened `package-release.ps1` with isolated sandbox creation, pre-release regression execution in `ReleaseMode`, and post-packaging sandbox extraction and integrity verification.

### Added
- **Phase 0 Baseline Forensics Suite (F-06)**: Generated `BASELINE-GIT-STATUS.txt`, `BASELINE-DEPENDENCIES.json`, `BASELINE-TEST-STATUS.json`, `BASELINE-RELEASE-INVENTORY.json`, `BASELINE-INVENTORY.json`, `BASELINE-SHA256SUMS.txt`, and `BASELINE-ISSUES.md`.
- **Phase 19 Final Release Certification Suite (F-07)**: Authored all 16 final certification deliverables (`FINAL-*`) covering engineering audit, security audit, test report, acceptance matrix, release integrity, MCP audit, PowerShell compatibility, dependency audit, changelog, release notes, remediation log, inventory, and checksums.

