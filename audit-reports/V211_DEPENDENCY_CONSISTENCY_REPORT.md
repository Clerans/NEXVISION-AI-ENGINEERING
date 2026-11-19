# Antigravity Setup V2.1.1 — Dependency Consistency Report
**Evaluation Date:** November 19, 2026  
**Auditor:** DevSecOps Lead & Configuration Management Engineer  
**Canonical Source of Truth:** `project-template/docs/standards/PINNED_DEPENDENCIES.json`  

---

## 1. Single Source of Truth Alignment

All external dependencies across the toolkit were audited for version drift and naming consistency:

| Dependency | Ecosystem | Pinned Version | Catalog Definition (`PINNED_DEPENDENCIES.json`) | Installer Constant (`1-install-global.ps1`) | CI Workflow Check (`.github/workflows/ci.yml`) | Consistency Status |
|:---|:---:|:---:|:---|:---|:---|:---:|
| **Playwright MCP** | npm | `0.0.82` | `dependencies.playwrightMcp.pinnedVersion = '0.0.82'` | `$Script:PinnedPlaywrightVersion = '0.0.82'` | `dependencies.playwrightMcp.pinnedVersion` | **PASS (100% Match)** |
| **Context7 MCP** | npm | `4.7.3` | `dependencies.context7Mcp.pinnedVersion = '4.7.3'` | `$Script:PinnedContext7Version = '4.7.3'` | `dependencies.context7Mcp.pinnedVersion` | **PASS (100% Match)** |
| **Scrapling AI** | pip | `0.5.1` | `dependencies.scraplingAi.pinnedVersion = '0.5.1'` | `$Script:PinnedScraplingVersion = '0.5.1'` | `dependencies.scraplingAi.pinnedVersion` | **PASS (100% Match)** |
| **Agent Skills** | git/skills | `1.0.0` (`a988d44`) | `dependencies.agentSkills.pinnedVersion = '1.0.0'` | Sync across all 3 roots | Presence verified | **PASS (100% Match)** |
| **Archify** | git/skills | `3.0.1` | `dependencies.archify.pinnedVersion = '3.0.1'` | Installed via skills CLI | Presence verified | **PASS (100% Match)** |
| **Security Audit Skill** | git/skills | `1.0.0` | `dependencies.securityAuditSkill.pinnedVersion = '1.0.0'` | Installed via skills CLI | Presence verified | **PASS (100% Match)** |
| **Scrapling Official Skill** | git/skills | `0.5.1` | `dependencies.scraplingSkill.pinnedVersion = '0.5.1'` | Installed via skills CLI | Presence verified | **PASS (100% Match)** |

---

## 2. Remediated Schema Drift
- In previous V2.1 baseline, CI evaluated `dependencies.playwright_mcp.version`, which diverged from `dependencies.playwrightMcp.pinnedVersion` in the JSON catalog.
- Remediated: The CI workflow (`.github/workflows/ci.yml`) was updated to strictly validate the canonical camelCase structure, eliminating schema drift.

