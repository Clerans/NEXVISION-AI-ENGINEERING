# Phase 1: Full Initial Source Code & Architecture Audit

**Target Package:** Antigravity Setup Bundle (`c:\Users\micha\Music\antigravity-setup`)  
**Auditor:** Principal Software Architect & Release Engineering Team  
**Date:** 2026-11-15  
**Baseline Estimated Readiness:** 65.0%

---

## 1. Executive Summary

A comprehensive source code, architecture, and security audit was performed across all scripts (`1-install-global.ps1`, `2-apply-to-project.ps1`), templates (`project-template/`), rules, workflows, and documentation. 

While the concept and documentation set are rich and well-structured, the initial codebase contained critical architectural, security, and reliability defects that prevent production-grade unattended usage:
1. **Unsafe Dynamic Execution:** `1-install-global.ps1` used `Invoke-Expression` for running installation commands, exposing the script to command injection, quoting breakage, and unpredictable execution.
2. **Deficient Error Handling:** Command failures in `1-install-global.ps1` only emitted non-terminating warnings (`Write-Warning`) and ignored exit codes, allowing partially failed setups to report false success.
3. **Hardcoded Interactive Blocking:** The global installer relied exclusively on interactive `Read-Host [Y/n]` prompts, making it impossible to run in CI/CD, headless environments, or unattended pipelines.
4. **Non-Atomic MCP Configuration:** Configuration files were read and written directly with `[System.IO.File]::WriteAllText`, risking configuration loss or JSON corruption upon process interruption.
5. **Destructive Project Application:** `2-apply-to-project.ps1` provided `-Force` which overwrote user files without creating backups, manifest tracking, or rollback capability.
6. **No Uninstaller:** The repository lacked any uninstallation mechanism (`3-uninstall.ps1`) to safely reverse global or project-level changes.
7. **No Automated Regression Tests & CI:** Zero test coverage existed for parameter validation, error propagation, or idempotency.

---

## 2. Granular Findings & Root Cause Analysis

### 2.1 File: `1-install-global.ps1`

| Finding ID | Lines | Severity | Category | Description & Root Cause | Remediation Plan |
|---|---|---|---|---|---|
| **AUD-01** | L15-L19 | **CRITICAL** | Security / Correctness | `Run` function uses `Invoke-Expression $cmd`. `Invoke-Expression` evaluates strings dynamically in the current shell scope, leading to command injection vulnerabilities, broken argument parsing on spaces/Unicode, and inability to safely escape subprocess flags. | Replace with native Process Execution (`System.Diagnostics.Process` or `& $Executable @Arguments`), with explicit argument arrays, exit-code capture, and standard error handling. |
| **AUD-02** | L18 | **HIGH** | Reliability | `if ($LASTEXITCODE -ne 0) { Write-Warning ... }`. Failed critical steps do not abort the script or record structured errors; `$LASTEXITCODE` is not cleared before native cmdlets, leading to false negatives and silent downstream failures. | Implement a strict Result Model (`SUCCESS`, `FAILED`, `SKIPPED`, `BLOCKED`, `ALREADY_INSTALLED`) and propagate fatal errors immediately on mandatory components. |
| **AUD-03** | L10-L13 | **MEDIUM** | Automation | `Read-Host` blocks execution in automated, headless, or CI environments. No non-interactive execution mode exists. | Add parameter flags: `-Interactive`, `-NonInteractive`, `-DryRun`, `-Status`, `-Repair`, and `-Components`. Validate parameter combinations safely. |
| **AUD-04** | L8, L22-43 | **HIGH** | Data Integrity | `Add-McpServer` writes directly to `$McpConfig` without atomic staging (temp file + atomic move) and checks only a single hardcoded path (`$env:USERPROFILE\.gemini\config\mcp_config.json`). | Implement transactional atomic writes (read -> validate -> backup -> write to temp in same dir -> atomic move -> verify). Add support for multi-root discovery. |
| **AUD-05** | L45-57 | **MEDIUM** | Prerequisites | Prerequisite check verifies only `node`, `npm`, `npx` and throws unformatted exceptions. It fails to check Windows OS, PowerShell version (5.1 vs 7+), filesystem permissions, or Python before step 2b. | Implement a structured prerequisite matrix that validates OS, PowerShell, Node.js, Python, Git, and write permissions, distinguishing mandatory vs optional requirements. |
| **AUD-06** | L60-86 | **MEDIUM** | Supply Chain | Skills are fetched from unpinned remote branches (`addyosmani/agent-skills`, `tt-a1i/archify`, `D4Vinci/Scrapling`) without hash verification or fallback. | Document and pin immutable tags/revisions, and provide local fallback or offline capability. |
| **AUD-07** | L67, 73, 78, 84 | **HIGH** | Agent Discovery | `npx skills add ... --agent antigravity --global --copy` copies skills into `~/.agents/skills/`. However, Antigravity global runtime primarily indexes `~/.gemini/config/skills/` and `~/.gemini/antigravity/skills/`. | Ensure the installer verifies and synchronizes skills across all verified Antigravity global roots. |
| **AUD-08** | L94-117 | **HIGH** | MCP Verification | Playwright uses `@playwright/mcp@latest` (floating version) and Scrapling venv install does not verify process startup, JSON-RPC initialize, or tool listing. | Implement live MCP health check (process launch, stdio ping, tool enumeration) during verification. |

---

### 2.2 File: `2-apply-to-project.ps1`

| Finding ID | Lines | Severity | Category | Description & Root Cause | Remediation Plan |
|---|---|---|---|---|---|
| **AUD-09** | L13-15 | **HIGH** | Path Validation | Does not sanitize `ProjectPath` against system directories (`C:\Windows`, `C:\`), does not resolve relative/canonical paths, and does not check for junction/symlink directory escape. | Implement rigorous path validation: canonicalize path, verify write permissions, ensure path is not a system root, and check target filesystem. |
| **AUD-10** | L22-29 | **CRITICAL** | Data Loss | When `-Force` is passed, existing project files are overwritten silently without creating a timestamped backup. | Before overwriting any file in `-Force` mode, create a timestamped backup in `.agents/.backups/` and record the change in a manifest. |
| **AUD-11** | L17-30 | **HIGH** | Auditability | No installation manifest (`.agents/manifest.json`) is created. There is no cryptographic hash (SHA-256) tracking to know which files belong to the toolkit vs modified by the developer. | Generate a machine-readable `.agents/manifest.json` containing file paths, timestamps, SHA-256 hashes, and version metadata. |
| **AUD-12** | L6-9 | **MEDIUM** | Usability | Missing `-DryRun`, `-Status`, and `-Repair` modes. Users cannot inspect what changes would occur before running. | Add `-DryRun`, `-Status`, and `-Repair` switch parameters with detailed diff previews. |

---

### 2.3 Repository Architecture & Uninstallation

| Finding ID | Component | Severity | Category | Description & Root Cause | Remediation Plan |
|---|---|---|---|---|---|
| **AUD-13** | Root | **HIGH** | Lifecycle | Completely missing `3-uninstall.ps1`. Users have no sanctioned, safe path to revert project application or global registrations. | Develop `3-uninstall.ps1` supporting both global MCP/skill cleanup and project template removal with backup preservation and manifest verification. |
| **AUD-14** | Root | **HIGH** | Quality Assurance | Zero test infrastructure (`tests/` directory did not exist). No Pester unit tests, no integration test harness, no static analysis. | Build a comprehensive automated test suite with Pester covering unit, integration, error recovery, and path safety scenarios. |
| **AUD-15** | CI/CD | **MEDIUM** | DevOps | No `.github/workflows/ci.yml` exists to continuously validate PowerShell syntax, static analysis rules, and unit test pass rates. | Implement `.github/workflows/ci.yml` with PSScriptAnalyzer, Pester, and secret scanning. |

---

## 3. Baseline Production Readiness Calculation

Using the weighted 8-category production readiness model:

| Category | Weight | Baseline Score | Weighted Contribution | Key Deficiencies |
|---|---:|---:|---:|---|
| **Architecture & Implementation** | 10% | 70% | 7.0% | Functional structure exists, but lacks uninstallation, manifest tracking, and structured result models. |
| **Installer Reliability** | 15% | 50% | 7.5% | Relies on `Invoke-Expression`, `Write-Warning` error suppression, and unverified process completion. |
| **MCP Integration** | 15% | 65% | 9.75% | Non-atomic file writes, single-path assumption, unpinned `@latest` packages, no JSON-RPC health check. |
| **Agent Rules & Workflows** | 10% | 85% | 8.5% | Rules and workflows are well-written and under 12k chars, but have minor UTF-8 encoding artifacts. |
| **Security & Hardening** | 20% | 55% | 11.0% | `Invoke-Expression` execution risk, lack of path boundary enforcement, unbacked overwrite risk. |
| **Automated Testing** | 15% | 10% | 1.5% | No test suites, no Pester tests, no mocks or disposable testing environments. |
| **Recovery & Uninstallation** | 10% | 30% | 3.0% | No uninstall script, no rollback on partial failure, no backup on `-Force` overwrite. |
| **Documentation** | 5% | 75% | 3.75% | Good reference docs, but missing CLI parameter flags, troubleshooting, and testing guides. |
| **Total** | **100%** | — | **52.0%** | *(Initial subjective estimate of 65% was overly optimistic; empirical baseline is 52.0%).* |

---

## 4. Prioritized Remediation Roadmap

1. **Phase 2:** Complete rewrite of `1-install-global.ps1` with native execution, strict error codes, safe parameter modes, atomic MCP updates, and multi-root discovery.
2. **Phase 3 & 4 & 5:** MCP configuration hardening, version pinning, and live MCP protocol/health verification helpers.
3. **Phase 6:** Skill path resolution and multi-root synchronization.
4. **Phase 7:** Production hardening of `2-apply-to-project.ps1` with path canonicalization, manifest generation with SHA-256 hashes, backup-before-overwrite, and dry-run/status/repair modes.
5. **Phase 8:** Construction of `3-uninstall.ps1` with manifest-verified resource deletion and backup preservation.
6. **Phase 9:** Comprehensive security review and elimination of dynamic evaluation.
7. **Phase 10:** Cleaning encoding and validating workflows.
8. **Phase 11 & 12:** Automated Pester test suite (`tests/`) and CI quality gate (`.github/workflows/ci.yml`).
9. **Phase 13-18:** Execution of all tests, logging, reports generation, and empirical re-scoring.

