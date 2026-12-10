# Release Notes — Google Antigravity Setup V2.1.3.2.6 Master Edition

- **Release Version:** `2.1.3.2.6`
- **Release Date:** 2026-11-29
- **Target OS:** Microsoft Windows 10 / Windows 11
- **PowerShell Target:** Windows PowerShell 5.1 & PowerShell 7.4.6 Core
- **Release Artifact:** `antigravity-setup-v2.1.3.2.6-master.zip`
- **Preserved Baselines:** `V2.1.3.2.3`, `V2.1.3.2.4`, `V2.1.3.2.5` (Immutable historical baselines preserved)
- **Release Status:** **PROVISIONALLY CERTIFIED — NOT PRODUCTION AUTHORISED (G22 GitHub Actions Live CI BLOCKED)**

---

## Highlights & Engineering Remediations (V2.1.3.2.6)

### 0. Independent Audit Findings Correction (`V2.1.3.2.6`)
- **ZIP Path Portability (Finding 3):** Replaced `Compress-Archive` with `[System.IO.Compression.ZipFile]::Open` in `package-release.ps1` using strict forward-slash (`/`) entry names for full POSIX & Windows compatibility.
- **Playwright MCP Proxy & Verifier Hardening (Finding 4):** Updated `scripts/playwright-mcp-safe-proxy.js` to drain `child.stdout` completely before exiting, and hardened `verify-setup.ps1` (`Test-PlaywrightProxyConfig`) to fail closed (even with `-SkipMcpLiveProbe`) on direct `@playwright/mcp` invocations, missing config, disallowed flags, or proxy script SHA-256 mismatches.
- **Certification & G22 Evidence Reconciliation (Findings 1, 2, 5):** Reconciled all `FINAL-*` certification/acceptance/provenance JSON & Markdown reports and `logs/final-g22-github-actions-evidence.json` for `V2.1.3.2.6` while preserving historical `V2.1.3.2.3`/`V2.1.3.2.4`/`V2.1.3.2.5` records and keeping `G22` `BLOCKED`.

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
