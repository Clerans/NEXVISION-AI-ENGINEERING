# Antigravity Setup V2.1.1 — Remediation Changelog & Traceability
**Release:** V2.1.1 Master Engineering Edition  
**Date:** November 19, 2026  
**Auditor:** DevSecOps Lead & Release Engineer  

---

## 1. Summary of Engineering Fixes

| Change ID | Type | Component | Description of Fix |
|:---|:---:|:---|:---|
| **FIX-01** | **BUG FIX** | `package-release.ps1` | Completely repaired SHA-256 manifest generation pipeline; resolved 45 desynchronized file hashes to 100% bit-for-bit parity. |
| **FIX-02** | **SCHEMA FIX** | `.github/workflows/ci.yml` | Aligned CI dependency checks to canonical camelCase schema (`playwrightMcp.pinnedVersion`, `context7Mcp.pinnedVersion`, `scraplingAi.pinnedVersion`). |
| **FIX-03** | **INTERFACE FIX** | `2-apply-to-project.ps1` | Added `[Alias('TargetProjectDirectory')]` to `-ProjectPath` and optional `-Install` switch; aligned CI calls. |
| **FIX-04** | **INTERFACE FIX** | `3-uninstall.ps1` | Added `[Alias('TargetProjectDirectory')]` to `-ProjectPath` and optional `-CleanProject` switch; aligned CI calls. |
| **FIX-05** | **SECURITY FIX** | `Test-ReparsePointSafe` | Enforced strict directory separator boundary containment (`Equals` and `StartsWith("$boundaryPrefix")`), preventing sibling prefix collision traversal attacks (`C:\ProjectBackup` vs `C:\Project`). |
| **FIX-06** | **SECURITY FIX** | `Test-ReparsePointSafe` | Resolved relative symlink targets relative to the symlink's containing folder (`$item.DirectoryName`). |
| **FIX-07** | **FEATURE** | `verify-setup.ps1` | Extended general diagnostic verifier to live probe Playwright MCP, Context7 MCP, and Scrapling MCP independently over stdio JSON-RPC. |
| **FIX-08** | **TESTING** | `tests/Run-Tests.ps1` | Overhauled test runner to support `-ReleaseMode` and `-DiagnosticMode`, emitting discrete machine-readable test records for all 69 assertions. |
| **FIX-09** | **TOOLING** | `tests/Test-ReleaseIntegrity.ps1` | Authored standalone release integrity verifier detecting malformed hashes, duplicates, path traversal, missing files, and unexpected inventory. |
| **FIX-10** | **PACKAGING** | `package-release.ps1` | Built 10-stage gated pipeline that verifies test exit codes, creates clean staging, generates manifests from staging, and verifies extracted sandbox integrity. |
| **FIX-11** | **METADATA** | Entire Repository | Bumped version consistently to `2.1.1` across `VERSION`, `PINNED_DEPENDENCIES.json`, `README.md`, `CHANGELOG.md`, and scripts. |
| **FIX-12** | **DOC RECONCILIATION** | `audit-reports/` | Reconciled rule and workflow filenames to actual repository inventory (`mcp-and-tool-safety.md`, `project-workflow.md`, `seo-website-rules.md`). |

