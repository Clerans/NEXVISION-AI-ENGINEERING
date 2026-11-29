# Automated Test Report — Antigravity Setup V2.1.3.2.5 Master Edition

- **Test Runner:** [`tests/Run-Tests.ps1`](file:///c:/Users/micha/Music/setup/antigravity-setup%202/tests/Run-Tests.ps1)
- **Execution Mode:** `RELEASE_GATING_MODE` (Fail-Closed Enforcement)
- **Test Date:** 2026-11-22
- **Target OS:** Windows 11 Enterprise (Build 10.0.26200.0)
- **PowerShell Versions:** Windows PowerShell 5.1.26100.9711 & PowerShell 7.4.6 Core
- **Pester Version:** 3.4.0 (PS 5.1) / Pester 5.7.1 (PS 7)
- **Evidence Logs:**
  - PS 5.1: [`logs/test-run-evidence.json`](file:///c:/Users/micha/Music/setup/antigravity-setup%202/logs/test-run-evidence.json)
  - PS 7.4.6: [`logs/pwsh7-test-evidence.json`](file:///c:/Users/micha/Music/setup/antigravity-setup%202/logs/pwsh7-test-evidence.json)

---

## 1. Test Execution Metrics (Dual Runtime Parity)

| Metric | Required Standard | PS 5.1 Result | PS 7.4.6 Result | Verdict |
| :--- | :--- | :--- | :--- | :--- |
| **Total Tests Discovered** | >= 85 | **87** | **87** | **PASS** |
| **Total Tests Executed** | 100% of Discovered | **87** | **87** | **PASS** |
| **Total Tests Passed** | 100% of Executed | **87** | **87** | **PASS** |
| **Total Tests Failed** | Exactly 0 | **0** | **0** | **PASS** |
| **Total Tests Skipped** | Exactly 0 | **0** | **0** | **PASS** |
| **Grand Total Pass Rate** | 100.0% | **100.0%** | **100.0%** | **PASS** |
| **Pester Suite Pass Count** | >= 65 | **67 / 67** | **67 / 67** | **PASS** |
| **Native Suite Pass Count** | >= 20 | **20 / 20** | **20 / 20** | **PASS** |
| **Test Identity Set Parity** | 100% Match | **87 / 87** | **87 / 87** | **PASS** |

> [!IMPORTANT]
> **Strict Reconciled Formula Satisfied on Both Runtimes:**
> `Discovered (87) = Passed (87) + Failed (0) + Skipped (0)`

---

## 2. Test Suite Breakdown

### 2.1 Pester Test Suites (67 Tests)
1. **Unit Tests (`tests/Unit.Tests.ps1`): 25 Tests Passed**
   - Static Analysis & PowerShell AST parsing of all repository scripts (zero parser errors, zero dynamic `Invoke-Expression` calls).
   - Template character limits (< 12,000 characters) across all 63 files.
   - MCP atomic replacement with `.bak` rollback preservation.
   - Filesystem boundary validation rejecting system root `C:\` and `C:\Windows`.
   - Strict SHA-256 release integrity verification (detecting tampered, missing, malformed, duplicate, traversal, and unexpected unmanifested log files).
   - Packaging pipeline fail-closed `-SkipPreTests` validation.
   - PSScriptAnalyzer integration verification (exit code 0, 0 mandatory errors).

2. **Security & Hardening Tests (`tests/Security.Tests.ps1`): 16 Tests Passed**
   - Zero dynamic command execution compliance across all root scripts.
   - Windows reparse point and junction path traversal defense.
   - Sibling directory prefix collision rejection (`C:\TargetDirBackup` vs `C:\TargetDir`).
   - Circular reparse point loop detection.
   - Dangling symlink fail-closed handling.
   - Internal benign junction traversal validation.
   - System directory and drive root defense (`C:\Windows\System32`, `C:\Program Files`, `C:\`).
   - Hardcoded secret scanning across 191 files (0 exposed secrets).
   - Safe process argument formatting without shell expansion.

3. **Compatibility Tests (`tests/Compatibility.Tests.ps1`): 7 Tests Passed**
   - Windows OS and PowerShell version >= 5.1 verification.
   - StrictMode 2.0 parsing.
   - Multilingual and UTF-8 path handling (`🚀`, CJK, diacritics).
   - Win32 atomic file replacement support (`System.IO.File.Replace`).
   - UTF-8 with BOM encoding compliance for multilingual literals.

4. **Integration Lifecycle Tests (`tests/Integration.Tests.ps1`): 19 Tests Passed**
   - Project application and idempotency across 63 files.
   - Manifest cryptographic verification and tampering detection.
   - Backup creation and restore lifecycle.
   - Clean manifest-driven uninstallation.
   - Global installer status and dry-run execution.

### 2.2 Native Automated Regression Tests (20 Tests)
1. **Native AST Syntax & Security Static Analysis: 8 Tests Passed**
   - Syntax and AST token parsing for `1-install-global.ps1`, `2-apply-to-project.ps1`, `3-uninstall.ps1`, `verify-setup.ps1`.
   - Zero dynamic invocation assertions.
2. **Native File Lifecycle, Idempotency & Tamper Detection: 8 Tests Passed**
   - Full 63-file application, idempotent re-run, verify mode code 0, tamper detection code 1, backup restore, uninstallation data loss prevention.
3. **NTFS Junction & Reparse-Point Path Traversal: 2 Tests Passed**
   - Project applier write-block through escaping junction.
   - Uninstaller delete-block through escaping junction.
4. **Space & Unicode Multilingual Path Handling: 2 Tests Passed**
   - Safe application and uninstallation in temporary directories containing spaces and Unicode rocket emoji (`🚀`).

---

## 3. Exit Code Gating & Independent Verdict
- Master Test Runner Exit Code: **0** (Both PS 5.1 & PS 7.4.6)
- Test Discrepancies: **0**
- Test Failures: **0**
- Final Verdict: **PASS (100% Dual-Runtime Verified)**
