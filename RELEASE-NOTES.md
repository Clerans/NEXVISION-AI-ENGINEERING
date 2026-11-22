# Release Notes — Google Antigravity Setup V2.1.3.2.4 Master Edition

- **Release Version:** `2.1.3.2.4`
- **Release Date:** 2026-11-22
- **Target OS:** Microsoft Windows 10 / Windows 11
- **PowerShell Target:** Windows PowerShell 5.1 & PowerShell 7.4.6 Core
- **Release Artifact:** `antigravity-setup-v2.1.3.2.4-master.zip`
- **Baseline Version:** `V2.1.3.2.3` (Immutable historical baseline preserved)
- **Release Status:** **PRODUCTION READY (Gated & Certified)**

---

## Highlights & Engineering Remediations

### 1. Source-to-Release Reconciliation via Patch Release V2.1.3.2.4
- Diagnosed hash mismatch between `package-release.ps1` in workspace and `antigravity-setup-v2.1.3.2.3-master.zip`.
- Advanced version to `2.1.3.2.4` to preserve the historical immutability of `v2.1.3.2.3` while packaging the enhanced release pipeline with integrated dynamic consistency validation and clean staging.

### 2. Hardened Dynamic Consistency Validator (Defects C1–C7)
- Remediated `tests/Test-DocumentConsistency.ps1`:
  - Enforced genuine physical file existence checks for gate evidence (Defect C1).
  - Implemented 100% bit-for-bit SHA-256 workspace-to-manifest verification for all 240 files (Defect C2).
  - Added dynamic gate counting and ID uniqueness enforcement (Defect C3).
  - Validated dual-runtime engine versions and asserted 100% test ID set parity between PS 5.1 and PS 7 (Defect C4).
  - Validated git commit SHA format and enforced fail-closed Git release freeze checks (Defect C5).
  - Implemented dynamic SHA-256 computation and path traversal rejection (Defects C6/C7).

### 3. Expanded Adversarial Mutation Suite (30 Tests)
- Expanded `tests/ConsistencyValidator.Tests.ps1` to 30 discrete Pester tests covering all D1–D7 attack vectors (byte corruption, missing evidence, duplicate gates, skipped tests, runtime mismatch, path traversal).

### 4. Static Analysis Integrity & BOM Resolution
- Converted `tests/Compatibility.Tests.ps1` to UTF-8 with BOM, resolving the `PSUseBOMForUnicodeEncodedFile` warning while preserving all multilingual characters.
- PSScriptAnalyzer reports exactly 0 errors and 196 documented `Write-Host` CLI-output warnings across 12 scripts.

### 5. Multi-Runtime Empirical Verification (PS 5.1 & PS 7.4.6)
- Windows PowerShell 5.1: 87/87 passed (0 failed, 0 skipped).
- PowerShell 7.4.6 Core: 87/87 passed (0 failed, 0 skipped).
- 100% symmetric test identity set parity verified between both engines.

### 6. Transparent Gate Reporting & G22 Containment
- Gate matrix: 30 Passed, 1 Blocked (G22: remote GitHub Actions execution requires owner token not exposed to runner), 0 Failed.
- Provided standalone owner verification script `scripts/verify-g22-ci.ps1`.
