# SEC-EXC-01 TECHNICAL SCREENING QUESTIONNAIRE

All candidate providers must answer every question in writing prior to package handover or appointment. Any unanswered or vague response must be recorded in `PROVIDER-RESPONSE-REGISTER.md` as `NOT CONFIRMED`.

---

## Mandatory Technical & Independence Questions

1. **Node.js `child_process` Reviews:** Have you conducted manual white-box security reviews of Node.js `child_process` spawning (`spawn`, `execFile`, `shell: false`, argument injection, executable resolution)? If yes, cite relevant public research, advisories, or anonymized examples.
2. **Windows Process Isolation:** Have you audited Windows process isolation boundaries, Windows `CreateProcess` semantics, and parent-child process-tree termination (e.g., `taskkill`, orphaned child cleanup)?
3. **PowerShell Security:** Have you assessed Windows PowerShell 5.1 and PowerShell 7.x automation scripts for strict-mode flaws, configuration fail-closed behavior, command/argument injection, and reparse-point / junction traversal?
4. **MCP Server Assessments:** Have you performed Model Context Protocol (MCP) client/server security assessments (stdio/HTTP transports, tool allowlisting, tool poisoning, unsafe tool execution)?
5. **JSON-RPC 2.0 Protocol Handling:** Can your reviewers inspect custom JSON-RPC 2.0 framing, message validation, malformed payload error handling, and response integrity filtering?
6. **Environment Isolation Reproduction:** Can your team independently reproduce tests proving environment-variable allowlisting, stripping of parent credentials/secrets, and fail-closed startup when `PATH` or `SystemRoot` is absent?
7. **Shell Injection & Executable Resolution:** Can you adversarially assess fallback-free `npx-cli.js` path resolution (`isReadableFile`, `findNpxCliScript`) on Windows without relying solely on SAST patterns?
8. **Isolated Windows Dynamic Testing:** Do you maintain or provision an isolated Windows 10/11 / Windows Server test environment with Node.js, Windows PowerShell 5.1, PowerShell 7.x, and `@playwright/mcp` to perform dynamic adversarial reproduction?
9. **Independent Code Review Guarantee:** Do you confirm your reviewers will inspect the actual source code (`scripts/playwright-mcp-safe-proxy.js`, `verify-setup.ps1`, `tests/Security.Tests.ps1`, and git diff `6c9835a..08c96df`) rather than relying on supplied internal test reports?
10. **Signed Assessment Report:** Can you deliver a formally signed independent assessment report stating engagement type (Source-Code Audit, Penetration Test, Architecture Review, or Combined), methodology, severity classifications, and `SEC-EXC-01` closure opinion?
11. **Remediation Retest Cycle:** Does your quotation include one bounded remediation retest cycle (or separate pricing) verifying any findings from `OPEN → REMEDIATED → RETESTED → CLOSED`?
12. **Independence & Conflict of Interest Disclosure:** Can the assigned lead and supporting auditors formally confirm independence from ANTIGRAVITY SETUP authors (`Clerans/NEXVISION-AI-ENGINEERING`) and disclose any real or potential conflicts of interest?

---

## Screening Disposition Rule

- Questions 1–12 default to `NOT CONFIRMED` until written provider answers are received and verified.
- If a provider answers `No` or `NOT CONFIRMED` on Question 3 (PowerShell) or Question 4 (MCP), note the gap explicitly in `PROVIDER-RESPONSE-REGISTER.md` and `REVIEWER-SELECTION-DECISION.md` (requiring either pairing with a complementary reviewer or pre-award technical verification).
