---
name: security-audit
description: Executes a rigorous 6-phase source security audit following Cloudflare methodology, evaluating OWASP Top 10 vulnerabilities, auth flaws, secret exposure, injection vectors, and dependency risks.
---

# Security Audit Skill

## 1. Description & Scope
Conducts structured, source-grounded security audits across the codebase following the 6-phase Cloudflare Security Audit methodology: Reconnaissance, Coverage-Led Hunting, Candidate Validation, Structured Findings, Independent Verification, and Reporting. Enforces safe source-only review when an OS-enforced sandbox is unavailable.

## 2. Trigger Conditions
- Triggered before merging major PRs, publishing releases, or when evaluating untrusted code.
- Triggered on commands: "security audit", "audit vulnerabilities", "check secrets", `/security-audit`.

## 3. Required Inputs
- Target codebase path.
- Threat model context from `docs/SECURITY.md`.
- Scope boundaries (e.g. source-only vs dynamic test fixtures).

## 4. Tool Requirements
- Code inspection tools (`read_file`, `search_code`, `run_command` for static scanners).
- AST static analyzers and dependency scanners (`npm audit`, `pip-audit`).

## 5. Execution Instructions
1. **Phase 1 (Reconnaissance):** Map entry points, public endpoints, authentication boundaries, and data stores.
2. **Phase 2 (Hunting):** Inspect for OWASP Top 10 vulnerabilities:
   - Secret leakage: Search git history, code, and config for committed API keys, tokens, and private keys.
   - Injection: Verify all database queries and shell executions use parameterization; zero string concatenation.
   - Broken Auth & IDOR: Verify server-side authorization checks on all mutating operations.
   - CSRF & XSS: Verify SameSite cookies, CSRF tokens, and output encoding on user inputs.
   - Security Headers: Check for HSTS, CSP, X-Frame-Options, and Referrer-Policy.
3. **Phase 3 (Validation):** Attempt to disprove each candidate finding. Require concrete trace from source input to vulnerable sink.
4. **Phase 4 (Classification):** Categorize findings into Confirmed, Needs-Validation (requires live sandbox), or Rejected.
5. **Phase 5 (Reporting):** Generate structured report detailing Finding ID, severity, affected line, impact, and remediation.

## 6. Expected Outputs
- `audit-reports/SECURITY_AUDIT_REPORT.md` containing verified findings and remediation code snippets.
- Machine-readable `findings.json` (if automated tracking configured).

## 7. Error Handling & Sandbox Boundary
- If an OS-enforced sandbox is NOT available, **do not execute target-controlled builds, tests, or fixtures**. Default strictly to source-only static review and label dynamic leads as `needs-validation`.
- If an exposed secret is detected, immediately alert user to revoke and rotate the credential.

## 8. Safety Boundaries
- Never probe live third-party or production systems without explicit written authorization.
- Write audit findings to dedicated audit reports outside production application code.

## 9. Verification Criteria
- Zero false claims of security coverage without source citations.
- Every confirmed vulnerability links to exact file and line ranges with concrete remediation diffs.

