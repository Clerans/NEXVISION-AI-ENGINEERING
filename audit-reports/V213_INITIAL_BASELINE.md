# Antigravity Setup V2.1.3 — Initial Baseline Audit Report
**Starting Version:** 2.1.2  
**Target Release:** 2.1.3  
**Evaluation Date:** November 21, 2026  
**Auditor:** Principal Software Engineer, DevSecOps Architect & Independent Release Auditor  
**Git Branch:** `fix/v2.1.3-final-remediation`  
**Classification:** Pre-Remediation Baseline Assessment  

---

## 1. Executive Summary

This report establishes the baseline status of the **Google Antigravity Setup** repository prior to executing the V2.1.3 final engineering remediation and hardening cycle. The inspection was performed on `Windows NT 10.0.26200.0` running Windows PowerShell `5.1.26100.9711`.

The repository features robust security architectures established in earlier versions (including the reparse point boundary guard `Test-ReparsePointSafe`, strict zero-dynamic execution ban on `Invoke-Expression`, and 63 standardized project templates). However, this baseline audit confirmed seven specific defects and hardening opportunities that must be resolved to achieve full production certification for V2.1.3.

---

## 2. Environment & Repository Inventory

### A. Host Environment:
* **Operating System:** Microsoft Windows NT 10.0.26200.0 (Windows 11 Enterprise / Pro 64-bit)
* **Default Shell:** Windows PowerShell 5.1.26100.9711 (`powershell.exe`)
* **PowerShell 7 Availability:** `pwsh.exe` is **NOT installed** on the host environment PATH. Live host execution of PS7 is BLOCKED / NOT TESTED; cross-platform AST syntax compatibility is verified. Dedicated CI matrix testing under `pwsh` on GitHub Actions runner is required.
* **Tool Runtimes:**
  * Node.js: `v24.18.0` / npm: `11.16.0` / npx: `11.16.0`
  * Python: `3.13.0rc2` (`py.exe`)
  * Git: `2.45.2.windows.1`

### B. Directory Structure & File Counts:
* **Active Staged Files in Scope:** 126 files (excluding `.git`, `.backups`, and transient `logs`)
* **Historical Backups Preserved:** 4 timestamped archives:
  1. `.backups/v2.0-baseline-20261119-184725`
  2. `.backups/v2.1-baseline-20261119-203056`
  3. `.backups/v2.1.1-baseline-20261119-220800`
  4. `.backups/v2.1.2-baseline-20261121-175500` (126 files preserved)
* **Project Templates:** 63 standardized template files (12 modern Agent Skills with validated `SKILL.md` frontmatter, 3 agent rules, 7 slash workflows, 15 markdown document templates, 4 engineering standards, 15 reference guides, 6 SEO rules).

---

## 3. PowerShell Scripts & Architecture

| Script | Primary Responsibility | Baseline Status |
|:---|:---|:---:|
| `1-install-global.ps1` | Machine-level provisioning of skills, tools, and MCP servers. | Functional; uses pinned dependencies. |
| `2-apply-to-project.ps1` | Deploys 63 template assets to target projects; creates cryptographic `.agents/manifest.json`. | Hardened with reparse-point boundary protection. |
| `3-uninstall.ps1` | Safely removes toolkit files while protecting user modifications. | Hardened with reparse-point boundary protection. |
| `verify-setup.ps1` | 24-point diagnostic health check & MCP protocol verification engine. | Functional JSON-RPC 2024-11-05; needs stderr draining and safe tool execution. |
| `package-release.ps1` | 10-stage deterministic release packaging pipeline. | Functional; `-SkipPreTests` needs bypass protection. |
| `tests/Run-Tests.ps1` | Master automated regression test runner (`-ReleaseMode` / `-DiagnosticMode`). | Mismatched hash in manifest; emits discrete test evidence. |
| `tests/Test-ReleaseIntegrity.ps1` | Cryptographic SHA-256 release manifest validator (`-StrictInventory`). | Functional; UTF-8 no-BOM compliant. |

---

## 4. Confirmed Baseline Findings & Remediation Plan

| Issue ID | Severity | Area | Technical Description | Root Cause |
|:---|:---:|:---|:---|:---|
| **ISSUE-A** | **CRITICAL (P0)** | Manifest Integrity | `SHA256SUMS.txt` hash mismatch on `tests/Run-Tests.ps1` (`30aa5dde...` vs manifest `53a55c70...`). | File updated after manifest generation. Must regenerate deterministically after all source edits. |
| **ISSUE-B** | **HIGH (P1)** | CI/CD Matrix | `.github/workflows/ci.yml` runs only Windows PowerShell (`powershell`); lacks dedicated PowerShell 7 (`pwsh`) test job. | CI matrix not configured to test both PowerShell runtimes. |
| **ISSUE-C** | **HIGH (P1)** | MCP Verification | `verify-setup.ps1` protocol probe lacks stderr draining (deadlock risk), tool schema validation, safe local invocation, and graceful shutdown. | Initial JSON-RPC probe focused only on tool listing without functional invocation. |
| **ISSUE-D** | **HIGH (P1)** | Filesystem Security | Reparse point edge cases require deeper NTFS live tests (junctions, relative symlinks, loop detection, fail-closed target resolution). | Existing tests cover basic boundary checks; deeper real NTFS tests required. |
| **ISSUE-E** | **CRITICAL (P0)** | Release Pipeline | `package-release.ps1` contains `-SkipPreTests` which could allow unverified releases. | Pipeline needs explicit policy: bypass mode cannot produce an approved release. |
| **ISSUE-F** | **HIGH (P1)** | Release Artifact | V2.1.2 release archive was not retained in git; requires fresh V2.1.3 package generation and extraction audit. | Transient file excluded from repository tracking. |
| **ISSUE-G** | **MEDIUM** | Evidence Sync | Historical evidence in `logs/` must be completely refreshed from the final V2.1.3 execution. | Stale execution logs must be replaced with fresh run evidence. |

---

## 5. Baseline SHA-256 Manifest Verification Result

Execution of `tests/Test-ReleaseIntegrity.ps1` against `SHA256SUMS.txt`:
* **Total Entries:** 126
* **Matched:** 125
* **Mismatched:** 1 (`tests/Run-Tests.ps1`)
* **Missing:** 0
* **Duplicates:** 0
* **Traversals:** 0
* **Status:** **FAILED (Exit Code 1)**

---

## 6. Action Plan for V2.1.3 Remediation

1. **Phase 1 (P0):** Fix SHA-256 integrity and author `audit-reports/V213_CHANGELOG.md`.
2. **Phase 2 (P0):** Harden `package-release.ps1` release pipeline bypass protection (mandatory tests required for release approval; bypass generates only DIAGNOSTIC/UNAPPROVED archives).
3. **Phase 3 (P1):** Create explicit PowerShell 5.1 and PowerShell 7 (`pwsh`) test jobs in `.github/workflows/ci.yml`.
4. **Phase 4 (P1):** Overhaul MCP verification engine in `verify-setup.ps1` with asynchronous stderr draining, structured schema validation, safe representative tool invocation, and graceful shutdown.
5. **Phase 5 (P1):** Add real NTFS junction and reparse-point regression tests in `tests/Security.Tests.ps1`.
6. **Phase 6 (P1):** Expand test harness in `tests/Run-Tests.ps1` and `tests/Unit.Tests.ps1` to cover all new edge cases with unique IDs.
7. **Phase 7-10:** Reconcile dependencies (`PINNED_DEPENDENCIES.json` -> `2.1.3`), update documentation (`README.md`, `CHANGELOG.md`, `START-HERE.md`), and author all required V213 audit reports.
8. **Phase 11-12:** Execute full regression testing, package `antigravity-setup-v2.1.3-master.zip`, perform independent extracted package verification, and certify release.

