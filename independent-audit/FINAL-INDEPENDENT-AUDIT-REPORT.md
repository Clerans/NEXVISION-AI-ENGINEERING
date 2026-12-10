# Independent Source and Release Audit — Antigravity Setup V2.1.3.2.6

**Audit date:** 2026-12-03  
**Input:** `antigravity-setup 2(20261203-180629).zip`  
**Release under review:** `2.1.3.2.6 — Master Engineering Edition`  
**Decision:** **PROVISIONALLY CERTIFIED — NOT PRODUCTION AUTHORISED**

## Executive result

The frozen V2.1.3.2.6 archive is cryptographically intact and its embedded 241-file manifest matches all 241 payload files. The outer workspace had one manifest mismatch: `verify-setup.ps1`. The uploaded workspace copy differs from the copy inside the frozen archive and from the hash recorded in `SHA256SUMS.txt`.

The audit deliverable restores the frozen-archive copy of `verify-setup.ps1` in the reconciled workspace only. The differing uploaded workspace version is preserved as `independent-audit/evidence/verify-setup.workspace-variant.ps1`. The original frozen release archive is not modified.

## 1. Independently verified facts

| Check | Result |
|---|---:|
| Uploaded ZIP entries | 2329 |
| Uploaded ZIP files | 2082 |
| Uploaded ZIP CRC | PASS |
| Embedded V2.1.3.2.6 archive size | 508,041 bytes |
| Embedded V2.1.3.2.6 SHA-256 | `e2403abf63571d4c9a7da3076c8a668018e133abfc1d3c981618eca5de45c6f4` |
| Embedded archive entries | 242 |
| Embedded archive CRC | PASS |
| Embedded manifest entries | 241 |
| Embedded payload hash matches | 241/241 |
| ZIP backslash paths | 0 |
| Duplicate ZIP entries | 0 |
| Path traversal entries | 0 |
| Detached checksum | PASS |
| Root manifest entries | 241 |
| Root manifest equals embedded manifest | YES |
| Root JSON files parsed | 24/24 |
| Embedded release JSON files parsed | 45/45 |
| Playwright proxy JavaScript syntax | PASS |
| Playwright proxy allowlist | PASS — 24 tools, unsafe tool excluded |

## 2. `verify-setup.ps1` mismatch

| Source | SHA-256 |
|---|---|
| Frozen archive / manifest version | `1372cb72eab80ca6c3d7f9c5089043c5314be591ff2c14505ac8419b013b86fe` |
| Uploaded workspace version | `1c62aaf78130c3523fa3e0a8a8efa4d619a3d18492e524c9dacc332dbaa7095b` |

The uploaded workspace version differs from the archived file in more than whitespace. It reformats multiple `if`/`elseif`/`else` and `try`/`catch` blocks and changes six optional MCP server checks from explicit `PSObject.Properties` existence checks to direct property access, for example:

- Frozen archive: `$mcpConfig.mcpServers.PSObject.Properties['playwright'] -and $mcpConfig.mcpServers.playwright`
- Workspace: `$mcpConfig.mcpServers.playwright`

`verify-setup.ps1` enables `Set-StrictMode -Version 2.0`. Direct access to optional properties can be less robust when a server entry is absent. The explicit property-existence check in the frozen file is safer for optional configuration and is consistent with the fail-closed intent.

**Authority decision:** for the already-frozen V2.1.3.2.6 release, the archive copy is authoritative because it matches both the embedded archive payload and the 241-entry release manifest. The workspace variant is preserved for review. The actual historical cause (accidental edit, formatter rewrite, intentional change or post-freeze edit) is **NOT DETERMINED** because `.git` metadata is absent.

## 3. Source reconciliation performed in this audit copy

- Restored root `verify-setup.ps1` from the frozen V2.1.3.2.6 archive.
- Preserved the differing uploaded version at `independent-audit/evidence/verify-setup.workspace-variant.ps1`.
- Preserved the original frozen archive byte-for-byte.
- Preserved the original root `SHA256SUMS.txt`.
- Rechecked all 241 root manifest entries against the reconciled workspace.
- No release version was incremented and no new official release archive was created.

## 4. Documentation corrections

- Corrected `FINAL-PACKAGING-VERIFICATION.json` so it no longer mixes V2.1.3.2.4 stage values with V2.1.3.2.6 archive facts.
- Added `FINAL-PACKAGING-VERIFICATION.md` with explicit distinctions between independently verified archive facts, historical reported test results, and tests not rerun.
- Corrected `FINAL-RELEASE-INVENTORY.json`: Category A is 15 files, not 14; total distributable payload is 241, not 240. Categories now reconcile: 15 + 63 + 7 + 1 + 155 = 241.
- Added an independent provenance status record. The reported freeze commit (`f25a6cb8...`) and reported final audit HEAD (`db35f679...`) are kept distinct; Git provenance remains NOT VERIFIED without `.git`.

## 5. Test and environment limits

**Executed during this audit:**
- ZIP CRC and structural checks.
- SHA-256 checks for release archive, detached checksum and manifest payload.
- JSON parsing of all 24 root-level JSON documents and all 45 JSON files in the embedded release archive.
- Node.js syntax check for `scripts/playwright-mcp-safe-proxy.js`.
- Execution of the proxy's `--print-allowlist` mode; 24 tools returned and `browser_run_code_unsafe` was absent.

**Not executed in this environment:**
- Windows PowerShell 5.1 test suites.
- PowerShell 7.4.6 test suites.
- PSScriptAnalyzer.
- Windows-specific installer, junction/reparse-point, lifecycle and in-sandbox PowerShell diagnostics.
- Authenticated GitHub Actions verification.

The package's historical reports claim 92/92 regression tests per runtime, 36/36 adversarial tests per runtime, 21/21 security tests, and 74/74 consistency checks per runtime. These remain **reported historical evidence**, not tests rerun in this audit.

## 6. Git provenance and CI

The uploaded ZIP contains no `.git` directory. `BASELINE-GIT-STATUS.txt` records an older commit (`dba2ecaa...`) and cannot prove the current branch, HEAD, clean working tree, or ancestry for V2.1.3.2.6.

G22 remains **BLOCKED**. The private GitHub repository requires owner authentication and an actual workflow run/artifact check for the intended commit.

## 7. Final status

| Area | Status |
|---|---|
| Frozen V2.1.3.2.6 archive integrity | PASS |
| Embedded manifest | PASS |
| Workspace manifest after audit-copy reconciliation | PASS |
| `verify-setup.ps1` historical root cause | NOT VERIFIED |
| Packaging documentation | CORRECTED IN AUDIT COPY |
| Inventory arithmetic | CORRECTED IN AUDIT COPY |
| PowerShell regression/security/consistency reruns | NOT VERIFIED |
| Git provenance | NOT VERIFIED |
| Authenticated GitHub Actions G22 | BLOCKED |
| Production authorisation | NOT GRANTED |

**Recommendation:** retain V2.1.3.2.6 as the frozen artifact. Review the preserved workspace variant and provide the actual Git repository metadata before deciding whether any further source change is warranted. Do not create V2.1.3.2.7 or authorise production from this audit alone.
