# V2.1.3.2.6 — Owner Remediation and Verification Status

**Release boundary:** V2.1.3.2.6 remains frozen. This package does not modify the frozen release archive, create V2.1.3.2.7, deploy, or grant production approval.

## Completed within the supplied package

- Owner approval recorded: the frozen archive copy of `verify-setup.ps1` is authoritative for V2.1.3.2.6; the divergent workspace copy is retained as historical evidence.
- Frozen archive identity rechecked: 508,041 bytes; SHA-256 `e2403abf63571d4c9a7da3076c8a668018e133abfc1d3c981618eca5de45c6f4`.
- ZIP CRC and embedded payload manifest: PASS, 241/241.
- Proxy syntax, 24-tool allowlist, unsafe-tool exclusion, and deterministic mock JSON-RPC tests: PASS.
- A read-only owner-side verification helper has been added: `VERIFY-V2.1.3.2.6-OWNER-GATES.ps1`.

## Still open — cannot be completed from this Linux audit container

| Gate | Status | Evidence needed to close |
|---|---|---|
| Windows PowerShell 5.1 | BLOCKED / NOT RUN | Run the frozen verifier and project regression suite on supported Windows PowerShell 5.1 |
| PowerShell 7.4.6 | BLOCKED / NOT RUN | Run the same suite under PowerShell 7.4.6 |
| PSScriptAnalyzer | BLOCKED / NOT RUN | Run against the frozen verifier and all shipped PowerShell scripts; review each diagnostic |
| Live Antigravity MCP | BLOCKED / NOT RUN | Confirm actual MCP config points to the proxy, then test real Playwright/Context7/Scrapling startup and allowed calls |
| Git provenance | NOT VERIFIED | Provide the real `.git` checkout or Git bundle; confirm branch, HEAD, ancestry, clean tree, and source-to-archive provenance |
| G22 GitHub Actions | BLOCKED | Owner-authenticated workflow run for the exact V2.1.3.2.6 source commit and archive hash |
| Independent penetration test | PENDING | External black-box assessment of proxy bypasses, process launch, JSON-RPC edge cases, and MCP configuration integrity |

These are not documentation defects that can be closed by changing a report. They require execution or access to the relevant system. No passing result is inferred.

## Run the owner-side helper on Windows

From the extracted V2.1.3.2.6 owner-review package root, open PowerShell and run:

```powershell
# Windows PowerShell 5.1
.\VERIFY-V2.1.3.2.6-OWNER-GATES.ps1 -RepositoryPath .

# PowerShell 7.4.6
pwsh -NoProfile -File .\VERIFY-V2.1.3.2.6-OWNER-GATES.ps1 -RepositoryPath .
```

The helper is read-only with respect to source, Git, MCP configuration, and release artifacts. It does not install modules or authenticate GitHub. It runs `verify-setup.ps1` with `-SkipMcpLiveProbe`, checks whether PSScriptAnalyzer is already installed, inspects Git metadata if present, and checks GitHub CLI authentication / workflow-run visibility without displaying credentials. It emits JSON results to stdout. Review `REVIEW`, `BLOCKED`, and `FAIL` results; do not interpret `INFO` as a pass.

For G22, authenticate separately on the trusted machine with `gh auth login`, then inspect runs for the exact source commit. Do not paste tokens into ChatGPT or include credential files in the audit package.

## Important source observation

The frozen `verify-setup.ps1` header still describes itself as a “V2.1.3.2.4 Master Edition” while later diagnostics identify V2.1.3.2.6. This header/version-label inconsistency is recorded for review, not silently edited, because the frozen archive source is immutable under the approved release boundary. A future source change requires a separately authorised development branch and full regression/release process.

## Decision

**Current disposition: FROZEN — OWNER VERIFICATION REQUIRED — NOT PRODUCTION APPROVED.**
