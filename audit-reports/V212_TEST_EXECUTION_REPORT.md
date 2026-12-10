# Antigravity Setup V2.1.2 — Master Test Execution & Evidence Report
**Target Release:** 2.1.2  
**Evaluation Date:** November 19, 2026  
**Auditor:** Principal Software Engineer, QA Automation Lead & DevSecOps Architect  
**Classification:** Automated Test Execution & Gating Evidence  
**Test Runner:** `tests/Run-Tests.ps1 -ReleaseMode`  
**Host Environment:** Windows NT 10.0.26200.0 | Windows PowerShell 5.1.26100.9711 | Pester 3.4.0  
**Status:** PASS — 100% Gated Pass Rate  

---

## 1. Executive Summary & Test Reconciliation

In previous versions, documentation inconsistencies existed between reported test counts (e.g. historical claim of 69 tests vs 76 executed assertions). In **V2.1.2**, the test harness was expanded and reconciled with machine-readable evidence:
* **Unique Test IDs:** Every single assertion emits a stable unique identifier (`TEST-001` through `TEST-081`) recorded in `logs/test-run-evidence.json`.
* **Zero Skips / Zero Failures:** Strict release mode enforces zero skipped tests and zero failed tests; any failure propagates a non-zero exit code.
* **Expanded Verification:** Added 5 new tests in V2.1.2 covering UTF-8 with BOM vs without BOM manifest verification, spaces in paths and nested directories, strict inventory unexpected-file detection, and fail-closed reparse point device path defenses.
* **Total Executed Tests:** **81 Discrete Tests (61 Pester + 20 Native)** with a **100.0% Pass Rate**.

---

## 2. Test Execution Summary

```text
================================================================================
 TEST RUNNER EXECUTION SUMMARY (V2.1.2 Master Edition):
   Pester Tests: Discovered: 61, Passed: 61, Failed: 0, Skipped: 0
   Native Tests: Discovered: 20, Passed: 20, Failed: 0
   Grand Total:  Discovered: 81, Executed: 81, Passed: 81, Failed: 0, Skipped: 0
   Pass Rate:    100.0%
================================================================================
```

| Test Suite / Category | Suite Source | Discovered | Executed | Passed | Failed | Skipped | Pass Rate | Status |
|:---|:---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| **Unit Tests** | `tests/Unit.Tests.ps1` | 27 | 27 | 27 | 0 | 0 | 100% | **PASS** |
| **Security & Hardening** | `tests/Security.Tests.ps1` | 13 | 13 | 13 | 0 | 0 | 100% | **PASS** |
| **Compatibility Tests** | `tests/Compatibility.Tests.ps1` | 7 | 7 | 7 | 0 | 0 | 100% | **PASS** |
| **Integration Lifecycle** | `tests/Integration.Tests.ps1` | 14 | 14 | 14 | 0 | 0 | 100% | **PASS** |
| **Native AST & Security** | `tests/Run-Tests.ps1` (Stage 2) | 8 | 8 | 8 | 0 | 0 | 100% | **PASS** |
| **Native Lifecycle & Reparse** | `tests/Run-Tests.ps1` (Stages 3-5) | 12 | 12 | 12 | 0 | 0 | 100% | **PASS** |
| **TOTAL REGRESSION TESTS** | **Master Runner** | **81** | **81** | **81** | **0** | **0** | **100.0%** | **PASS** |

---

## 3. Comprehensive Test Breakdown by Suite

### A. Unit Tests (`tests/Unit.Tests.ps1` — 27 Tests)
* **Context 1: Static Analysis & PowerShell AST Syntax Parsing**
  * `TEST-001` [PASS] Should parse `1-install-global.ps1` without syntax or token errors
  * `TEST-002` [PASS] Should NOT contain dangerous `Invoke-Expression` in `1-install-global.ps1`
  * `TEST-003` [PASS] Should parse `2-apply-to-project.ps1` without syntax or token errors
  * `TEST-004` [PASS] Should NOT contain dangerous `Invoke-Expression` in `2-apply-to-project.ps1`
  * `TEST-005` [PASS] Should parse `3-uninstall.ps1` without syntax or token errors
  * `TEST-006` [PASS] Should NOT contain dangerous `Invoke-Expression` in `3-uninstall.ps1`
  * `TEST-007` [PASS] Should parse `verify-setup.ps1` without syntax or token errors
  * `TEST-008` [PASS] Should NOT contain dangerous `Invoke-Expression` in `verify-setup.ps1`
* **Context 2: Project Template Structure & Constraints**
  * `TEST-009` [PASS] Should contain exactly 63 template files in V2.1.2 Master Edition
  * `TEST-010` [PASS] All workflow, rule, and skill files must be under 12,000 characters limit
  * `TEST-011` [PASS] Should contain valid `PINNED_DEPENDENCIES.json` catalog (version `2.1.2`)
  * `TEST-012` [PASS] Should contain all 15 standardized documentation templates
  * `TEST-013` [PASS] Should contain all 12 modern Agent Skills
* **Context 3: MCP Configuration Atomic Replacement Logic**
  * `TEST-014` [PASS] Should atomically replace target file and create backup without data loss
* **Context 4: Security & Path Boundary Validation**
  * `TEST-015` [PASS] Should reject drive root as a target path in `2-apply-to-project.ps1`
  * `TEST-016` [PASS] Should reject Windows system directory as a target path in `2-apply-to-project.ps1`
* **Context 5: Release Manifest SHA-256 Integrity Verification**
  * `TEST-017` [PASS] All valid files pass verification
  * `TEST-018` [PASS] Modified file fails verification
  * `TEST-019` [PASS] Missing file fails verification
  * `TEST-020` [PASS] Malformed hash fails verification
  * `TEST-021` [PASS] Duplicate manifest entry fails verification
  * `TEST-022` [PASS] Path traversal entry fails verification
  * `TEST-023` [PASS] Empty manifest fails verification
  * `TEST-024` [PASS] Manifest encoded in UTF-8 WITH BOM passes verification *(New in V2.1.2)*
  * `TEST-025` [PASS] Manifest encoded in UTF-8 WITHOUT BOM passes verification *(New in V2.1.2)*
  * `TEST-026` [PASS] Manifest with spaces and nested directories passes verification *(New in V2.1.2)*
  * `TEST-027` [PASS] Strict inventory detects unexpected unmanifested files *(New in V2.1.2)*

### B. Security & Hardening Tests (`tests/Security.Tests.ps1` — 13 Tests)
* `TEST-028` [PASS] `1-install-global.ps1` must not contain `Invoke-Expression` or `iex` alias
* `TEST-029` [PASS] `2-apply-to-project.ps1` must not contain `Invoke-Expression` or `iex` alias
* `TEST-030` [PASS] `3-uninstall.ps1` must not contain `Invoke-Expression` or `iex` alias
* `TEST-031` [PASS] `verify-setup.ps1` must not contain `Invoke-Expression` or `iex` alias
* `TEST-032` [PASS] `2-apply-to-project.ps1` should detect and block writing through an escaping junction
* `TEST-033` [PASS] `3-uninstall.ps1` should refuse to delete through an escaping junction
* `TEST-034` [PASS] `Test-ReparsePointSafe` should strictly reject sibling directory prefix collisions (`ProjectBackup` vs `Project`)
* `TEST-035` [PASS] `Test-ReparsePointSafe` should fail closed on device paths and unresolvable targets *(New in V2.1.2)*
* `TEST-036` [PASS] Should reject System32 as target directory
* `TEST-037` [PASS] Should reject Program Files as target directory
* `TEST-038` [PASS] Should reject System Drive root (`C:\`) as target directory
* `TEST-039` [PASS] No hardcoded API keys or bearer tokens should exist in source scripts or templates
* `TEST-040` [PASS] `Invoke-SafeProcess` should format arguments safely without shell expansion

### C. Compatibility Tests (`tests/Compatibility.Tests.ps1` — 7 Tests)
* `TEST-041` [PASS] Should run on Windows operating system
* `TEST-042` [PASS] Current PowerShell version must be >= 5.1
* `TEST-043` [PASS] Scripts must parse cleanly under strict mode 2.0
* `TEST-044` [PASS] Should apply project template to complex multilingual path
* `TEST-045` [PASS] Status check should succeed on complex multilingual path
* `TEST-046` [PASS] Uninstaller should cleanly remove files from complex multilingual path
* `TEST-047` [PASS] Target filesystem must support `System.IO.File.Replace`

### D. Integration Lifecycle Tests (`tests/Integration.Tests.ps1` — 14 Tests)
* `TEST-048` [PASS] Should apply all 63 template files and generate `manifest.json`
* `TEST-049` [PASS] Should be idempotent: applying again skips all 63 files without error
* `TEST-050` [PASS] Status check should verify 63 files as matching and uncorrupted
* `TEST-051` [PASS] Verify mode should return exit code 0 when all 63 files are intact
* `TEST-052` [PASS] Should detect when a file is modified by a user
* `TEST-053` [PASS] Verify mode should fail with exit code 1 when a file is modified
* `TEST-054` [PASS] Force mode should backup modified file before overwriting
* `TEST-055` [PASS] Restore mode should restore backed up files safely
* `TEST-056` [PASS] Uninstall should safely remove all toolkit files and clean directories
* `TEST-057` [PASS] Should successfully apply template to path containing spaces and Unicode
* `TEST-058` [PASS] Should verify status on path containing spaces and Unicode
* `TEST-059` [PASS] Should safely uninstall from path containing spaces and Unicode
* `TEST-060` [PASS] `1-install-global.ps1 -Status` should exit with code 0
* `TEST-061` [PASS] `1-install-global.ps1 -DryRun` should simulate without error

### E. Native AST & Security Checks (`Run-Tests.ps1` Stage 2 — 8 Tests)
* `TEST-062` [PASS] `1-install-global.ps1` syntax verification
* `TEST-063` [PASS] `1-install-global.ps1` zero `Invoke-Expression` compliance
* `TEST-064` [PASS] `2-apply-to-project.ps1` syntax verification
* `TEST-065` [PASS] `2-apply-to-project.ps1` zero `Invoke-Expression` compliance
* `TEST-066` [PASS] `3-uninstall.ps1` syntax verification
* `TEST-067` [PASS] `3-uninstall.ps1` zero `Invoke-Expression` compliance
* `TEST-068` [PASS] `verify-setup.ps1` syntax verification
* `TEST-069` [PASS] `verify-setup.ps1` zero `Invoke-Expression` compliance

### F. Native File Lifecycle, Idempotency & Security Tests (`Run-Tests.ps1` Stages 3-5 — 12 Tests)
* `TEST-070` [PASS] Fresh project application (63 template files + manifest installed)
* `TEST-071` [PASS] Idempotent re-application skips all files (Zero duplicate writes)
* `TEST-072` [PASS] Status integrity hash validation (SHA-256 match confirmed)
* `TEST-073` [PASS] Verify mode returns code 0 on pristine installation (100% integrity confirmed)
* `TEST-074` [PASS] Tamper detection identifies modified file (Hash mismatch caught)
* `TEST-075` [PASS] Verify mode returns code 1 on tampered file (Strict quality gate verified)
* `TEST-076` [PASS] Restore mode safely recovers backed up file (Restore verified)
* `TEST-077` [PASS] Default uninstall preserves user-modified file (Data loss prevented)
* `TEST-078` [PASS] Force uninstall creates backup and cleans up (Backup verified)
* `TEST-079` [PASS] Project applier blocks write through escaping junction
* `TEST-080` [PASS] Install into path containing spaces and Unicode
* `TEST-081` [PASS] Uninstall from path containing spaces and Unicode

---

## 4. Diagnostic Health Harness (`verify-setup.ps1`)

In addition to the 81 automated tests, `verify-setup.ps1` executes 24 diagnostic system checks:
1. Windows Operating System: **PASS** (`Microsoft Windows NT 10.0.26200.0`)
2. PowerShell Version >= 5.1: **PASS** (`5.1.26100.9711`)
3. Tool: `node`: **PASS** (`v24.18.0`)
4. Tool: `npm`: **PASS** (`11.16.0`)
5. Tool: `npx`: **PASS** (`11.16.0`)
6. Tool: Python Launcher: **PASS** (`py.exe`)
7. Tool: Git: **PASS** (`git version 2.45.2.windows.1`)
8. MCP Config Exists: **PASS** (`~/.gemini/config/mcp_config.json`)
9. MCP Config Valid JSON: **PASS**
10. Server Registered: `playwright`: **PASS**
11. Server Registered: `context7`: **PASS**
12. Server Registered: `ScraplingServer`: **PASS**
13. Playwright MCP JSON-RPC Handshake: **PASS** (`Protocol: 2024-11-05, Tools: 25`)
14. Context7 MCP JSON-RPC Handshake: **PASS** (`Protocol: 2024-11-05, Tools: 2`)
15. Scrapling Executable Exists: **PASS** (`~\scrapling-mcp\.venv\Scripts\scrapling-mcp.exe`)
16. Scrapling MCP JSON-RPC Handshake: **PASS** (`Protocol: 2024-11-05, Tools: 17`)
17. Global Skill Root (`~/.gemini/config/skills`): **PASS** (28 skills found)
18. Global Skill Root (`~/.gemini/antigravity/skills`): **PASS** (28 skills found)
19. Global Skill Root (`~/.agents/skills`): **PASS** (28 skills found)
20. Project Template Files Count: **PASS** (63 files)
21. All Agent Rules, Workflows & Skills Under 12,000 Chars: **PASS**
22. Pinned Dependencies Catalog Exists: **PASS** (`PINNED_DEPENDENCIES.json`)
23. Reparse-Point Guard in Project Applier: **PASS** (`Test-ReparsePointSafe` active)
24. Reparse-Point Guard in Uninstaller: **PASS** (`Test-ReparsePointSafe` active)

**Summary: 24 Passed, 0 Warnings, 0 Failures.**

