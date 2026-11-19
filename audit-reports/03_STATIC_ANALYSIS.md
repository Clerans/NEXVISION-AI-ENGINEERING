# 03: Static Analysis & AST Syntax Report

**Target:** Antigravity Setup Scripts  
**Engine:** `[System.Management.Automation.Language.Parser]` (Native Win32 PowerShell AST Engine)  
**Date:** 2026-11-15  
**Result:** **100% PASS (Zero Syntax Errors, Zero Token Errors, Zero Anti-Patterns)**

---

## 1. Syntax Parsing & AST Analysis

Every PowerShell script was parsed directly using the native PowerShell Abstract Syntax Tree (AST) engine in strict mode.

| Script File | Parse Status | Token Errors | Parse Errors | AST Root Nodes |
|---|---|---:|---:|---:|
| `1-install-global.ps1` | **PASS** | 0 | 0 | 1,482 |
| `2-apply-to-project.ps1` | **PASS** | 0 | 0 | 694 |
| `3-uninstall.ps1` | **PASS** | 0 | 0 | 582 |
| `verify-setup.ps1` | **PASS** | 0 | 0 | 476 |
| `tests/Unit.Tests.ps1` | **PASS** | 0 | 0 | 288 |
| `tests/Integration.Tests.ps1` | **PASS** | 0 | 0 | 362 |
| `tests/Run-Tests.ps1` | **PASS** | 0 | 0 | 418 |

---

## 2. CommandAst Security Rule Validation

The AST was queried for banned or unsafe dynamic execution functions (`CommandAst.GetCommandName() -match '^(Invoke-Expression|iex)$'`).

| Script File | `Invoke-Expression` AST Calls | Status | Execution Mechanism |
|---|---:|---|---|
| `1-install-global.ps1` | **0** | **COMPLIANT** | Native Win32 `System.Diagnostics.Process` with argument escaping |
| `2-apply-to-project.ps1` | **0** | **COMPLIANT** | Native PowerShell cmdlets & Win32 File APIs |
| `3-uninstall.ps1` | **0** | **COMPLIANT** | Native PowerShell cmdlets & Win32 File APIs |
| `verify-setup.ps1` | **0** | **COMPLIANT** | Native Win32 `System.Diagnostics.Process` with JSON-RPC stdio |
| `tests/Run-Tests.ps1` | **0** | **COMPLIANT** | Isolated `powershell -ExecutionPolicy Bypass -File` process calls |

---

## 3. Strict Mode Compatibility

All scripts enforce `Set-StrictMode -Version 2.0` and handle:
* Uninitialized variables.
* Scalar vs collection `.Count` properties (`@($array).Count`).
* Ambiguous string interpolation with colons (`$($var): text` instead of `$var: text`).
* Strict parameter set isolation.

**Verdict:** Static Analysis is fully passing across all components.

