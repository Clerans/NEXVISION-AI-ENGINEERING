# External Reviewer Handover Checklist — SEC-EXC-01 / SEC-FIND-04

- **Package Version:** `V2.1.3.2.6 Master Engineering Edition`
- **Remediation Baseline Commit:** `08c96df04c0b4aa6353d1ee1ee7bce495678b2a1` (`Clerans`)
- **Original Base Baseline Commit:** `6c9835a429b9a0f917ef972678b8950398b6cf57` (`Clerans`)
- **Original Base Package (`6c9835a`):** `SEC-EXC-01-EXTERNAL-ASSESSMENT-PACKAGE.zip` — SHA-256 `d60c09a05c4062696d82caba3e29da78cc52d599b39cf4e8f054e8980e6777f2`
- **Supplemental Remediation Package (`08c96df`):** `SEC-EXC-01-SUPPLEMENTAL-EVIDENCE-08c96df.zip` — SHA-256 `2eb2bc78300dbb3b7f168276affdb2c0a433face331f375483ccff363a954d51`
- **Frozen Release Archive (reference only):** `antigravity-setup-v2.1.3.2.6-master.zip` — SHA-256 `e2403abf63571d4c9a7da3076c8a668018e133abfc1d3c981618eca5de45c6f4`

> **Handover status:** The three artifacts are verified but **not released**. Evidence release is `NOT AUTHORIZED`; no assessor has been appointed and no provider response has been received. This checklist records the approved handover inventory and baseline — it does not authorize transfer.

---

## Assessment Artifact Inventory

| Artifact | Exact filename | Purpose | Verified SHA-256 | Manifest / integrity status | Handover role |
|---|---|---|---|---|---|
| Original base assessment package | `SEC-EXC-01-EXTERNAL-ASSESSMENT-PACKAGE.zip` | Original baseline (`6c9835a`) scope, architecture, control matrix, internal evidence, templates, and original implementation references | `d60c09a05c4062696d82caba3e29da78cc52d599b39cf4e8f054e8980e6777f2` | `27` ZIP entries; `10-Integrity-and-Provenance/PACKAGE-SHA256SUMS.txt` `26/26` matched; `testzip()` clean | **Part of assessment handover** — original base package; base proxy is historical, not the remediated implementation |
| Supplemental remediation evidence package | `SEC-EXC-01-SUPPLEMENTAL-EVIDENCE-08c96df.zip` | Remediation delta for `08c96df`: corrected proxy, internal security test suite, remediation and revalidation evidence, CI/test records | `2eb2bc78300dbb3b7f168276affdb2c0a433face331f375483ccff363a954d51` | `12` ZIP entries; `SUPPLEMENTAL-SHA256SUMS.txt` `11/11` matched; `testzip()` clean | **Part of assessment handover** — authoritative source for corrected behavior and remediation evidence |
| Frozen release archive | `antigravity-setup-v2.1.3.2.6-master.zip` | Frozen `V2.1.3.2.6 Master Engineering Edition` release archive | `e2403abf63571d4c9a7da3076c8a668018e133abfc1d3c981618eca5de45c6f4` | `242` ZIP entries; `SHA256SUMS.txt` `241/241` matched; `testzip()` clean | **Reference only** — immutable release artifact; not the remediation baseline; transfer only if scoped |

All three artifacts are separate files. None was regenerated, repackaged, or modified in preparing this reconciliation.

## Remediation Baseline

- **Confirmed remediation baseline:** `08c96df04c0b4aa6353d1ee1ee7bce495678b2a1` (`Clerans`).
- **Original base baseline:** `6c9835a429b9a0f917ef972678b8950398b6cf57` (`Clerans`).
- The **original base assessment package** documents the original implementation at `6c9835a429b9a0f917ef972678b8950398b6cf57`.
- The **supplemental remediation evidence package** documents the remediation evidence and corrected proxy implementation at `08c96df04c0b4aa6353d1ee1ee7bce495678b2a1`.
- The **frozen release archive** remains a separate, immutable release artifact. It is retained as reference and is not the remediation baseline.
- Reviewers must not treat the base-package proxy revision as the current remediated implementation.

## Proxy Precedence Rule

> For assessment of remediated behavior, the supplemental proxy revision associated with baseline `08c96df04c0b4aa6353d1ee1ee7bce495678b2a1` supersedes the base-package proxy revision. The base proxy remains preserved for historical comparison. This precedence rule does not authorize modification or replacement of either archived package.

Traceability (verified against the repository commits):

| Package copy | SHA-256 | Matches Git blob at |
|---|---|---|
| Base package `05-Implementation-References/playwright-mcp-safe-proxy.js` | `fe3cadfb4199a396888ba632257955526f515572674c6e5e19eb84531afa6b56` | `scripts/playwright-mcp-safe-proxy.js` at `6c9835a429b9a0f917ef972678b8950398b6cf57` |
| Supplemental `playwright-mcp-safe-proxy.js` | `2658afa996ecfd1d152949f5e6cfa649f499ee92d05b0e926df925d6d362077e` | `scripts/playwright-mcp-safe-proxy.js` at `08c96df04c0b4aa6353d1ee1ee7bce495678b2a1` |

## Pre-Handover Verification (Completed)
- [x] `SEC-EXC-01-EXTERNAL-ASSESSMENT-PACKAGE.zip` SHA-256 verified (`d60c09a05c4062696d82caba3e29da78cc52d599b39cf4e8f054e8980e6777f2`).
- [x] All `27` files extracted cleanly from ZIP; `26/26` entries in `10-Integrity-and-Provenance/PACKAGE-SHA256SUMS.txt` matched (`0` mismatched, `0` missing).
- [x] Secret scan across all `27` files returned `0` hits.
- [x] Certified source code (`6c9835a429b9a0f917ef972678b8950398b6cf57`) and frozen archive (`e2403abf...`) verified unchanged.
- [x] `SEC-EXC-01-SUPPLEMENTAL-EVIDENCE-08c96df.zip` SHA-256 verified (`2eb2bc78300dbb3b7f168276affdb2c0a433face331f375483ccff363a954d51`); all `12` files in ZIP; `11/11` entries in `SUPPLEMENTAL-SHA256SUMS.txt` matched (`0` mismatched, `0` missing); secret scan returned `0` hits.
- [x] `antigravity-setup-v2.1.3.2.6-master.zip` SHA-256 verified (`e2403abf63571d4c9a7da3076c8a668018e133abfc1d3c981618eca5de45c6f4`); `242` ZIP entries; `241/241` entries in `SHA256SUMS.txt` matched.
- [x] Remediation baseline `08c96df04c0b4aa6353d1ee1ee7bce495678b2a1` exists in the repository; supplemental proxy and tests match the `08c96df` blob; base proxy matches the `6c9835a` blob.

## Reviewer Onboarding & Independent Execution Requirements
- [ ] Reviewer verifies ZIP SHA-256 of all three artifacts (`d60c09a0...`, `2eb2bc78...`, `e2403abf...`) and each package manifest before testing.
- [ ] Reviewer confirms the correct proxy revision (supplemental, baseline `08c96df04c0b4aa6353d1ee1ee7bce495678b2a1`) has been identified before testing.
- [ ] Reviewer signs `ASSESSMENT-ACCEPTANCE-FORM.md`, including the artifact acknowledgement and the proxy precedence rule.
- [ ] **Mandatory Independent Reproduction:** Reviewer must **independently reproduce** all security tests (24-tool allowlist, `browser_run_code_unsafe` block, env isolation, JSON-RPC validation, bounded process cleanup, and `verify-setup.ps1` fail-closed config checks) in an isolated test environment rather than accepting internal test results.
- [ ] Reviewer logs findings in `FINDINGS-SUBMISSION-TEMPLATE.json` and updates `EVIDENCE-AND-RETEST-REGISTER.md`.
- [ ] Reviewer delivers signed `09-Assessment-Report-Template/EXTERNAL-ASSESSMENT-REPORT-TEMPLATE.md`.

**Current Gate Status:** `SEC-FIND-04 = PENDING (OPEN)` | `SEC-EXC-01 = MITIGATED — NOT CLOSED` | `Evidence Release = NOT AUTHORIZED` | `Production Deployment = NOT AUTHORIZED`
