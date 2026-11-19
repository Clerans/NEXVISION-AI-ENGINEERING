---
description: Structured security review using the Cloudflare security-audit skill (guidance mode or full audit)
---

# Security Audit

Uses the `security-audit` skill (cloudflare/security-audit-skill). If the skill is not available in this session, say so and stop. Do not improvise a different audit method.

1. Ask me which mode I want:
   - **Guidance**: focused review or triage of specific code or a question. Use relevant parts of the skill. Do not run all phases or create report files.
   - **Full audit**: all six phases (reconnaissance, coverage-led hunting, candidate validation, structured findings, independent verification, reporting).
2. For a full audit, check capabilities before starting and tell me the result:
   - Can I run parallel sub-agents? If not, a full audit is not supported here. Offer guidance mode instead.
   - Is an OS-enforced sandbox available (no network, read-only target, scratch-only writes, resource limits)? A normal terminal or permission prompt is not a sandbox. If there is none, do NOT execute target-controlled code; stay source-only and mark unresolved leads as `needs-validation`, naming the missing control.
3. Output location: write report artifacts to a new directory outside the repository (for example `~/security-audit-skill/<repo-name>/run-1`). Do not modify source, deploy, or contact live production systems.
4. Findings need a concrete trust boundary, affected principal/resource, source trace and bounded evidence. A missing best practice is not automatically a vulnerability.
5. Never describe a blocked or partial run as a complete audit. End with confirmed, needs-validation and rejected counts and where the files are.
