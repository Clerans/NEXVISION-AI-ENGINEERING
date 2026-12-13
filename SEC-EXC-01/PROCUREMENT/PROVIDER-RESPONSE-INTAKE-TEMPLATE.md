# SEC-EXC-01 PROVIDER RESPONSE INTAKE TEMPLATE

- **Purpose:** Single reusable intake template for evaluating actual incoming provider responses identically across **Trail of Bits** and **7ASecurity** (without modifying historical scores or fabricating correspondence).
- **Record Scope:** Complete one separate copy of this template per provider. Never combine Trail of Bits and 7ASecurity evidence, timestamps, quotations, or findings in a single record.
- **Non-Substitution Rules (apply to every field):**
  - `PROVIDER CLAIM` is never promoted to `VERIFIED` without independent corroboration.
  - Missing or unanswered information is recorded `NOT EVIDENCED`, never as a pass or partial pass.
  - An acknowledgement is receipt only — never technical approval or screening completion.
  - A quotation is commercial data only — never an appointment, award, or authorization to spend.
  - An NDA template, draft, or copy under legal review is never an executed NDA.
  - Internal remediation or provider self-testing is never independent validation.
- **Mandatory Distinction Labels (Use on Every Evaluated Item):**
  - `VERIFIED` — Independently corroborated by primary documentation, reproducible proof, or verifiable artifact.
  - `PROVIDER CLAIM` — Stated by the provider in correspondence/proposal, not yet independently corroborated.
  - `NOT EVIDENCED` — Required capability, qualification, or term not supported by supplied evidence.
  - `PENDING VERIFICATION` — Evidence received and queued for technical/legal verification.
  - `NOT APPLICABLE` — Criterion does not apply (requires brief justification).
- **Legacy Status Transcription (owner-approved):** Owner-approved policy: legacy labels `NOT CONFIRMED` / `NOT VERIFIED` are normalized to `NOT EVIDENCED` in active operational records and transcribed into this record as `NOT EVIDENCED`; historical reports and registers remain verbatim and are never rewritten. Normalization changes the label only and never the underlying evaluation result: a `PROVIDER CLAIM` is not verified evidence, missing evidence is never a pass (`NOT EVIDENCED` is not `PASS` or `VERIFIED`), and `VERIFIED` requires positive written evidence.

---

## 1. Provider Identification
- **Provider Name:** `[Trail of Bits / 7ASecurity]`
- **Primary Contact Channel:** `[Official Portal / Email]`
- **Dispatch Reference (this provider only):** `[Trail of Bits: submissionGuid: 9790f0b2-32be-41e1-bd9b-5b0d8bd05136 / 7ASecurity: Gmail sent message, 2026-12-12 10:17 PM (record time zone)]`
- **Intake Date:** `[YYYY-MM-DD]`

## 2. Original Correspondence Metadata
- **Sender Name & Email:** `[...]`
- **Recipient Email:** `[cleranspc@gmail.com]`
- **Received Timestamp (with Time Zone):** `[YYYY-MM-DD HH:MM TZ]`
- **Subject:** `[...]`
- **Message / Thread / Ticket ID:** `[...]`

## 3. Evidence Inventory and SHA-256
*(Assign one `E-##` reference per file and cite it wherever a section asks for an Evidence Ref. Preserve original emails and attachments completely unchanged.)*

| Evidence Ref | Original Filename | Provider | Sender | Received Timestamp | File Type | SHA-256 | Evaluation Status |
|---|---|---|---|---|---|---|---|
| `[E-01]` | `[example-proposal.pdf]` | `[...]` | `[...]` | `[...]` | `[EML/PDF/DOCX]` | `[64-hex]` | `PENDING VERIFICATION` |

## 4. Acknowledgement Status
- **Status:** `[PENDING / ACKNOWLEDGED / RESPONSE RECEIVED / NOT APPLICABLE]`
- **Classification:** `[VERIFIED / NOT EVIDENCED]`
- **Expected Substantive Follow-Up Date (if stated):** `[...]`

## 5. Technical Response Evaluation (13 Criteria)
*(Cross-reference `RESPONSE-EVALUATION-CHECKLIST.md`. Record `VERIFIED` / `PROVIDER CLAIM` / `NOT EVIDENCED` / `PENDING VERIFICATION` / `NOT APPLICABLE` for each criterion.)*
1. MCP security assessment experience: `[Status + Evidence Ref]`
2. Node.js security expertise: `[Status + Evidence Ref]`
3. Windows process isolation: `[Status + Evidence Ref]`
4. PowerShell 5.1 & 7.x security testing: `[Status + Evidence Ref]`
5. Environment-variable sanitization: `[Status + Evidence Ref]`
6. IPC and child-process security: `[Status + Evidence Ref]`
7. Process lifecycle & cleanup testing: `[Status + Evidence Ref]`
8. Cross-platform assessment capability: `[Status + Evidence Ref]`
9. Source-code review methodology: `[Status + Evidence Ref]`
10. Dynamic testing methodology: `[Status + Evidence Ref]`
11. Independent reviewer qualifications: `[Status + Evidence Ref]`
12. Signed assessment report capability: `[Status + Evidence Ref]`
13. Remediation retest capability: `[Status + Evidence Ref]`

## 6. Questionnaire Evaluation (Q1–Q12)
*(Cross-reference `TECHNICAL-SCREENING-QUESTIONNAIRE.md` & `QUOTATION-COMPARISON.xlsx` Sheet 3.)*
- **Q1–Q12 Summary:** `[Count VERIFIED / PROVIDER CLAIM / NOT EVIDENCED / PENDING VERIFICATION / NOT APPLICABLE — total 12]`
- **Unanswered or Deficient Questions:** `[Q numbers + reason + Evidence Ref]`
- **Evidence Ref(s):** `[...]`

## 7. Commercial Quotation Evaluation
*(Update `QUOTATION-COMPARISON.xlsx` only from actual written quotes; never invent figures or FX rates.)*
- **3 Auditor-Days (Focused):** `[Amount + Currency / QUOTE REQUIRED]`
- **5 Auditor-Days (Standard):** `[Amount + Currency / QUOTE REQUIRED]`
- **8 Auditor-Days (Comprehensive):** `[Amount + Currency / QUOTE REQUIRED]`
- **Taxes / Travel / Expenses / Payment Terms / Validity:** `[...]`
- **Retest Coverage & Signed Report Inclusion:** `[...]`
- **Quote Evidence Ref(s):** `[...]`

## 8. Named Auditor Credentials
- **Named Lead & Supporting Auditors:** `[...]` (Evidence Ref: `[...]`)
- **Certifications & Relevant Background:** `[Status: VERIFIED / PROVIDER CLAIM / NOT EVIDENCED]` (Evidence Ref: `[...]`)

## 9. Independence Assessment (11 Criteria)
*(Cross-reference `NDA-AND-CONFIDENTIALITY-CHECKLIST.md` Section 1.)*
- **Summary (0–11 Verified):** `[Verified count / 11 — list every criterion not VERIFIED]` (Evidence Ref: `[...]`)
- **Subcontractor Involvement & Conflicts of Interest:** `[...]`

## 10. NDA and Confidentiality Review
*(Do not sign or execute without explicit owner authorization.)*
- **NDA Template Supplied:** `[YES / NO]` (Filename & SHA-256: `[...]`)
- **NDA Execution Status:** `[NOT EXECUTED / DRAFT OR TEMPLATE ONLY / UNDER LEGAL REVIEW / EXECUTED — OWNER AUTHORIZED]`
- **Executed NDA Reference:** `[Filename & SHA-256 / NOT EXECUTED]`
- **Clause Review Checklist:** Parties & legal entities | Confidential info definition | Permitted use | Disclosure restrictions | Data handling & retention | Subcontractor access | Breach notification | Liability & indemnity | Governing law & jurisdiction | Termination & return/destruction
- **Clauses Flagged for Owner / Legal Review:** `[...]`

## 11. Evidence-Release Gate Evaluation (Gates 1–6)
*(Cross-reference `NDA-AND-CONFIDENTIALITY-CHECKLIST.md` Section 2. All 6 must pass before sharing `d60c09a0...`, `2eb2bc78...`, or `e2403abf...`.)*
- **Gates Satisfied:** `[0/6 — NOT AUTHORIZED]`
- **Gate-by-Gate Status:** `[G1 / G2 / G3 / G4 / G5 / G6 — status + Evidence Ref each]`

## 12. Outstanding Questions
- `[List missing Q1–Q12 answers, missing quote items, unverified Windows/PowerShell or MCP proofs, or NDA flags. Record question reference, owner, due date, and status for each entry.]`

## 13. Owner Decision and Authorization
- **Recommendation:** `[INSUFFICIENT EVIDENCE — DECISION DEFERRED / CONDITIONALLY SUITABLE / SUITABLE FOR OWNER REVIEW / NOT SUITABLE]` *(Advisory only — does not appoint a provider or authorize spend.)*
- **Owner Decision:** `PENDING` (`No NDA execution, appointment, spending, or evidence release authorized`)
- **Owner Decision Date:** `[...]`
- **Authorization Reference & Scope:** `NONE — no NDA execution, appointment, spending, or evidence release authorized`
