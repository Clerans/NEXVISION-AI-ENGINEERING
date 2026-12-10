# Antigravity Setup V2.1.3.2.1 — Master Engineering Remediation Plan

- **Target Release:** `2.1.3.2.1`
- **Lead Architect:** Principal Software Architect & DevSecOps Architect
- **Execution Date:** 2026-11-21
- **Branch Strategy:** Dedicated release branch `fix/v2.1.3.2-final-certification`

---

## 1. Remediation Objectives & Governance
The primary objective of this engineering cycle is to achieve **100% compliance across all 31 mandatory acceptance gates (G01–G31)**, eliminating all 25 workspace hash mismatches, resolving circular log dependencies, ensuring multi-runtime PowerShell compatibility, and proving bit-for-bit release integrity.

---

## 2. Phased Execution Roadmap

### Phase 1: Baseline Forensics & Inventory Accounting
- Account for all 1,052 physical files on disk.
- Mathematically reconcile the 215 vs 241 active file count (177 tracked + 64 untracked installer logs = 241).
- Identify and catalog the exact causes of the 25 workspace hash mismatches.

### Phase 2: Codebase Remediation & UTF-8 Normalization
- Fix UTF-8 encoding in `tests/Run-Tests.ps1` and `tests/Integration.Tests.ps1` (normalize corrupted `ðŸš€` into genuine UTF-8 `🚀`).
- Add `-NoWriteEvidence` parameter to `tests/Test-ReleaseIntegrity.ps1` to break the self-modifying circular dependency.
- Synchronize toolkit version declaration to `2.1.3.2.1` across all 15 core files.

### Phase 3: Static Analysis Gating & Classification
- Execute PSScriptAnalyzer 1.25.0 across all 12 scripts.
- Assert 0 mandatory errors and 0 unapproved verbs.
- Classify all 227 findings into formal mutually exclusive categories.

### Phase 4: Full Automated Regression Suite
- Run all 87 tests (67 Pester + 20 Native) via `tests/Run-Tests.ps1`.
- Verify 100% pass rate with zero skips and zero failures.
- Collect machine-readable evidence in `logs/test-run-evidence.json`.

### Phase 5: MCP Protocol & Real Tool Verification
- Probe Playwright (`browser_tabs`), Context7 (`resolve-library-id`), and Scrapling (`list_sessions`).
- Complete pagination capability analysis per server.
- Record evidence in `audit-reports/V2321_MCP_VERIFICATION.*`.

### Phase 6: Authoring Final Certification Reports Prior to Freeze
- Author all 21 `V2321_*` audit reports in `audit-reports/`.
- Ensure all report numbers and hashes reference actual empirical data.

### Phase 7: Source Freeze & Deterministic Release Packaging
- Freeze source commit in git (`git commit`).
- Execute `package-release.ps1` to stage files, generate deterministic `SHA256SUMS.txt`, compress `antigravity-setup-v2.1.3.2.1-master.zip`, generate detached `.sha256`, and verify in isolated clean sandbox.
- Run independent verification against root workspace and extracted sandbox.

### Phase 8: Independent Audit & Final Verdict
- Validate all 31 acceptance gates.
- Issue final release certification.

