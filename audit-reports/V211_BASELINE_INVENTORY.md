# Antigravity Setup V2.1.1 — Baseline Inventory
**Date:** November 19, 2026  
**Repository Working Directory:** `C:\Users\micha\Music\setup\antigravity-setup 2`  
**Baseline Version:** 2.1.0  
**Target Release:** 2.1.1  
**Backup Path:** `.backups/v2.1-baseline-20261119-203056` (98 files)

---

## 1. Directory Tree & File Inventory

The repository consists of the following structure (98 active files in scope, excluding `.backups` and `logs`):

```text
antigravity-setup 2/
├── .gitignore
├── 1-install-global.ps1
├── 2-apply-to-project.ps1
├── 3-uninstall.ps1
├── CHANGELOG.md
├── package-release.ps1
├── README.md
├── SHA256SUMS.txt
├── verify-setup.ps1
├── VERSION
├── .github/
│   └── workflows/
│       └── ci.yml
├── audit-reports/
│   ├── 01_INITIAL_AUDIT.md through 11_FINAL_SUMMARY.md
│   ├── INITIAL_AUDIT.md
│   ├── V21_FINAL_INDEPENDENT_AUDIT.md
│   ├── V21_REFERENCE_IMPLEMENTATION_MATRIX.md
│   ├── V21_SECURITY_MASTER_AUDIT.md
│   ├── V21_SOURCE_INVENTORY.md
│   └── mcp/
│       ├── CONTEXT7_VERIFICATION.md
│       ├── PLAYWRIGHT_VERIFICATION.md
│       └── SCRAPLING_VERIFICATION.md
├── project-template/ (63 files)
│   ├── .agents/
│   │   ├── rules/ (3 files)
│   │   │   ├── antigravity-rules.md
│   │   │   ├── context7-rules.md
│   │   │   └── seo-website-rules.md
│   │   ├── workflows/ (7 files)
│   │   │   ├── architecture-diagram.md
│   │   │   ├── post-launch-seo.md
│   │   │   ├── pre-launch-audit.md
│   │   │   ├── security-audit.md
│   │   │   ├── start-project-docs.md
│   │   │   ├── test-with-playwright.md
│   │   │   └── ui-review.md
│   │   └── skills/ (12 skills, 12 files)
│   │       ├── accessibility-audit/SKILL.md
│   │       ├── architecture-review/SKILL.md
│   │       ├── mcp-diagnostics/SKILL.md
│   │       ├── performance-audit/SKILL.md
│   │       ├── playwright-testing/SKILL.md
│   │       ├── powershell-setup-verify/SKILL.md
│   │       ├── project-docs/SKILL.md
│   │       ├── project-init/SKILL.md
│   │       ├── release-readiness/SKILL.md
│   │       ├── security-audit/SKILL.md
│   │       ├── seo-audit/SKILL.md
│   │       └── ui-review/SKILL.md
│   ├── docs/
│   │   ├── reference/ (16 files)
│   │   │   ├── 15 foundational text guides (.txt)
│   │   │   └── SLASH_PROMPT_INDEX.md
│   │   ├── standards/ (4 files)
│   │   │   ├── ARCHITECTURE_STANDARDS.md
│   │   │   ├── DEVELOPMENT_STANDARDS.md
│   │   │   ├── PINNED_DEPENDENCIES.json
│   │   │   └── PRODUCTION_CHECKLIST.md
│   │   └── templates/ (15 files)
│   │       ├── API_SPECIFICATION.md, APP_FLOW.md, ARCHITECTURE.md
│   │       ├── BACKEND_SCHEMA.md, CHANGELOG.md, DECISIONS.md
│   │       ├── DEPLOYMENT.md, IMPLEMENTATION_PLAN.md, MEMORY.md
│   │       ├── PRD.md, SECURITY.md, TASKS.md, TEST_PLAN.md
│   │       ├── TRD.md, UI_UX_DESIGN.md
│   │   └── seo-rules/ (6 files)
│   │       ├── SEO-INDEXING.md, SEO-LOCAL.md, SEO-ONPAGE.md
│   │       ├── SEO-PROGRAMMATIC.md, SEO-SCHEMA.md, SEO-TECHNICAL.md
└── tests/ (5 files)
    ├── Compatibility.Tests.ps1
    ├── Integration.Tests.ps1
    ├── Run-Tests.ps1
    ├── Security.Tests.ps1
    └── Unit.Tests.ps1
```

---

## 2. File Classification Breakdown

| Component Group | File Count | Purpose & Health Status |
|:---|:---:|:---|
| **Root PowerShell Automation** | 5 | `1-install-global.ps1`, `2-apply-to-project.ps1`, `3-uninstall.ps1`, `verify-setup.ps1`, `package-release.ps1`. Syntax valid. |
| **Root Metadata & Docs** | 5 | `README.md`, `CHANGELOG.md`, `VERSION`, `.gitignore`, `SHA256SUMS.txt`. Needs version bump to 2.1.1 and checksum fix. |
| **CI/CD Workflows** | 1 | `.github/workflows/ci.yml`. Contains outdated dependency property names and parameter mismatches. |
| **Automated Test Suites** | 5 | Unit, Security, Compatibility, Integration, Master Runner. Requires discrete test evidence and dual execution modes. |
| **Agent Rules** | 3 | Always-on & triggered rules. Valid Markdown < 12k chars. |
| **Workflows** | 7 | Markdown slash workflows. Valid < 12k chars. |
| **Agent Skills** | 12 | Validated `SKILL.md` packages with YAML frontmatter. |
| **Doc Templates** | 15 | Skeleton templates with strict `[TODO: ...]` placeholders. |
| **Engineering Standards** | 4 | Multi-stack architecture, dev standards, 42-page production checklist, pinned dependency catalog. |
| **Reference Guides & SEO** | 22 | 16 reference documents (all 21 original references accounted for) + 6 SEO rule specifications. |
| **Audit Reports** | 19 | Historical audit documentation and V2.1 audit reports. |
| **Total Active Files** | **98** | Tracked in baseline inventory. |

