# FINAL SOURCE ARCHITECTURE — ANTIGRAVITY SETUP V2.1.3.2.3
## COMPREHENSIVE ARCHITECTURAL DESIGN, SUBSYSTEMS & COMPONENT SPECIFICATION

- **Product:** Google Antigravity Setup Toolkit
- **Target Version:** `2.1.3.2.3` (Master Engineering Edition)
- **Target OS:** Windows 10 & Windows 11 (64-bit)
- **Runtime Targets:** Windows PowerShell 5.1 & PowerShell 7+ Core
- **Architecture Lead:** Principal Software Architect & Senior PowerShell Engineer
- **Date:** 2026-11-22

---

## 1. System Overview & Architectural Topology

The Google Antigravity Setup Toolkit is an enterprise-grade, deterministic automation framework designed to provision, govern, and verify Google Antigravity IDE environments on Windows workstations.

```
+-----------------------------------------------------------------------------+
|                          ANTIGRAVITY SETUP TOOLKIT                          |
+-----------------------------------------------------------------------------+
        |                                     |                     |
        v                                     v                     v
+-----------------------+         +-----------------------+   +-------------------+
|  1. Global Installer  |         |  2. Project Applier   |   |   3. Uninstaller  |
|  1-install-global.ps1 |         |  2-apply-to-project   |   |   3-uninstall.ps1 |
+-----------------------+         +-----------------------+   +-------------------+
        |                                     |                     |
        | [Atomic JSON Write]                 | [63 Template Files] | [Preserves User Mod]
        v                                     v                     v
+-----------------------+         +-----------------------+   +-------------------+
| ~/.gemini/config/     |         | Target Repository     |   | Safe Rollback &   |
| mcp_config.json       |         | .agents/ rules/skills |   | Backup Archive    |
+-----------------------+         +-----------------------+   +-------------------+
        |                                     |
        +------------------+------------------+
                           |
                           v
        +-------------------------------------+
        |         Diagnostic Verifier         |
        |          verify-setup.ps1           |
        |   - Live JSON-RPC MCP Handshakes    |
        |   - Project Manifest Integrity      |
        +-------------------------------------+
                           |
                           v
        +-------------------------------------+
        |     Deterministic Release Engine    |
        |          package-release.ps1        |
        |   - Clean Staging Allowlist (240)   |
        |   - SHA256SUMS.txt Generation       |
        |   - Isolated Sandbox Verification   |
        +-------------------------------------+
```

---

## 2. Core Execution Entry Points & Contracts

### 2.1 `1-install-global.ps1` (Global Provisioning & MCP Orchestrator)
- **Purpose:** Global workstation setup for Antigravity IDE. Discovers external runtime prerequisites (Git, Node.js, Python), provisions global skills, and configures the 3 MCP daemon servers (`playwright`, `context7`, `scrapling`).
- **Safety Mechanisms:**
  - Employs Win32 `[System.IO.File]::Replace` for atomic configuration updates against `~/.gemini/config/mcp_config.json`.
  - Creates automatic timestamped rollback backups (`mcp_config.json.bak.*`).
  - Supports non-destructive execution modes: `-DryRun` and `-Status`.

### 2.2 `2-apply-to-project.ps1` (Project Governance & Template Deployment)
- **Purpose:** Deploys exactly 63 managed agent assets into target project repositories:
  - 23 Agent Rules (`.agents/rules/`)
  - 24 Agent Workflows (`.agents/workflows/`)
  - 4 Agent Skills (`.agents/skills/`)
  - 12 Architecture & Governance Templates (`docs/`)
- **Key Features:**
  - Computes cryptographic SHA-256 state manifest (`manifest.json`) in the project root.
  - Fully idempotent: repeated execution skips identical files without redundant writes.
  - `-Verify` diagnostic mode returns exit code 0 on pristine projects, exit code 1 on tampered/modified files.
  - Fail-closed path boundary protection against system roots (`C:\`, `C:\Windows`).

### 2.3 `3-uninstall.ps1` (Safe Rollback & Uninstaller)
- **Purpose:** Safely rolls back project-level or global installations.
- **Safety Guarantee:** Preserves user-modified files by default. Under `-Force`, creates an immutable timestamped backup archive before removing managed files.
- **Traversal Defense:** Inspects directory junctions with `Test-ReparsePointSafe` before descending or deleting.

### 2.4 `verify-setup.ps1` (Live Protocol & State Verifier)
- **Purpose:** Executes comprehensive diagnostics, testing tool dependencies, project template integrity, and active MCP daemons over JSON-RPC 2.0 `stdio` connections.
- **Protocol Audit:** Negotiates protocol version `2024-11-05` and validates tool catalog discovery.

### 2.5 `package-release.ps1` (Deterministic Packaging Pipeline)
- **Purpose:** Compiles the official production release archive through a 10-stage gated pipeline.
- **Stages:** Version check $\rightarrow$ Dependency check $\rightarrow$ Full regression suite $\rightarrow$ PSScriptAnalyzer $\rightarrow$ Diagnostics $\rightarrow$ Clean staging (240 files) $\rightarrow$ Manifest generation $\rightarrow$ ZIP compression $\rightarrow$ Sandbox clean extraction $\rightarrow$ Strict integrity verification.

---

## 3. Subsystem Architecture

### 3.1 Security & Path Defense Subsystem (`Test-ReparsePointSafe`)
- **Vulnerability Solved:** Malicious NTFS directory junctions (`mklink /J`) or symbolic links pointing outside project boundaries.
- **Defensive Implementation:**
  1. Strict trailing backslash normalization prevents sibling folder collisions (`C:\Project-evil` colliding with `C:\Project`).
  2. Rejects device paths (`\\.\`, `\\?\`).
  3. Resolves Win32 kernel handles; fails closed on cyclic, broken, or dangling reparse points.

### 3.2 Dynamic Process Runner Subsystem (`Invoke-SafeProcess`)
- **Vulnerability Solved:** Arbitrary Command Injection and shell metacharacter expansion.
- **Implementation:** Wraps .NET `System.Diagnostics.ProcessStartInfo` using strongly typed `ArgumentList` string collections. Eliminates string interpolation into shell interpreters. Ban on `Invoke-Expression` enforced across the repository.

### 3.3 Dynamic Runtime Resolution Architecture
- **Problem Solved:** When running under PowerShell 7 (`pwsh.exe`), spawning child processes via hardcoded `powershell.exe` silently caused runtime fallback to Windows PowerShell 5.1.
- **Solution:** Dynamically resolves active runtime:
  ```powershell
  $currentPsExe = (Get-Process -Id $PID).Path
  ```
  Guarantees that child processes execute natively within the invoking runtime environment.

### 3.4 MCP Multi-Server Subsystem
- **Transport:** Bidirectional standard I/O (`stdio`) framing using JSON-RPC 2.0.
- **Servers:**
  - Playwright: Browser automation (25 tools) with Chromium sandbox isolation.
  - Context7: Documentation resolution (2 tools).
  - Scrapling: Stealth scraping (17 tools) in isolated Python virtual environment.
- **Protocol Capabilities:** Single-page tool catalogs (`PaginationSupported: false`); client-mediated model sampling.

---

## 4. Test Harness Architecture

The testing architecture provides dual-runtime verification across 87 tests:
- `tests/Run-Tests.ps1`: Master orchestrator supporting Pester 5/6 and Native fallback.
- `tests/Unit.Tests.ps1`: AST parsing, character limits, manifest engine, bypass protection (30 tests).
- `tests/Security.Tests.ps1`: Reparse points, system root guards, entropy secret scanning, argument injection (16 tests).
- `tests/Compatibility.Tests.ps1`: Dual-runtime, strict mode, multilingual Unicode literal integrity (7 tests).
- `tests/Integration.Tests.ps1`: Lifecycle application, idempotency, tamper detection, safe uninstallation (14 tests).
- `Native Regression Runners`: Embedded assertion runner executing all 20 native tests independently of Pester.
- `tests/Test-ReleaseIntegrity.ps1`: Cryptographic SHA-256 manifest verifier.
- `tests/Test-DocumentConsistency.ps1`: Cross-document consistency and provenance validator.

---

## 5. Architectural Quality Attributes

- **Determinism:** Bit-for-bit reproducible packaging and manifest generation.
- **Atomicity:** All configuration writes leverage Win32 atomic file replacement.
- **Idempotency:** Re-running setup or project application results in a clean no-op without unintended mutations.
- **Fail-Closed Safety:** Unresolvable paths, ambiguous junctions, and missing permissions immediately abort without data loss.
- **Cross-Platform Compatibility:** Runs identically on Windows PowerShell 5.1 and modern PowerShell 7.4.6 Core.

