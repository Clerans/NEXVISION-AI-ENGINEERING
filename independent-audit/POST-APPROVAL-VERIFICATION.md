# Post-Approval Verification — V2.1.3.2.6

**Date:** 2026-12-08  
**Scope:** Read-only verification after owner approval of the frozen `verify-setup.ps1` source reconciliation.

## Passed checks

- Frozen archive: 508,041 bytes; SHA-256 `e2403abf63571d4c9a7da3076c8a668018e133abfc1d3c981618eca5de45c6f4`; ZIP CRC passed (242 entries).
- Embedded manifest: 241/241 payload hashes matched; no missing, mismatched, duplicate, malformed, or unexpected entries.
- Reconciled audit-copy `verify-setup.ps1` is byte-for-byte identical to the frozen archive copy. The differing workspace variant remains preserved separately and is distinct.
- Proxy syntax, 24-entry unique allowlist, unsafe-tool exclusion, mock filtering, local denial, allowed forwarding, invalid-argument handling, missing-name rejection, and malformed-upstream rejection all passed.

## Not verified / blocked

Windows PowerShell 5.1, PowerShell 7.4.6, PSScriptAnalyzer, live Windows Antigravity MCP configuration and Playwright integration, Git history/working-tree status, authenticated GitHub Actions G22, and independent penetration testing remain NOT VERIFIED or BLOCKED. The proxy tests used a mock upstream and do not prove live deployment or security under penetration testing.

## Release controls

No frozen archive or source payload was modified. The divergent workspace variant was not overwritten. No V2.1.3.2.7 release was created. Production is not authorised. Owner approval applies only to the V2.1.3.2.6 `verify-setup.ps1` source reconciliation.
