# Antigravity Setup V2.1.2 — Safe Change Management & Remediation Changelog
**Target Release:** 2.1.2  
**Baseline Release:** 2.1.1  
**Git Branch:** `fix/v2.1.2-remediation`  
**Date:** November 19, 2026  
**Auditor:** Principal Software Engineer, DevSecOps Architect & Release Engineer  

---

## 1. Change Management Strategy

To ensure zero unintended regressions and maintain complete traceability throughout the V2.1.2 remediation:
1. **Branch Isolation:** All remediation work occurs on branch `fix/v2.1.2-remediation`.
2. **Baseline Protection:** Preserved complete V2.1.1 source tree in `.backups/v2.1.1-baseline-20261119-220800` (115 files).
3. **Historical Preservation:** All historical release packages (`antigravity-setup-v2.1.0-master.zip`, `antigravity-setup-v2.1.1-master.zip`), historical backups (`v2.0-baseline-*`, `v2.1-baseline-*`), and historical audit reports (`V21_*`, `V211_*`, `01_` through `11_`) are strictly retained.
4. **Deterministic Version Bumping:** Updated version identifiers across `VERSION`, `package-release.ps1`, `CHANGELOG.md`, `README.md`, `PINNED_DEPENDENCIES.json`, and CI workflows to `2.1.2`.
5. **Atomic Testing & Manifest Generation:** SHA-256 manifest will be generated as clean UTF-8 without BOM only after all source files, documentation, and tests have been modified and verified.

---

## 2. File Modification & Creation Inventory

| File Path | Type | Category | Remediation Purpose |
|:---|:---:|:---:|:---|
| `START-HERE.md` | Created | Quickstart Documentation | Comprehensive developer quickstart and repository map. |
| `VERSION` | Modified | Core Versioning | Bumped to `2.1.2`. |
| `project-template/docs/standards/PINNED_DEPENDENCIES.json` | Modified | Dependency Catalog | Updated version property to `2.1.2`. |
| `verify-setup.ps1` | Modified | Diagnostic & MCP Engine | Replaced basic substring checks with full JSON-RPC response parsing (`ConvertFrom-Json`), protocol negotiation (`initialize`), initialized notification, and tool capability inspection (`tools/list`); enhanced Scrapling path portability. |
| `.github/workflows/ci.yml` | Modified | CI/CD Quality Gates | Added `-ReleaseMode` to regression test step; checked `$LASTEXITCODE`; added release packaging verification job; updated workflow naming to V2.1.2. |
| `package-release.ps1` | Modified | Packaging Pipeline | Updated synopsis to 10 stages; bumped target archive to `antigravity-setup-v2.1.2-master.zip`; generated `SHA256SUMS.txt` as clean UTF-8 without BOM; included `START-HERE.md`. |
| `tests/Test-ReleaseIntegrity.ps1` | Modified | Release Verifier | Added UTF-8 BOM tolerance (strips `\uFEFF` if present); enhanced error reporting and strict inventory enforcement. |
| `tests/Unit.Tests.ps1` | Modified | Unit Tests | Added tests for UTF-8 with BOM vs without BOM handling, and verified BOM-less manifest generation. |
| `CHANGELOG.md` | Modified | Documentation | Added V2.1.2 section detailing all fixes and enhancements. |
| `README.md` | Modified | Master Documentation | Updated documentation to V2.1.2 Master Engineering Edition. |
| `SHA256SUMS.txt` | Modified | Cryptographic Manifest | Regenerated bit-for-bit SHA-256 signatures for all staged release files (UTF-8 without BOM). |
| `logs/test-run-evidence.json` | Generated | Test Evidence | Re-generated with discrete machine-readable test records. |
| `antigravity-setup-v2.1.2-master.zip` | Generated | Release Artifact | Deterministic, verified release distribution archive. |
| `audit-reports/V212_INITIAL_BASELINE.md` | Created | Audit Report | Phase 0 baseline assessment. |
| `audit-reports/V212_CHANGELOG.md` | Created | Audit Report | Phase 1 change management record. |
| `audit-reports/V212_TEST_EXECUTION_REPORT.md` | Created | Audit Report | Phase 7 test execution report. |
| `audit-reports/V212_COMPATIBILITY_REPORT.md` | Created | Audit Report | Phase 4 PowerShell compatibility report. |
| `audit-reports/V212_FILESYSTEM_SECURITY_REPORT.md` | Created | Audit Report | Phase 5 filesystem & reparse point security report. |
| `audit-reports/V212_MCP_VERIFICATION_REPORT.md` | Created | Audit Report | Phase 6 JSON-RPC MCP verification report. |
| `audit-reports/V212_RELEASE_INTEGRITY_REPORT.md` | Created | Audit Report | Phase 8 release integrity and manifest report. |
| `audit-reports/V212_SECURITY_AUDIT.md` | Created | Audit Report | Phase 12 comprehensive security audit. |
| `audit-reports/V212_RELEASE_READINESS_REPORT.md` | Created | Audit Report | Phase 14 20-gate release readiness scorecard. |
| `audit-reports/V212_FINAL_INDEPENDENT_AUDIT.md` | Created | Audit Report | Phase 14 final release certification. |

---

## 3. Retained Files
All 63 standardized project templates, 21 reference guides and SEO rules, legacy audit reports, and baseline scripts are retained with zero unwanted deletions.

