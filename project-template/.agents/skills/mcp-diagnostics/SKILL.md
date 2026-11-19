---
name: mcp-diagnostics
description: Performs live JSON-RPC protocol diagnostics, stdio handshakes, capability verification, and tool enumeration for registered Model Context Protocol (MCP) servers on Windows.
---

# MCP Diagnostics Skill

## 1. Description & Scope
Performs deep live diagnostics on registered Model Context Protocol (MCP) servers (Playwright, Context7, Scrapling, and custom servers) in Antigravity. Validates JSON syntax, spawns stdio processes, executes the MCP `initialize` handshake, verifies protocol compatibility (2024-11-05), enumerates tools and schemas, and checks clean shutdown.

## 2. Trigger Conditions
- Triggered when diagnosing failing MCP tools, after installing new MCP servers, or verifying global setup.
- Triggered on commands: "mcp diagnostics", "test mcp servers", "check mcp health".

## 3. Required Inputs
- Path to `mcp_config.json` (defaults to `~/.gemini/config/mcp_config.json`).
- Optional target server name to test individually (`playwright`, `context7`, `ScraplingServer`).

## 4. Tool Requirements
- Terminal execution tools (`run_command`, PowerShell execution).
- File reading tools (`read_file`).

## 5. Execution Instructions
1. Read target `mcp_config.json` and validate JSON syntax and schema.
2. For each registered server:
   - Verify command / executable exists on PATH or filesystem.
   - Spawn server process via stdio without shell wrapper.
   - Send JSON-RPC 2.0 `initialize` request (`protocolVersion: "2024-11-05"`).
   - Verify server response contains valid `capabilities` and `serverInfo`.
   - Send `notifications/initialized`.
   - Send `tools/list` request and parse exposed tool schemas.
   - Close stdio streams and verify clean process exit without hanging zombies.
3. Classify each server status: NOT INSTALLED, REGISTERED, PROCESS STARTED, INITIALIZED, TOOLS DISCOVERED, FUNCTIONALLY VERIFIED, or FAILED.
4. Output diagnostic report summarizing findings and remediation steps if failures occur.

## 6. Expected Outputs
- Detailed MCP diagnostic report with pass/fail metrics per server.
- Tool inventory with input schema parameter tables.

## 7. Error Handling
- If a server times out (exceeding 10s), forcefully kill the process tree and report timeout defect.
- If JSON-RPC returns error code (e.g. -32601), log detailed response payload for debugging.

## 8. Safety Boundaries
- Do not execute destructive or state-changing tools during diagnostic discovery.
- Redact environment variables or API keys from logs.

## 9. Verification Criteria
- All target MCP servers complete handshake and tool listing with 0 unhandled exceptions.

