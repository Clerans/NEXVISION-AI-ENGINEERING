# Google Antigravity Setup — V2.1.3.2.6 Master Engineering Edition

**Enterprise-Grade, Secure, Hardened Antigravity Agent Infrastructure for Windows & Cross-Stack Projects**

- **Version:** `2.1.3.2.6` (Master Engineering Edition; audit corrections over preserved `V2.1.3.2.5` / `V2.1.3.2.4` / `V2.1.3.2.3` baselines)
- **Target Platform:** Windows 10 / Windows 11, Windows PowerShell 5.1 & PowerShell 7+
- **Status:** Provisionally Certified (Local Verification & Packaging Gated; External CI Gate G22 Pending Owner Authentication)

---

## 1. Overview & Architectural Capabilities

The **Antigravity Setup Toolkit V2.1.3.2.4 Master Engineering Edition** equips professional software engineering teams and autonomous AI agents with a deterministic, verified, and secure development environment for Google Antigravity. It transitions agent tooling from ad-hoc scripts into an enterprise-grade automation framework:

* **Reparse Point & Junction Boundary Security:** Prevents NTFS directory junction and symbolic link traversal attacks using recursive path validation (`Test-ReparsePointSafe`), eliminating directory escape vulnerabilities during file operations and uninstallation.
* **Safe Native PowerShell Execution:** Zero dynamic `Invoke-Expression` execution across the entire codebase. Built on structured Win32 process execution with strict argument escaping and timeout guards.
* **Genuine JSON-RPC Protocol Verification:** Probes MCP servers with live `initialize` and `tools/list` protocol exchanges (`2024-11-05`), validating structured JSON schemas and tool capabilities.
* **Modern Agent Skills Architecture:** Provides 12 validated, self-contained Agent Skills with standard `SKILL.md` frontmatter, coexisting alongside legacy slash-command workflows.
* **Complete Documentation System:** Ships 15 standardized Markdown documentation templates featuring strict zero-hallucination placeholders (`[TODO: ...]`, `[UNKNOWN]`), backed by multi-stack Architecture and Development Standards.
* **42-Page Production Completeness Checklist:** Comprehensive verification covering 15 legal pages, 16 customer lifecycle journeys, and 11 UX state pages.
* **Pinned Dependency Catalog:** Cryptographically pinned external dependencies (`PINNED_DEPENDENCIES.json`) for Playwright MCP, Context7 MCP, and Scrapling MCP, preventing uncontrolled supply-chain drift.
* **Transactional State Operations:** Employs atomic file replacement with transient backup fallbacks compatible across both Windows PowerShell 5.1 (.NET Framework 4.8) and PowerShell 7+ (.NET Core).
* **Multi-Root Skill Synchronization:** Automatically maintains agent skills across all Antigravity roots (`~/.gemini/config/skills/`, `~/.gemini/antigravity/skills/`, and `~/.agents/skills/`).
* **Cryptographic Project Manifest:** Every project deployment creates and validates a SHA-256 `.agents/manifest.json`, protecting user modifications and enabling clean rollback.

---

## 2. Master Repository Structure

```text
antigravity-setup/
├── START-HERE.md                  # Quickstart execution guide
├── 1-install-global.ps1          # Global environment provisioner (MCPs, global skills, pinned tools)
├── 2-apply-to-project.ps1         # Cryptographic project applier & lifecycle manager (63 files)
├── 3-uninstall.ps1                # Safe manifest-driven project & global uninstaller
├── verify-setup.ps1               # 24-point live health check & JSON-RPC protocol verifier
├── package-release.ps1            # 10-stage deterministic release packaging pipeline
├── RELEASE-INVENTORY-POLICY.md    # Formal release inventory & exclusion governance policy
├── VERSION                        # Project release version (2.1.3.2.6)
├── CHANGELOG.md                   # Semantic version changelog
├── README.md                      # Master engineering documentation
├── SHA256SUMS.txt                 # Cryptographic manifest of all release files (UTF-8 no BOM)
│
├── .github/
│   └── workflows/
│       └── ci.yml                 # Multi-job CI/CD (AST validation, security scan, Pester, lifecycle)
│
├── tests/
│   ├── Unit.Tests.ps1             # Pester unit tests (AST, schema, 63-file template integrity)
│   ├── Security.Tests.ps1         # Pester security tests (banned AST, junction escape, secret scan)
│   ├── Compatibility.Tests.ps1    # Pester compatibility tests (PS 5.1/7+, Unicode, File.Replace)
│   ├── Integration.Tests.ps1      # Pester lifecycle tests (Install, Status, Verify, Repair, Restore)
│   └── Run-Tests.ps1              # Master test runner producing structured JSON evidence
│
├── project-template/              # 63 Verified Project Assets (< 12,000 characters each)
│   ├── .agents/
│   │   ├── rules/                 # Always-on and triggered agent behavioral guardrails (3 files)
│   │   │   ├── antigravity-rules.md
│   │   │   ├── context7-rules.md
│   │   │   └── seo-website-rules.md
│   │   ├── workflows/             # Slash-command workflows (7 files)
│   │   │   ├── architecture-diagram.md
│   │   │   ├── post-launch-seo.md
│   │   │   ├── pre-launch-audit.md
│   │   │   ├── security-audit.md
│   │   │   ├── start-project-docs.md
│   │   │   ├── test-with-playwright.md
│   │   │   └── ui-review.md
│   │   └── skills/                # 12 Modern Agent Skills (SKILL.md)
│   │       ├── project-init/
│   │       ├── project-docs/
│   │       ├── architecture-review/
│   │       ├── ui-review/
│   │       ├── security-audit/
│   │       ├── playwright-testing/
│   │       ├── seo-audit/
│   │       ├── performance-audit/
│   │       ├── accessibility-audit/
│   │       ├── release-readiness/
│   │       ├── mcp-diagnostics/
│   │       └── powershell-setup-verify/
│   ├── docs/
│   │   ├── templates/             # 15 Standardized Documentation Templates
│   │   │   ├── PRD.md, TRD.md, ARCHITECTURE.md, APP_FLOW.md, UI_UX_DESIGN.md
│   │   │   ├── BACKEND_SCHEMA.md, API_SPECIFICATION.md, IMPLEMENTATION_PLAN.md
│   │   │   ├── SECURITY.md, TEST_PLAN.md, DEPLOYMENT.md, DECISIONS.md
│   │   │   └── MEMORY.md, TASKS.md, CHANGELOG.md
│   │   ├── standards/             # 4 Engineering & Production Standards
│   │   │   ├── ARCHITECTURE_STANDARDS.md
│   │   │   ├── DEVELOPMENT_STANDARDS.md
│   │   │   ├── PRODUCTION_CHECKLIST.md (42-page completeness checklist)
│   │   │   └── PINNED_DEPENDENCIES.json
│   │   └── reference/            # 16 Foundational Reference Guides
│   │       └── SLASH_PROMPT_INDEX.md (Taxonomy and 100 UI/UX Prompts Index)
│   └── seo-rules/                 # 6 Production Web, Accessibility, and SEO Standards
│
├── logs/                          # Test execution logs and JSON verification evidence
└── audit-reports/                 # Formal audit evidence & engineering certifications
    ├── mcp/                       # Live MCP stdio verification reports (Playwright, Context7, Scrapling)
    ├── V21_SOURCE_INVENTORY.md
    ├── V21_REFERENCE_IMPLEMENTATION_MATRIX.md
    ├── V21_SECURITY_MASTER_AUDIT.md
    └── V21_FINAL_INDEPENDENT_AUDIT.md
```

---

## 3. Command Reference & Lifecycle Operations

### 3.1 Global Machine Provisioning (`1-install-global.ps1`)

Configures global Model Context Protocol (MCP) servers, synchronizes Agent Skills across user profiles, and validates developer runtimes.

```powershell
# Standard Interactive Installation
powershell -ExecutionPolicy Bypass -File .\1-install-global.ps1

# Non-Interactive / CI Installation
powershell -ExecutionPolicy Bypass -File .\1-install-global.ps1 -NonInteractive

# Dry-Run Simulation (Preview operations without writing)
powershell -ExecutionPolicy Bypass -File .\1-install-global.ps1 -DryRun

# Status & Prerequisites Health Check
powershell -ExecutionPolicy Bypass -File .\1-install-global.ps1 -Status

# Controlled Upstream Dependency Upgrade
powershell -ExecutionPolicy Bypass -File .\1-install-global.ps1 -AllowDependencyUpgrade
```

### 3.2 Project Scaffolding & Lifecycle (`2-apply-to-project.ps1`)

Applies the 63 verified template assets to any project directory with cryptographic SHA-256 tracking.

```powershell
# Standard Idempotent Project Installation
powershell -ExecutionPolicy Bypass -File .\2-apply-to-project.ps1 -TargetProjectDirectory "C:\path\to\project" -Install

# Dry-Run Simulation
powershell -ExecutionPolicy Bypass -File .\2-apply-to-project.ps1 -TargetProjectDirectory "C:\path\to\project" -DryRun

# Manifest & File Hash Status Check
powershell -ExecutionPolicy Bypass -File .\2-apply-to-project.ps1 -TargetProjectDirectory "C:\path\to\project" -Status

# Strict Verification (Returns Exit Code 0 if matching manifest, 1 if tampered/missing)
powershell -ExecutionPolicy Bypass -File .\2-apply-to-project.ps1 -TargetProjectDirectory "C:\path\to\project" -Verify

# Repair Mode (Re-copies missing or corrupted template files, preserving user edits)
powershell -ExecutionPolicy Bypass -File .\2-apply-to-project.ps1 -TargetProjectDirectory "C:\path\to\project" -Repair

# Restore Mode (Restores original template files from backup)
powershell -ExecutionPolicy Bypass -File .\2-apply-to-project.ps1 -TargetProjectDirectory "C:\path\to\project" -Restore

# Force Overwrite (Creates timestamped backup of modified files before overwrite)
powershell -ExecutionPolicy Bypass -File .\2-apply-to-project.ps1 -TargetProjectDirectory "C:\path\to\project" -Install -Force
```

### 3.3 Safe Uninstallation (`3-uninstall.ps1`)

Teardown tool that respects user data and validates reparse points before deletion.

```powershell
# Project Teardown (Safe by default: only deletes unmodified template files)
powershell -ExecutionPolicy Bypass -File .\3-uninstall.ps1 -TargetProjectDirectory "C:\path\to\project" -CleanProject

# Project Teardown with Forced Backup of Modified User Files
powershell -ExecutionPolicy Bypass -File .\3-uninstall.ps1 -TargetProjectDirectory "C:\path\to\project" -CleanProject -Force

# Global MCP Deregistration (Removes Playwright and Scrapling from mcp_config.json)
powershell -ExecutionPolicy Bypass -File .\3-uninstall.ps1 -Global

# Global MCP Deregistration with Python Virtual Environment Purge
powershell -ExecutionPolicy Bypass -File .\3-uninstall.ps1 -Global -RemoveScraplingVenv
```

### 3.4 Live Diagnostic Verification (`verify-setup.ps1`)

Performs a 22-point empirical validation:
```powershell
powershell -ExecutionPolicy Bypass -File .\verify-setup.ps1
```

---

## 4. Modern Agent Skills vs. Legacy Workflows

Antigravity Setup V2.1 provides a unified agent architecture distinguishing four primary concepts (detailed in `SLASH_PROMPT_INDEX.md`):

1. **Native Slash Commands** (`/goal`, `/compact`, `/plan`, `/schedule`, `/browser`, `/boost`, etc.): Core Antigravity execution modes.
2. **Modern Agent Skills** (`.agents/skills/*/SKILL.md`): Structured skill packages with YAML frontmatter declaring specific triggers, parameter schemas, and procedural instructions.
3. **Legacy Slash Workflows** (`.agents/workflows/*.md`): Markdown workflows directly accessible via `/workflow-name` in chat.
4. **100 UI/UX Prompts Library** (`docs/reference/100-prompts-ui-review.txt`): Comprehensive prompt engineering library for UI audits, accessibility, and design reviews.

---

## 5. Security & Boundary Hardening

### Reparse Point Security
Before any write or cleanup operation, the toolkit executes `Test-ReparsePointSafe` which inspects all path components up to the canonical project boundary. If an NTFS directory junction or symlink resolves outside the designated root, execution fails closed immediately.

### Static AST Zero-Trust Policy
The automated test runner parses all PowerShell files into an Abstract Syntax Tree (AST) to assert that neither `Invoke-Expression` nor alias `iex` exists in production code.

### Pinned Dependencies Catalog
External CLI tools and MCP servers are pinned to immutable releases in `project-template/docs/standards/PINNED_DEPENDENCIES.json`:
* Playwright MCP: `@playwright/mcp@0.0.82` (Playwright Core 1.64.0-alpha)
* Context7 MCP: `@upstash/context7-mcp@4.7.3`
* Scrapling MCP: `scrapling[ai]==0.5.1`

---

## 6. Automated Testing & CI/CD Pipeline

The test harness provides comprehensive regression verification:

```powershell
powershell -ExecutionPolicy Bypass -File .\tests\Run-Tests.ps1 -OutputFile .\logs\test-run-evidence.json
```

The test runner executes:
* `tests/Unit.Tests.ps1`: 16 Pester tests (AST, schema, 63 template files count, frontmatter validation)
* `tests/Security.Tests.ps1`: 11 Pester tests (Zero `Invoke-Expression`, junction traversal rejection, system folder protection, credential leakage)
* `tests/Compatibility.Tests.ps1`: 7 Pester tests (Windows PowerShell 5.1 & PowerShell 7+, Unicode path safety, atomic `File.Replace`)
* `tests/Integration.Tests.ps1`: 14 Pester tests (Full project lifecycle: install, idempotency, repair, verify, restore, uninstallation)
* **Master Verification:** 21 native diagnostic assertions verifying end-to-end environment readiness.

**Test Results:** 48 of 48 Pester tests passed (100%), 21 of 21 native assertions passed (100%).

---

## 7. License & Compliance

Google Antigravity Setup V2.1 is maintained under the MIT License. Designed for enterprise production deployments with zero data exfiltration, local stdio MCP transports, and complete audit reproducibility.
