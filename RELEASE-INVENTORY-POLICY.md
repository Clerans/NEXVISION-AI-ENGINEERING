# Release Inventory & Exclusion Policy — Google Antigravity Setup

- **Version:** `2.1.3.2.4` (Master Engineering Edition)
- **Effective Date:** 2026-11-21
- **Target OS:** Windows 10 / Windows 11 (Windows PowerShell 5.1 & PowerShell 7+)
- **Authority:** Independent Quality Auditor, Release Engineering Specialist & DevSecOps Architect

---

## 1. Executive Purpose & Scope

This policy formally defines the file inventory governance, cryptographic manifest inclusion rules, and exclusion classifications for the Google Antigravity Setup Toolkit. It establishes an unambiguous contract separating release-track distributable artifacts from local execution telemetry, diagnostic caches, and historical backup records.

All production release packaging, continuous integration runners, and independent verification harnesses (`package-release.ps1`, `tests/Test-ReleaseIntegrity.ps1`, and `.github/workflows/ci.yml`) must strictly adhere to this inventory policy.

---

## 2. Inventory Classification Categories

All files residing within the repository workspace belong to exactly one of the following mutually exclusive categories:

| Category | Description | Tracked by Git | Included in `SHA256SUMS.txt` | Included in Distributable ZIP |
| :--- | :--- | :---: | :---: | :---: |
| **Category A: Approved Core Release Files** | Root PowerShell scripts, core documentation, version declaration, and root configuration. | **Yes** | **Yes** | **Yes** |
| **Category B: Approved Project Templates** | The 63 agent rules, workflows, skills, architecture standards, and templates. | **Yes** | **Yes** | **Yes** |
| **Category C: Approved Automated Test Suites** | Unit, integration, security, compatibility tests, and test orchestration runners. | **Yes** | **Yes** | **Yes** |
| **Category D: Approved CI/CD Workflows** | GitHub Actions quality gate workflows under `.github/workflows/`. | **Yes** | **Yes** | **Yes** |
| **Category E.1: Approved Formal Audit Reports** | Formal baseline, security, MCP, and release certification reports under `audit-reports/`. | **Yes** | **Yes** | **Yes** |
| **Category E.2: Approved Frozen Release Evidence Logs** | 7 frozen JSON execution evidence logs staged under `logs/` at release freeze. | **No** (Git-ignored) | **Yes** | **Yes** |
| **Category F: Local Ephemeral Runtime Logs (Excluded)** | Ephemeral installer and development run telemetry (`logs/install-global-*.json`, ad-hoc test output) generated during manual runs. | **No** (Ignored) | **No** | **No** |
| **Category G: Historical Backup Archives (Excluded)** | Version baseline archives and migration records under `.backups/`. | **No** (Ignored) | **No** | **No** |
| **Category H: Distributable Release Packages** | The final zipped distributable (`antigravity-setup-v*.zip`) and detached hash (`.sha256`). | **No** (Release Artifact) | **No** (Parent of manifest) | **Output Payload** |

---

## 3. Explicit Inclusion Allowlist (The Distributable Payload)

Only the following files and directories are permitted into the clean staging environment and the resulting `antigravity-setup-v2.1.3.2.4-master.zip` release archive:

### 3.1 Approved Root Files
1. `1-install-global.ps1`: Global Antigravity installer and MCP orchestrator.
2. `2-apply-to-project.ps1`: Project template deployment and state manifest applier.
3. `3-uninstall.ps1`: Safe rollback uninstaller with junction traversal defense.
4. `verify-setup.ps1`: Comprehensive diagnostics and MCP JSON-RPC protocol verifier.
5. `package-release.ps1`: Deterministic staging, packaging, and cryptographic certification runner.
6. `VERSION`: Single source of truth version string (`2.1.3.2.4`).
7. `START-HERE.md`: Rapid onboarding and execution guide.
8. `README.md`: Master architectural overview and engineering reference.
9. `CHANGELOG.md`: Structured semantic version change log.
10. `RELEASE-NOTES.md`: Official V2.1.3.2.4 release notes and certification ledger.
11. `RELEASE-CHECKLIST.md`: Pre-release verification checklist.
12. `TEST-REPORT.md`: Master regression test metrics and exit code certification.
13. `RELEASE-INVENTORY-POLICY.md`: This inventory governance policy document.
14. `.gitignore`: Git exclusion patterns enforcing policy boundaries.

### 3.2 Approved Directories
- `project-template/`: Exactly 63 files across `.agents/rules/`, `.agents/workflows/`, `.agents/skills/`, and `docs/`.
- `tests/`: Automated test suites (`Unit.Tests.ps1`, `Integration.Tests.ps1`, `Security.Tests.ps1`, `Compatibility.Tests.ps1`), test runner (`Run-Tests.ps1`), static analysis runner (`Run-ScriptAnalyzer.ps1`), and integrity verifier (`Test-ReleaseIntegrity.ps1`).
- `.github/workflows/`: Master CI quality gate workflow (`ci.yml`).
- `audit-reports/`: Authoritative architectural, security, MCP, and release audit certifications.
- `logs/` (Approved Frozen Release Evidence Logs — Exactly 7 Files):
  - `logs/test-run-evidence.json`
  - `logs/psscriptanalyzer-results.json`
  - `logs/mcp-verification-evidence.json`
  - `logs/release-integrity-evidence.json`
  - `logs/V2321_RELEASE_INTEGRITY_EVIDENCE.json`
  - `logs/V2322_RELEASE_INTEGRITY_EVIDENCE.json`
  - `logs/V323_RELEASE_EVIDENCE.json`

---

## 4. Exclusion Classification & Governance Rules

### 4.1 Local Installer Execution Logs (`logs/install-global-*.json`)
- **Count Identified in Forensic Audit:** Exactly 64 historical files (e.g., `install-global-20261119-190100.json`).
- **Nature:** Ephemeral telemetry emitted when `1-install-global.ps1` runs on a machine.
- **Exclusion Rationale:** These logs contain local system timestamps, host file paths, and transient execution state unique to individual runs. Including them in distributable releases would leak workstation telemetry, cause non-deterministic package hashing, and violate supply chain hygiene.
- **Handling:** Governed by root `.gitignore` pattern `logs/install-global-*.json`. Filtered out of release staging and strictly excluded from `SHA256SUMS.txt`.

### 4.1.1 Dynamic Test Execution Logs vs. Release Manifest Concordance
- **Nature:** When automated test harnesses (such as `Run-ScriptAnalyzer.ps1` or `Run-AdversarialTests.ps1`) are executed in the local development workspace, they emit real-time execution telemetry with dynamic UTC timestamps (e.g., in `logs/psscriptanalyzer-results.json` or `logs/pwsh7-adversarial-test-evidence.json`).
- **Policy Contract:** The authoritative, immutable baseline for release verification is the frozen evidence captured inside `antigravity-setup-v2.1.3.2.4-master.zip` and hashed in `SHA256SUMS.txt`. Standalone development test runs in the local workspace must not be confused with release freeze artifacts. To restore bit-for-bit concordance between the workspace and the release manifest, workspace files must be validated against or restored from the certified release package.

### 4.2 Historical Backup Directories (`.backups/`)
- **Count Identified in Forensic Audit:** Exactly 811 files across 6 baseline snapshots (`v2.0`, `v2.1`, `v2.1.1`, `v2.1.2`, `v2.1.3`, `v2.1.3.1`).
- **Nature:** Immutable local rollback points preserved for disaster recovery.
- **Exclusion Rationale:** Historical baselines contain deprecated code and obsolete configurations.
- **Handling:** Governed by root `.gitignore` pattern `.backups/`. Excluded from staging and manifests.

### 4.3 Python and Build Caches (`__pycache__`, `*.pyc`, `.pytest_cache`)
- **Exclusion Rationale:** Bytecode caches are non-deterministic and machine-specific.
- **Handling:** Explicitly purged during Stage 5 of `package-release.ps1` and ignored by `.gitignore`.

### 4.4 Immutable Release Distributables (`*.zip`, `*.sha256`)
- **Exclusion Rationale:** The release archive is the output artifact generated from the frozen staging directory. Manifest `SHA256SUMS.txt` hashes the *contents* of the release; the ZIP file cannot contain its own hash without circular recursion.
- **Handling:** Distributable archives are placed in the output directory alongside detached checksum files.

---

## 5. Enforcement & Audit Matrix

| Verification Harness | Enforcement Mechanism | Failure Condition |
| :--- | :--- | :--- |
| `package-release.ps1` | Strict Stage 5 explicit file copy allowlist | Throws exception if any unexpected unapproved file is staged. |
| `Test-ReleaseIntegrity.ps1` | `-StrictInventory` flag | Fails with exit code 1 if any unmanifested file exists in the target payload. |
| `.github/workflows/ci.yml` | Step 4 Template File Count Assert | Fails build if template count differs from exactly 63. |
| `tests/Unit.Tests.ps1` | Context 2 File Count & Limit Assert | Fails if template count differs from 63 or characters exceed 12,000. |

---

## 6. Policy Certification

This policy has been independently verified and enforced across all release automation tooling. Any addition or deletion of release files requires formal update to this document, `package-release.ps1`, `tests/Unit.Tests.ps1`, and `.github/workflows/ci.yml`.

