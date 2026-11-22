# FINAL THREAT MODEL — ANTIGRAVITY SETUP V2.1.3.2.3
## STRIDE THREAT MODEL & APPLICATION ATTACK SURFACE ANALYSIS

- **Product:** Google Antigravity Setup Toolkit
- **Version:** `2.1.3.2.3` (Master Engineering Edition)
- **Target OS:** Windows 10 & Windows 11 (64-bit)
- **Analysis Methodology:** STRIDE (Spoofing, Tampering, Repudiation, Information Disclosure, Denial of Service, Elevation of Privilege)
- **Date:** 2026-11-22
- **Lead Security Architect:** DevSecOps Architect & Application Security Engineer

---

## 1. System Overview & Component Architecture

The Google Antigravity Setup Toolkit automates the provisioning, configuration, and project governance for Google Antigravity IDE environments.

```
       +--------------------------------------------------------+
       |                  User Console / Shell                  |
       +--------------------------------------------------------+
                                   |
                       [Parameters / CLI Flags]
                                   v
       +--------------------------------------------------------+
       |          Core PowerShell Scripts (AST Guarded)         |
       |  1-install-global.ps1  2-apply-to-project.ps1         |
       |  3-uninstall.ps1       verify-setup.ps1               |
       |  package-release.ps1                                   |
       +--------------------------------------------------------+
              |                                    |
   [Argument Arrays]                        [Win32 API Traversal Check]
              v                                    v
+-----------------------------+     +-------------------------------+
|     External Processes      |     |      Filesystem Boundaries    |
| git, npm, npx, python, pwsh |     | Target Project Root (Allowed) |
+-----------------------------+     | Windows / System32 (Blocked)  |
              |                     | External Junctions (Blocked)  |
   [stdio JSON-RPC 2.0]             +-------------------------------+
              v
+---------------------------------------------------------------+
|                      MCP Daemon Subsystem                     |
|  - Playwright (Chromium Sandbox / browser_run_code_unsafe)    |
|  - Context7 (Package Documentation)                           |
|  - Scrapling (Stealth Scraping Engine)                        |
+---------------------------------------------------------------+
```

---

## 2. Protected Assets

1. **Host Operating System Filesystem:** Critical Windows system directories (`C:\Windows`, `C:\Windows\System32`, `C:\Program Files`, drive root `C:\`), and non-project user directories.
2. **Antigravity User Configuration:** `~/.gemini/config/mcp_config.json`, tool configurations, and API settings.
3. **Target Project Source Trees:** Code, git repositories, and files residing in projects where `.agents/` assets are deployed.
4. **Process Execution Integrity:** PowerShell runspaces, external process arguments, and child execution processes.
5. **Supply Chain & Release Manifests:** Git commit history, SHA-256 release manifests (`SHA256SUMS.txt`), and zipped release packages.

---

## 3. Threat Actors & Capabilities

| Threat Actor | Motivation | Capabilities |
| :--- | :--- | :--- |
| **Untrusted Web Content / Prompt Injection** | Hijack agent session or exfiltrate local data | Manipulates DOM content, induces agent to run arbitrary JS or browse malicious origins. |
| **Malicious Cloned Repository** | Escape project boundaries, overwrite system files | Contains crafted NTFS directory junctions, cyclic links, or symlinks targeting sensitive host directories. |
| **Local Unprivileged User / Compromised Software** | Privilege escalation or arbitrary file deletion | Manipulates CLI flags, injects shell metacharacters, or targets unprotected setup directories. |
| **Supply Chain Adversary** | Compromise downstream users | Tampers with upstream dependencies or alters unverified release archives. |

---

## 4. Attack Surfaces & Entry Points

1. **Command Line Parameters:** Arguments supplied to scripts (`-TargetDirectory`, `-ConfigPath`, `-Components`, `-Force`).
2. **Filesystem Traversal:** Directory creation, file deployment, rollback backup creation, and uninstallation deletion.
3. **External Process Runner:** Invocations of `git`, `npm`, `npx`, `python`, `powershell`, and `pwsh`.
4. **MCP Communication Channel:** Standard I/O JSON-RPC 2.0 message streams between Antigravity and server daemons.
5. **Browser Execution Context:** DOM interaction and script execution via `browser_run_code_unsafe`.

---

## 5. Trust Boundaries

- **Boundary 1 (User / CLI Input $\leftrightarrow$ PowerShell Scripts):** Untrusted strings are strictly validated and normalized; invalid characters or paths are rejected.
- **Boundary 2 (PowerShell $\leftrightarrow$ External Process Executables):** Untrusted arguments are never passed via shell string interpolation; discrete string arrays via `ProcessStartInfo.ArgumentList` isolate command execution.
- **Boundary 3 (Toolkit Scripts $\leftrightarrow$ Project Filesystem):** NTFS reparse points, junctions, and relative paths (`..`) are resolved using Win32 API handles and constrained within the validated project root.
- **Boundary 4 (Host Operating System $\leftrightarrow$ MCP Subprocesses / Browser):** MCP servers run as independent child processes; Playwright operates within sandboxed Chromium instances.

---

## 6. STRIDE Threat Analysis Matrix

| STRIDE Threat Category | Threat Scenario | Architectural Mitigation | Verification Evidence |
| :--- | :--- | :--- | :--- |
| **Spoofing** | Adversary alters `SHA256SUMS.txt` or injects unverified code. | Cryptographic SHA-256 verification (`Test-ReleaseIntegrity.ps1`) and Git commit provenance. | 240/240 manifest match; clean sandbox extraction. |
| **Tampering** | User-modified template files overwritten or corrupted. | `2-apply-to-project.ps1` computes state hashes, detects modifications, and preserves user files unless `-Force` is specified with backups. | Gate G26 & G27 verified. |
| **Repudiation** | Actions performed without audit trail or logging. | Non-destructive machine-readable execution telemetry (`FINAL-TEST-RESULTS.json`, `FINAL-RELEASE-PROVENANCE.json`). | Machine-readable provenance verified. |
| **Information Disclosure** | Hardcoded API keys, tokens, or private telemetry leaked in release. | Automated Shannon entropy scanning and strict exclusion of local execution telemetry (`logs/install-global-*.json`). | Gate G14 verified (0 secrets). |
| **Denial of Service** | Malicious directory junction causes infinite loop during traversal. | Win32 kernel handle resolution in `Test-ReparsePointSafe` detects cyclic links and fails closed. | Gate G11 verified in unit tests. |
| **Elevation of Privilege** | Command injection via shell metacharacters in paths or arguments. | Strict ban on `Invoke-Expression`; all processes invoke through `Invoke-SafeProcess` using strongly typed argument arrays. | Gate G10 & G13 verified (0 AST violations). |

---

## 7. Residual Risks & Compensating Controls

1. **`browser_run_code_unsafe` Execution Risk:**  
   - *Residual Risk:* Evaluating arbitrary JS in web pages could allow DOM data theft if untrusted pages are visited.  
   - *Compensating Control:* Sandboxed inside Chromium renderer under Windows restricted token (`Low Integrity Level`); zero access to host filesystem or shell.
2. **Third-Party Upstream Dependencies:**  
   - *Residual Risk:* Vulnerabilities in upstream npm packages (`@executeautomation/playwright-mcp-server`) or Python packages (`scrapling`).  
   - *Compensating Control:* Pinned to explicit versions in `PINNED_DEPENDENCIES.json` and isolated in dedicated virtual environments.

