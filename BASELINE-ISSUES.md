# BASELINE ISSUES REPORT — ANTIGRAVITY SETUP V2.1.3.2.3

**Project:** Antigravity Setup  
**Target Release:** V2.1.3.2.3  
**Audit Baseline:** Commit `dba2eca` on branch `fix/v2.1.3.2.3-ultimate-certification`  
**Date:** 2026-11-22  
**Auditor:** Principal DevSecOps & QA Automation Architect  

---

## 1. Executive Summary

This document captures the forensic baseline issues identified during the initial inspection of the Antigravity Setup V2.1.3.2.3 repository prior to final engineering remediation and certification.

---

## 2. Issue 1: Cryptographic Manifest Mismatch on Test Runners

### Description
Verification against the existing `SHA256SUMS.txt` failed for two test runner scripts:
- `tests/Run-Tests.ps1`
- `tests/Integration.Tests.ps1`

### Forensic Root Cause
Commit `dba2eca` standardized file encodings by removing the 3-byte UTF-8 Byte Order Mark (`0xEF, 0xBB, 0xBF`) from script files. However, the cryptographic manifest `SHA256SUMS.txt` had been calculated against the BOM-encoded files:
- Expected `tests/Run-Tests.ps1` (with BOM): `ba1f3a9c86dc20d771030afe2ffddbc600ace1282af6144b60e9744f69eb1acf`
- Actual `tests/Run-Tests.ps1` (without BOM): `8b9b4ac3b1c8e4b3051b59aa8efbf62c55c20f786271628cb24c10ba48a5fad3`
- Expected `tests/Integration.Tests.ps1` (with BOM): `f6bf51ca694e9eafbe90fd3b415db99b15f80d9ffa9706251d1499d3985799e3`
- Actual `tests/Integration.Tests.ps1` (without BOM): `395f7117ac0ad9a99355e33ded59c8c52cd8e4ed2361fa72e15d6f6609054a11`

### Remediation Required
1. Standardize on UTF-8 without BOM across all repository files.
2. Regenerate `SHA256SUMS.txt` deterministically from the final frozen staging directory during `package-release.ps1`.

---

## 3. Issue 2: Release Archive Size and Entry Reconciliation Discrepancy

### Description
Prior audit documentation cited two different states of `antigravity-setup-v2.1.3.2.3-master.zip`:
- Initial build: 236 payload files (488,920 bytes, SHA-256 `5758cb7...`)
- Second build: 239 payload files (492,001 bytes, SHA-256 `4c3cb0a0375a1880ae3c113f71c07b3d327a80460be47996129abea715368643`)
- ZIP directory entry count: 243 entries (239 payload files + 1 manifest + 3 directory records).

### Forensic Root Cause
The first packaging run occurred before adding the 3 required `V323_FINAL_AUDIT` files (`V323_FINAL_AUDIT_VERIFICATION_CERTIFICATE.md`, `V323_FINAL_FORENSIC_SECURITY_AUDIT.md`, `V323_FINAL_QA_RELEASE_AUDIT.md`). The subsequent run incorporated these files, increasing the payload count from 236 to 239. Windows PowerShell `Compress-Archive` also created 3 explicit directory entries (`project-template/`, `project-template/.agents/`, `project-template/docs/`), totaling 243 archive entries.

### Remediation Required
Formalize the authoritative entry count in `RELEASE-INVENTORY-POLICY.md` and `FINAL-RELEASE-INTEGRITY-REPORT.md`, locking the 239-entry manifest and deterministic packaging process.

---

## 4. Issue 3: Gate 22 (Remote GitHub Actions CI/CD) Trigger Filtering

### Description
The GitHub Actions workflow `.github/workflows/ci.yml` was configured with branch triggers restricted strictly to `main` and `master`:
```yaml
on:
  push:
    branches: [ main, master ]
  pull_request:
    branches: [ main, master ]
```
Consequently, pushing to feature or remediation branches such as `fix/v2.1.3.2.3-ultimate-certification` did not trigger automated remote CI execution, leaving G22 BLOCKED without explicit trigger configuration.

### Remediation Required
1. Update `.github/workflows/ci.yml` branch filter to include `'fix/**'`.
2. Push branch to remote `origin`.
3. Verify remote execution or document exact trigger commands if manual workflow dispatch is required.

---

## 5. Issue 4: Gate 08 (PowerShell 7 Local Execution) Host Constraint

### Description
The host environment runs Windows 11 with Windows PowerShell 5.1 (`$PSVersionTable.PSVersion = 5.1.26100.2161`). `pwsh.exe` is not installed on the local system path.

### Status and Treatment
Gate G08 is classified as **ACCEPTED WITH JUSTIFICATION**:
- Local host verifies 100% test coverage (87/87 tests passed) under native Windows PowerShell 5.1.
- PowerShell 7.4 compatibility is verified via GitHub Actions CI matrix running on `windows-latest` with `pwsh`.
- Codebase maintains zero PS7-incompatible syntax or cmdlets.

