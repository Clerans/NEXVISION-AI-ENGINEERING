# Antigravity Setup V2.1.3.2 — Baseline Repository Inventory

- **Baseline Date:** 2026-11-21 16:05:00 UTC (21:35:00 Local)
- **Target Version:** `2.1.3.2`
- **Current Git Branch:** `fix/v2.1.3.2-final-certification`
- **Baseline Commit SHA:** `dd13b0ff05aff291e1931bb8249cde6f74878c50`
- **Working Tree Status:** Clean (checkpoint backup created at `.backups/v2.1.3.1-baseline-20261121-213000`)
- **Total Active Files (Excluding `.git` and `.backups`):** 215

---

## 1. File Categorization & Breakdown

| Category | File Count | Scope / Description |
| :--- | :--- | :--- |
| **Root PowerShell Scripts** | 5 | `1-install-global.ps1`, `2-apply-to-project.ps1`, `3-uninstall.ps1`, `verify-setup.ps1`, `package-release.ps1` |
| **Automated Test Scripts** | 7 | `tests/Compatibility.Tests.ps1`, `tests/Integration.Tests.ps1`, `tests/Run-ScriptAnalyzer.ps1`, `tests/Run-Tests.ps1`, `tests/Security.Tests.ps1`, `tests/Test-ReleaseIntegrity.ps1`, `tests/Unit.Tests.ps1` |
| **Project Template Files** | 63 | Reference guides (16), markdown templates (15), engineering standards (4), agent skills (12), agent rules (3), agent workflows (7), SEO rules (6) |
| **Version & Manifest Metadata** | 4 | `VERSION`, `SHA256SUMS.txt`, `.gitignore`, `antigravity-setup-v2.1.3.1-master.zip.sha256` |
| **Root Markdown Documentation** | 4 | `README.md`, `START-HERE.md`, `CHANGELOG.md`, `RELEASE-NOTES.md` (or checklist) |
| **CI/CD Workflows** | 1 | `.github/workflows/ci.yml` |
| **Audit Reports** | 70 | Historical audit reports from V2.0 through V2.1.3.1 |
| **Evidence & Run Logs** | 62 | `logs/test-run-evidence.json`, `logs/mcp-verification-evidence.json`, `logs/psscriptanalyzer-results.json`, `logs/release-integrity-evidence.json`, and historical run logs |
| **Total Active Files** | **215** | Verified active filesystem count |

---

## 2. Release Packaging Scope & Manifest Policy

The production release package is deterministically assembled by `package-release.ps1` into a staging area containing exactly the files required for distribution:
1. Root operational scripts (5)
2. Automated test harness & test suites (7)
3. Project template files (63)
4. Core release documentation (`README.md`, `START-HERE.md`, `CHANGELOG.md`, `VERSION`)
5. CI/CD workflow (`.github/workflows/ci.yml`)
6. Release evidence logs (`test-run-evidence.json`, `mcp-verification-evidence.json`, `psscriptanalyzer-results.json`, `release-integrity-evidence.json`)
7. Release audit reports (`audit-reports/V232_*`)

Excluded from release staging:
- Transient interactive installation logs (`logs/install-global-*.json`)
- Version control (`.git/`)
- Historical local developer backups (`.backups/`)
- Python bytecode caches (`__pycache__/`, `*.pyc`)

