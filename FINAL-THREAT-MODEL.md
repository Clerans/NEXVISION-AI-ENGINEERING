# FINAL THREAT MODEL — ANTIGRAVITY SETUP V2.1.3.2.4
## STRIDE THREAT MODEL & ACCURATE TRUST BOUNDARY ANALYSIS

- **Product:** Google Antigravity Setup Toolkit
- **Version:** `2.1.3.2.4` (Master Engineering Edition)
- **Target OS:** Windows 10 & Windows 11 (64-bit)
- **Analysis Methodology:** STRIDE (Spoofing, Tampering, Repudiation, Information Disclosure, Denial of Service, Elevation of Privilege)
- **Date:** `2026-11-29`
- **Lead Security Architect:** DevSecOps Architect & Application Security Engineer

---

## 1. System Overview & Component Architecture

The Google Antigravity Setup Toolkit provisions Antigravity skills, project agent rules/workflows/templates (`project-template/`), and local `stdio` MCP server definitions into developer workstations and project repositories.

```
       +--------------------------------------------------------+
       |                  User Console / IDE                    |
       +--------------------------------------------------------+
                                   |
                       [Parameters / CLI Flags]
                                   v
       +--------------------------------------------------------+
       |          Core PowerShell Scripts (AST Guarded)         |
       |  1-install-global.ps1  2-apply-to-project.ps1          |
       |  3-uninstall.ps1       verify-setup.ps1                |
       |  package-release.ps1                                   |
       +--------------------------------------------------------+
              |                                    |
   [Escaped Args / No Shell]            [Test-ReparsePointSafe]
              v                                    v
+-----------------------------+     +-------------------------------+
|     External Processes      |     |      Filesystem Boundaries    |
| git, npm, npx, python, pwsh |     | Target Project Root (Allowed) |
+-----------------------------+     | Windows / System32 (Blocked)  |
              |                     | External Junctions (Blocked)  |
   [stdio JSON-RPC 2.0]             +-------------------------------+
              v
+-------------------------------------------------------------------+
|                   Local MCP Servers (User Token Privilege)        |
| Playwright (@playwright/mcp 0.0.82) [Note: browser_run_code_unsafe |
| runs in Node.js server process!] | Context7 (4.7.3) | Scrapling   |
+-------------------------------------------------------------------+
```

---

## 2. STRIDE Threat Analysis Matrix

| Threat Category | Potential Threat Vector | Mitigating Engineering Control & Verification | Residual Risk | Status |
| :--- | :--- | :--- | :---: | :---: |
| **Spoofing** | Execution of forged `.ps1` or unvetted command resolution. | `Invoke-SafeProcess` (`1-install-global.ps1`) resolves executables via `Get-Command -CommandType Application`, uses explicit process invocations (`UseShellExecute = $false`), and avoids interactive shell command assembly. | LOW | MITIGATED |
| **Tampering** | In-place modification of deployed project template files. | `.agents/manifest.json` records SHA-256 hashes; `2-apply-to-project.ps1 -Verify` returns exit code `1` on tamper (verified in `tests/Integration.Tests.ps1`). | LOW | MITIGATED |
| **Tampering** | NTFS directory junction / reparse-point escape overwriting files outside target root. | `Test-ReparsePointSafe` enforces trailing path separator prefix checks, blocks `\\.\` / `\\?\`, checks `ReparsePoint` attributes via `Get-Item` + `.Target` resolution, and fails closed on dangling/escaping links (`7` tests in `tests/Security.Tests.ps1`). | LOW | MITIGATED |
| **Tampering** | Partial/corrupted `mcp_config.json` or `.agents/manifest.json` writes. | Writes to same-directory temp file, validates JSON parse prior to commit, backs up target, and uses Win32 `[System.IO.File]::Replace`. | LOW | MITIGATED |
| **Repudiation** | Untracked modification/deletion of user project files. | `3-uninstall.ps1` removes only manifest-tracked toolkit files, preserves user-modified files by default, and backs up modified files under `.backups` when `-Force` is passed (`tests/Integration.Tests.ps1`). Structured install logs recorded in `logs/install-global-*.json`. | LOW | MITIGATED |
| **Information Disclosure** | Leakage of hardcoded secrets/API tokens in toolkit source/templates or installer logs. | Regex secret scans (`sk-`, `ghp_`, `AIza`, `github_pat_`, `AKIA`, `BEGIN ... PRIVATE KEY`) in `tests/Security.Tests.ps1` and `.github/workflows/ci.yml` find `0` matches; `Invoke-SafeProcess -RedactArgs` masks sensitive args in logs; local install logs excluded from release ZIP. | LOW | MITIGATED |
| **Information Disclosure** | Workspace file read via Playwright `browser_run_code_unsafe` `filename` parameter. | Requires explicit host IDE user confirmation before invocation; `filename` reads occur within host user privileges and must not be triggered by untrusted prompts/pages. | **MEDIUM** | **DOCUMENTED (User Auth Gate)** |
| **Denial of Service** | Path traversal loops (`\..\` or junction cycles) or hanging child processes. | `Test-ReparsePointSafe` uses `HashSet[string]` visited-path cycle detection; `Invoke-SafeProcess` and `verify-setup.ps1` enforce explicit subprocess timeouts. | LOW | MITIGATED |
| **Elevation of Privilege** | Arbitrary PowerShell command injection via user parameter concatenation. | Zero `Invoke-Expression`/`iex` across AST (`tests/Unit.Tests.ps1`, `tests/Security.Tests.ps1`); `Format-SafeArgumentString` escapes argument vectors cleanly. | LOW | MITIGATED |
| **Elevation of Privilege** | Arbitrary host code execution via Playwright `browser_run_code_unsafe` (`@playwright/mcp@0.0.82`). | **Critical Correction:** Executes arbitrary Playwright JS in the **Node.js Playwright MCP server process (RCE-equivalent at OS user privilege)** — NOT inside the browser renderer sandbox. Exposed by default by frozen `1-install-global.ps1`. Governed by strict automated-test exclusion and **mandatory explicit host IDE user authorization (`SEC-EXC-01`)**. | **HIGH (if invoked without review)** | **DOCUMENTED EXPOSURE (`SEC-EXC-01`)** |

---

## 3. Trust Boundaries & Verified Attack Surfaces

1. **User CLI Boundary (`1-install-global.ps1`, `2-apply-to-project.ps1`, `3-uninstall.ps1`):** Parameters (`-ProjectPath`, `-McpConfigPath`) are normalized via `Resolve-CanonicalPath` and rejected if targeting `C:\`, `Windows`, `System32`, or `Program Files`.
2. **Filesystem Boundary (`Test-ReparsePointSafe`):** Write/delete operations reject `\\.\` / `\\?\` device namespaces, sibling prefix bypasses, escaping junctions, and dangling reparse points via `.Target` canonical resolution.
3. **Subprocess Boundary (`Invoke-SafeProcess`):** Child executables invoke via `System.Diagnostics.ProcessStartInfo` (`UseShellExecute = $false`, escaped `Arguments`).
4. **MCP Transport vs. Handler Boundary:** JSON-RPC 2.0 traffic stays confined to local `stdio` streams (zero network sockets exposed by Antigravity toolkit). However, within Playwright MCP (`@playwright/mcp@0.0.82`), `browser_run_code_unsafe` crosses from the browser DOM domain into **Node.js server-process execution**, representing the highest-privilege MCP surface (`SEC-EXC-01`).

---

## 4. Threat Model Conclusion

PowerShell installer and filesystem boundaries demonstrate verified protections against script injection, accidental OS directory targeting, and escaping junctions. The primary unblocked residual attack surface in the installed IDE runtime is Playwright's `browser_run_code_unsafe` tool (Node.js server-process RCE-equivalent exposed by frozen installer defaults), which is mitigated organizationally through **host IDE user-confirmation controls**, automated test exclusion, and explicit threat documentation (`SEC-EXC-01`).
