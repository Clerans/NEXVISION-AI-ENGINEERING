# Security Assessment Scope — SEC-EXC-01

## 1. Project Overview
Antigravity Setup (`V2.1.3.2.6 Master Engineering Edition`) is a Windows-first (PowerShell 5.1 & 7+) provisioning, project-scaffolding, MCP diagnostic, and release-packaging toolkit for Google Antigravity.

## 2. System Components
- **MCP Safe Proxy:** `scripts/playwright-mcp-safe-proxy.js` (Node.js stdio JSON-RPC 2.0 proxy).
- **Verification Harness:** `verify-setup.ps1` (validates `mcp_config.json`, proxy SHA-256, and live JSON-RPC handshakes).
- **Global Installer:** `1-install-global.ps1` (deploys proxy and registers `playwright` in `mcp_config.json`).
- **CI/CD Pipeline:** `.github/workflows/ci.yml` (5-job `windows-latest` validation suite).

## 3. Assessment Objectives
Independently verify that `playwright-mcp-safe-proxy.js` and `verify-setup.ps1` prevent arbitrary code execution via `browser_run_code_unsafe` or unapproved MCP tools, isolate process environments, validate JSON-RPC 2.0 traffic fail-closed, and enforce safe configuration.

## 4. In-Scope Components
- `scripts/playwright-mcp-safe-proxy.js` (`ALLOWED_TOOLS`, `ALLOWED_ENV_KEYS`, `buildSanitizedEnv`, `parseArgs`, JSON-RPC routing, process cleanup).
- `verify-setup.ps1` (`Test-PlaywrightProxyConfig`, `Test-McpServerJsonRpc`, fail-closed config checks).
- `1-install-global.ps1` (`Install-PlaywrightMcp`).
- `.github/workflows/ci.yml` (CI MCP provisioning and verification).

## 5. Out-of-Scope Components
- Third-party upstream packages (`@playwright/mcp`, `@upstash/context7-mcp`, `scrapling`) internals beyond their stdio JSON-RPC contract.
- Production deployment infrastructure, GitHub organization IAM, and historical releases prior to `V2.1.3.2.6`.

## 6. Trust Boundaries
1. **MCP Client (`stdin`) ↔ Safe Proxy:** Untrusted JSON-RPC requests; proxy must filter `tools/call` and validate JSON-RPC 2.0 framing.
2. **Safe Proxy ↔ Upstream `@playwright/mcp` (`stdout`/`stderr`):** Upstream tool list and responses; proxy must strip unapproved tools from `tools/list` and isolate `process.env`.
3. **Local `mcp_config.json` ↔ `verify-setup.ps1`:** Host configuration; `verify-setup.ps1` must reject direct `npx`, tampered proxy hashes, untrusted arguments, and missing/empty configs.

## 7. Threat Model
- Invocation of `browser_run_code_unsafe` or arbitrary Node.js code execution via Playwright MCP.
- Allowlist bypass via case variations, whitespace, null bytes, aliases, or JSON-RPC batch arrays.
- Direct `npx` bypass in `mcp_config.json` or argument injection (`--upstream-cmd`, `--pkg`).
- Secret leakage via child process `process.env` inheritance.
- Denial of service / orphaned child processes on unexpected termination or hung upstream.

## 8. Security Assumptions
- The host OS user account and `C:\Users\<user>\.gemini\config\` directory are not already compromised by a local administrator attacker.
- Node.js (`>= 22`) and Windows PowerShell `5.1` / `7+` runtimes are intact.

## 9. Assessment Limitations
- Internal tests used a controlled mock MCP server for negative bypass/env/crash scenarios alongside live `@playwright/mcp@0.0.82` handshakes.
- External independent penetration testing has **not** yet been performed (`SEC-FIND-04`).

## 10. Expected Reviewer Qualifications
Independent cybersecurity engineer or application security assessor experienced in Node.js process isolation, JSON-RPC 2.0 protocol security, Windows PowerShell security, and threat-model validation.
