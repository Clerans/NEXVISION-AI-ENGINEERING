# STANDARDIZED SECURITY ASSESSMENT REQUEST (RFP SCOPE & QUOTATION SPECIFICATION)

- **Project:** ANTIGRAVITY SETUP (`V2.1.3.2.6 Master Engineering Edition` + Post-Freeze Remediation)
- **Repository:** `Clerans/NEXVISION-AI-ENGINEERING`
- **Authoritative Branch:** `Clerans`
- **Baseline Source Commit:** `08c96df04c0b4aa6353d1ee1ee7bce495678b2a1` (delta over `6c9835a429b9a0f917ef972678b8950398b6cf57`)
- **Security Exception / Finding:** `SEC-EXC-01` / `SEC-FIND-04 — Independent Security Assessment Required`

Every shortlisted provider must quote against this exact standardized scope so proposals are apples-to-apples comparable.

---

## 1. Standardized Technical Scope

### Scope A — White-Box Source-Code Security Review
Line-by-line manual review of:
- `scripts/playwright-mcp-safe-proxy.js`
- `verify-setup.ps1`
- `tests/Security.Tests.ps1`
- Approved remediation diff from `6c9835a429b9a0f917ef972678b8950398b6cf57` to `08c96df04c0b4aa6353d1ee1ee7bce495678b2a1`.

### Scope B — Security Architecture & MCP Review
Review:
- Trust boundaries across client agent host, safe proxy, upstream MCP server, and local filesystem.
- MCP client/server communication over stdio transport.
- JSON-RPC 2.0 request/response parsing and validation.
- Environment-variable isolation (`ALLOWED_ENV_KEYS`, `buildSanitizedEnv()`).
- Explicit 24-tool allowlist and blocking of unsafe tools (`browser_run_code_unsafe`).
- Configuration file handling and schema fail-closed checks (`mcp_config.json`).
- Security-sensitive child-process spawning and upstream package validation.

### Scope C — Windows & PowerShell Security Review
Review:
- Windows PowerShell 5.1 compatibility and execution behavior (`Set-StrictMode` handling).
- PowerShell 7.x compatibility.
- Windows process creation (`process.execPath` direct invocation of `npx-cli.js`).
- Child-process environment/handle inheritance.
- Graceful termination and forced process-tree termination (`taskkill` / `SIGKILL`).
- Shell-free execution (`shell: false` verification across all Windows paths, zero `npx.cmd` or shell fallback).
- Path and executable resolution (`findNpxCliScript()`, `isReadableFile()`, reparse-point / junction guards).

### Scope D — Independent Adversarial & Dynamic Testing
Independently reproduce and adversarially challenge controls in an isolated Windows test environment:
- `SEC-FIND-01` environment isolation and secret stripping (`PATH`, Windows `SystemRoot` / `WINDIR` omission checks).
- `SEC-FIND-02` fail-closed configuration validation (missing, 0-byte, malformed JSON, missing `mcpServers`, direct `npx` bypass).
- `SEC-FIND-03` shell-free `npx-cli.js` resolution, unreadable/directory path failures, package injection, and bounded orphan-free cleanup.
- MCP tool restriction bypass attempts (case sensitivity, whitespace, null bytes, server prefixes, batch JSON-RPC arrays, oversized frames).

### Scope E — Deliverables & Classification Requirement
1. **Explicit Classification:** Reviewer must state whether the delivered assessment qualifies as a **Source-Code Audit**, **Penetration Test**, **Architecture Review**, or a **Combined Assessment**.
2. **Signed Final Report** containing: Executive Summary, Scope & Methodology, Architecture Assessment, Technical Findings with Severity Classifications, Reproducible PoC Evidence, Remediation Recommendations, Retest Results (for 1 remediation retest cycle), and Reviewer Signature / Independence Attestation.

---

## 2. Standardized Quotation Pricing Structure Required

All providers must return a structured breakdown covering:

| Engagement Option | Requested Quotation |
|---|---|
| Focused security review | **3 auditor-days** (fixed price + daily/hourly rate) |
| Standard assessment | **5 auditor-days** (fixed price + daily/hourly rate) |
| Comprehensive assessment | **8 auditor-days** (fixed price + daily/hourly rate) |
| Additional remediation retest | Separate price / confirmation if 1 retest cycle is included |
| Executive / Signed Report | Confirmation whether included or separately priced |

**Required Commercial & Operational Details:**
- Currency and total fixed price per option (or `QUOTE REQUIRED` prior to receipt).
- Daily/hourly labor rates, number of auditors, and seniority of assigned reviewers.
- Estimated kickoff lead time and delivery schedule.
- Isolated Windows/Node/MCP testing environment assumptions.
- NDA availability, payment terms, and any applicable open-source or small-project discount.
