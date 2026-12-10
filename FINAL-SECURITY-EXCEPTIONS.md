# FINAL SECURITY EXCEPTIONS — ANTIGRAVITY SETUP V2.1.3.2.4
## FORMAL SECURITY EXCEPTIONS, RESIDUAL RISK & GOVERNANCE REGISTER

- **Project:** Google Antigravity Setup Toolkit
- **Target Release:** `2.1.3.2.4` (Master Engineering Edition)
- **Effective Date:** `2026-11-29`
- **Lead Security Architect:** DevSecOps Architect & Application Security Engineer
- **Status:** **DOCUMENTED WITH COMPENSATING GOVERNANCE & OWNER DISCLOSURE**

---

## 1. Exception & Residual Risk Governance Policy

Any capability that introduces elevated privilege, deviates from strict linter baselines, or narrows verification coverage is documented transparently with exact source attribution, factual technical behavior, compensating controls, and explicit scope limits.

---

## 2. Registered Exceptions

| Exception ID | Target Component | Threat / Governance Category | Severity | Current Status | Owner / Approver |
| :--- | :--- | :--- | :---: | :---: | :--- |
| **SEC-EXC-01** | `browser_run_code_unsafe` (`@playwright/mcp@0.0.82`) | Host Node.js Server RCE-Equivalent Tool Exposure | **HIGH** | **OPEN — PENDING EXPLICIT OWNER RISK ACCEPTANCE OR CONTROL REMEDIATION** | Release Owner / Security Approver |
| **SEC-EXC-02** | `PSAvoidUsingWriteHost` (`196` occurrences across 8 scripts) | Console Stream Output | INFORMATIONAL | **APPROVED** (`FINAL-ANALYZER-EXCEPTIONS.json`) | Lead PowerShell Architect |
| **SEC-EXC-03** | Representative MCP Live Probing (`13/44` probed; `31/44` schema-only) | Protocol Test Coverage Scope | LOW | **APPROVED** (`FINAL-MCP-VERIFICATION-MATRIX.json`) | QA Automation Architect |
| **SEC-EXC-04** | White-Box Security Verification Scope (No External Black-Box Pen Test) | Audit Methodology Boundary | INFORMATIONAL | **DOCUMENTED** (`FINAL-SECURITY-AUDIT.md`) | Independent Certification Reviewer |

---

## 3. Detailed Exception & Residual Risk Rationales

### 3.1 SEC-EXC-01: Playwright `browser_run_code_unsafe` (`@playwright/mcp@0.0.82`)
- **Actual Execution Boundary (Corrected):** Upstream schema (`browser_run_code_unsafe.json`) specifies: *"Unsafe: executes arbitrary JavaScript in the Playwright server process and is RCE-equivalent."* Execution occurs directly inside the **host Node.js Playwright MCP server process** (not merely inside the Chromium browser renderer DOM), and accepts a workspace-relative `filename` parameter.
- **Requirement Necessity:** **Not required** for standard UI interactions (`browser_click`, `browser_snapshot`, `browser_type`, `browser_evaluate` suffice for ordinary page actions and in-page JS). Retained upstream in `@playwright/mcp@0.0.82` strictly as an optional escape hatch.
- **Default Exposure Observation:** Frozen installer `1-install-global.ps1` (line 644) writes `args = @('-y', '@playwright/mcp@0.0.82')` into `mcp_config.json` without tool-filtering flags, exposing this tool by default. Because V2.1.3.2.4 payload scripts are frozen in `SHA256SUMS.txt`, removing it by default is deferred to post-V2.1.3.2.4 maintenance.
- **Compensating Controls & Enforced-Code Findings (`FINAL-SEC-EXC-01-REVIEW.md`):**
  1. Never invoked in automated toolkit tests or MCP verification probes (`FINAL-MCP-VERIFICATION-MATRIX.json` exempts it).
  2. **Not enforced in code:** Neither frozen `1-install-global.ps1` nor `@playwright/mcp@0.0.82` enforces interactive user confirmation, and `@playwright/mcp@0.0.82` (`coreBundle.js` line 69421) unconditionally exposes `capability: "core"` tools (`--caps` only adds optional capabilities and cannot disable `browser_run_code_unsafe`).
  3. **Status:** Remains **OPEN (pending explicit owner risk acceptance)**; immediate local mitigation requires Antigravity IDE / MCP client tool-policy blocking or removing Playwright from `mcp_config.json`, while code-level remediation is scoped to a separately versioned post-V2.1.3.2.4 release.

### 3.2 SEC-EXC-02: `PSAvoidUsingWriteHost` (`196` Instances)
- **Component:** 8 approved PowerShell scripts (`1-install-global.ps1`: 10, `2-apply-to-project.ps1`: 36, `3-uninstall.ps1`: 30, `package-release.ps1`: 37, `verify-setup.ps1`: 16, `tests/Run-ScriptAnalyzer.ps1`: 19, `tests/Run-Tests.ps1`: 21, `tests/Test-ReleaseIntegrity.ps1`: 27).
- **Rationale & Verification:** Verified 196/196 against `FINAL-ANALYZER-EXCEPTIONS.json` in `logs/final-psscriptanalyzer-evidence.json` (`0` errors, `0` new/unexcused warnings). Used strictly for ANSI terminal UI logging (Stream 6), keeping stdout pipelines clean.

### 3.3 SEC-EXC-03: Representative MCP Probing (`13` Live Probes / `31` Schema-Only)
- **Scope:** Out of `44` discovered tools across 3 MCP servers, **13** non-destructive representative tools were executed live (Playwright `9`, Context7 `2`, ScraplingServer `2`) and verified in `FINAL-MCP-VERIFICATION-MATRIX.json`.
- **Rationale:** Remaining `31` tools require live third-party websites, active interactive DOM forms/dialogs, or involve high-privilege execution (`browser_run_code_unsafe`). All `44` passed Level 4 JSON Schema validation, while `31` are explicitly recorded as **schema-validated only (not live-tested)**.

### 3.4 SEC-EXC-04: Security Verification Methodology Boundary
- **Scope:** Security verification comprises PowerShell AST parsing, PSScriptAnalyzer `1.25.0`, regex credential scanning, and the `16` Pester assertions in `tests/Security.Tests.ps1` (run on PS 5.1 and PS 7.4.6). Independent external penetration testing was not executed and is never claimed.
