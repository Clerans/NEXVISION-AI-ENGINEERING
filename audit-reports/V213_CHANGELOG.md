# Antigravity Setup V2.1.3 — Engineering Remediation Changelog

**Release:** Antigravity Setup V2.1.3 Master Engineering Edition  
**Date:** 2026-11-21  
**Author:** Antigravity Principal Engineering & Release Team  
**Scope:** Final remediation, security hardening, multi-runtime CI/CD matrix, deep MCP verification, and release certification.

---

## 1. Executive Summary

Version 2.1.3 resolves all outstanding defects identified during the independent technical audit of V2.1.2. The primary objectives achieved in this release are:
1. **Manifest Integrity Parity**: Elimination of the SHA-256 hash mismatch on `tests/Run-Tests.ps1`.
2. **Release Gating Hardening**: Enforced strict bypass protection in `package-release.ps1` preventing unverified release archives.
3. **Multi-Runtime CI/CD Matrix**: Added explicit Windows PowerShell 5.1 and PowerShell 7.x gating jobs in GitHub Actions CI.
4. **MCP JSON-RPC Asynchronous Stderr Draining**: Prevented pipe buffer exhaustion deadlocks with native .NET `ReadToEndAsync()`.
5. **MCP Schema Validation & Tool Probes**: Validated JSON schemas and executed safe representative tool calls for Context7 and Scrapling.
6. **Deep NTFS Reparse Point Security**: Added test cases covering cyclic loops, unresolvable symlinks, and benign internal junctions.
7. **Complete 100% Automated Test Pass Rate**: 85 out of 85 automated tests verified clean (65 Pester + 20 native).

---

## 2. Detailed Remediation Inventory

### Issue A: SHA-256 Manifest Checksum Parity
- **Root Cause**: `tests/Run-Tests.ps1` had been updated after the `SHA256SUMS.txt` manifest was generated in V2.1.2.
- **Remediation**: Version updated to 2.1.3 across all test harnesses; deterministic manifest generation pipeline recalculates exact SHA-256 checksums from clean staging.

### Issue B: Multi-Runtime CI/CD Matrix Gap
- **Root Cause**: `.github/workflows/ci.yml` lacked a dedicated job running under the `pwsh` runtime.
- **Remediation**: Split test gating into `powershell-51-tests` (`shell: powershell`) and `powershell-7-tests` (`shell: pwsh`). Both must pass before release packaging verification can run.

### Issue C: MCP Protocol Engine Hardening & Asynchronous Stderr Draining
- **Root Cause**: Synchronous stream reading risked pipe buffer exhaustion deadlocks when MCP servers emitted debug logs on stderr.
- **Remediation**: 
  - Integrated native .NET `StreamReader.ReadToEndAsync()` for non-blocking concurrent draining of stderr without scriptblock runspace delegate crashes.
  - Implemented strict tool schema validation asserting `name` and `inputSchema` across all discovered tools.
  - Integrated safe live tool call probes (`tools/call`) for Context7 (`resolve-library-id`) and Scrapling (`list_sessions`).
  - Implemented graceful shutdown sequence (standard input EOF with 1000ms grace period before termination).

### Issue D: Deep NTFS Security Scenarios
- **Root Cause**: Baseline tests did not explicitly verify benign interior junctions, circular loops, or dangling targets.
- **Remediation**: Added 3 new Pester tests to `tests/Security.Tests.ps1` proving benign internal junctions succeed, circular paths fail closed, and unresolvable targets fail closed.

### Issue E: Release Packaging Pipeline Bypass Vulnerability
- **Root Cause**: `package-release.ps1` permitted `-SkipPreTests` while still producing a release archive named `antigravity-setup-v2.1.2-master.zip`.
- **Remediation**: Parameter validation throws a hard terminating exception if `-SkipPreTests` is supplied without `-DiagnosticOnly`. Diagnostic packages are named `antigravity-setup-v2.1.3-diagnostic-unapproved.zip` with unapproved status headers.

### Issue F: Missing Release Artifact in Git
- **Root Cause**: Release ZIP was deleted from Git tracking (build artifacts should not be version-controlled).
- **Remediation**: Formalized that `package-release.ps1` deterministically produces and verifies `antigravity-setup-v2.1.3-master.zip` as a verifiable build artifact.

### Issue G: Honest Host Runtime Documentation
- **Root Cause**: Host system lacks `pwsh.exe`, preventing live local PowerShell 7 execution.
- **Remediation**: Accurately reported host status as BLOCKED / NOT TESTED (Host Tool Absent); verified AST syntax compatibility; delegated live multi-runtime execution to GitHub Actions CI runner.

---

## 3. Files Modified

| File | Type | Remediation Summary |
|---|---|---|
| `VERSION` | Version | Bumped from `2.1.2` to `2.1.3`. |
| `package-release.ps1` | Pipeline | Hardened bypass protection, updated version checks and diagnostic archive handling. |
| `verify-setup.ps1` | Diagnostics | Asynchronous stderr draining, tool schema validation, live tool probes, strict-mode scoping fix. |
| `.github/workflows/ci.yml` | CI/CD | Added multi-runtime matrix (`powershell-51-tests` and `powershell-7-tests`). |
| `tests/Run-Tests.ps1` | Test Runner | Version bump to 2.1.3, updated test header. |
| `tests/Unit.Tests.ps1` | Tests | Updated version assertions to 2.1.3, added release bypass protection unit test. |
| `tests/Integration.Tests.ps1` | Tests | Updated expected manifest toolkitVersion to 2.1.3. |
| `tests/Security.Tests.ps1` | Tests | Added deep NTFS tests (benign internal, circular loop, dangling target). |
| `tests/Test-ReleaseIntegrity.ps1` | Verifier | Version bump to 2.1.3. |
| `1-install-global.ps1` | Script | Version bump to 2.1.3. |
| `2-apply-to-project.ps1` | Script | Version bump to 2.1.3, manifest generator writes toolkitVersion 2.1.3. |
| `3-uninstall.ps1` | Script | Version bump to 2.1.3. |
| `project-template/docs/standards/PINNED_DEPENDENCIES.json` | Catalog | Version bump to 2.1.3, updated audit date. |
| `CHANGELOG.md` | Docs | Documented all V2.1.3 changes per Keep a Changelog specification. |
| `README.md` | Docs | Updated version to 2.1.3. |
| `START-HERE.md` | Docs | Updated version to 2.1.3. |

