# 04: Live Automated Test Results

**Test Suite:** Antigravity Master Regression Suite (`tests/Run-Tests.ps1`)  
**Execution Timestamp:** 2026-11-15 21:29:46+05:30  
**Host Platform:** Windows 11 Enterprise (PowerShell 5.1.26100.9711)  
**Evidence Artifact:** `logs/test-run-evidence.json`  
**Overall Result:** **100% PASS (24 Pester Tests Passed + 17 Native Assertions Passed, 0 Failures)**

---

## 1. Test Summary

| Metric | Measured Value |
|---|---|
| Total Executed Suites | 4 |
| Pester Unit & Integration Tests | 24 Passed, 0 Failed |
| Native AST & Security Checks | 8 Passed, 0 Failed |
| Native Lifecycle & Idempotency Tests | 6 Passed, 0 Failed |
| Space & Unicode Path Safety Tests | 2 Passed, 0 Failed |
| Master Regression Pass Rate | **100.0%** |
| Total Execution Duration | 25.11 seconds |
| Exit Code | **0** |

---

## 2. Granular Test Execution Matrix

| # | Suite | Test Name | Result | Evidence / Details |
|---|---|---|---|---|
| 1 | Pester / Unit | `1-install-global.ps1` AST Parse | **PASS** | 0 token/syntax errors |
| 2 | Pester / Unit | `1-install-global.ps1` Zero `Invoke-Expression` | **PASS** | No dynamic string evaluation |
| 3 | Pester / Unit | `2-apply-to-project.ps1` AST Parse | **PASS** | 0 token/syntax errors |
| 4 | Pester / Unit | `2-apply-to-project.ps1` Zero `Invoke-Expression` | **PASS** | No dynamic string evaluation |
| 5 | Pester / Unit | `3-uninstall.ps1` AST Parse | **PASS** | 0 token/syntax errors |
| 6 | Pester / Unit | `3-uninstall.ps1` Zero `Invoke-Expression` | **PASS** | No dynamic string evaluation |
| 7 | Pester / Unit | `verify-setup.ps1` AST Parse | **PASS** | 0 token/syntax errors |
| 8 | Pester / Unit | `verify-setup.ps1` Zero `Invoke-Expression` | **PASS** | No dynamic string evaluation |
| 9 | Pester / Unit | Template Files Count Constraint | **PASS** | Exactly 31 files in template |
| 10 | Pester / Unit | Rules & Workflows Character Limits | **PASS** | All files < 12,000 characters |
| 11 | Pester / Unit | Atomic Replace with Backup | **PASS** | Target updated, backup created, temp unlinked |
| 12 | Pester / Unit | Path Security: Reject Drive Root | **PASS** | `C:\` rejected with security violation |
| 13 | Pester / Unit | Path Security: Reject Windows Folder | **PASS** | `C:\Windows` rejected with security violation |
| 14 | Pester / Integration | Fresh Project Application | **PASS** | 31 template files + manifest.json created |
| 15 | Pester / Integration | Idempotency Verification | **PASS** | Re-apply skips 31 files without duplicate copy |
| 16 | Pester / Integration | Status Integrity Verification | **PASS** | 31 verified, 0 modified, 0 missing |
| 17 | Pester / Integration | Tamper Detection | **PASS** | Detected modified rule via SHA-256 mismatch |
| 18 | Pester / Integration | Force Mode Auto-Backup | **PASS** | Created backup in `.agents/.backups/` before overwrite |
| 19 | Pester / Integration | Safe Uninstall | **PASS** | Removed all 31 files + manifest.json |
| 20 | Pester / Integration | Space & Unicode Apply | **PASS** | Applied to `agy-space-unicode 🚀 <GUID>` |
| 21 | Pester / Integration | Space & Unicode Status | **PASS** | Verified 31 files on Unicode path |
| 22 | Pester / Integration | Space & Unicode Uninstall | **PASS** | Cleaned directory on Unicode path |
| 23 | Pester / Integration | Installer Status Mode | **PASS** | `1-install-global.ps1 -Status` exit code 0 |
| 24 | Pester / Integration | Installer Dry-Run Mode | **PASS** | `1-install-global.ps1 -DryRun` simulated successfully |

---

## 3. Diagnostic Harness (`verify-setup.ps1`) Results

Ran `powershell -ExecutionPolicy Bypass -File .\verify-setup.ps1`:
* **Windows OS:** Microsoft Windows NT 10.0.26200.0 (PASS)
* **PowerShell:** Version 5.1.26100.9711 (PASS)
* **Node.js:** v24.18.0 (PASS)
* **npm:** 11.16.0 (PASS)
* **npx:** 11.16.0 (PASS)
* **Python Launcher:** Python 3.13.0rc2 (PASS)
* **Git:** git version 2.45.2.windows.1 (PASS)
* **MCP Registrations:** `playwright`, `context7`, `ScraplingServer` (PASS)
* **Live Scrapling MCP Protocol Handshake:** JSON-RPC Capabilities/Tools Enumerated (PASS)
* **Global Skills:** 28 skills verified in all 3 discovery roots (PASS)
* **Summary:** 19 Checks Passed, 0 Warnings, 0 Failures.

