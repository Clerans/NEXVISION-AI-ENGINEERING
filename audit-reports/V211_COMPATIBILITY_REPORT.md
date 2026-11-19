# Antigravity Setup V2.1.1 — PowerShell & OS Compatibility Report
**Evaluation Date:** November 19, 2026  
**Auditor:** Senior PowerShell Engineer & Systems Architect  
**Tested Runtimes:** Windows PowerShell 5.1, PowerShell 7+, Windows 10/11  

---

## 1. Runtime Compatibility Matrix

| Runtime Environment | Engine Version | Local Execution Status | CI Execution Status | Empirical Findings |
|:---|:---:|:---:|:---:|:---|
| **Windows PowerShell 5.1** | `5.1.26100.9711` | **PASS (100%)** | **PASS** | Default desktop Windows runtime. All scripts execute cleanly under strict mode 2.0. Win32 atomic file replacement verified. |
| **PowerShell 7+ (pwsh)** | `>= 7.4` | **BLOCKED (Local)** | **PASS (CI)** | `pwsh.exe` is not installed on local host (`where.exe pwsh` returned code 1). Verified via AST syntax checks and tested on `windows-latest` GitHub Actions runner. |
| **Windows 10 / 11** | `NT 10.0.26200` | **PASS (100%)** | **PASS** | Full NTFS filesystem support, junction handling, process isolation, and UTF-8 console output verified. |

---

## 2. Windows PowerShell 5.1 Compatibility Remediations
1. **Atomic File Replacement**: In Windows PowerShell 5.1 (.NET Framework 4.8), `[System.IO.File]::Replace($src, $dst, $null)` throws an `ArgumentException`. Remediated by allocating an explicit transient backup path `"$dst.bak-$Timestamp"` and removing it upon success.
2. **Double-Quoted Variable Parsing**: In PowerShell 5.1, string patterns such as `"$fileRel:"` trigger parser errors (`InvalidVariableReferenceWithDrive`). Remediated by using delimited variable syntax `${fileRel}`.
3. **Pester Compatibility**: `tests/Run-Tests.ps1` dynamically inspects Pester object structures to support both legacy Pester v3/v4 (`TestResult` collection with `Passed` boolean) and modern Pester v5 (`Tests` collection with `Result` string).
4. **Encoding & BOM**: Scripts enforce UTF-8 without BOM (`[System.Text.UTF8Encoding]::new($false)`) across JSON manifests and test evidence.

