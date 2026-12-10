# Security Architecture and Data Flow — SEC-EXC-01

## 1. Architecture & Trust Boundary Diagram

```mermaid
flowchart LR
    Client["Antigravity MCP Client"] -->|"stdin: JSON-RPC 2.0"| Proxy["playwright-mcp-safe-proxy.js"]
    Proxy -->|"Allowlist Check (24 tools) + Env Sanitization (ALLOWED_ENV_KEYS)"| Upstream["@playwright/mcp@0.0.82 (node.exe, shell:false)"]
    Upstream -->|"stdout: JSON-RPC 2.0"| Proxy
    Proxy -->|"Filter tools/list via ALLOWED_TOOLS"| Client
    Config["mcp_config.json"] -->|"Validated by Test-PlaywrightProxyConfig (SHA-256 + args)"| Verifier["verify-setup.ps1"]
```

## 2. Implemented Controls (Verified Against Source)
- **Playwright MCP Safe Proxy (`scripts/playwright-mcp-safe-proxy.js`):**
  - **24-Tool Allowlist (`ALLOWED_TOOLS`):** Exact case-sensitive `Set` of 24 `browser_*` tools (`browser_close` through `browser_wait_for`). Excludes `browser_run_code_unsafe`.
  - **Environment Isolation (`ALLOWED_ENV_KEYS`, `buildSanitizedEnv`):** Copies only 24 permitted runtime/Windows/cache/proxy keys; fails closed (exit `2`) if `PATH`/`Path` or Windows `SystemRoot`/`WINDIR` is missing.
  - **Upstream Execution:** Prefers cached `@playwright/mcp` `cli.js` via `process.execPath` (`shell: false`). On Windows uncached fallback, resolves `npx-cli.js` via `findNpxCliScript()` and executes via `process.execPath` (`shell: false`). `PKG_SPEC_RE` (`/^@playwright\/mcp@[a-zA-Z0-9._-]+$/`) validates `--pkg`.
  - **JSON-RPC Validation:** Rejects malformed JSON (`-32700`), non-object/non-2.0/batch-array/non-string `method` (`-32600`), missing/non-string `tools/call` `params.name` (`-32602`), and unallowlisted tools (`-32601`). Drops non-JSON upstream lines to `stderr` and fails closed (`-32603`) if upstream `tools/list` `result.tools` is not an array.
  - **Bounded Cleanup (`initiateGracefulShutdown`, `forceKillChildTree`):** Guarded by `cleanupStarted`; closes `child.stdin` on `stdin` EOF/`SIGINT`/`SIGTERM` and escalates after `1500 ms` to `taskkill.exe /PID <pid> /T /F` + `SIGKILL`.
- **Configuration & Live Verification (`verify-setup.ps1`):**
  - Fails closed (`ExitCode=1`) on missing `mcp_config.json`, 0-byte empty file, malformed JSON, or missing/null `mcpServers`.
  - `Test-PlaywrightProxyConfig` requires `command` in `@('node', 'node.exe')`, `args[0]` filename `playwright-mcp-safe-proxy.js` matching `scripts/playwright-mcp-safe-proxy.js` SHA-256, and only `--pkg @playwright/mcp@<ver>`.
  - `Test-McpServerJsonRpc` uses bounded `ReadLineAsync()` (`StartupTimeoutMs = 15000`), BOM-free UTF-8 `[Console]::InputEncoding`, and `taskkill /T /F` cleanup, writing `logs/mcp-verification-evidence.json`.
