# REQUEST FOR SECURITY ASSESSMENT (RFP & INQUIRY EMAIL DRAFT)

> **Governance Notice:** This document is a **draft inquiry only**. Do **not** send emails, submit web forms, accept quotations, or appoint any provider without explicit project owner approval.

---

## Draft Inquiry Email

**Subject:** Request for Proposal: Independent Code Review & Security Assessment — Node.js MCP Proxy & PowerShell Toolkit (SEC-EXC-01 / Commit `08c96df`)

Dear [Provider / Security Team Name],

We are seeking an independent cybersecurity assessment for **ANTIGRAVITY SETUP**, a Windows automation and AI-tooling environment manager maintained in `Clerans/NEXVISION-AI-ENGINEERING` (current assessment baseline commit `08c96df04c0b4aa6353d1ee1ee7bce495678b2a1` on branch `Clerans`).

This engagement is a targeted **white-box secure code review, architecture review, and independent security test reproduction** (not a generic web vulnerability scan) intended to satisfy governance finding **`SEC-FIND-04`**.

### Scope Summary
The primary security-critical components are compact and self-contained (~1,200–1,500 lines of primary security logic plus Pester/Node test harnesses):
1. **`scripts/playwright-mcp-safe-proxy.js` (Node.js):**
   - JSON-RPC 2.0 stdin/stdout MCP proxy enforcing a strict 24-tool allowlist and blocking unsafe browser code execution (`browser_run_code_unsafe`).
   - Minimal `ALLOWED_ENV_KEYS` process environment isolation and fail-closed validation of `PATH` / Windows `SystemRoot` / `WINDIR`.
   - Direct `process.execPath` execution of validated `npx-cli.js` (`shell: false` across all paths, zero `npx.cmd`/shell fallback) and bounded child-process tree cleanup.
2. **`verify-setup.ps1` (Windows PowerShell 5.1 & PowerShell 7.x):**
   - Fail-closed parsing and validation of `mcp_config.json` (rejecting missing, 0-byte, malformed, or bypass configurations).
   - Live MCP JSON-RPC protocol probing and reparse-point / junction path boundary checks.
3. **Independent Reproduction:** Re-running and adversarially stress-testing our existing Node.js, Pester security, and PowerShell adversarial controls in an isolated Windows test environment.

### Handover & NDA Readiness
Upon mutual NDA and scope acceptance, we will provide verified offline packages containing full source code, architecture/data-flow diagrams, control matrices, and internal verification baselines (`SEC-EXC-01-EXTERNAL-ASSESSMENT-PACKAGE.zip` and `SEC-EXC-01-SUPPLEMENTAL-EVIDENCE-08c96df.zip`)—with zero production credentials or live external systems in scope.

### Questions for Your Proposal
1. **Engagement Classification & Scope:** Would you classify your proposed service as a Source-Code Audit, Penetration Test, Security Architecture Review, or a combined assessment?
2. **Relevant Experience:** Please share examples of prior work involving Node.js process isolation (`child_process`), Windows/PowerShell security, or MCP / JSON-RPC protocol reviews.
3. **Methodology & Deliverables:** Do you provide a signed independent report, findings register with reproduction PoCs, and one round of remediation retesting?
4. **Team Independence & Credentials:** Can the assigned assessor confirm independence from our project team and provide relevant certifications or public research links?
5. **Estimated Effort, Timeline & Pricing:** Please provide an estimated duration (e.g., auditor-days/weeks), earliest availability for remote execution, and a fixed-price or hourly range (including any open-source or small-scope discounts).

Thank you for your time. Please reply or let us know your preferred intake process for a brief scoping call.

Sincerely,  
[Owner Name]  
[Role / Organization]  
[Contact Email]
