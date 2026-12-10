# SEC-EXC-01 PROVIDER-SPECIFIC OUTREACH DRAFTS

> **GOVERNANCE LOCK:** These inquiry emails are **DRAFTS ONLY**. Do **not** send emails, submit contact forms, attach protected assessment packages, or agree to terms without explicit owner approval. Confidentiality/NDA and technical screening (`TECHNICAL-SCREENING-QUESTIONNAIRE.md`) must precede sharing `SEC-EXC-01-EXTERNAL-ASSESSMENT-PACKAGE.zip`, `SEC-EXC-01-SUPPLEMENTAL-EVIDENCE-08c96df.zip`, or `antigravity-setup-v2.1.3.2.6-master.zip`.

---

## Standard Common Core Referenced in Every Inquiry

- **Project:** ANTIGRAVITY SETUP (`Clerans/NEXVISION-AI-ENGINEERING`, branch `Clerans`, baseline commit `08c96df04c0b4aa6353d1ee1ee7bce495678b2a1`).
- **Technical Stack:** Node.js (`scripts/playwright-mcp-safe-proxy.js`), Model Context Protocol (MCP) / JSON-RPC 2.0 stdio transport, Windows PowerShell 5.1 & PowerShell 7.x (`verify-setup.ps1`, `tests/Security.Tests.ps1`), Pester test harnesses.
- **Remediation & Verification History:** Internal findings `SEC-FIND-01` (env isolation), `SEC-FIND-02` (fail-closed `mcp_config.json`), and `SEC-FIND-03` (direct shell-free `npx-cli.js` execution + bounded child-tree cleanup) have been remediated and internally verified (97/97 dual-runtime PowerShell suites, 26/26 Pester security tests, 36/36 adversarial tests, 25/25 live MCP probes, 5/5 GitHub Actions CI jobs). **`SEC-FIND-04`** remains open: an **independent external security assessment** is mandatory before `SEC-EXC-01` can be evaluated for closure.
- **Standardized Request:** Quote **3 auditor-days (Focused: Priority security review)**, **5 auditor-days (Standard: Source audit + dynamic testing)**, and **8 auditor-days (Comprehensive: Expanded audit + independent reproduction)**. Require itemized details for fixed price, currency, **taxes**, daily/hourly rates, auditor seniority, delivery timeline, **retest cost** (1 remediation retest cycle), **report format** (signed final report declaring Source-Code Audit vs. Pentest vs. Architecture Review vs. Combined), NDA availability, and **payment milestones**, plus written answers to Q1–Q12 (`TECHNICAL-SCREENING-QUESTIONNAIRE.md`).

---

## 1. Trail of Bits (`info@trailofbits.com` / `https://www.trailofbits.com/contact`)

**Subject:** Security Assessment RFP — Independent White-Box Review & MCP Proxy Verification (`SEC-FIND-04` / `08c96df`)

Dear Trail of Bits Software Assurance Team,

We are preparing an independent cybersecurity assessment for **ANTIGRAVITY SETUP**, a Windows-oriented developer-environment provisioning and AI-tooling safety toolkit (`Clerans/NEXVISION-AI-ENGINEERING`, branch `Clerans`, baseline commit `08c96df04c0b4aa6353d1ee1ee7bce495678b2a1`). Given Trail of Bits' public MCP security research and work on `mcp-context-protector`, we would value a proposal for an independent third-party review.

Internal findings (`SEC-FIND-01` environment isolation, `SEC-FIND-02` fail-closed MCP config parsing, and `SEC-FIND-03` shell-free `npx-cli.js` child-process execution and cleanup) have been remediated and verified internally, leaving **`SEC-FIND-04 — Independent Security Assessment Required`** open. Specifically, we request:
- **White-box source-code security review** of `scripts/playwright-mcp-safe-proxy.js`, `verify-setup.ps1`, `tests/Security.Tests.ps1`, and the `6c9835a..08c96df` diff.
- **MCP & JSON-RPC 2.0 assessment** of the 24-tool allowlist, schema validation, and unsafe tool blocking (`browser_run_code_unsafe`).
- **Windows PowerShell 5.1/7.x & Node.js process-isolation review** (`shell: false`, `ALLOWED_ENV_KEYS`, `findNpxCliScript()`, bounded `taskkill`/graceful shutdown).
- **Isolated Windows dynamic testing**, a **signed final assessment report** clarifying engagement classification, and **1 remediation retest cycle**.

For comparability across candidates, please provide itemized fixed/rate quotations for **3 auditor-days (Focused)**, **5 auditor-days (Standard)**, and **8 auditor-days (Comprehensive)**, state whether **1 retest cycle** and the signed report are included, and answer our 12 technical screening questions (we will withhold offline source/evidence packages until screening and mutual NDA are finalized via SendSafely/PGP).

Sincerely,  
[Owner Name] | [Role / Organization] | [Contact Email]

---

## 2. 7ASecurity (`sales@7asecurity.com` / `https://7asecurity.com/#contact`)

**Subject:** RFP: Independent White-Box Source Review & Dynamic Assessment — Node.js MCP Proxy & PowerShell Toolkit (`SEC-FIND-04`)

Dear 7ASecurity Team,

We are seeking an independent cybersecurity assessment for **ANTIGRAVITY SETUP** (`Clerans/NEXVISION-AI-ENGINEERING`, branch `Clerans`, baseline commit `08c96df04c0b4aa6353d1ee1ee7bce495678b2a1`), a Windows automation toolkit combining PowerShell 5.1/7.x, Node.js, and Model Context Protocol (MCP) tooling. We shortlisted 7ASecurity based on your ISO 27001 / SOC 2 posture and experience auditing JavaScript desktop/CLI applications and open-source software.

Although internal remediation and verification of `SEC-FIND-01` (env allowlisting), `SEC-FIND-02` (fail-closed JSON configuration), and `SEC-FIND-03` (shell-free direct `npx-cli.js` process spawning and cleanup) are complete, governance gate **`SEC-FIND-04`** requires independent external assurance. We are requesting:
- **White-box code review** of `scripts/playwright-mcp-safe-proxy.js`, `verify-setup.ps1`, `tests/Security.Tests.ps1`, and commits `6c9835a..08c96df`.
- **MCP & JSON-RPC 2.0 trust-boundary assessment**, **Windows PowerShell 5.1/7.x security review**, and **Node.js `child_process` isolation & lifecycle review**.
- **Isolated Windows dynamic testing** reproducing controls independently, a **signed final report** (stating Source-Code Audit vs. Pentest vs. Combined), and **1 remediation retest cycle**.

Please share fixed-price/daily-rate quotes for **3 auditor-days**, **5 auditor-days**, and **8 auditor-days** (noting NDA process, lead auditor seniority, open-source applicability if any, and retest inclusion) along with brief written replies to our 12-question technical screening questionnaire. Verified offline evidence packages will follow NDA and screening.

Sincerely,  
[Owner Name] | [Role / Organization] | [Contact Email]

---

## 3. Radically Open Security (`info@radicallyopensecurity.com`)

**Subject:** Security Assessment Quote Request — Open Toolkit Code Review, Node.js Process Isolation & PowerShell (`SEC-FIND-04`)

Dear Radically Open Security Team,

We are procuring an independent external security assessment for **ANTIGRAVITY SETUP** (`Clerans/NEXVISION-AI-ENGINEERING`, branch `Clerans`, commit `08c96df04c0b4aa6353d1ee1ee7bce495678b2a1`), a Windows PowerShell 5.1/7.x and Node.js toolkit wrapping Playwright MCP via a local JSON-RPC 2.0 safe proxy.

Our internal engineering team remediated and internally verified `SEC-FIND-01` (minimal env allowlist), `SEC-FIND-02` (fail-closed configuration checks), and `SEC-FIND-03` (shell-free `npx-cli.js` execution and bounded child-process cleanup). Governance finding **`SEC-FIND-04`** now mandates independent verification before release approval. Scope comprises:
- **White-box source-code security review** of `scripts/playwright-mcp-safe-proxy.js`, `verify-setup.ps1`, `tests/Security.Tests.ps1`, and the `6c9835a..08c96df` changes.
- **MCP / JSON-RPC 2.0**, **Windows PowerShell 5.1/7.x**, and **Node.js process isolation / lifecycle** evaluation.
- **Independent isolated Windows dynamic testing**, a **signed findings report** declaring engagement type, and **1 remediation retest cycle**.

Could you provide comparative quotes for **3 auditor-days**, **5 auditor-days**, and **8 auditor-days**, clarify retest and report pricing, confirm non-profit / open-source rate applicability, and complete our short 12-point technical screening (especially Windows PowerShell and MCP experience)? No source archives will be transmitted prior to NDA/PGP confirmation.

Sincerely,  
[Owner Name] | [Role / Organization] | [Contact Email]

---

## 4. Doyensec (`info@doyensec.com`)

**Subject:** RFP: Node.js Process Isolation, MCP Proxy & PowerShell Independent Security Audit (`SEC-FIND-04` / `08c96df`)

Dear Doyensec Team,

Given Doyensec's deep expertise in Node.js process isolation, IPC boundaries, and desktop runtime security, we would like to request a proposal for an independent security assessment of **ANTIGRAVITY SETUP** (`Clerans/NEXVISION-AI-ENGINEERING`, branch `Clerans`, commit `08c96df04c0b4aa6353d1ee1ee7bce495678b2a1`).

The target components implement a security boundary on Windows combining Node.js (`scripts/playwright-mcp-safe-proxy.js` JSON-RPC 2.0 proxy enforcing a 24-tool allowlist, environment allowlisting, direct `npx-cli.js` execution with `shell: false`, and child-tree cleanup) and PowerShell 5.1/7.x (`verify-setup.ps1`, `tests/Security.Tests.ps1`). Following internal remediation of `SEC-FIND-01` through `SEC-FIND-03`, **`SEC-FIND-04`** requires independent third-party evaluation:
- **White-box source-code audit** (`scripts/playwright-mcp-safe-proxy.js`, `verify-setup.ps1`, `tests/Security.Tests.ps1`, diff `6c9835a..08c96df`).
- **Process isolation, child-process lifecycle, MCP/JSON-RPC 2.0, and Windows PowerShell 5.1/7.x** security review.
- **Isolated Windows dynamic adversarial testing**, a **signed findings report**, and **1 remediation retest cycle**.

Please provide quotations scoped at **3 auditor-days**, **5 auditor-days**, and **8 auditor-days**, specify assigned auditor seniority and retest terms, and answer our 12 technical screening questions (notably covering Windows PowerShell and MCP protocols). All evidence packages remain withheld pending mutual NDA.

Sincerely,  
[Owner Name] | [Role / Organization] | [Contact Email]

---

## 5. Zealynx Security (`contact@zealynx.io` / `https://zealynx.io/` Quote Intake)

**Subject:** Quotation & Technical Screening Request — MCP Proxy, Node.js Isolation & Windows PowerShell Audit (`SEC-FIND-04`)

Dear Zealynx Security Team,

We are inviting Zealynx Security to submit a proposal for an independent cybersecurity assessment of **ANTIGRAVITY SETUP** (`Clerans/NEXVISION-AI-ENGINEERING`, branch `Clerans`, commit `08c96df04c0b4aa6353d1ee1ee7bce495678b2a1`), specifically focusing on our local Playwright Model Context Protocol (MCP) safe proxy and Windows setup validation suite.

While `SEC-FIND-01` (env isolation), `SEC-FIND-02` (fail-closed config checks), and `SEC-FIND-03` (shell-free direct `npx-cli.js` execution and child-tree cleanup) are internally remediated and verified, **`SEC-FIND-04`** requires an independent assessment before release sign-off. The standardized scope covers:
- **White-box source review** of `scripts/playwright-mcp-safe-proxy.js`, `verify-setup.ps1`, `tests/Security.Tests.ps1`, and commit delta `6c9835a..08c96df`.
- **MCP / JSON-RPC 2.0 tool-allowlist review**, **Node.js `child_process` isolation**, and **Windows PowerShell 5.1/7.x config/path validation**.
- **Independent dynamic testing on isolated Windows**, a **signed findings report** specifying assessment type, and **1 remediation retest cycle**.

Because your site emphasizes Web3 and AI/MCP systems, we kindly ask for written confirmation of your **Windows PowerShell and Node.js OS-process isolation** capabilities alongside our 12 screening questions, plus comparative pricing for **3 auditor-days**, **5 auditor-days**, and **8 auditor-days** (and how any Founder Sprint / fixed-scope options map to this scope and retest). Source archives will follow NDA and screening approval.

Sincerely,  
[Owner Name] | [Role / Organization] | [Contact Email]

---

## 6. TechCERT (`services@techcert.lk`, `info@techcert.lk`) — Sri Lankan Comparison

**Subject:** RFP: Independent Secure Code Review & Technical Assessment — PowerShell & Node.js MCP Proxy (`SEC-FIND-04`)

Dear TechCERT Advisory & Security Assessment Team,

We are seeking a quotation from TechCERT for an independent security assessment of **ANTIGRAVITY SETUP** (`Clerans/NEXVISION-AI-ENGINEERING`, branch `Clerans`, baseline commit `08c96df04c0b4aa6353d1ee1ee7bce495678b2a1`), a Windows automation and AI-tooling environment provisioning toolkit using PowerShell 5.1/7.x, Node.js, and Model Context Protocol (MCP) stdio proxies.

Internal remediation of `SEC-FIND-01` through `SEC-FIND-03` has passed automated CI and regression suites, and **`SEC-FIND-04`** requires an external, independent security assessment (specifically white-box code review and dynamic verification rather than generic automated scanning). Standardized scope:
- **White-box source-code security review:** `scripts/playwright-mcp-safe-proxy.js`, `verify-setup.ps1`, `tests/Security.Tests.ps1`, and `6c9835a..08c96df`.
- **MCP & JSON-RPC 2.0 validation**, **Node.js `child_process` isolation/cleanup**, and **Windows PowerShell 5.1/7.x fail-closed security review**.
- **Isolated Windows dynamic testing**, a **signed findings report** declaring engagement type, and **1 remediation retest cycle**.

Please share fixed-price and daily-rate options (USD/LKR) for **3 auditor-days**, **5 auditor-days**, and **8 auditor-days**, including reviewer credentials and written responses to our 12-question technical screening questionnaire (specifically confirming experience with Node.js process isolation, Windows PowerShell auditing, and JSON-RPC/MCP). Evidence packages will only be shared after screening and NDA execution.

Sincerely,  
[Owner Name] | [Role / Organization] | [Contact Email]

---

## 7. CryptoGen (`info@crypto-gen.com`) — Sri Lankan Comparison

**Subject:** RFP: Independent White-Box Code Review & Dynamic Security Assessment — Node.js MCP Proxy & PowerShell (`SEC-FIND-04`)

Dear CryptoGen Security Team,

We invite CryptoGen to quote on an independent external security assessment for **ANTIGRAVITY SETUP** (`Clerans/NEXVISION-AI-ENGINEERING`, branch `Clerans`, baseline commit `08c96df04c0b4aa6353d1ee1ee7bce495678b2a1`) under security governance finding **`SEC-FIND-04`**.

This engagement evaluates our internally remediated controls (`SEC-FIND-01` env isolation, `SEC-FIND-02` fail-closed MCP config, `SEC-FIND-03` shell-free Node.js process execution and child-tree cleanup) and is explicitly a **white-box source-code audit + isolated dynamic verification** rather than a network/web VAPT scan. Scope includes:
- **Source-code review** of `scripts/playwright-mcp-safe-proxy.js`, `verify-setup.ps1`, `tests/Security.Tests.ps1`, and commit changes `6c9835a..08c96df`.
- **Node.js process isolation & cleanup**, **Windows PowerShell 5.1/7.x**, and **MCP / JSON-RPC 2.0 allowlist review**.
- **Isolated Windows dynamic reproduction**, a **signed assessment report** clarifying engagement type, and **1 remediation retest cycle**.

Please submit itemized quotations for **3 auditor-days**, **5 auditor-days**, and **8 auditor-days**, state retest and executive-report pricing, describe reviewer certifications/seniority, and provide written answers to our 12 technical screening questions. Assessment packages will be provided strictly under NDA following screening.

Sincerely,  
[Owner Name] | [Role / Organization] | [Contact Email]
