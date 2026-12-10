# Security Architecture Review — V2.1.3.2.6

## Playwright MCP boundary

The project includes `scripts/playwright-mcp-safe-proxy.js`, which exposes an explicit allowlist of 24 Playwright MCP tools. The `browser_run_code_unsafe` tool is excluded from the allowlist. Unknown tools are intended to be rejected by the proxy.

## Independently checked

- Node.js syntax check passed.
- `--print-allowlist` returned 24 unique tool names.
- `browser_run_code_unsafe` was absent.

## Residual risks and limitations

- This audit did not execute the full MCP stdio handshake against a live upstream Playwright server.
- This audit did not execute the PowerShell installer or configuration verifier.
- Manual changes to MCP configuration may bypass the proxy if the upstream server is invoked directly.
- No independent black-box penetration test was performed.
- Browser-side evaluation and file-upload capabilities require separate threat review and least-privilege controls.

## Recommendation

Keep the proxy as the default execution path, validate the active MCP configuration at startup, fail closed on missing or unexpected configuration, and perform Windows-side security tests before production authorisation.
