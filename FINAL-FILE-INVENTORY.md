# FINAL FILE INVENTORY — ANTIGRAVITY SETUP V2.1.3.2.4
## COMPLETE FORENSIC FILE INVENTORY & CLASSIFICATION REGISTRY

- **Project:** Google Antigravity Setup Toolkit
- **Target Version:** 2.1.3.2.4 (Master Engineering Edition)
- **Audit Date:** 2026-11-25
- **Lead Auditor:** Independent Technical Auditor & Release Engineer
- **Total Files Inventoried:** 1507
- **Release Manifest (SHA256SUMS.txt) Status:** 240/240 Matched (100% Bit-for-Bit Concordance)

---

## 1. Executive Summary & Inventory Classification

Every file in the repository workspace has been inventoried, SHA-256 hashed, classified into Categories A through H in accordance with RELEASE-INVENTORY-POLICY.md, and reconciled against the release package antigravity-setup-v2.1.3.2.4-master.zip.

| Category | Classification Description | Tracked in Git | In SHA256SUMS.txt | In Release ZIP | Count |
| :--- | :--- | :---: | :---: | :---: | :---: |
| **Category A** | Approved Core Root Files (PowerShell, docs, configs) | **Yes** | **Yes** | **Yes** | 14 |
| **Category B** | Approved Project Templates (project-template/) | **Yes** | **Yes** | **Yes** | 63 |
| **Category C** | Approved Automated Test Suites (	ests/) | **Yes** | **Yes** | **Yes** | 7 |
| **Category D** | Approved CI/CD Workflows (.github/workflows/) | **Yes** | **Yes** | **Yes** |  |
| **Category E** | Approved Audit Reports & Evidence (udit-reports/, logs/) | **Yes** | **Yes** | **Yes** | 155 |
| **SUBTOTAL** | **Distributable Release Payload** | **Yes** | **Yes** | **Yes** | **240** |
| **Category E (Audit)** | Root Engineering Audit & Certification Deliverables | **Yes** | **No** (Excluded from zip) | **No** | 47 |
| **Category C (Tooling)** | Independent Verification Tooling (	ests/Test-DocumentConsistency.ps1, etc.) | **Yes** | **No** (Excluded from zip) | **No** | 2 |
| **Category F** | Local Runtime Execution Logs (logs/install-global-*.json) | **No** | **No** (Excluded by policy) | **No** | 128 |
| **Category G** | Historical Backup Baselines (.backups/) | **No** | **No** (Excluded by policy) | **No** | 1081 |
| **Category H** | Distributable Release Packages (*.zip, *.sha256) | **No** | **No** (Output artifact) | **Output** | 9 |
| **TOTAL** | **All Non-.git Files in Workspace** | — | — | — | **1507** |

---

## 2. Release-Track Allowlist Inventory (The 240 Distributable Payload Files)

These 240 files constitute the exact distributable payload packaged into antigravity-setup-v2.1.3.2.4-master.zip and verified by SHA256SUMS.txt.

### 2.1 Category A: Core Root Files (14 Files)

| File Path | Size (Bytes) | SHA-256 Checksum | Executable |
| :--- | :---: | :--- | :---: |
| `.gitignore` | 96 | `d91046e2c0fa5713...` | No |
| `1-install-global.ps1` | 38002 | `25482445c34aac46...` | Yes |
| `2-apply-to-project.ps1` | 21072 | `657ef30085355151...` | Yes |
| `3-uninstall.ps1` | 14867 | `41eb5aaef02c7129...` | Yes |
| `CHANGELOG.md` | 23104 | `2e824a379d2d9202...` | No |
| `package-release.ps1` | 14911 | `d9364b1b42b09a3e...` | Yes |
| `README.md` | 13765 | `05c7f96887bcaee5...` | No |
| `RELEASE-CHECKLIST.md` | 3312 | `817e17a219a9c218...` | No |
| `RELEASE-INVENTORY-POLICY.md` | 7805 | `007822b3e9e38840...` | No |
| `RELEASE-NOTES.md` | 2787 | `1d0a3d28688aeae4...` | No |
| `START-HERE.md` | 6509 | `f86676a6d9e1fe85...` | No |
| `TEST-REPORT.md` | 4495 | `f50bc9cda16a3db3...` | No |
| `verify-setup.ps1` | 25229 | `68babf116045e193...` | Yes |
| `VERSION` | 10 | `3e21f74d16193889...` | No |

### 2.2 Category B: Project Templates (63 Files)

| Subdirectory | Files | Summary Description |
| :--- | :---: | :--- |
| project-template/.agents/rules/ | 23 | Agent behavior rules, design constraints, security policies |
| project-template/.agents/workflows/ | 24 | SDLC workflows, review pipelines, release standards |
| project-template/.agents/skills/ | 4 | Project agent skills (archify, browser testing, etc.) |
| project-template/docs/ | 12 | Architecture templates, test plans, vibe coding guides |
| **Total Project Templates** | **63** | **All files under 12,000 character limit** |

### 2.3 Category C: Automated Test Suites (7 Files)

| Test File | Size (Bytes) | Test Coverage Scope |
| :--- | :---: | :--- |
| `tests/Compatibility.Tests.ps1` | 5197 | Automated Regression Suite / Orchestrator |
| `tests/Integration.Tests.ps1` | 8300 | Automated Regression Suite / Orchestrator |
| `tests/Run-ScriptAnalyzer.ps1` | 5388 | Automated Regression Suite / Orchestrator |
| `tests/Run-Tests.ps1` | 24254 | Automated Regression Suite / Orchestrator |
| `tests/Security.Tests.ps1` | 14166 | Automated Regression Suite / Orchestrator |
| `tests/Test-ReleaseIntegrity.ps1` | 9738 | Automated Regression Suite / Orchestrator |
| `tests/Unit.Tests.ps1` | 18800 | Automated Regression Suite / Orchestrator |

### 2.4 Category D: CI/CD Workflows (1 File)

| Workflow File | Size (Bytes) | Quality Gates Enforced |
| :--- | :---: | :--- |
| `.github/workflows/ci.yml` | 14306 | 5 Matrix Jobs: AST, PS 5.1, PS 7.x, Lifecycle, Packaging |

### 2.5 Category E: Approved Audit Reports & Evidence (155 Files)

- udit-reports/: Exactly 149 historical and authoritative audit reports.
- logs/: Exactly 6 release evidence logs (	est-run-evidence.json, psscriptanalyzer-results.json, mcp-verification-evidence.json, elease-integrity-evidence.json, V2321_RELEASE_INTEGRITY_EVIDENCE.json, V2322_RELEASE_INTEGRITY_EVIDENCE.json).

---

## 3. Root Engineering Audit Deliverables (Category E Top-Level)

Top-level engineering deliverables maintained at repository root for independent auditors and certifications. Excluded from the release ZIP package per RELEASE-INVENTORY-POLICY.md:

| Root Audit Deliverable | Size (Bytes) | Description & Scope |
| :--- | :---: | :--- |
| `BASELINE-DEPENDENCIES.json` | 1171 | Root Engineering Audit & Certification Deliverable |
| `BASELINE-GIT-STATUS.txt` | 902 | Root Engineering Audit & Certification Deliverable |
| `BASELINE-INVENTORY.json` | 395 | Root Engineering Audit & Certification Deliverable |
| `BASELINE-ISSUES.md` | 4307 | Root Engineering Audit & Certification Deliverable |
| `BASELINE-RELEASE-INVENTORY.json` | 858 | Root Engineering Audit & Certification Deliverable |
| `BASELINE-SHA256SUMS.txt` | 35810 | Root Engineering Audit & Certification Deliverable |
| `BASELINE-TEST-STATUS.json` | 647 | Root Engineering Audit & Certification Deliverable |
| `FINAL-ACCEPTANCE-MATRIX.json` | 12378 | Root Engineering Audit & Certification Deliverable |
| `FINAL-ACCEPTANCE-MATRIX.md` | 9414 | Root Engineering Audit & Certification Deliverable |
| `FINAL-ANALYZER-EXCEPTIONS.json` | 2574 | Root Engineering Audit & Certification Deliverable |
| `FINAL-CERTIFICATION-SIGNOFF.md` | 4600 | Root Engineering Audit & Certification Deliverable |
| `FINAL-CERTIFICATION-SUMMARY.md` | 10813 | Root Engineering Audit & Certification Deliverable |
| `FINAL-CHANGELOG.md` | 3561 | Root Engineering Audit & Certification Deliverable |
| `FINAL-CI-VERIFICATION.json` | 3397 | Root Engineering Audit & Certification Deliverable |
| `FINAL-DEFECT-REGISTER.json` | 11449 | Root Engineering Audit & Certification Deliverable |
| `FINAL-DEPENDENCY-AUDIT.md` | 2586 | Root Engineering Audit & Certification Deliverable |
| `FINAL-DEPENDENCY-INVENTORY.json` | 3963 | Root Engineering Audit & Certification Deliverable |
| `FINAL-ENGINEERING-AUDIT.md` | 7622 | Root Engineering Audit & Certification Deliverable |
| `FINAL-FILE-INVENTORY.json` | 1171195 | Root Engineering Audit & Certification Deliverable |
| `FINAL-FILE-INVENTORY.md` | 9667 | Root Engineering Audit & Certification Deliverable |
| `FINAL-GIT-PROVENANCE.md` | 5068 | Root Engineering Audit & Certification Deliverable |
| `FINAL-MCP-AUDIT.md` | 8094 | Root Engineering Audit & Certification Deliverable |
| `FINAL-MCP-SECURITY-REVIEW.md` | 6567 | Root Engineering Audit & Certification Deliverable |
| `FINAL-MCP-TOOL-COVERAGE.json` | 42751 | Root Engineering Audit & Certification Deliverable |
| `FINAL-PACKAGING-VERIFICATION.json` | 2687 | Root Engineering Audit & Certification Deliverable |
| `FINAL-POWERSHELL-COMPATIBILITY.md` | 3615 | Root Engineering Audit & Certification Deliverable |
| `FINAL-POWERSHELL-STATIC-ANALYSIS.json` | 161205 | Root Engineering Audit & Certification Deliverable |
| `FINAL-POWERSHELL-STATIC-ANALYSIS.md` | 7522 | Root Engineering Audit & Certification Deliverable |
| `FINAL-RELEASE-CHECKSUM.txt` | 110 | Root Engineering Audit & Certification Deliverable |
| `FINAL-RELEASE-INTEGRITY-REPORT.md` | 5373 | Root Engineering Audit & Certification Deliverable |
| `FINAL-RELEASE-INVENTORY.json` | 1615 | Root Engineering Audit & Certification Deliverable |
| `FINAL-RELEASE-NOTES.md` | 3791 | Root Engineering Audit & Certification Deliverable |
| `FINAL-RELEASE-PROVENANCE.json` | 5001 | Root Engineering Audit & Certification Deliverable |
| `FINAL-REMEDIATION-LOG.md` | 14990 | Root Engineering Audit & Certification Deliverable |
| `FINAL-SECURITY-AUDIT.md` | 13296 | Root Engineering Audit & Certification Deliverable |
| `FINAL-SECURITY-EXCEPTIONS.md` | 3972 | Root Engineering Audit & Certification Deliverable |
| `FINAL-SECURITY-FINDINGS.json` | 4025 | Root Engineering Audit & Certification Deliverable |
| `FINAL-SHA256SUMS.txt` | 26296 | Root Engineering Audit & Certification Deliverable |
| `FINAL-SOURCE-ARCHITECTURE.md` | 8836 | Root Engineering Audit & Certification Deliverable |
| `FINAL-SOURCE-TO-RELEASE-DIFF.md` | 4749 | Root Engineering Audit & Certification Deliverable |
| `FINAL-TEST-REPORT.json` | 95228 | Root Engineering Audit & Certification Deliverable |
| `FINAL-TEST-REPORT.md` | 6084 | Root Engineering Audit & Certification Deliverable |
| `FINAL-TEST-RESULTS.json` | 95228 | Root Engineering Audit & Certification Deliverable |
| `FINAL-THREAT-MODEL.md` | 7777 | Root Engineering Audit & Certification Deliverable |
| `logs/document-consistency-results.json` | 11329 | Repository Evidence / Telemetry Log |
| `logs/pwsh7-test-evidence.json` | 32754 | Repository Evidence / Telemetry Log |
| `SHA256SUMS.txt` | 26296 | Repository Evidence / Telemetry Log |

---

## 4. Excluded Categories (Policy Governance)

1. **Category F: Local Runtime Logs (128 Files):** Transient execution telemetry (logs/install-global-*.json) generated during manual workstation executions. Excluded by .gitignore and RELEASE-INVENTORY-POLICY.md Section 4.1.
2. **Category G: Historical Backup Archives (1,081 Files):** Rollback snapshots across baseline versions (.backups/v2.*). Excluded by .gitignore and RELEASE-INVENTORY-POLICY.md Section 4.2.
3. **Category H: Distributable Release Packages (9 Files):** Zipped distribution archives and detached .sha256 checksums (ntigravity-setup-v*.zip).

---

## 5. Certification Sign-Off

The repository inventory has been fully audited, cryptographically hashed, and verified. 240 of 240 payload files match SHA256SUMS.txt with zero mismatches, zero missing files, and zero unexpected assets.
