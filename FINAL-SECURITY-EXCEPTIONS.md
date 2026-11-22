# FINAL SECURITY EXCEPTIONS — ANTIGRAVITY SETUP V2.1.3.2.3
## FORMAL SECURITY EXCEPTIONS & RISK ACCEPTANCE REGISTER

- **Project:** Google Antigravity Setup Toolkit
- **Target Release:** `2.1.3.2.3` (Master Engineering Edition)
- **Effective Date:** 2026-11-22
- **Lead Security Architect:** DevSecOps Architect & Application Security Engineer
- **Status:** **APPROVED WITH DOCUMENTED MITIGATIONS**

---

## 1. Exception Governance Policy

In accordance with enterprise DevSecOps principles, zero security vulnerabilities or unmanaged risks are permitted into production. Where operational requirements mandate specific capabilities that deviate from strict baseline security heuristics, those capabilities are formally evaluated, documented, bounded by defense-in-depth controls, and tracked in this exceptions register.

---

## 2. Approved Security Exceptions Register

| Exception ID | Target Component | Threat Category | Classification | Status | Approver |
| :--- | :--- | :--- | :---: | :---: | :--- |
| **SEC-EXC-01** | `browser_run_code_unsafe` (Playwright MCP) | Code Execution | MEDIUM | **APPROVED** | Lead DevSecOps Architect |
| **SEC-EXC-02** | `PSAvoidUsingWriteHost` (196 occurrences) | Console Output | LOW | **APPROVED** | Senior PowerShell Architect |
| **SEC-EXC-03** | Representative MCP Probing Policy | Protocol Coverage | LOW | **APPROVED** | QA Automation Architect |
| **SEC-EXC-04** | Synthetic Automated Pen-Testing Scope | Audit Methodology | INFORMATIONAL | **APPROVED** | Lead Security Auditor |

---

## 3. Detailed Exception Rationale & Compensating Controls

### 3.1 SEC-EXC-01: Direct DOM Script Execution via `browser_run_code_unsafe`
- **Component:** `@executeautomation/playwright-mcp-server` tool `browser_run_code_unsafe`.
- **Operational Need:** Autonomous agents require dynamic JavaScript evaluation in single-page applications (SPAs) where standard CSS selectors cannot reach shadow DOM, canvas contexts, or complex client-side state.
- **Compensating Controls:**
  1. Sandboxed inside Chromium renderer process running at `Low Integrity Level`.
  2. Zero access to host filesystem, registry, or local process execution.
  3. No Node.js integration inside browser execution context.
  4. Enterprise administrators can disable this tool in `mcp_config.json` when browsing untrusted external websites.

### 3.2 SEC-EXC-02: Interactive Console Output via `PSAvoidUsingWriteHost`
- **Component:** 6 administrative PowerShell scripts and test runners (196 occurrences).
- **Operational Need:** Interactive developer CLI requires colored status lines (`-ForegroundColor Cyan/Green/Red/Yellow`), progress banners, and interactive prompts.
- **Compensating Controls:**
  1. In PowerShell 5.1 and 7+, `Write-Host` writes to the Information Stream (Stream 6), preserving stdout (Stream 1) purity for automation.
  2. Scripts never use `Write-Host` for programmatic function return values.

### 3.3 SEC-EXC-03: Representative Live Probing for MCP Servers
- **Component:** 44 discovered tools across 3 servers.
- **Operational Need:** Release testing must not destroy user browser sessions or execute unwanted network requests.
- **Compensating Controls:**
  1. 100% of tool schemas (44/44) are strictly validated against JSON Schema definitions.
  2. Exactly 3 safe, read-only representative tools (`browser_tabs`, `resolve-library-id`, `list_sessions`) are invoked live to verify end-to-end JSON-RPC protocol health.

### 3.4 SEC-EXC-04: Automated White-Box Penetration Testing Scope
- **Component:** Security verification suite (`tests/Security.Tests.ps1`).
- **Operational Need:** Clarify boundary between synthetic regression tests and external third-party red-teaming.
- **Compensating Controls:**
  1. Automated test suite explicitly exercises junction traversal, path escapes, argument injection, and entropy scanning.
  2. Documentation explicitly disclaims manual external red-team testing to maintain honest audit integrity.

