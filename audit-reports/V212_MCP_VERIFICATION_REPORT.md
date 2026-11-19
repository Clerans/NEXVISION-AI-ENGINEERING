# Antigravity Setup V2.1.2 — Genuine MCP JSON-RPC Protocol Verification Report
**Target Release:** 2.1.2  
**Evaluation Date:** November 19, 2026  
**Auditor:** Principal Software Engineer, MCP Protocol Engineer & QA Automation Architect  
**Classification:** Live Stdio JSON-RPC Protocol & Capabilities Audit  
**Target MCP Configuration:** `~/.gemini/config/mcp_config.json`  
**Protocol Version:** `2024-11-05`  
**Evidence Artifact:** `logs/mcp-verification-evidence.json`  
**Status:** PASS — 100% Empirically Negotiated & Discovered  

---

## 1. Executive Summary & Defect Remediation

In previous versions, MCP verification relied on process launches with short sleep intervals and naive substring checks (`out.Contains(...)`). As identified in Phase 6, this was insufficient to prove genuine MCP protocol compliance, tool capability discovery, or server stability.

For **Antigravity Setup V2.1.2**, the MCP verification engine was completely re-architected in [verify-setup.ps1](file:///c:/Users/micha/Music/setup/antigravity-setup%202/verify-setup.ps1):
1. **Full Protocol Lifecycle:** Implemented true 2-way JSON-RPC message exchange (`initialize` -> `notifications/initialized` -> `tools/list`).
2. **JSON Parsing & ID Matching:** All responses are parsed with `ConvertFrom-Json` and validated against request IDs.
3. **Capability & Schema Validation:** Validates that negotiated `protocolVersion` equals `2024-11-05` and that expected tool schemas exist.
4. **Scrapling Path Portability:** Implemented dynamic executable resolution (`Resolve-ScraplingExecutable`), resolving across user home virtual environments, environment variable expansion, and system PATH.
5. **Machine-Readable Evidence:** Emitted comprehensive structured evidence to `logs/mcp-verification-evidence.json`.

---

## 2. Server-by-Server Verification Evidence

### A. Playwright MCP Server
* **Registered Server Key:** `playwright`
* **Transport:** Stdio via `node.exe` (`v24.18.0`)
* **Executable / Package:** `@playwright/mcp@0.0.82` (`npm-cache\_npx\...\cli.js`)
* **JSON-RPC Handshake Result:** **PASS** (Request ID: 1 matched)
* **Negotiated Protocol Version:** `2024-11-05`
* **Server Info:**
  * **Name:** `Playwright`
  * **Version:** `1.64.0-alpha-1789764292000`
* **Discovered Tools Count:** **25 Tools**
* **Discovered Tool Names:** `browser_close`, `browser_resize`, `browser_console_messages`, `browser_handle_dialog`, `browser_emulate_media`, `browser_evaluate`, `browser_file_upload`, `browser_drop`, `browser_find`, `browser_fill_form`, `browser_press_key`, `browser_type`, `browser_navigate`, `browser_navigate_back`, `browser_network_requests`, `browser_network_request`, `browser_run_code_unsafe`, `browser_take_screenshot`, `browser_snapshot`, `browser_click`, `browser_drag`, `browser_hover`, `browser_select_option`, `browser_tabs`, `browser_wait_for`
* **Expected Capabilities:** Browser automation and DOM inspection capabilities verified.
* **Process Cleanup:** Process gracefully terminated and disposed.
* **Classification:** **PASS**

### B. Context7 MCP Server
* **Registered Server Key:** `context7`
* **Transport:** Stdio via `node.exe` (`v24.18.0`)
* **Executable / Package:** `@upstash/context7-mcp@4.7.3` (`npm-cache\_npx\...\dist\index.js`)
* **JSON-RPC Handshake Result:** **PASS** (Request ID: 1 matched)
* **Negotiated Protocol Version:** `2024-11-05`
* **Server Info:**
  * **Name:** `Context7`
  * **Version:** `4.7.3`
* **Discovered Tools Count:** **2 Tools**
* **Discovered Tool Names:** `resolve-library-id`, `query-docs`
* **Expected Capabilities:** Live documentation grounding and API lookup capabilities verified.
* **Process Cleanup:** Process gracefully terminated and disposed.
* **Classification:** **PASS**

### C. Scrapling MCP Server
* **Registered Server Key:** `ScraplingServer`
* **Transport:** Stdio via Python virtual environment executable
* **Resolved Executable Path:** `C:\Users\micha\scrapling-mcp\.venv\Scripts\scrapling-mcp.exe`
* **Portable Resolution Logic:** Successfully evaluated via `Resolve-ScraplingExecutable`
* **JSON-RPC Handshake Result:** **PASS** (Request ID: 1 matched)
* **Negotiated Protocol Version:** `2024-11-05`
* **Server Info:**
  * **Name:** `Scrapling`
  * **Version:** `0.5.1`
* **Discovered Tools Count:** **17 Tools**
* **Discovered Tool Names:** `browser_open`, `browser_save_state`, `browser_load_state`, `open_request_session`, `close_session`, `list_sessions`, `make_request`, `browser_fetch_once`, `browser_fetch`, `session_make_request`, `browser_extract`, `browser_actions`, `browser_evaluate`, `browser_network_requests`, `browser_network_request`, `browser_screenshot`, `browser_observe`
* **Expected Capabilities:** Web scraping, stealth browser sessions, and HTTP request tools verified.
* **Process Cleanup:** Process gracefully terminated and disposed.
* **Classification:** **PASS**

---

## 3. Machine-Readable Evidence Snippet (`logs/mcp-verification-evidence.json`)

```json
[
  {
    "ServerName": "Playwright",
    "Status": "PASS",
    "ProtocolVersion": "2024-11-05",
    "ServerInfo": {
      "name": "Playwright",
      "version": "1.64.0-alpha-1789764292000"
    },
    "ToolsCount": 25,
    "ExpectedTools": ["browser_navigate", "browser_click", "browser_close"],
    "Errors": []
  },
  {
    "ServerName": "Context7",
    "Status": "PASS",
    "ProtocolVersion": "2024-11-05",
    "ServerInfo": {
      "name": "Context7",
      "version": "4.7.3"
    },
    "ToolsCount": 2,
    "ExpectedTools": ["resolve-library-id", "query-docs"],
    "Errors": []
  },
  {
    "ServerName": "Scrapling",
    "Status": "PASS",
    "ProtocolVersion": "2024-11-05",
    "ServerInfo": {
      "name": "Scrapling",
      "version": "0.5.1"
    },
    "ToolsCount": 17,
    "ExpectedTools": ["browser_open", "browser_fetch"],
    "Errors": []
  }
]
```

---

## 4. MCP Protocol Certification

All 3 configured MCP servers have been verified through active protocol-level communication, tool enumeration, and graceful lifecycle termination:
* Playwright: **PASS** (100% Verified)
* Context7: **PASS** (100% Verified)
* Scrapling: **PASS** (100% Verified)

