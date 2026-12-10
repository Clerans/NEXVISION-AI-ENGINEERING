# FINAL SECURITY AUDIT — ANTIGRAVITY SETUP V2.1.3.2.4
## APPLICATION SECURITY ASSESSMENT, CONTROL VERIFICATION & HONEST SCOPE DISCLOSURE

- **Project:** Google Antigravity Setup Toolkit
- **Target Release:** `2.1.3.2.4` (Master Engineering Edition)
- **Security Assessment Date:** `2026-11-29`
- **Lead Security Architect:** Principal DevSecOps & Application Security Engineer
- **Security Scope:** Core PowerShell scripts (`1-install-global.ps1`, `2-apply-to-project.ps1`, `3-uninstall.ps1`, `verify-setup.ps1`, `package-release.ps1`), project templates, manifest verifier, and MCP server configuration

---

## 1. Executive Summary & Honest Scope Statement

A white-box source review, PowerShell AST inspection, PSScriptAnalyzer scan, and automated security regression execution were performed across the V2.1.3.2.4 codebase.

**Key Verified Facts:**
- **Zero `Invoke-Expression` / `iex` Dynamic Execution:** Verified via PowerShell Language Parser AST scanning across all scripts (`tests/Unit.Tests.ps1`, `tests/Security.Tests.ps1`, `tests/Run-Tests.ps1`).
- **Automated Security Regression Suite (`tests/Security.Tests.ps1`):** Executed **16 / 16 Pester security tests** (`0` failed, `0` skipped) on both **Windows PowerShell 5.1** and **PowerShell 7.4.6 Core** (`logs/final-ps51-regression-evidence.json` & `logs/final-pwsh746-regression-evidence.json`). Note: previous audit versions mistakenly cited `12/12` — the actual discovered and passed count in `tests/Security.Tests.ps1` is `16/16`.
- **Filesystem & Junction Traversal Defenses:** `Test-ReparsePointSafe` enforces trailing path separator checks (blocking sibling prefix bypasses), rejects device namespaces (`\\.\`, `\\?\`), guards against path loops, and fails closed on escaping or dangling junctions.
- **Residual Exposure Documented (`SEC-EXC-01` — Open Pending Owner Risk Acceptance):** Frozen `1-install-global.ps1` (line 644) registers `@playwright/mcp@0.0.82` with default arguments, exposing Playwright `browser_run_code_unsafe` (**Node.js server-process RCE-equivalent**). Inspected `@playwright/mcp@0.0.82` (`coreBundle.js` line 69421) unconditionally exposes `capability: "core"` tools and does not enforce interactive user confirmation in code (`FINAL-SEC-EXC-01-REVIEW.md`); thus `SEC-EXC-01` remains open pending explicit owner residual-risk acceptance or post-V2.1.3.2.4 code hardening.
- **Scope Boundary Disclaimer:** This assessment is **not** a third-party red-team or full black-box penetration test. Phrases such as "100% secure" or "zero vulnerabilities" are intentionally rejected; all findings reflect only the automated checks and code inspections actually executed.

---

## 2. Verified Security Controls (Source-Backed)

### 2.1 Dynamic Code Execution Ban (`Zero Invoke-Expression`)
- **Implementation:** `Invoke-SafeProcess` (`1-install-global.ps1` lines 184–285) resolves commands via `Get-Command -CommandType Application` and invokes external executables with `System.Diagnostics.ProcessStartInfo` (`UseShellExecute = $false`, `$psi.Arguments = Format-SafeArgumentString $ArgumentList`). Passing `[string[]]$ArgumentList` avoids `cmd.exe /c` shell interpolation while maintaining Windows PowerShell 5.1 / .NET 4.x compatibility.
- **Verification:** AST scans in `tests/Unit.Tests.ps1` (4 checks), `tests/Security.Tests.ps1` (4 checks), and `tests/Run-Tests.ps1` Native AST Stage (4 checks), plus `PSScriptAnalyzer 1.25.0` (`logs/final-psscriptanalyzer-evidence.json`: `0` errors).

### 2.2 Reparse-Point, Junction & System Root Protections (`2-apply-to-project.ps1`, `3-uninstall.ps1`)
- **Reparse-Point Guard (`Test-ReparsePointSafe`):**
  - Enforces trailing `DirectorySeparatorChar` prefix comparison (`$canonicalBoundary + '\'`), rejecting sibling directories (e.g., `projectBackup` vs `project`).
  - Blocks `\\.\` and `\\?\` device namespaces.
  - Iterates parent components with a `HashSet[string]` visited guard to fail closed on cycles.
  - Inspects `(Get-Item -LiteralPath $current -Force).Attributes` for `ReparsePoint`, resolves `$item.Target` via `[System.IO.Path]::GetFullPath`, and fails closed if target is null/empty, unresolvable (dangling), or outside `$RootBoundary`. *(Correction: earlier docs inaccurately cited P/Invoke `GetFinalPathNameByHandle`; actual implementation inspects managed `FileSystemInfo.Attributes` and `.Target`.)*
- **Drive Root & OS System Path Protection:** Explicitly blocks `C:\` (drive root), `Windows`, `System32`, and `Program Files` in both `2-apply-to-project.ps1` and `3-uninstall.ps1`.
- **Verification:** 7 reparse/junction tests + 3 system-boundary tests in `tests/Security.Tests.ps1` (`16/16 PASS`), plus `tests/Run-Tests.ps1` Native Section 4. *(Note: circular path assertion in `Security.Tests.ps1` line 192 validates boolean return rather than asserting `$false` on OS symlink cycles, which is documented cleanly in test review.)*

### 2.3 Secret & Credential Scanning & Installer Redaction
- **Regex Token Scanning (`tests/Security.Tests.ps1` line 244 & `.github/workflows/ci.yml` lines 94–115):** Scans repository files (excluding `.git`, `.backups`, `logs`) against hardcoded token patterns (`sk-...`, `ghp_...`, `github_pat_...`, `AIza...`, `AKIA...`, `BEGIN ... PRIVATE KEY`, `api_key=...`). Zero matches observed. *(Correction: does NOT use mathematical Shannon entropy calculation — regex pattern scanning only.)*
- **Log Redaction Support (`1-install-global.ps1` line 213):** `Invoke-SafeProcess -RedactArgs` masks command arguments as `<REDACTED>` in `Write-StructuredLog` entries.
- **Supply Chain Log Exclusion:** Local installer logs (`logs/install-global-*.json`, `146` files) and historical backups (`.backups/`, `1,537` files) are excluded from the 240-file distributable payload (`RELEASE-INVENTORY-POLICY.md` & `SHA256SUMS.txt`).

### 2.4 Atomic Configuration & Manifest Writes
- Both `1-install-global.ps1` (`mcp_config.json`, lines 494–504) and `2-apply-to-project.ps1` (`.agents/manifest.json`, line 476) write to a unique same-directory temp file (`*.tmp-...`), validate serialization (for JSON config), create backups, and perform atomic replacement via `[System.IO.File]::Replace`.

### 2.5 Temp File Handling
- Automated test suites generate GUID-suffixed sandbox folders under `[System.IO.Path]::GetTempPath()` and clean up in `finally` blocks (`tests/Integration.Tests.ps1`, `tests/Compatibility.Tests.ps1`, `tests/Run-Tests.ps1`, `tests/ConsistencyValidator.Tests.ps1`), avoiding predictable fixed filenames. Config mutations in production scripts write temp files into the same protected directory as the target file rather than world temp.

---

## 3. Audited Security Test Breakdown (`tests/Security.Tests.ps1` — 16 Tests)

1. `1-install-global.ps1` zero `Invoke-Expression`/`iex` AST check (1)
2. `2-apply-to-project.ps1` zero `Invoke-Expression`/`iex` AST check (2)
3. `3-uninstall.ps1` zero `Invoke-Expression`/`iex` AST check (3)
4. `verify-setup.ps1` zero `Invoke-Expression`/`iex` AST check (4)
5. `2-apply-to-project.ps1` blocks escaping NTFS junction write (5)
6. `3-uninstall.ps1` blocks escaping NTFS junction deletion (6)
7. `Test-ReparsePointSafe` blocks sibling directory prefix collision & parent `..` escape (7)
8. `Test-ReparsePointSafe` blocks `\\.\PhysicalDrive0` and `\\?\C:\Windows` device paths (8)
9. `Test-ReparsePointSafe` permits benign internal junction strictly within root boundary (9)
10. `Test-ReparsePointSafe` handles nested parent/self `..` path navigation safely (10)
11. `Test-ReparsePointSafe` fails closed on dangling reparse point target (11)
12. Rejects `System32` as target directory (12)
13. Rejects `Program Files` as target directory (13)
14. Rejects system drive root (`C:\`) as target directory (14)
15. Regex secret pattern scan finds zero matching API keys/tokens (15)
16. Verifies `Format-SafeArgumentString` exists in `1-install-global.ps1` (16)

**Dual-Runtime Result:** **16 / 16 PASSED (`0` Failed, `0` Skipped)** in both Windows PowerShell 5.1 (`5.1.26100.9818`) and PowerShell 7.4.6 Core.

---

## 4. Security Exception & Residual Exposure Register

| Exception ID | Target Component | Severity | Finding & Boundary | Mitigation / Status |
| :--- | :--- | :---: | :--- | :--- |
| **SEC-EXC-01** | Playwright MCP `browser_run_code_unsafe` (`@playwright/mcp@0.0.82`) | **HIGH** (Residual Exposure) | Upstream schema & `coreBundle.js` (lines 68622–68662, 69421) confirm **RCE-equivalent host Node.js VM execution** exposed unconditionally under `capability: "core"`. Frozen `1-install-global.ps1` registers it by default without filtering. | **OPEN — Pending explicit owner risk acceptance.** User auth is NOT enforced in code; locally deny via Antigravity IDE tool policy or remove Playwright from `mcp_config.json`. Patch proposed for post-V2.1.3.2.4 (`FINAL-SEC-EXC-01-REVIEW.md`). |
| **SEC-EXC-02** | PowerShell UI `Write-Host` (`196` instances) | INFORMATIONAL | Interactive ANSI terminal feedback in 8 scripts; mapped 196/196 in `FINAL-ANALYZER-EXCEPTIONS.json`. | Writes to Stream 6 (`Information`), preserving Stream 1 object output purity. `0` unapproved warnings. |
| **SEC-EXC-03** | Representative Live MCP Probing (`13 / 44` tools) | LOW | 31 tools validated at Level 4 schema only to prevent destructive session actions or unmocked outbound internet access. | Rationales documented per tool in `FINAL-MCP-VERIFICATION-MATRIX.json` and `FINAL-MCP-AUDIT.md`. |
| **SEC-EXC-04** | White-Box vs. External Pen-Test Boundary | INFORMATIONAL | No independent external black-box penetration test was conducted. | Scope explicitly limited to AST inspection, PSScriptAnalyzer, `Security.Tests.ps1` (16/16), and manual code review. |

---

## 5. Security Assessment Verdict

The V2.1.3.2.4 PowerShell scripts (`1-install-global.ps1`, `2-apply-to-project.ps1`, `3-uninstall.ps1`, `verify-setup.ps1`, `package-release.ps1`) demonstrate strong defensive coding controls (`0` `Invoke-Expression`, regex token hygiene, `Test-ReparsePointSafe`, `[System.IO.File]::Replace`), passing `16/16` automated security tests across PS 5.1 and PS 7.4.6 Core. One open residual configuration risk (`SEC-EXC-01`: default exposure of Playwright `browser_run_code_unsafe` in frozen `1-install-global.ps1`, with user authorization enforced only externally by host IDE policy and non-filterable via `@playwright/mcp@0.0.82` `--caps`) remains **open pending explicit owner risk acceptance** (`FINAL-SEC-EXC-01-REVIEW.md`).
