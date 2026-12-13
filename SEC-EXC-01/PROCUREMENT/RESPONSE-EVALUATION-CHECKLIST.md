# SEC-EXC-01 TECHNICAL SCREENING & RESPONSE EVALUATION CHECKLIST (PHASE E)

- **Aligned Questionnaire:** `SEC-EXC-01/PROCUREMENT/TECHNICAL-SCREENING-QUESTIONNAIRE.md` (Q1–Q12)
- **Evidence Rule:** Unknown capabilities must remain `NOT EVIDENCED`. Keep historical pre-outreach research strictly separate from actual provider responses. Never award technical points without verifiable written evidence.
- **Current State:** `AWAITING PROVIDER RESPONSE` (`2` dispatches `SENT — VERIFIED`; `0` acknowledgements; `0` substantive responses; `0/13` criteria confirmed)

---

## 0. Phase D — Windows, PowerShell, Node.js & MCP Deep-Screening Gates

| Domain | Required Verification Areas | Trail of Bits | 7ASecurity |
|---|---|---|---|
| **Windows Security** | Windows process execution; Child-process env isolation; PowerShell 5.1 & 7 compatibility; Windows path & executable resolution; Process termination & cleanup; Windows privilege boundaries | `NOT EVIDENCED` | `NOT EVIDENCED` |
| **Node.js Security** | `child_process` security; Environment-variable sanitization; Executable resolution; Process lifecycle handling; Shell execution risks; IPC boundaries; Error handling & fail-closed behavior | `NOT EVIDENCED` | `NOT EVIDENCED` |
| **MCP Security** | MCP server trust boundaries; Tool execution authorization; Unsafe tool invocation; Configuration validation; Input validation; Credential exposure; Process isolation | `NOT EVIDENCED` | `NOT EVIDENCED` |

---

## 1. Trail of Bits — 13-Criterion Evaluation Matrix (`SENT — VERIFIED — AWAITING RESPONSE`)

| # | Screening Area | Actual Provider Response | Supporting Evidence | Evidence Source | Verification Status | Score, if Justified | Confidence | Outstanding Questions |
|---:|---|---|---|---|---|---|---|---|
| 1 | MCP security assessment experience | `AWAITING RESPONSE` | `NONE` | `PENDING` | `NOT EVIDENCED` | `NOT EVIDENCED` | `UNCONFIRMED` | Confirm scope applicability for Playwright stdio proxy & JSON-RPC |
| 2 | Node.js security expertise | `AWAITING RESPONSE` | `NONE` | `PENDING` | `NOT EVIDENCED` | `NOT EVIDENCED` | `UNCONFIRMED` | Confirm assigned Node.js auditor background |
| 3 | Windows process isolation | `AWAITING RESPONSE` | `NONE` | `PENDING` | `NOT EVIDENCED` | `NOT EVIDENCED` | `UNCONFIRMED` | Confirm `CreateProcess` / Windows isolation review track record |
| 4 | PowerShell security testing | `AWAITING RESPONSE` | `NONE` | `PENDING` | `NOT EVIDENCED` | `NOT EVIDENCED` | `UNCONFIRMED` | Explicitly verify Windows PowerShell 5.1 & 7.x expertise |
| 5 | Environment-variable sanitization | `AWAITING RESPONSE` | `NONE` | `PENDING` | `NOT EVIDENCED` | `NOT EVIDENCED` | `UNCONFIRMED` | Confirm reproduction of `ALLOWED_ENV_KEYS` / secret stripping |
| 6 | IPC and child-process security | `AWAITING RESPONSE` | `NONE` | `PENDING` | `NOT EVIDENCED` | `NOT EVIDENCED` | `UNCONFIRMED` | Confirm `child_process` (`shell: false`, `npx-cli.js`) review |
| 7 | Process lifecycle & cleanup testing | `AWAITING RESPONSE` | `NONE` | `PENDING` | `NOT EVIDENCED` | `NOT EVIDENCED` | `UNCONFIRMED` | Confirm graceful shutdown & forced `taskkill` tree testing |
| 8 | Cross-platform testing | `AWAITING RESPONSE` | `NONE` | `PENDING` | `NOT EVIDENCED` | `NOT EVIDENCED` | `UNCONFIRMED` | Confirm isolated Windows VM + PS 5.1/7.x + Node.js lab |
| 9 | Source-code review methodology | `AWAITING RESPONSE` | `NONE` | `PENDING` | `NOT EVIDENCED` | `NOT EVIDENCED` | `UNCONFIRMED` | Confirm line-by-line review of `scripts/`, `verify-setup.ps1`, `Security.Tests.ps1` |
| 10 | Dynamic testing methodology | `AWAITING RESPONSE` | `NONE` | `PENDING` | `NOT EVIDENCED` | `NOT EVIDENCED` | `UNCONFIRMED` | Confirm adversarial reproduction steps in isolated testbed |
| 11 | Reviewer qualifications | `AWAITING RESPONSE` | `NONE` | `PENDING` | `NOT EVIDENCED` | `NOT EVIDENCED` | `UNCONFIRMED` | Request named reviewer credentials & COI disclosure |
| 12 | Signed report deliverables | `AWAITING RESPONSE` | `NONE` | `PENDING` | `NOT EVIDENCED` | `NOT EVIDENCED` | `UNCONFIRMED` | Confirm signed final opinion + engagement classification |
| 13 | Remediation retest capability | `AWAITING RESPONSE` | `NONE` | `PENDING` | `NOT EVIDENCED` | `NOT EVIDENCED` | `UNCONFIRMED` | Confirm 1 retest cycle inclusion/pricing |

---

## 2. 7ASecurity — 13-Criterion Evaluation Matrix (`SENT — VERIFIED — AWAITING RESPONSE`)

| # | Screening Area | Actual Provider Response | Supporting Evidence | Evidence Source | Verification Status | Score, if Justified | Confidence | Outstanding Questions |
|---:|---|---|---|---|---|---|---|---|
| 1 | MCP security assessment experience | `AWAITING RESPONSE` | `NONE` | `PENDING` | `NOT EVIDENCED` | `NOT EVIDENCED` | `UNCONFIRMED` | Confirm prior MCP / AI-agent tool-proxy audit experience |
| 2 | Node.js security expertise | `AWAITING RESPONSE` | `NONE` | `PENDING` | `NOT EVIDENCED` | `NOT EVIDENCED` | `UNCONFIRMED` | Confirm JS desktop/Node.js code review scope depth |
| 3 | Windows process isolation | `AWAITING RESPONSE` | `NONE` | `PENDING` | `NOT EVIDENCED` | `NOT EVIDENCED` | `UNCONFIRMED` | Confirm Windows OS process-isolation testing experience |
| 4 | PowerShell security testing | `AWAITING RESPONSE` | `NONE` | `PENDING` | `NOT EVIDENCED` | `NOT EVIDENCED` | `UNCONFIRMED` | Explicitly verify Windows PowerShell 5.1 & 7.x expertise |
| 5 | Environment-variable sanitization | `AWAITING RESPONSE` | `NONE` | `PENDING` | `NOT EVIDENCED` | `NOT EVIDENCED` | `UNCONFIRMED` | Confirm reproduction of `ALLOWED_ENV_KEYS` / missing `PATH`/`SystemRoot` |
| 6 | IPC and child-process security | `AWAITING RESPONSE` | `NONE` | `PENDING` | `NOT EVIDENCED` | `NOT EVIDENCED` | `UNCONFIRMED` | Confirm `child_process` (`shell: false`, `npx-cli.js`) review |
| 7 | Process lifecycle & cleanup testing | `AWAITING RESPONSE` | `NONE` | `PENDING` | `NOT EVIDENCED` | `NOT EVIDENCED` | `UNCONFIRMED` | Confirm bounded child-tree termination & orphan verification |
| 8 | Cross-platform testing | `AWAITING RESPONSE` | `NONE` | `PENDING` | `NOT EVIDENCED` | `NOT EVIDENCED` | `UNCONFIRMED` | Confirm isolated Windows VM + PS 5.1/7.x + Node.js lab |
| 9 | Source-code review methodology | `AWAITING RESPONSE` | `NONE` | `PENDING` | `NOT EVIDENCED` | `NOT EVIDENCED` | `UNCONFIRMED` | Confirm manual code review of `scripts/`, `verify-setup.ps1`, `Security.Tests.ps1` |
| 10 | Dynamic testing methodology | `AWAITING RESPONSE` | `NONE` | `PENDING` | `NOT EVIDENCED` | `NOT EVIDENCED` | `UNCONFIRMED` | Confirm dynamic adversarial JSON-RPC & config fail-closed testing |
| 11 | Reviewer qualifications | `AWAITING RESPONSE` | `NONE` | `PENDING` | `NOT EVIDENCED` | `NOT EVIDENCED` | `UNCONFIRMED` | Request named reviewer credentials & COI disclosure |
| 12 | Signed report deliverables | `AWAITING RESPONSE` | `NONE` | `PENDING` | `NOT EVIDENCED` | `NOT EVIDENCED` | `UNCONFIRMED` | Confirm signed final opinion + engagement classification |
| 13 | Remediation retest capability | `AWAITING RESPONSE` | `NONE` | `PENDING` | `NOT EVIDENCED` | `NOT EVIDENCED` | `UNCONFIRMED` | Confirm 1 retest cycle terms/pricing |
