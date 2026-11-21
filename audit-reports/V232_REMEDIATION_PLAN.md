# Antigravity Setup V2.1.3.2 — Master Engineering Remediation Plan

- **Date:** 2026-11-21
- **Target Release:** `2.1.3.2`
- **Execution Strategy:** Phased Remediation, Protocol Hardening, Test Regression, Deterministic Packaging & Release Certification

---

## 1. Remediation Phases

### Phase 1: MCP JSON-RPC Protocol Hardening & Playwright Live Tool Probe
- Enhance JSON-RPC line reader in [`verify-setup.ps1`](file:///c:/Users/micha/Music/setup/antigravity-setup%202/verify-setup.ps1) to correlate response IDs and safely skip server-to-client notifications (such as `notifications/tools/list_changed`).
- Add live representative tool call probe for Playwright MCP using `browser_tabs` with `action: "list"`.
- Verify all 3 MCP servers (Playwright: 25 tools + live probe, Context7: 2 tools + live probe, Scrapling: 17 tools + live probe).
- Document pagination handling: explicitly verify single-page full catalog handling and document `PaginationSupported=false` for all 3 servers per spec.

### Phase 2: Version Synchronization to 2.1.3.2
- Update version declaration from `2.1.3.1` to `2.1.3.2` across:
  - `VERSION`
  - `project-template/docs/standards/PINNED_DEPENDENCIES.json`
  - `1-install-global.ps1`
  - `2-apply-to-project.ps1`
  - `3-uninstall.ps1`
  - `verify-setup.ps1`
  - `package-release.ps1`
  - `tests/Run-Tests.ps1`
  - `tests/Test-ReleaseIntegrity.ps1`
  - `tests/Unit.Tests.ps1`
  - `tests/Security.Tests.ps1`
  - `tests/Integration.Tests.ps1`
  - `README.md`
  - `START-HERE.md`
  - `CHANGELOG.md`
  - `.github/workflows/ci.yml`

### Phase 3: PSScriptAnalyzer Quality & Warning Classification
- Execute [`tests/Run-ScriptAnalyzer.ps1`](file:///c:/Users/micha/Music/setup/antigravity-setup%202/tests/Run-ScriptAnalyzer.ps1) to verify 0 errors across all 12 scripts.
- Classify all 225 findings into FIXED, ACCEPTED_WITH_JUSTIFICATION, FALSE_POSITIVE, DEFERRED, or UNRESOLVED.
- Generate [`audit-reports/V232_SCRIPTANALYZER_REPORT.json`](file:///c:/Users/micha/Music/setup/antigravity-setup%202/audit-reports/V232_SCRIPTANALYZER_REPORT.json) and `.md`.

### Phase 4: Full Automated Regression Test Execution
- Execute [`tests/Run-Tests.ps1`](file:///c:/Users/micha/Music/setup/antigravity-setup%202/tests/Run-Tests.ps1) with `-ReleaseMode -OutputFile logs/test-run-evidence.json`.
- Verify 100% pass rate across all 87 tests (67 Pester + 20 Native).
- Generate [`audit-reports/V232_TEST_EVIDENCE.json`](file:///c:/Users/micha/Music/setup/antigravity-setup%202/audit-reports/V232_TEST_EVIDENCE.json) and [`TEST-REPORT.md`](file:///c:/Users/micha/Music/setup/antigravity-setup%202/TEST-REPORT.md).

### Phase 5: Production Release Documentation & Checklist
- Generate root release documentation:
  - [`RELEASE-NOTES.md`](file:///c:/Users/micha/Music/setup/antigravity-setup%202/RELEASE-NOTES.md)
  - [`RELEASE-CHECKLIST.md`](file:///c:/Users/micha/Music/setup/antigravity-setup%202/RELEASE-CHECKLIST.md)
  - [`audit-reports/V232_SECURITY_REPORT.md`](file:///c:/Users/micha/Music/setup/antigravity-setup%202/audit-reports/V232_SECURITY_REPORT.md)
  - [`audit-reports/V232_REMEDIATION_LOG.md`](file:///c:/Users/micha/Music/setup/antigravity-setup%202/audit-reports/V232_REMEDIATION_LOG.md)
  - [`audit-reports/V232_MCP_VERIFICATION.json`](file:///c:/Users/micha/Music/setup/antigravity-setup%202/audit-reports/V232_MCP_VERIFICATION.json) and `.md`
  - [`audit-reports/V232_ACCEPTANCE_MATRIX.md`](file:///c:/Users/micha/Music/setup/antigravity-setup%202/audit-reports/V232_ACCEPTANCE_MATRIX.md)

### Phase 6: Deterministic Packaging & Release Certification
- Update [`package-release.ps1`](file:///c:/Users/micha/Music/setup/antigravity-setup%202/package-release.ps1) to stage all final documents and audit evidence prior to manifest generation.
- Execute [`package-release.ps1`](file:///c:/Users/micha/Music/setup/antigravity-setup%202/package-release.ps1) to:
  - Run pre-release tests in `ReleaseMode`.
  - Assemble clean staging directory.
  - Generate deterministic [`SHA256SUMS.txt`](file:///c:/Users/micha/Music/setup/antigravity-setup%202/SHA256SUMS.txt) (UTF-8 without BOM).
  - Compress `antigravity-setup-v2.1.3.2-master.zip`.
  - Generate detached checksum `antigravity-setup-v2.1.3.2-master.zip.sha256`.
  - Extract to clean sandbox and verify 100% bit-for-bit with `Test-ReleaseIntegrity.ps1 -StrictInventory`.
  - Run sandbox diagnostic verifier.
- Generate [`audit-reports/V232_FINAL_AUDIT.md`](file:///c:/Users/micha/Music/setup/antigravity-setup%202/audit-reports/V232_FINAL_AUDIT.md) and [`.json`](file:///c:/Users/micha/Music/setup/antigravity-setup%202/audit-reports/V232_FINAL_AUDIT.json).

