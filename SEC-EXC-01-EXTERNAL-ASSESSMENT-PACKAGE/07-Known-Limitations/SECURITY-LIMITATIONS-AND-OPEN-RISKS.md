# Security Limitations and Open Risks — SEC-EXC-01

1. **Internal vs. Independent Testing (`SEC-FIND-04`):** All tests in `06-Test-Evidence/` were executed internally. **PENDING — INDEPENDENT SECURITY ASSESSMENT REQUIRED** before `SEC-EXC-01` can be marked `CLOSED`.
2. **Mock-Test Limitations:** Negative tests (`SEC-A01`..`SEC-F01`) used a controlled mock Node.js upstream MCP server; live `@playwright/mcp@0.0.82` was verified via `verify-setup.ps1` (`browser_tabs` + `tools/list`).
3. **Windows-Specific Execution Assumptions:** `Test-PlaywrightProxyConfig`, `Find-NpxPackageScript`, and `taskkill.exe /PID <pid> /T /F` assume Windows PowerShell `5.1` / `7+` and Windows `taskkill.exe`.
4. **npm/npx Fallback Behavior:** `scripts/playwright-mcp-safe-proxy.js` prefers cached `_npx` `cli.js`, then `<nodeDir>\node_modules\npm\bin\npx-cli.js` (`shell: false`), and only falls back to `npx.cmd` (`shell: true`) if `npx-cli.js` is absent.
5. **Process Cleanup Limitations:** `1500 ms` grace period before `taskkill /T /F` assumes `taskkill.exe` is available on Windows `PATH`.
6. **Environment-Variable Allowlist Maintenance:** `ALLOWED_ENV_KEYS` is static; future Playwright or proxy features requiring new environment variables will fail or omit them until explicitly added.
7. **MCP Configuration Risks:** `verify-setup.ps1` detects direct `npx` or tampered proxy hashes when run, but does not prevent a local user with write access to `~/.gemini/config/mcp_config.json` from manually editing the file between verification runs.
