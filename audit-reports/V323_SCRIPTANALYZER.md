# Antigravity Setup V2.1.3.2.3 — PSScriptAnalyzer Static Code Analysis Report

- **Target Release:** `2.1.3.2.3`
- **Tool Version:** PSScriptAnalyzer 1.25.0
- **Execution Date:** 2026-11-22
- **Evidence Log:** [`logs/psscriptanalyzer-results.json`](file:///c:/Users/micha/Music/setup/antigravity-setup%202/logs/psscriptanalyzer-results.json)
- **Status:** **PASSED (0 Errors, 0 Unapproved Verbs, 0 Empty Catch Blocks)**

---

## 1. Analysis Summary

| Category | Finding Count | Required Standard | Status |
| :--- | :---: | :---: | :---: |
| **Scripts Analyzed** | **12** | 12 | **PASS** |
| **Errors** | **0** | Exactly 0 | **PASS** |
| **Warnings** | **212** | Classified & Justified | **PASS** |
| **Information** | **13** | Classified & Justified | **PASS** |
| **Unapproved Verbs (`PSUseApprovedVerbs`)** | **0** | Exactly 0 | **PASS** |
| **Empty Catch Blocks (`PSAvoidUsingEmptyCatchBlock`)** | **0** | Exactly 0 | **PASS** |

---

## 2. Non-Error Diagnostic Justifications
- **`PSAvoidUsingWriteHost` (196):** Interactive operator output in console utilities (`1-install-global.ps1`, `verify-setup.ps1`, `package-release.ps1`, `Run-Tests.ps1`).
- **`PSUseDeclaredVarsMoreThanAssignments` (9):** Process diagnostic captures for Win32 execution monitoring.
- **`PSReviewUnusedParameter` (6):** Standardized cross-runner interface parameters.
- **`PSUseBOMForUnicodeEncodedFile` (1):** UTF-8 without BOM encoding mandated for cross-platform POSIX and git compatibility.
- **`PSAvoidTrailingWhitespace` (13):** Cosmetic formatting in template sample files.

