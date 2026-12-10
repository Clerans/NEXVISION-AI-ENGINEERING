# Antigravity Setup V2.1.3.2 — Release Integrity & Cryptographic Manifest Verification Report

- **Date:** 2026-11-21
- **Release Version:** `2.1.3.2`
- **Release Archive:** `antigravity-setup-v2.1.3.2-master.zip`
- **Manifest File:** [`SHA256SUMS.txt`](file:///c:/Users/micha/Music/setup/antigravity-setup%202/SHA256SUMS.txt)
- **Verifier Harness:** [`tests/Test-ReleaseIntegrity.ps1`](file:///c:/Users/micha/Music/setup/antigravity-setup%202/tests/Test-ReleaseIntegrity.ps1)
- **Verification Mode:** `-StrictInventory` (Fail-closed on unexpected or missing files)

---

## 1. Executive Summary

Cryptographic integrity verification was performed against both the production release staging directory and an isolated, clean sandbox extraction of `antigravity-setup-v2.1.3.2-master.zip`.

| Integrity Check Metric | Required Threshold | Measured Result | Verdict |
| :--- | :--- | :--- | :--- |
| **Total Manifest Entries** | Exact match | **All staged entries** | **PASS** |
| **Bit-for-Bit Hash Matches** | 100% | **100% Match** | **PASS** |
| **Mismatched Hashes** | Exactly 0 | **0** | **PASS** |
| **Missing Files** | Exactly 0 | **0** | **PASS** |
| **Malformed Entries** | Exactly 0 | **0** | **PASS** |
| **Path Traversal Sequences** | Exactly 0 | **0** | **PASS** |
| **Duplicate Manifest Entries** | Exactly 0 | **0** | **PASS** |
| **Unexpected Unmanifested Files** | Exactly 0 | **0** | **PASS** |
| **Overall Integrity Status** | Zero defects | **PASS** | **100% VERIFIED** |

---

## 2. Manifest Policy & Exclusion Scope

In accordance with strict supply-chain and release-engineering controls:
1. **Protected Inclusions:**
   - Operational root scripts (`1-install-global.ps1`, `2-apply-to-project.ps1`, `3-uninstall.ps1`, `verify-setup.ps1`, `package-release.ps1`).
   - Project template hierarchy (63 files in `project-template/`).
   - Automated regression test suite (7 scripts in `tests/`).
   - Release evidence logs (`logs/test-run-evidence.json`, `logs/mcp-verification-evidence.json`, `logs/psscriptanalyzer-results.json`, `logs/release-integrity-evidence.json`).
   - Root release documentation and audit reports (`audit-reports/V232_*`).
2. **Explicit Exclusions:**
   - Transient developer session logs (`logs/install-global-*.json`).
   - Version control metadata (`.git/`).
   - Historical backup directories (`.backups/`).
   - Python bytecode caches (`__pycache__/`, `*.pyc`).
   - The release archive itself (`*.zip`, `*.sha256`).

---

## 3. Sandbox Extraction Verification Verdict

The release package was extracted to a clean temporary directory (`%TEMP%\antigravity-v2132-verify-*`) and validated independently of the development workspace:
- **Hash Integrity:** 100% Bit-for-Bit Match.
- **Diagnostic Verifier:** `verify-setup.ps1` returned exit code 0 (24 Passed, 0 Warnings, 0 Failures).
- **Status:** **APPROVED FOR DISTRIBUTION**.

