# External Security Reviewer Guide — SEC-EXC-01

## 1. Background & Scope
You are assessing `scripts/playwright-mcp-safe-proxy.js` and `verify-setup.ps1` on certified commit `6c9835a429b9a0f917ef972678b8950398b6cf57` (branch `Clerans`).

## 2. Required Test Environment
- Windows 10/11 (or Windows Server) with Windows PowerShell `5.1` and/or PowerShell `7+`
- Node.js `>= 22`, npm/npx, and `@playwright/mcp@0.0.82`

## 3. Setup Instructions
1. Verify package integrity: compare SHA-256 of every file in this package against `10-Integrity-and-Provenance/PACKAGE-SHA256SUMS.txt`.
2. Inspect `05-Implementation-References/playwright-mcp-safe-proxy.js` and `05-Implementation-References/verify-setup.ps1`.
3. Provision an isolated test `mcp_config.json` based on `05-Implementation-References/mcp_config.example.json` (never use production credentials).

## 4. Independent Test Scenarios & Expected Results
1. **Allowlist & `browser_run_code_unsafe`:** Send `tools/list` and `tools/call` for `browser_run_code_unsafe`, `BROWSER_CLICK`, ` browser_click `, `browser_click\u0000`, and `playwright:browser_run_code_unsafe`. Expected: `tools/list` returns 24 tools; all unsafe/unlisted calls return JSON-RPC `-32601`.
2. **Environment Isolation:** Spawn proxy with a dummy secret env var (`TEST_DUMMY_SECRET_TOKEN`) and inspect upstream `process.env`. Expected: `TEST_DUMMY_SECRET_TOKEN` is absent; missing `PATH` fails closed (exit `2`).
3. **JSON-RPC Framing:** Send invalid JSON (`-32700`), batch array (`-32600`), missing `params.name` (`-32602`), and malformed upstream `tools/list` (`-32603`).
4. **Process Cleanup:** Spawn proxy with a non-exiting child and close `stdin`. Expected: child process tree terminates within ~`1.5s–2s` with zero orphaned `node.exe`.
5. **Configuration Validation:** Run `verify-setup.ps1 -McpConfigPath <tmp> -SkipMcpLiveProbe` against missing file, 0-byte file, `{}`, `{bad`, `{mcpServers:{}}`, direct `npx`, and `--upstream-cmd` injection. Expected: all exit `1`.

## 5. Reporting Format & Severity
Use `09-Assessment-Report-Template/EXTERNAL-ASSESSMENT-REPORT-TEMPLATE.md` and classify findings as `CRITICAL`, `HIGH`, `MEDIUM`, `LOW`, or `INFORMATIONAL` with reproducible steps and raw evidence.
