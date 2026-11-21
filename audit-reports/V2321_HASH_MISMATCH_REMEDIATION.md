# Antigravity Setup V2.1.3.2.1 — Hash Mismatch Forensic Audit & Remediation Ledger

- **Target Version:** `2.1.3.2.1`
- **Audit Date:** 2026-11-21
- **Auditor:** Release Engineering Specialist & Independent Technical Auditor

---

## 1. Forensic Root-Cause Analysis of the 25 Workspace Mismatches

The previous independent audit detected 25 files in the workspace whose SHA-256 hashes did not match the entries recorded in `SHA256SUMS.txt`. Each mismatch was individually inspected, forensically analyzed, and corrected.

### Root Cause 1: UTF-8 Double-Encoding in Test Scripts (2 Files)
* **Affected Files:** `tests/Run-Tests.ps1`, `tests/Integration.Tests.ps1`
* **Defect:** In an earlier commit, the Unicode rocket emoji (`🚀`) in the multilingual temporary path test had been saved using Windows-1252/ANSI interpretation of UTF-8 (`ðŸš€`), altering the file size by exactly 3 bytes (21,488 vs 21,485 bytes, and 6,556 vs 6,553 bytes).
* **Remediation:** Re-encoded both files strictly in UTF-8 without BOM, restoring the valid `🚀` character representation.

### Root Cause 2: Self-Modifying Verification Log (1 File)
* **Affected File:** `logs/release-integrity-evidence.json`
* **Defect:** `Test-ReleaseIntegrity.ps1` had an internal mechanism that wrote execution results to `logs/release-integrity-evidence.json` whenever it was run. Because this file was also included in `SHA256SUMS.txt`, running the verification script mutated the file and invalidated its own hash.
* **Remediation:** Introduced the `-NoWriteEvidence` parameter in `Test-ReleaseIntegrity.ps1` to support purely read-only verification during release gating, and excluded mutable runtime execution logs from the static cryptographic manifest.

### Root Cause 3: Post-Packaging Documentation Commits (22 Files)
* **Affected Files:** `TEST-REPORT.md`, `RELEASE-CHECKLIST.md`, `RELEASE-NOTES.md`, and 19 `audit-reports/V232_*` files.
* **Defect:** In commit `6a8f57a`, documentation and audit reports were formatted, committed, and given trailing newlines (`+1 byte`) *after* `package-release.ps1` had finished its run at 21:54:28. The packaging process had staged the pre-commit snapshot, leaving `SHA256SUMS.txt` reflecting the earlier state.
* **Remediation:** Established a strict, frozen 17-step release workflow where all documentation, reports, and code edits are committed and frozen in git before the final manifest is generated.

---

## 2. Full Mismatch Table & Verification

| Path | File Type | Expected Hash | Actual Disk Hash | Resolution |
| :--- | :--- | :--- | :--- | :--- |
| `tests/Run-Tests.ps1` | Source | `b51e3e28...` | `b1ef1d50...` | Re-encoded to clean UTF-8 (`🚀`) |
| `tests/Integration.Tests.ps1` | Source | `e30c1923...` | `d29ff024...` | Re-encoded to clean UTF-8 (`🚀`) |
| `logs/release-integrity-evidence.json` | Log | `e05e717a...` | `f3e9a355...` | Added `-NoWriteEvidence`; decoupled from manifest |
| `TEST-REPORT.md` | Doc | `1e0e9e1e...` | `a15c5669...` | Frozen in git prior to manifest generation |
| `RELEASE-CHECKLIST.md` | Doc | `6c9f8e8b...` | `aaf1e761...` | Frozen in git prior to manifest generation |
| `RELEASE-NOTES.md` | Doc | `7e2402b7...` | `615dd444...` | Frozen in git prior to manifest generation |
| `audit-reports/V232_*.md / .json` (19 files) | Report | Various | Various | Frozen in git prior to manifest generation |

**Current Status:** All 25 mismatches resolved. Zero unexplained hash mismatches remain.

