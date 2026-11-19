# Antigravity Setup V2.1.1 — Master Remediation Plan
**Target Release:** 2.1.1  
**Execution Strategy:** Sequential Engineering Remediation, Security Hardening, Gated Testing & Release Packaging  

---

## 1. Remediation Phases & Implementation Order

### Phase 1: Security & Path Containment Hardening (DEF-04)
- **Target Files:** `2-apply-to-project.ps1`, `3-uninstall.ps1`, `verify-setup.ps1`.
- **Action:**
  - Replace naive prefix matching with true path-boundary-aware containment (`Equals` or `StartsWith("$boundaryPrefix")`).
  - Resolve relative symlink targets relative to link's parent directory (`$item.DirectoryName`).
  - Add comprehensive regression tests in `tests/Security.Tests.ps1` covering sibling collision (`C:\ProjectBackup`), relative symlinks, absolute symlinks, nested junctions, and `..` traversal.

### Phase 2: CLI Parameter & Script Interface Harmonization (DEF-03)
- **Target Files:** `2-apply-to-project.ps1`, `3-uninstall.ps1`, `.github/workflows/ci.yml`.
- **Action:**
  - Add `[Alias('TargetProjectDirectory')]` to `-ProjectPath` in `2-apply-to-project.ps1` and `3-uninstall.ps1`.
  - Add optional `-Install` switch to `2-apply-to-project.ps1`.
  - Add optional `-CleanProject` switch to `3-uninstall.ps1`.
  - Standardize `.github/workflows/ci.yml` to call canonical `-ProjectPath`.

### Phase 3: Pinned Dependencies & CI JSON Schema Alignment (DEF-02)
- **Target Files:** `.github/workflows/ci.yml`, `project-template/docs/standards/PINNED_DEPENDENCIES.json`, `verify-setup.ps1`.
- **Action:**
  - Update `ci.yml` schema validator to query `playwrightMcp.pinnedVersion`, `context7Mcp.pinnedVersion`, `scraplingAi.pinnedVersion`.
  - Update `1-install-global.ps1` and `verify-setup.ps1` to ensure single source of truth alignment.

### Phase 4: Full Multi-Server MCP Verification Engine (DEF-05)
- **Target Files:** `verify-setup.ps1`, `tests/Integration.Tests.ps1`.
- **Action:**
  - Implement modular verification adapters in `verify-setup.ps1` for Playwright MCP, Context7 MCP, and Scrapling MCP.
  - Implement protocol handshake (`2024-11-05`), initialize request, tool list discovery, and graceful termination.
  - Support distinct statuses: `PASS`, `PARTIAL`, `FAIL`, `BLOCKED`, `NOT_CONFIGURED`, `NOT_APPLICABLE`.

### Phase 5: Test Harness & Pester Release Gating Overhaul (DEF-06)
- **Target Files:** `tests/Run-Tests.ps1`, `tests/Unit.Tests.ps1`, `tests/Security.Tests.ps1`, `tests/Compatibility.Tests.ps1`, `tests/Integration.Tests.ps1`.
- **Action:**
  - Support `-ReleaseMode` (requires Pester, enforces zero skips/failures, propagates exit codes) and `-DiagnosticMode`.
  - Emit discrete machine-readable test records for all Pester assertions and native assertions into `logs/test-run-evidence.json`.
  - Reconcile test count reporting.

### Phase 6: Release Packaging & Integrity Pipeline Overhaul (DEF-01, DEF-07)
- **Target Files:** `package-release.ps1`.
- **Action:**
  - Build staging directory with approved files only.
  - Generate deterministic `SHA256SUMS.txt` directly on staging files.
  - Generate `antigravity-setup-v2.1.1-master.zip`.
  - Extract to clean temporary folder, verify all hashes, verify zero missing/mismatched/extraneous files, check `$LASTEXITCODE` on test verifier.
  - Copy validated `SHA256SUMS.txt` back to root.

### Phase 7: Version Bump & Audit Documentation Generation (DEF-08)
- **Target Files:** `VERSION` (2.1.1), `CHANGELOG.md`, `README.md`, all required V2.1.1 audit reports in `audit-reports/`.

