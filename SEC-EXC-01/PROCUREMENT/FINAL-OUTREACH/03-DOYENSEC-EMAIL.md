# 03 — Doyensec Inquiry Draft (`NOT SENT`)

- **To:** `info@doyensec.com` *(official website: `https://doyensec.com/`)*
- **Subject:** `Request for Independent Application Security Assessment — ANTIGRAVITY SETUP`
- **Communication Stage / Dispatch Status:** `REVIEWED` / `NOT SENT`

---

```text
Subject: Request for Independent Application Security Assessment — ANTIGRAVITY SETUP

Dear Doyensec Team,

We are reaching out to invite Doyensec to submit a proposal for an independent white-box application security assessment of ANTIGRAVITY SETUP. Given Doyensec's deep technical leadership in Node.js process isolation, IPC security, runtime sandboxing, and JavaScript application security reviews, your perspective on our execution boundary is directly aligned with our technical risk profile.

## Project Overview

ANTIGRAVITY SETUP is a Windows-oriented automation and environment-provisioning toolkit utilizing:
- Windows PowerShell 5.1 and PowerShell 7.x
- Node.js
- Model Context Protocol (MCP) integrations
- JSON-RPC 2.0 communication
- A local Playwright MCP security proxy
- Project provisioning, integrity verification, and lifecycle management

## Source Baseline

- Repository: Clerans/NEXVISION-AI-ENGINEERING
- Branch: Clerans
- Current Remediation HEAD: 08c96df04c0b4aa6353d1ee1ee7bce495678b2a1

## Current Security Context

We have completed internal remediation and regression checks for three findings, while the fourth finding requires third-party assurance:
- SEC-FIND-01: Environment isolation — internally remediated and verified.
- SEC-FIND-02: Fail-closed configuration — internally remediated and verified.
- SEC-FIND-03: Process execution and cleanup — internally remediated and verified.
- SEC-FIND-04: Independent security assessment — pending.

These first three items represent internal verification results awaiting independent evaluation and must not be treated as externally certified controls.

## Requested Assessment Scope

We are requesting an independent white-box security assessment covering:
1. Source-code security review
2. Node.js child-process isolation
3. Windows PowerShell security
4. MCP and JSON-RPC 2.0 security
5. Environment-variable isolation
6. Configuration validation and fail-closed behaviour
7. Shell-free execution and executable resolution
8. Graceful and forced process termination
9. Tool allowlisting and unsafe execution restrictions
10. Isolated dynamic security testing

## Engagement Options & Quotation Request

Please provide comparative pricing and scheduling across these three options:

| Option | Auditor-Days |
|---|---:|
| Focused | 3 |
| Standard | 5 |
| Comprehensive | 8 |

Please also specify:
- Fixed-price quotation and daily/hourly rates
- Auditor seniority and qualifications
- Estimated delivery timeline
- Technical methodology
- Delivery of a signed final assessment report
- One remediation retest cycle
- NDA availability
- Taxes and payment terms
- Confirmation of your experience with Node.js process security, Windows PowerShell, MCP, and JSON-RPC 2.0

## Confidentiality & Evidence Transfer

No source files, internal security reports, ZIP packages, frozen archives, credentials, tokens, or private configuration files are attached to this inquiry. This initial inquiry involves no financial or contractual commitment. Confidential technical evidence packages will only be considered over a mutually agreed encrypted transfer mechanism after technical screening, reviewer independence verification, mutual NDA execution, and explicit owner authorization.

We look forward to your reply regarding scoping and availability.

Sincerely,

MICHAEL CLERANS
FOUNDER
NEXVISION TECHNOLOGIES (PVT) LTD
Email: cleranspc@gmail.com
```
