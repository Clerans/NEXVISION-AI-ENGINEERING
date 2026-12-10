# FINAL MCP SECURITY REVIEW — ANTIGRAVITY SETUP V2.1.3.2.4
## MODEL CONTEXT PROTOCOL (MCP) SECURITY, ISOLATION & `browser_run_code_unsafe` GOVERNANCE

- **Project:** Google Antigravity Setup Toolkit
- **Target Release:** `2.1.3.2.4` (Master Engineering Edition)
- **Protocol Version:** MCP JSON-RPC 2.0 (Specification `2024-11-05`)
- **Review Date:** `2026-11-29`
- **Lead Security Architect:** DevSecOps Architect & Senior MCP Protocol Engineer

---

## 1. Executive Security Summary

The Model Context Protocol (MCP) subsystem integrated into the Google Antigravity Setup Toolkit configures three local `stdio` servers:
1. **playwright** (`npx -y @playwright/mcp@0.0.82` — `PINNED_DEPENDENCIES.json`, server info `Playwright 1.64.0-alpha-1789764292000`) — 25 tools.
2. **context7** (`@upstash/context7-mcp@4.7.3` / `npx ctx7@latest`) — 2 tools.
3. **ScraplingServer** (`scrapling-mcp.exe` in isolated Python virtual environment `~/scrapling-mcp/.venv`, `scrapling[ai]==0.5.1`) — 17 tools.

This Phase 10 security review audited the installer implementation (`1-install-global.ps1`), setup verifier (`verify-setup.ps1`), MCP verification evidence (`logs/mcp-verification-evidence.json`), and upstream Playwright tool schema definitions (`browser_run_code_unsafe.json`).

**Key Findings & Corrections from Earlier Audits:**
- **Transport Isolation (`stdio`):** All 3 servers communicate solely over local OS standard input/output pipes (`stdio`), opening zero listening TCP/HTTP ports on localhost.
- **Process Execution Hygiene (`1-install-global.ps1`):** Server invocations escape string arrays through `Format-SafeArgumentString` into `System.Diagnostics.ProcessStartInfo.Arguments` with `UseShellExecute = $false` (and support `-RedactArgs` in installer logging); `Invoke-Expression` / `iex` is strictly absent (`0` AST violations).
- **Schema vs. Live Verification Separation:** All `44` tools passed Level 4 JSON Schema discovery; `13` safe tools (`9` Playwright, `2` Context7, `2` ScraplingServer) passed Level 5 live probes, while `31` remain schema-validated with explicit technical/security exemptions (`browser_run_code_unsafe` is never invoked in automated probes).
- **Critical Correction on `browser_run_code_unsafe`:** Earlier V2.1.3.2.3 documentation inaccurately described `browser_run_code_unsafe` as running inside the Chromium browser DOM sandbox with zero host Node.js/OS access. Inspection of the upstream schema confirms `browser_run_code_unsafe` executes **arbitrary JavaScript inside the host Playwright Node.js MCP server process and is RCE-equivalent**. Moreover, frozen `1-install-global.ps1` installs `@playwright/mcp@0.0.82` without tool-filtering flags (`--caps`), leaving the tool present in default installations and requiring mandatory host IDE user authorization and optional `mcp_config.json` hardening.

---

## 2. Process Transport & Lifecycle Governance

### 2.1 Standard I/O (`stdio`) Framing
- Communication uses newline-delimited JSON-RPC 2.0 messages over local process `stdin`/`stdout` pipes; `verify-setup.ps1` verifies `protocolVersion: "2024-11-05"`.
- No unauthenticated network daemon ports or shared HTTP endpoints are opened by the toolkit.

### 2.2 Startup, Timeout & Log Redaction (`1-install-global.ps1`, `verify-setup.ps1`)
- Child process startup uses `System.Diagnostics.ProcessStartInfo` with `UseShellExecute = $false`, discrete working directories, `Format-SafeArgumentString` argument escaping, and explicit timeout bounds (`Invoke-SafeProcess` default `300s`; MCP JSON-RPC startup/read timeouts in `verify-setup.ps1`).
- On probe completion or timeout in `verify-setup.ps1`, child processes are terminated to avoid orphaned background runtimes.

---

## 3. Specific Review of `browser_run_code_unsafe` (Playwright MCP)

Per `FINAL-MCP-VERIFICATION-MATRIX.json` and the Playwright MCP tool definition (`browser_run_code_unsafe.json`), `browser_run_code_unsafe` accepts:
- `code`: JavaScript function `async (page) => { ... }` executed with full Playwright `Page` object access.
- `filename`: Path to a JavaScript file (resolved relative to workspace root; overrides `code` if both supplied).

Upstream tool description:
> *"Run a Playwright code snippet. Unsafe: executes arbitrary JavaScript in the Playwright server process and is RCE-equivalent."*

### 3.1 Five-Point Security Evaluation

| Evaluation Criterion | Finding | Evidence & Rationale |
| :--- | :---: | :--- |
| **1. Is it genuinely required?** | **NO (Optional Escape Hatch Only)** | Selector/action tools (`browser_click`, `browser_type`, `browser_snapshot`, `browser_find`, `browser_wait_for`) plus in-page DOM evaluation (`browser_evaluate`, which runs inside the browser `page.evaluate` sandbox rather than Node.js) satisfy standard browser workflows. `browser_run_code_unsafe` is only an optional escape hatch for bespoke multi-step Node.js Playwright API scripting on trusted targets. |
| **2. Is its execution boundary documented?** | **REMEDIATED IN V2.1.3.2.4 DOCS** | Previous docs misstated the boundary as Chromium Low-Integrity renderer-only. Corrected across `FINAL-MCP-SECURITY-REVIEW.md`, `FINAL-THREAT-MODEL.md`, `FINAL-SECURITY-AUDIT.md`, `FINAL-SECURITY-EXCEPTIONS.md`, `FINAL-SECURITY-FINDINGS.json`, and `FINAL-MCP-AUDIT.md`: execution occurs in the **Playwright Node.js server process on the host under the user's OS account (RCE-equivalent, including filesystem access via Node/Playwright and `filename` loading)** — NOT solely inside the Chromium renderer sandbox. |
| **3. Does it require explicit user authorisation?** | **YES (Host IDE Governance Required)** | `@playwright/mcp@0.0.82` itself does not prompt interactively before executing a received `tools/call`. Therefore, execution requires **explicit user authorization in the host IDE/agent approval prompt** before invocation, and the tool is strictly excluded from automated testing and unattended verification suites. |
| **4. Is it exposed through an unsafe default?** | **YES (Open Configuration Finding)** | Frozen `1-install-global.ps1` (line 644, SHA-256 frozen in `SHA256SUMS.txt`) writes `args = @('-y', '@playwright/mcp@0.0.82')` to `mcp_config.json` with no tool filter, exposing `browser_run_code_unsafe` in default installs. Direct inspection of `@playwright/mcp@0.0.82` (`coreBundle.js` lines 69421, 74986) confirms `capability: "core"` is unconditionally exposed (`--caps` cannot remove it). Because `1-install-global.ps1` cannot be edited in V2.1.3.2.4, `SEC-EXC-01` remains **open pending explicit owner risk acceptance**, with local mitigation via host IDE tool-policy blocking or removing Playwright from `mcp_config.json` (see `FINAL-SEC-EXC-01-REVIEW.md`). |
| **5. Is its risk reflected in the threat model?** | **YES (Updated in `FINAL-THREAT-MODEL.md`)** | `FINAL-THREAT-MODEL.md` explicitly models `browser_run_code_unsafe` under Elevation of Privilege (server-process RCE-equivalent under user OS privileges) and Information Disclosure (workspace `filename` read / local credential reachability). |

---

## 4. Protocol Capabilities & Boundaries

- **`tools/list` Cursor Pagination (`nextCursor`):** `PaginationSupported: false`, `HasMorePages: false` observed across all 3 servers in `logs/mcp-verification-evidence.json`; full 44-tool catalog is returned cleanly in single-page responses (`25` Playwright, `2` Context7, `17` ScraplingServer).
- **Model Sampling (`sampling/createMessage`):** Not utilized by configured servers; client-side Antigravity agent runtime retains prompt/inference control.
- **Verification Scope Distinction:** Level 4 verifies schema structure (`44/44`); Level 5 verifies live tool execution (`13/44` safe tools). The remaining `31` tools are **schema-validated only** and are **never claimed as live-tested**.

---

## 5. Security Exceptions & Operational Controls

| Exception ID | Target Component | Risk Classification | Status | Compensating Controls & Owner Action |
| :--- | :--- | :---: | :---: | :--- |
| **SEC-EXC-01** | `browser_run_code_unsafe` (`@playwright/mcp@0.0.82`) | **HIGH** (Residual Exposure) | **OPEN — PENDING EXPLICIT OWNER RISK ACCEPTANCE** | Excluded from automated test suites; user authorization is **not enforced in repo or server code** and depends solely on host IDE policy. `@playwright/mcp@0.0.82` (`coreBundle.js` line 69421) cannot disable `capability: "core"` via `--caps`; administrators requiring strict isolation must deny `browser_run_code_unsafe` in IDE/client policy or omit/wrap Playwright in `mcp_config.json`. Code-level remediation is scoped to a separately versioned post-V2.1.3.2.4 patch (`FINAL-SEC-EXC-01-REVIEW.md`). |
| **SEC-EXC-02** | Representative Live MCP Probing Policy (`13/44`) | LOW | **APPROVED** | Schema validation covers 44/44 tools; 13 safe/non-destructive tools probed live (`browser_tabs`, etc. + Context7 + Scrapling `list_sessions`/`close_session`) to avoid destructive side effects or unmocked outbound internet mutations during offline CI/certification. |

---

## 6. Conclusion

Within the frozen V2.1.3.2.4 toolkit boundary, `stdio` transport containment, atomic `mcp_config.json` writes (`[System.IO.File]::Replace` + timestamped `.bak`), argument escaping, and zero `Invoke-Expression` controls are verified. However, default exposure of Playwright `browser_run_code_unsafe` (server-process RCE-equivalent) via frozen `1-install-global.ps1` constitutes a documented residual configuration risk requiring host IDE approval enforcement and user `mcp_config.json` hardening where untrusted web content is processed.
