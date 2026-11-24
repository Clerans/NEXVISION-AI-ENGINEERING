# FINAL DEPENDENCY AUDIT — ANTIGRAVITY SETUP V2.1.3.2.4
## SOFTWARE SUPPLY CHAIN & PINNED DEPENDENCIES AUDIT

- **Project:** Google Antigravity Setup Toolkit
- **Target Release:** `2.1.3.2.4` (Master Engineering Edition)
- **Specification Source:** `project-template/docs/standards/PINNED_DEPENDENCIES.json`
- **Audit Date:** 2026-11-25
- **Lead Supply Chain Auditor:** Principal DevSecOps Architect

---

## 1. Executive Summary

This audit assesses the third-party ecosystem dependencies, agent skills, and protocol servers integrated by the Antigravity Setup Toolkit.

All external components are strictly pinned to exact cryptographic versions or semantic releases. The toolkit enforces a **Controlled Manual Upgrade** policy: dependencies are never automatically updated during standard installation, preventing supply-chain poisoning and upstream breaking changes.

---

## 2. Pinned Dependency Inventory

| Component Name | Package Identifier | Ecosystem | Pinned Version | Supported Range | Audit Status | Verification Method |
| :--- | :--- | :--- | :---: | :---: | :---: | :--- |
| **Playwright MCP** | `@playwright/mcp` | npm | `0.0.82` | `>=0.0.80 <0.1.0` | **PASS** | Live stdio JSON-RPC handshake (`2024-11-05`) |
| **Context7 MCP** | `@upstash/context7-mcp` | npm | `4.7.3` | `>=4.0.0 <5.0.0` | **PASS** | Tool enumeration (`resolve-library-id`, `query-docs`) |
| **Scrapling MCP** | `scrapling[ai]` | pip | `0.5.1` | `>=0.5.0 <0.6.0` | **PASS** | Virtualenv executable check & stdio handshake |
| **Agent Skills** | `addyosmani/agent-skills` | skills-cli | `1.0.0` (`a988d44`) | Strict commit | **PASS** | File presence check in `~/.gemini/config/skills/` |
| **Archify** | `tt-a1i/archify` | skills-cli | `3.0.1` | Exact semver | **PASS** | Skill presence check in `~/.gemini/config/skills/archify` |
| **Security Audit** | `cloudflare/security-audit-skill` | skills-cli | `1.0.0` | Exact semver | **PASS** | Skill presence check in `~/.gemini/config/skills/security-audit` |

---

## 3. Host Runtime Prerequisites

| Runtime Tool | Required Version Range | Host Detected Version | Audit Status |
| :--- | :--- | :--- | :---: |
| **Node.js** | `>= 18.0.0` | `v24.18.0` | **PASS** |
| **npm** | `>= 9.0.0` | `11.16.0` | **PASS** |
| **npx** | `>= 9.0.0` | `11.16.0` | **PASS** |
| **Python** | `>= 3.10.0` | `Python 3.12+ (py launcher)` | **PASS** |
| **Git** | `>= 2.30.0` | `git version 2.45.2.windows.1` | **PASS** |
| **PowerShell** | `>= 5.1.0` | `5.1.26100.9711` | **PASS** |

All host runtime prerequisites are satisfied with zero outdated or missing tooling.

