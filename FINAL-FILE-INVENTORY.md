# FINAL FILE INVENTORY — ANTIGRAVITY SETUP V2.1.3.2.4
## COMPLETE FORENSIC FILE INVENTORY & CLASSIFICATION REGISTRY

- **Project:** Google Antigravity Setup Toolkit
- **Target Version:** 2.1.3.2.4 (Master Engineering Edition)
- **Root Path Enumerated:** `c:\Users\micha\Music\setup\antigravity-setup 2`
- **Enumeration Timestamp:** `2026-11-29T18:34:49+05:30`
- **Lead Auditor:** Independent Technical Auditor & Release Engineer
- **Total Non-Git Files Scanned:** `2056`
- **Release Manifest (SHA256SUMS.txt) Status:** `241/241` Matched (`0` mismatched, `0` missing)

---

## 1. Mutually Exclusive Inventory Classification Summary (Categories A–H)

Every file on disk outside `.git/` has been enumerated, SHA-256 hashed, and placed into **exactly one mutually exclusive category**. The 240-file distributable release payload is shown as a non-additive subset breakdown of Categories A–E and is **not double-counted** in `2056`.

| Category | Classification Description | In Release Payload | Outside Payload | Category Total |
| :--- | :--- | :---: | :---: | :---: |
| **Category A** | Approved Core Root Files (PowerShell scripts, core docs, `VERSION`, `.gitignore`) | 14 | 0 | **14** |
| **Category B** | Approved Project Templates (`project-template/`) | 63 | 0 | **63** |
| **Category C** | Automated Tests (`tests/`) & Independent Tooling (`tests/Test-DocumentConsistency.ps1`, `scripts/`) | 8 | 4 | **12** |
| **Category D** | Approved CI/CD Workflows (`.github/workflows/`) | 1 | 0 | **1** |
| **Category E** | Audit Reports (`audit-reports/`, manifested `logs/`), Root Deliverables & Verification Logs | 155 | 91 | **246** |
| **Category F** | Local Runtime Execution Logs (`logs/install-global-*.json`, excluded by policy) | 0 | 170 | **170** |
| **Category G** | Historical Backup Baselines (`.backups/`, excluded by policy) | 0 | 1537 | **1537** |
| **Category H** | Distributable Release Packages & Detached Checksums (`antigravity-setup-v*.zip*`) | 0 | 13 | **13** |
| **TOTAL** | **All Non-`.git` Files on Disk (Zero Nulls, Zero Double-Counting)** | **241** | **1815** | **2056** |

---

## 2. Distributable Release Payload Breakdown (240 Files Subtotal)

### 2.1 Category A: Approved Core Root Files (14 Files)

| File | Size (Bytes) | SHA-256 Prefix |
| :--- | :---: | :--- |
| `.gitignore` | 96 | `d91046e2c0fa5713...` |
| `1-install-global.ps1` | 39038 | `933438a28b18bd8c...` |
| `2-apply-to-project.ps1` | 21420 | `2e3dbcf94ae6dade...` |
| `3-uninstall.ps1` | 14867 | `859908d032df2a1b...` |
| `CHANGELOG.md` | 26342 | `ca37fc6c04f90e93...` |
| `package-release.ps1` | 16871 | `b62297580b1971c4...` |
| `README.md` | 13868 | `579bff2fd10c7e75...` |
| `RELEASE-CHECKLIST.md` | 3918 | `00c3b9bafab1d907...` |
| `RELEASE-INVENTORY-POLICY.md` | 8055 | `1cf227dd42a5ef3d...` |
| `RELEASE-NOTES.md` | 2713 | `11367529f6698e1f...` |
| `START-HERE.md` | 6509 | `dfcb52251328fd32...` |
| `TEST-REPORT.md` | 5054 | `4a2fb99718c0e9f9...` |
| `verify-setup.ps1` | 25774 | `3841a1dba07550d6...` |
| `VERSION` | 10 | `c369585112117f88...` |

### 2.2 Category B: Approved Project Templates (63 Files)

- `project-template/.agents/rules/`, `project-template/.agents/workflows/`, `project-template/.agents/skills/`, `project-template/docs/`, `project-template/seo-rules/`: **63** files total, all inside `SHA256SUMS.txt` and `antigravity-setup-v2.1.3.2.4-master.zip`.

### 2.3 Category C: Automated Test Suites & Audit Tooling (12 Total: 8 Payload + 4 Outside Payload)

| File | Size (Bytes) | In Release Payload | Description |
| :--- | :---: | :---: | :--- |
| `scripts/generate-inventory.ps1` | 3006 | No (Audit Tooling) | Independent Verification & Audit Tooling (Outside Release Payload) |
| `scripts/playwright-mcp-safe-proxy.js` | 7915 | Yes | Approved Automated Test Suites (In Release Payload) |
| `tests/Compatibility.Tests.ps1` | 5197 | Yes | Approved Automated Test Suites (In Release Payload) |
| `tests/ConsistencyValidator.Tests.ps1` | 46183 | No (Audit Tooling) | Independent Verification & Audit Tooling (Outside Release Payload) |
| `tests/Integration.Tests.ps1` | 8457 | Yes | Approved Automated Test Suites (In Release Payload) |
| `tests/Run-AdversarialTests.ps1` | 7229 | No (Audit Tooling) | Independent Verification & Audit Tooling (Outside Release Payload) |
| `tests/Run-ScriptAnalyzer.ps1` | 5828 | Yes | Approved Automated Test Suites (In Release Payload) |
| `tests/Run-Tests.ps1` | 24729 | Yes | Approved Automated Test Suites (In Release Payload) |
| `tests/Security.Tests.ps1` | 20699 | Yes | Approved Automated Test Suites (In Release Payload) |
| `tests/Test-DocumentConsistency.ps1` | 44194 | No (Audit Tooling) | Independent Verification & Audit Tooling (Outside Release Payload) |
| `tests/Test-ReleaseIntegrity.ps1` | 9738 | Yes | Approved Automated Test Suites (In Release Payload) |
| `tests/Unit.Tests.ps1` | 18800 | Yes | Approved Automated Test Suites (In Release Payload) |

### 2.4 Category D: Approved CI/CD Workflows (1 File)

| Workflow File | Size (Bytes) | In Release Payload | Quality Gates Enforced |
| :--- | :---: | :---: | :--- |
| `.github/workflows/ci.yml` | 17945 | Yes | 5 Matrix Jobs: AST, PS 5.1, PS 7.x, Lifecycle, Packaging |

### 2.5 Category E (In-Payload Subset): Audit Reports & Release Evidence (155 Files)

- `audit-reports/`: **150** files (historical and baseline audit records included in frozen release payload).
- `logs/` (manifested subset): **5** files (`mcp-verification-evidence.json`, `psscriptanalyzer-results.json`, `release-integrity-evidence.json`, `test-run-evidence.json`, `V2321_RELEASE_INTEGRITY_EVIDENCE.json`).

---

## 3. Outside-Payload Audit Deliverables & Verification Logs (Category E Non-Payload: 91 Files)

### 3.1 Root Audit Deliverables, Baseline Snapshots & Manifests (66 Files)

| File | Size (Bytes) | Classification |
| :--- | :---: | :--- |
| `BASELINE-DEPENDENCIES.json` | 1171 | Root Audit / Certification Deliverable |
| `BASELINE-GIT-STATUS.txt` | 902 | Root Audit / Certification Deliverable |
| `BASELINE-INVENTORY.json` | 395 | Root Audit / Certification Deliverable |
| `BASELINE-ISSUES.md` | 4307 | Root Audit / Certification Deliverable |
| `BASELINE-RELEASE-INVENTORY.json` | 858 | Root Audit / Certification Deliverable |
| `BASELINE-SHA256SUMS.txt` | 35810 | Root Audit / Certification Deliverable |
| `BASELINE-TEST-STATUS.json` | 647 | Root Audit / Certification Deliverable |
| `FINAL-ACCEPTANCE-MATRIX.json` | 38721 | Root Audit / Certification Deliverable |
| `FINAL-ACCEPTANCE-MATRIX.md` | 4978 | Root Audit / Certification Deliverable |
| `FINAL-ADVERSARIAL-TEST-MATRIX.json` | 11875 | Root Audit / Certification Deliverable |
| `FINAL-ADVERSARIAL-TEST-REPORT.md` | 7922 | Root Audit / Certification Deliverable |
| `FINAL-ANALYZER-EXCEPTIONS.json` | 2534 | Root Audit / Certification Deliverable |
| `FINAL-CERTIFICATION-BASELINE.json` | 50467 | Root Audit / Certification Deliverable |
| `FINAL-CERTIFICATION-REPORT.json` | 14085 | Root Audit / Certification Deliverable |
| `FINAL-CERTIFICATION-REPORT.md` | 12702 | Root Audit / Certification Deliverable |
| `FINAL-CERTIFICATION-SIGNOFF.md` | 7476 | Root Audit / Certification Deliverable |
| `FINAL-CERTIFICATION-SUMMARY.md` | 11483 | Root Audit / Certification Deliverable |
| `FINAL-CHANGELOG.md` | 7021 | Root Audit / Certification Deliverable |
| `FINAL-CI-VERIFICATION.json` | 14564 | Root Audit / Certification Deliverable |
| `FINAL-CI-VERIFICATION.md` | 3455 | Root Audit / Certification Deliverable |
| `FINAL-DEFECT-REGISTER.json` | 34154 | Root Audit / Certification Deliverable |
| `FINAL-DEPENDENCY-AUDIT.md` | 2586 | Root Audit / Certification Deliverable |
| `FINAL-DEPENDENCY-INVENTORY.json` | 6526 | Root Audit / Certification Deliverable |
| `FINAL-ENGINEERING-AUDIT.md` | 6994 | Root Audit / Certification Deliverable |
| `FINAL-FILE-INVENTORY.json` | 1632185 | Root Audit / Certification Deliverable |
| `FINAL-FILE-INVENTORY.md` | 14596 | Root Audit / Certification Deliverable |
| `FINAL-FORENSIC-AUDIT.md` | 4904 | Root Audit / Certification Deliverable |
| `FINAL-FORENSIC-INVENTORY.json` | 263182 | Root Audit / Certification Deliverable |
| `FINAL-GIT-PROVENANCE.md` | 9867 | Root Audit / Certification Deliverable |
| `FINAL-LIFECYCLE-VERIFICATION.md` | 11107 | Root Audit / Certification Deliverable |
| `FINAL-MCP-AUDIT.md` | 6652 | Root Audit / Certification Deliverable |
| `FINAL-MCP-ENGINEERING-REPORT.md` | 5322 | Root Audit / Certification Deliverable |
| `FINAL-MCP-SECURITY-REVIEW.md` | 9570 | Root Audit / Certification Deliverable |
| `FINAL-MCP-TOOL-COVERAGE.json` | 42772 | Root Audit / Certification Deliverable |
| `FINAL-MCP-TOOL-INVENTORY.json` | 1796 | Root Audit / Certification Deliverable |
| `FINAL-MCP-VERIFICATION-MATRIX.json` | 8044 | Root Audit / Certification Deliverable |
| `FINAL-PACKAGING-VERIFICATION.json` | 7132 | Root Audit / Certification Deliverable |
| `FINAL-POST-REMEDIATION-VERIFICATION.md` | 5020 | Root Audit / Certification Deliverable |
| `FINAL-POWERSHELL-COMPATIBILITY.md` | 3615 | Root Audit / Certification Deliverable |
| `FINAL-POWERSHELL-ENGINEERING-AUDIT.md` | 3800 | Root Audit / Certification Deliverable |
| `FINAL-POWERSHELL-STATIC-ANALYSIS.json` | 161200 | Root Audit / Certification Deliverable |
| `FINAL-POWERSHELL-STATIC-ANALYSIS.md` | 8468 | Root Audit / Certification Deliverable |
| `FINAL-RELEASE-CERTIFICATION.md` | 4182 | Root Audit / Certification Deliverable |
| `FINAL-RELEASE-CHECKSUM.txt` | 106 | Root Audit / Certification Deliverable |
| `FINAL-RELEASE-DECISION.md` | 5121 | Root Audit / Certification Deliverable |
| `FINAL-RELEASE-INTEGRITY-REPORT.md` | 5729 | Root Audit / Certification Deliverable |
| `FINAL-RELEASE-INVENTORY.json` | 3220 | Root Audit / Certification Deliverable |
| `FINAL-RELEASE-NOTES.md` | 4171 | Root Audit / Certification Deliverable |
| `FINAL-RELEASE-PROVENANCE.json` | 16378 | Root Audit / Certification Deliverable |
| `FINAL-REMEDIATION-LOG.md` | 21729 | Root Audit / Certification Deliverable |
| `FINAL-REMEDIATION-REPORT.md` | 6859 | Root Audit / Certification Deliverable |
| `FINAL-SEC-EXC-01-REVIEW.md` | 9341 | Root Audit / Certification Deliverable |
| `FINAL-SECURITY-AUDIT.md` | 10460 | Root Audit / Certification Deliverable |
| `FINAL-SECURITY-EXCEPTIONS.md` | 5441 | Root Audit / Certification Deliverable |
| `FINAL-SECURITY-FINDINGS.json` | 5917 | Root Audit / Certification Deliverable |
| `FINAL-SECURITY-REVIEW.md` | 4914 | Root Audit / Certification Deliverable |
| `FINAL-SHA256SUMS.txt` | 26296 | Root Audit / Certification Deliverable |
| `FINAL-SOURCE-ARCHITECTURE.md` | 8837 | Root Audit / Certification Deliverable |
| `FINAL-SOURCE-TO-RELEASE-DIFF.md` | 4749 | Root Audit / Certification Deliverable |
| `FINAL-TEST-REPORT.json` | 95225 | Root Audit / Certification Deliverable |
| `FINAL-TEST-REPORT.md` | 6621 | Root Audit / Certification Deliverable |
| `FINAL-TEST-RESULTS.json` | 51152 | Root Audit / Certification Deliverable |
| `FINAL-THREAT-MODEL.md` | 7806 | Root Audit / Certification Deliverable |
| `FINAL-TIMESTAMP-INTEGRITY-REPORT.md` | 9354 | Root Audit / Certification Deliverable |
| `FINAL-VERIFICATION-CHECKLIST.md` | 7790 | Root Audit / Certification Deliverable |
| `SHA256SUMS.txt` | 26400 | Root Audit / Certification Deliverable |

### 3.2 Unmanifested Verification Telemetry & MCP Snapshots (25 Files)

| File | Size (Bytes) | Classification |
| :--- | :---: | :--- |
| `.playwright-mcp/page-2026-11-22T19-50-37-702Z.png` | 4254 | Unmanifested Verification Log / Snapshot |
| `.playwright-mcp/page-2026-11-22T19-50-51-374Z.yml` | 0 | Unmanifested Verification Log / Snapshot |
| `logs/document-consistency-results.json` | 25803 | Unmanifested Verification Log / Snapshot |
| `logs/final-g22-github-actions-evidence.json` | 5749 | Unmanifested Verification Log / Snapshot |
| `logs/final-head-adversarial-ps51.json` | 14014 | Unmanifested Verification Log / Snapshot |
| `logs/final-head-adversarial-pwsh746.json` | 9052 | Unmanifested Verification Log / Snapshot |
| `logs/final-head-consistency-ps51.json` | 24908 | Unmanifested Verification Log / Snapshot |
| `logs/final-head-consistency-pwsh746.json` | 15529 | Unmanifested Verification Log / Snapshot |
| `logs/final-head-regression-ps51.json` | 49984 | Unmanifested Verification Log / Snapshot |
| `logs/final-head-regression-pwsh746.json` | 49900 | Unmanifested Verification Log / Snapshot |
| `logs/final-head-static-analysis.json` | 136864 | Unmanifested Verification Log / Snapshot |
| `logs/final-post-remediation-evidence.json` | 12590 | Unmanifested Verification Log / Snapshot |
| `logs/final-ps51-adversarial-evidence.json` | 14018 | Unmanifested Verification Log / Snapshot |
| `logs/final-ps51-consistency-evidence.json` | 24908 | Unmanifested Verification Log / Snapshot |
| `logs/final-ps51-regression-evidence.json` | 49992 | Unmanifested Verification Log / Snapshot |
| `logs/final-psscriptanalyzer-evidence.json` | 144207 | Unmanifested Verification Log / Snapshot |
| `logs/final-pwsh746-adversarial-evidence.json` | 9056 | Unmanifested Verification Log / Snapshot |
| `logs/final-pwsh746-consistency-evidence.json` | 15529 | Unmanifested Verification Log / Snapshot |
| `logs/final-pwsh746-regression-evidence.json` | 49906 | Unmanifested Verification Log / Snapshot |
| `logs/final-release-integrity-evidence.json` | 3085 | Unmanifested Verification Log / Snapshot |
| `logs/final-sec-exc-01-evidence.json` | 4282 | Unmanifested Verification Log / Snapshot |
| `logs/final-timestamp-integrity-evidence.json` | 3597 | Unmanifested Verification Log / Snapshot |
| `logs/ps51-adversarial-test-evidence.json` | 11517 | Unmanifested Verification Log / Snapshot |
| `logs/pwsh7-adversarial-test-evidence.json` | 7310 | Unmanifested Verification Log / Snapshot |
| `logs/pwsh7-test-evidence.json` | 34026 | Unmanifested Verification Log / Snapshot |

---

## 4. Excluded / Package Categories (Categories F–H: 1720 Files)

1. **Category F — Local Runtime Logs (170 Files):** Transient installer execution telemetry (`logs/install-global-*.json`), excluded per `RELEASE-INVENTORY-POLICY.md` Section 4.1.
2. **Category G — Historical Backup Archives (1537 Files):** Local rollback snapshots under `.backups/`, excluded per `RELEASE-INVENTORY-POLICY.md` Section 4.2.
3. **Category H — Distributable Release Packages & Checksums (13 Files):** Distribution archives and detached `.sha256` files at repository root (current V2.1.3.2.4 archive/checksum plus preserved historical V2.1.3.x artifacts).

---

## 5. Reconciliation Proof

- **Sum of Categories A through H:** `14 + 63 + 12 + 1 + 246 + 170 + 1537 + 13 = 2056`
- **Total Files Scanned on Disk (non-`.git`):** `2056`
- **Release Payload Subset + Outside-Payload Subset:** `241 + 1815 = 2056`
- **Classification Status:** `PASS` (Mutually exclusive, zero null counts, JSON and Markdown totals reconciled 100%, `2026-11-29`).