# FINAL FILE INVENTORY — ANTIGRAVITY SETUP V2.1.3.2.4
## COMPLETE FORENSIC FILE INVENTORY & CLASSIFICATION REGISTRY

- **Project:** Google Antigravity Setup Toolkit
- **Target Version:** 2.1.3.2.4 (Master Engineering Edition)
- **Root Path Enumerated:** `c:\Users\micha\Music\setup\antigravity-setup 2`
- **Enumeration Timestamp:** `2026-11-29T17:35:36+05:30`
- **Lead Auditor:** Independent Technical Auditor & Release Engineer
- **Total Non-Git Files Scanned:** `2037`
- **Release Manifest (SHA256SUMS.txt) Status:** `240/240` Matched (`0` mismatched, `0` missing)

---

## 1. Mutually Exclusive Inventory Classification Summary (Categories A–H)

Every file on disk outside `.git/` has been enumerated, SHA-256 hashed, and placed into **exactly one mutually exclusive category**. The 240-file distributable release payload is shown as a non-additive subset breakdown of Categories A–E and is **not double-counted** in `2037`.

| Category | Classification Description | In Release Payload | Outside Payload | Category Total |
| :--- | :--- | :---: | :---: | :---: |
| **Category A** | Approved Core Root Files (PowerShell scripts, core docs, `VERSION`, `.gitignore`) | 14 | 0 | **14** |
| **Category B** | Approved Project Templates (`project-template/`) | 63 | 0 | **63** |
| **Category C** | Automated Tests (`tests/`) & Independent Tooling (`tests/Test-DocumentConsistency.ps1`, `scripts/`) | 7 | 4 | **11** |
| **Category D** | Approved CI/CD Workflows (`.github/workflows/`) | 1 | 0 | **1** |
| **Category E** | Audit Reports (`audit-reports/`, manifested `logs/`), Root Deliverables & Verification Logs | 155 | 87 | **242** |
| **Category F** | Local Runtime Execution Logs (`logs/install-global-*.json`, excluded by policy) | 0 | 158 | **158** |
| **Category G** | Historical Backup Baselines (`.backups/`, excluded by policy) | 0 | 1537 | **1537** |
| **Category H** | Distributable Release Packages & Detached Checksums (`antigravity-setup-v*.zip*`) | 0 | 11 | **11** |
| **TOTAL** | **All Non-`.git` Files on Disk (Zero Nulls, Zero Double-Counting)** | **240** | **1797** | **2037** |

---

## 2. Distributable Release Payload Breakdown (240 Files Subtotal)

### 2.1 Category A: Approved Core Root Files (14 Files)

| File | Size (Bytes) | SHA-256 Prefix |
| :--- | :---: | :--- |
| `.gitignore` | 96 | `d91046e2c0fa5713...` |
| `1-install-global.ps1` | 38002 | `895c435c30e354a5...` |
| `2-apply-to-project.ps1` | 21420 | `2e3dbcf94ae6dade...` |
| `3-uninstall.ps1` | 14867 | `859908d032df2a1b...` |
| `CHANGELOG.md` | 24881 | `479031fecafb1e2f...` |
| `package-release.ps1` | 16312 | `f097253fdc8b97fe...` |
| `README.md` | 13818 | `93368be64a15cd07...` |
| `RELEASE-CHECKLIST.md` | 3918 | `08061cfad8e4b7dc...` |
| `RELEASE-INVENTORY-POLICY.md` | 7805 | `e1ff6fac8c53a4fe...` |
| `RELEASE-NOTES.md` | 2713 | `11367529f6698e1f...` |
| `START-HERE.md` | 6509 | `38d0e7e3a1cdabae...` |
| `TEST-REPORT.md` | 5054 | `75716d89cafcdbd7...` |
| `verify-setup.ps1` | 25229 | `f857e542d3ce9672...` |
| `VERSION` | 10 | `cc87a8ad4df217cc...` |

### 2.2 Category B: Approved Project Templates (63 Files)

- `project-template/.agents/rules/`, `project-template/.agents/workflows/`, `project-template/.agents/skills/`, `project-template/docs/`, `project-template/seo-rules/`: **63** files total, all inside `SHA256SUMS.txt` and `antigravity-setup-v2.1.3.2.4-master.zip`.

### 2.3 Category C: Automated Test Suites & Audit Tooling (11 Total: 7 Payload + 4 Outside Payload)

| File | Size (Bytes) | In Release Payload | Description |
| :--- | :---: | :---: | :--- |
| `scripts/generate-inventory.ps1` | 3006 | No (Audit Tooling) | Independent Verification & Audit Tooling (Outside Release Payload) |
| `tests/Compatibility.Tests.ps1` | 5197 | Yes | Approved Automated Test Suites (In Release Payload) |
| `tests/ConsistencyValidator.Tests.ps1` | 46183 | No (Audit Tooling) | Independent Verification & Audit Tooling (Outside Release Payload) |
| `tests/Integration.Tests.ps1` | 8457 | Yes | Approved Automated Test Suites (In Release Payload) |
| `tests/Run-AdversarialTests.ps1` | 7229 | No (Audit Tooling) | Independent Verification & Audit Tooling (Outside Release Payload) |
| `tests/Run-ScriptAnalyzer.ps1` | 5828 | Yes | Approved Automated Test Suites (In Release Payload) |
| `tests/Run-Tests.ps1` | 24729 | Yes | Approved Automated Test Suites (In Release Payload) |
| `tests/Security.Tests.ps1` | 14166 | Yes | Approved Automated Test Suites (In Release Payload) |
| `tests/Test-DocumentConsistency.ps1` | 44194 | No (Audit Tooling) | Independent Verification & Audit Tooling (Outside Release Payload) |
| `tests/Test-ReleaseIntegrity.ps1` | 9738 | Yes | Approved Automated Test Suites (In Release Payload) |
| `tests/Unit.Tests.ps1` | 18800 | Yes | Approved Automated Test Suites (In Release Payload) |

### 2.4 Category D: Approved CI/CD Workflows (1 File)

| Workflow File | Size (Bytes) | In Release Payload | Quality Gates Enforced |
| :--- | :---: | :---: | :--- |
| `.github/workflows/ci.yml` | 14306 | Yes | 5 Matrix Jobs: AST, PS 5.1, PS 7.x, Lifecycle, Packaging |

### 2.5 Category E (In-Payload Subset): Audit Reports & Release Evidence (155 Files)

- `audit-reports/`: **150** files (historical and baseline audit records included in frozen release payload).
- `logs/` (manifested subset): **5** files (`mcp-verification-evidence.json`, `psscriptanalyzer-results.json`, `release-integrity-evidence.json`, `test-run-evidence.json`, `V2321_RELEASE_INTEGRITY_EVIDENCE.json`).

---

## 3. Outside-Payload Audit Deliverables & Verification Logs (Category E Non-Payload: 87 Files)

### 3.1 Root Audit Deliverables, Baseline Snapshots & Manifests (62 Files)

| File | Size (Bytes) | Classification |
| :--- | :---: | :--- |
| `BASELINE-DEPENDENCIES.json` | 1171 | Root Audit / Certification Deliverable |
| `BASELINE-GIT-STATUS.txt` | 902 | Root Audit / Certification Deliverable |
| `BASELINE-INVENTORY.json` | 395 | Root Audit / Certification Deliverable |
| `BASELINE-ISSUES.md` | 4307 | Root Audit / Certification Deliverable |
| `BASELINE-RELEASE-INVENTORY.json` | 858 | Root Audit / Certification Deliverable |
| `BASELINE-SHA256SUMS.txt` | 35810 | Root Audit / Certification Deliverable |
| `BASELINE-TEST-STATUS.json` | 647 | Root Audit / Certification Deliverable |
| `FINAL-ACCEPTANCE-MATRIX.json` | 38969 | Root Audit / Certification Deliverable |
| `FINAL-ACCEPTANCE-MATRIX.md` | 14302 | Root Audit / Certification Deliverable |
| `FINAL-ADVERSARIAL-TEST-MATRIX.json` | 11875 | Root Audit / Certification Deliverable |
| `FINAL-ADVERSARIAL-TEST-REPORT.md` | 7922 | Root Audit / Certification Deliverable |
| `FINAL-ANALYZER-EXCEPTIONS.json` | 2534 | Root Audit / Certification Deliverable |
| `FINAL-CERTIFICATION-BASELINE.json` | 50467 | Root Audit / Certification Deliverable |
| `FINAL-CERTIFICATION-REPORT.json` | 6710 | Root Audit / Certification Deliverable |
| `FINAL-CERTIFICATION-REPORT.md` | 12702 | Root Audit / Certification Deliverable |
| `FINAL-CERTIFICATION-SIGNOFF.md` | 7452 | Root Audit / Certification Deliverable |
| `FINAL-CERTIFICATION-SUMMARY.md` | 11483 | Root Audit / Certification Deliverable |
| `FINAL-CHANGELOG.md` | 7021 | Root Audit / Certification Deliverable |
| `FINAL-CI-VERIFICATION.json` | 6672 | Root Audit / Certification Deliverable |
| `FINAL-DEFECT-REGISTER.json` | 34108 | Root Audit / Certification Deliverable |
| `FINAL-DEPENDENCY-AUDIT.md` | 2586 | Root Audit / Certification Deliverable |
| `FINAL-DEPENDENCY-INVENTORY.json` | 3964 | Root Audit / Certification Deliverable |
| `FINAL-ENGINEERING-AUDIT.md` | 6994 | Root Audit / Certification Deliverable |
| `FINAL-FILE-INVENTORY.json` | 1628451 | Root Audit / Certification Deliverable |
| `FINAL-FILE-INVENTORY.md` | 14496 | Root Audit / Certification Deliverable |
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
| `FINAL-PACKAGING-VERIFICATION.json` | 4084 | Root Audit / Certification Deliverable |
| `FINAL-POST-REMEDIATION-VERIFICATION.md` | 5020 | Root Audit / Certification Deliverable |
| `FINAL-POWERSHELL-COMPATIBILITY.md` | 3615 | Root Audit / Certification Deliverable |
| `FINAL-POWERSHELL-ENGINEERING-AUDIT.md` | 3800 | Root Audit / Certification Deliverable |
| `FINAL-POWERSHELL-STATIC-ANALYSIS.json` | 161202 | Root Audit / Certification Deliverable |
| `FINAL-POWERSHELL-STATIC-ANALYSIS.md` | 8468 | Root Audit / Certification Deliverable |
| `FINAL-RELEASE-CHECKSUM.txt` | 106 | Root Audit / Certification Deliverable |
| `FINAL-RELEASE-DECISION.md` | 5121 | Root Audit / Certification Deliverable |
| `FINAL-RELEASE-INTEGRITY-REPORT.md` | 5716 | Root Audit / Certification Deliverable |
| `FINAL-RELEASE-INVENTORY.json` | 1813 | Root Audit / Certification Deliverable |
| `FINAL-RELEASE-NOTES.md` | 4162 | Root Audit / Certification Deliverable |
| `FINAL-RELEASE-PROVENANCE.json` | 8040 | Root Audit / Certification Deliverable |
| `FINAL-REMEDIATION-LOG.md` | 21729 | Root Audit / Certification Deliverable |
| `FINAL-SEC-EXC-01-REVIEW.md` | 9341 | Root Audit / Certification Deliverable |
| `FINAL-SECURITY-AUDIT.md` | 10460 | Root Audit / Certification Deliverable |
| `FINAL-SECURITY-EXCEPTIONS.md` | 5441 | Root Audit / Certification Deliverable |
| `FINAL-SECURITY-FINDINGS.json` | 5917 | Root Audit / Certification Deliverable |
| `FINAL-SHA256SUMS.txt` | 26296 | Root Audit / Certification Deliverable |
| `FINAL-SOURCE-ARCHITECTURE.md` | 8837 | Root Audit / Certification Deliverable |
| `FINAL-SOURCE-TO-RELEASE-DIFF.md` | 4749 | Root Audit / Certification Deliverable |
| `FINAL-TEST-REPORT.json` | 95225 | Root Audit / Certification Deliverable |
| `FINAL-TEST-REPORT.md` | 6621 | Root Audit / Certification Deliverable |
| `FINAL-TEST-RESULTS.json` | 95225 | Root Audit / Certification Deliverable |
| `FINAL-THREAT-MODEL.md` | 7806 | Root Audit / Certification Deliverable |
| `FINAL-TIMESTAMP-INTEGRITY-REPORT.md` | 9354 | Root Audit / Certification Deliverable |
| `FINAL-VERIFICATION-CHECKLIST.md` | 7790 | Root Audit / Certification Deliverable |
| `SHA256SUMS.txt` | 26296 | Root Audit / Certification Deliverable |

### 3.2 Unmanifested Verification Telemetry & MCP Snapshots (25 Files)

| File | Size (Bytes) | Classification |
| :--- | :---: | :--- |
| `.playwright-mcp/page-2026-11-22T19-50-37-702Z.png` | 4254 | Unmanifested Verification Log / Snapshot |
| `.playwright-mcp/page-2026-11-22T19-50-51-374Z.yml` | 0 | Unmanifested Verification Log / Snapshot |
| `logs/document-consistency-results.json` | 24908 | Unmanifested Verification Log / Snapshot |
| `logs/final-g22-github-actions-evidence.json` | 5749 | Unmanifested Verification Log / Snapshot |
| `logs/final-head-adversarial-ps51.json` | 14014 | Unmanifested Verification Log / Snapshot |
| `logs/final-head-adversarial-pwsh746.json` | 9052 | Unmanifested Verification Log / Snapshot |
| `logs/final-head-consistency-ps51.json` | 24908 | Unmanifested Verification Log / Snapshot |
| `logs/final-head-consistency-pwsh746.json` | 15529 | Unmanifested Verification Log / Snapshot |
| `logs/final-head-regression-ps51.json` | 49984 | Unmanifested Verification Log / Snapshot |
| `logs/final-head-regression-pwsh746.json` | 49900 | Unmanifested Verification Log / Snapshot |
| `logs/final-head-static-analysis.json` | 136864 | Unmanifested Verification Log / Snapshot |
| `logs/final-post-remediation-evidence.json` | 12592 | Unmanifested Verification Log / Snapshot |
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
| `logs/pwsh7-test-evidence.json` | 32768 | Unmanifested Verification Log / Snapshot |

---

## 4. Excluded / Package Categories (Categories F–H: 1706 Files)

1. **Category F — Local Runtime Logs (158 Files):** Transient installer execution telemetry (`logs/install-global-*.json`), excluded per `RELEASE-INVENTORY-POLICY.md` Section 4.1.
2. **Category G — Historical Backup Archives (1537 Files):** Local rollback snapshots under `.backups/`, excluded per `RELEASE-INVENTORY-POLICY.md` Section 4.2.
3. **Category H — Distributable Release Packages & Checksums (11 Files):** Distribution archives and detached `.sha256` files at repository root (current V2.1.3.2.4 archive/checksum plus preserved historical V2.1.3.x artifacts).

---

## 5. Reconciliation Proof

- **Sum of Categories A through H:** `14 + 63 + 11 + 1 + 242 + 158 + 1537 + 11 = 2037`
- **Total Files Scanned on Disk (non-`.git`):** `2037`
- **Release Payload Subset + Outside-Payload Subset:** `240 + 1797 = 2037`
- **Classification Status:** `PASS` (Mutually exclusive, zero null counts, JSON and Markdown totals reconciled 100%, `2026-11-29`).