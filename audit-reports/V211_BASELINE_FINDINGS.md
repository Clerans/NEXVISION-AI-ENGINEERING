# Antigravity Setup V2.1.1 — Baseline Findings & Defect Analysis
**Evaluation Date:** November 19, 2026  
**Auditor:** Principal Software Architect, DevSecOps Lead & Independent QA Reviewer  
**Classification:** Critical Pre-Release Defect Analysis  

---

## 1. Executive Summary of Identified Defects

A comprehensive inspection of the V2.1 baseline identified eight release-blocking defects and inconsistencies requiring immediate remediation for V2.1.1:

| Defect ID | Severity | Area | Description | Root Cause |
|:---|:---:|:---|:---|:---|
| **DEF-01** | **CRITICAL** | Release Integrity | 45 of 97 SHA-256 manifest entries mismatched in `SHA256SUMS.txt`. | Files were modified/formatted at 19:24 after the 19:22 checksum generation. Stale manifest published. |
| **DEF-02** | **HIGH** | CI/CD Quality Gates | `.github/workflows/ci.yml` expects `dependencies.playwright_mcp.version`, but catalog defines `dependencies.playwrightMcp.pinnedVersion`. | Schema naming drift between CI verification script and `PINNED_DEPENDENCIES.json`. |
| **DEF-03** | **HIGH** | Script Interfaces | CI workflow called nonexistent parameters `-TargetProjectDirectory`, `-Install`, `-CleanProject`. | `2-apply-to-project.ps1` and `3-uninstall.ps1` declare `-ProjectPath` as mandatory parameter. |
| **DEF-04** | **CRITICAL** | Security / Path Traversal | Reparse point check used `$canonicalTarget.StartsWith($canonicalBoundary)`. Sibling directories (e.g. `C:\ProjectBackup`) falsely matched prefix of `C:\Project`. | Incomplete directory boundary validation; missing path separator boundary enforcement and relative symlink resolution. |
| **DEF-05** | **HIGH** | MCP Health Checks | `verify-setup.ps1` only live-probed Scrapling; Playwright and Context7 were only checked for JSON registration. | Lack of independent multi-stage verification adapters for Playwright MCP and Context7 MCP in general diagnostic harness. |
| **DEF-06** | **MEDIUM** | Test Evidence & Gating | Evidence file recorded 21 records with 1 aggregate Pester record, leading to ambiguous test count arithmetic (48 Pester + 21 native claimed as 69). | Master test runner lacked individual machine-readable Pester assertion emission and dual Diagnostic vs Release execution modes. |
| **DEF-07** | **HIGH** | Release Packaging | `package-release.ps1` relied on text scraping (`Select-String "VERIFICATION SUMMARY"`) without checking `$LASTEXITCODE`. | Weak child-process error gating in the packaging pipeline. |
| **DEF-08** | **MEDIUM** | Documentation Drift | Version referenced 2.1.0 across files; report naming discrepancies in earlier V2.1 security audit. | Version transition needed to 2.1.1 across all assets. |

---

## 2. Detailed Technical Root-Cause Analysis

### DEF-01: SHA-256 Checksum Desynchronization
- **Finding:** Running checksum verification against `SHA256SUMS.txt` produces:
  `Total: 97, Matched: 52, Mismatched: 45, Missing: 0`.
- **Root Cause:** In the previous release packaging run, `package-release.ps1` generated `SHA256SUMS.txt` at 19:22:25. Subsequent file writes at 19:24:03 altered 45 files (templates, skills, standards). The manifest was never regenerated after those updates.
- **Remediation:** Implement a clean, atomic, self-verifying manifest generation function in `package-release.ps1` and an independent `Test-ReleaseIntegrity.ps1` verification suite.

### DEF-02: CI Schema Naming Drift
- **Finding:** CI step failed with error: missing `playwright_mcp.version`.
- **Root Cause:** CI workflow used snake_case (`playwright_mcp.version`) while the canonical `PINNED_DEPENDENCIES.json` uses camelCase (`playwrightMcp.pinnedVersion`).
- **Remediation:** Update `.github/workflows/ci.yml` and all dependency checks to strictly query `playwrightMcp.pinnedVersion`, `context7Mcp.pinnedVersion`, and `scraplingAi.pinnedVersion`.

### DEF-03: Script CLI Parameter Discrepancies
- **Finding:** `2-apply-to-project.ps1` expects `-ProjectPath`; `3-uninstall.ps1` expects `-ProjectPath`. CI passed `-TargetProjectDirectory`, `-Install`, `-CleanProject`.
- **Remediation:**
  1. Add `[Alias('TargetProjectDirectory')]` to `-ProjectPath` in both scripts.
  2. Add optional `-Install` switch to `2-apply-to-project.ps1`.
  3. Add optional `-CleanProject` switch to `3-uninstall.ps1`.
  4. Standardize CI workflow to use the canonical `-ProjectPath` parameter.

### DEF-04: Path Boundary Containment Security Flaw
- **Finding:** `$canonicalTarget.StartsWith($canonicalBoundary)` allows string-prefix collisions.
  Example:
  ```powershell
  $boundary = "C:\Users\micha\Project"
  $target   = "C:\Users\micha\ProjectBackup"
  $target.StartsWith($boundary) # Evaluates to TRUE! But it is a sibling!
  ```
- **Remediation:** Enforce directory separator boundaries:
  ```powershell
  $boundaryPrefix = $canonicalBoundary.TrimEnd('\', '/') + [System.IO.Path]::DirectorySeparatorChar
  $isContained = $canonicalTarget.Equals($canonicalBoundary, [System.StringComparison]::OrdinalIgnoreCase) -or `
                 $canonicalTarget.StartsWith($boundaryPrefix, [System.StringComparison]::OrdinalIgnoreCase)
  ```
  Also resolve relative symlink targets relative to the symlink's parent folder (`$item.DirectoryName`).

### DEF-05: MCP Verification Gaps in General Verifier
- **Finding:** `verify-setup.ps1` only performed live probing on ScraplingServer. Playwright and Context7 had no live stdio handshake in the diagnostic script.
- **Remediation:** Author dedicated modular MCP probing functions for Playwright MCP, Context7 MCP, and Scrapling MCP within `verify-setup.ps1` and test them with distinct lifecycle stages.

### DEF-06: Test Gating & Evidence Transparency
- **Finding:** Test counts combined aggregate records and native assertions, confusing verification reporting.
- **Remediation:** Overhaul `tests/Run-Tests.ps1` to emit individual machine-readable test records for all Pester tests and native checks, supporting `-ReleaseMode` (fails if Pester is missing or tests fail) and `-DiagnosticMode` (reports environment state).

