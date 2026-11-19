# 02: Remediation Changelog

**Target:** Antigravity Setup Hardening  
**Date:** 2026-11-15  
**Version:** `2.0.0-hardened`

---

## Complete Log of Remediated Items

### 1. `1-install-global.ps1`
* **Eliminated `Invoke-Expression`:** Replaced all dynamic string evaluation with `Invoke-SafeProcess` using `System.Diagnostics.Process`, explicit argument arrays, proper Win32 escaping, and stream deadlock prevention.
* **Command Resolver:** Added multi-type executable resolution that correctly detects and launches `.cmd` / `.exe` binaries (e.g. `npm.cmd`, `npx.cmd`) without relying on shell associations.
* **Safe Parameter Modes:** Implemented `-Interactive`, `-NonInteractive`, `-DryRun`, `-Status`, `-Repair`, and `-Components` with strict parameter validation.
* **Prerequisites Matrix:** Added thorough pre-flight checks for Windows OS, PowerShell version (>= 5.1), Node.js, npm, npx, Python launcher, Git, and filesystem write permissions.
* **Atomic MCP Updates:** Upgraded `Add-TransactionalMcpServer` to use Win32 atomic file replacement (`ReplaceFile`), automatic timestamped backups, in-memory validation, and same-directory temporary file staging.
* **Multi-Root Skill Sync:** Added automatic synchronization of global skills across `~/.gemini/config/skills/`, `~/.gemini/antigravity/skills/`, and `~/.agents/skills/`.
* **Structured Logging:** Created dual-target logger outputting color-coded console messages and machine-readable JSON logs in `logs/install-global-*.json`.

### 2. `2-apply-to-project.ps1`
* **Path Canonicalization & Boundary Guard:** Added `Resolve-CanonicalPath` and safety checks that reject drive roots (`C:\`) and Windows system folders (`C:\Windows`, `C:\Program Files`).
* **Cryptographic Manifest Generation:** Implemented `.agents/manifest.json` indexing all 31 template files with SHA-256 hashes, timestamps, and file sizes.
* **Safe Overwrite Protection:** Updated `-Force` to create timestamped backups in `.agents/.backups/<timestamp>/` before overwriting any file.
* **Inspection & Status Modes:** Added `-DryRun`, `-Status`, and `-Repair` modes for non-destructive auditing and hash verification.
* **Post-Copy Verification:** Enforced immediate SHA-256 recalculation on copied files to guarantee bit-for-bit integrity against the template source.

### 3. `3-uninstall.ps1` (New Implementation)
* **Manifest-Driven Project Cleanup:** Created safe uninstallation that checks current file hashes against `.agents/manifest.json`.
* **Data Loss Prevention:** Automatically detects user-modified files and preserves them by default. When `-Force` is passed, creates backups prior to removal.
* **Hygiene & Cleanup:** Recursively prunes empty directories created by the toolkit without disturbing unrelated user directories.
* **Global MCP Deregistration:** Provides `-Global` mode to atomically remove `playwright` and `ScraplingServer` entries from `mcp_config.json`, with optional `-RemoveScraplingVenv` to delete `~/scrapling-mcp`.

### 4. `verify-setup.ps1` (New Implementation)
* Built a dedicated diagnostic harness verifying system prerequisites, MCP configuration syntax, live JSON-RPC MCP process initialization and tool enumeration, global skill counts, and character limit constraints (< 12,000 characters).

### 5. `tests/` Automated Test Infrastructure (New Implementation)
* **`tests/Unit.Tests.ps1`:** Pester unit tests covering AST parsing, security anti-patterns (`Invoke-Expression`), template integrity, atomic replacement, and path validation.
* **`tests/Integration.Tests.ps1`:** Pester integration tests covering project application, idempotency, tamper detection, force backup, uninstallation, space/Unicode path handling, and installer dry-run.
* **`tests/Run-Tests.ps1`:** Self-contained master regression test runner generating pass/fail metrics and JSON evidence logs.

### 6. `.github/workflows/ci.yml` (New Implementation)
* Implemented GitHub Actions CI workflow executing AST syntax validation, security analysis, template validation, and Pester/native test suites on `windows-latest`.

### 7. Documentation Upgrades
* Rewrote `README.md` to provide comprehensive architecture, CLI parameters, security rules, quick-start, and troubleshooting guidelines.

