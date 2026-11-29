# Google Antigravity Setup Toolkit — Quickstart Guide
**Version:** 2.1.3.2.5 (Master Engineering Edition)  
**Target Platform:** Windows 10 / Windows 11 (Windows PowerShell 5.1 & PowerShell 7+)  

---

## 1. Welcome to Antigravity Setup V2.1.3.2.5

The **Antigravity Setup Toolkit** is a hardened, cryptographically verified infrastructure suite designed to equip autonomous agents and developers with a deterministic, secure, and production-ready environment for Google Antigravity.

---

## 2. Quick Execution Workflow

### Step 1: Global Machine Installation (Run Once per Machine)
Installs global Antigravity skills, configures MCP servers (Playwright, Context7, Scrapling), and sets up external tool dependencies with cryptographic version pinning.

```powershell
# Interactive mode (prompts before optional components)
powershell -ExecutionPolicy Bypass -File .\1-install-global.ps1

# Non-interactive mode (ideal for CI / automated provisioning)
powershell -ExecutionPolicy Bypass -File .\1-install-global.ps1 -NonInteractive

# Inspect system status without modifying configuration
powershell -ExecutionPolicy Bypass -File .\1-install-global.ps1 -Status
```

### Step 2: Diagnostic & MCP Health Verification
Runs the 24-point diagnostic suite and executes genuine JSON-RPC protocol handshakes and tool discoveries against all configured MCP servers.

```powershell
powershell -ExecutionPolicy Bypass -File .\verify-setup.ps1
```

### Step 3: Apply to a Project (Run Once per Target Project)
Equips any target project repository with the 63 standardized template files (12 modern Agent Skills, 3 rules, 7 slash-command workflows, 15 markdown document templates, 4 engineering standards, and 15 reference guides), tracking them in a cryptographic `.agents/manifest.json`.

```powershell
# Apply template to target repository
powershell -ExecutionPolicy Bypass -File .\2-apply-to-project.ps1 -ProjectPath "C:\path\to\your\project"

# Verify integrity of applied files
powershell -ExecutionPolicy Bypass -File .\2-apply-to-project.ps1 -ProjectPath "C:\path\to\your\project" -Verify

# Check installation status
powershell -ExecutionPolicy Bypass -File .\2-apply-to-project.ps1 -ProjectPath "C:\path\to\your\project" -Status
```

### Step 4: Run Automated Regression Tests
Executes unit, security, compatibility, and integration test suites.

```powershell
# Release gating mode (enforces 100% pass rate and zero skips)
powershell -NoProfile -ExecutionPolicy Bypass -File .\tests\Run-Tests.ps1 -ReleaseMode -OutputFile .\logs\test-run-evidence.json

# Diagnostic / development mode
powershell -NoProfile -ExecutionPolicy Bypass -File .\tests\Run-Tests.ps1 -DiagnosticMode
```

### Step 5: Clean Rollback & Uninstallation
Safely removes toolkit files while protecting user modifications.

```powershell
# Preview files to be removed
powershell -ExecutionPolicy Bypass -File .\3-uninstall.ps1 -ProjectPath "C:\path\to\your\project" -DryRun

# Execute uninstallation
powershell -ExecutionPolicy Bypass -File .\3-uninstall.ps1 -ProjectPath "C:\path\to\your\project"
```

---

## 3. Repository Map & Directory Layout

```text
antigravity-setup/
├── START-HERE.md                  # This quickstart guide
├── 1-install-global.ps1          # Global environment provisioner (MCPs, skills, tools)
├── 2-apply-to-project.ps1         # Cryptographic project applier & lifecycle manager (63 files)
├── 3-uninstall.ps1                # Safe manifest-driven project & global uninstaller
├── verify-setup.ps1               # 24-point live health check & MCP protocol verification
├── package-release.ps1            # 10-stage deterministic release packaging pipeline
├── VERSION                        # Project release version (2.1.2)
├── CHANGELOG.md                   # Semantic version changelog
├── README.md                      # Comprehensive master technical documentation
├── SHA256SUMS.txt                 # Cryptographic manifest of all release files
│
├── project-template/              # 63 standardized assets deployed to target projects
│   ├── .agents/
│   │   ├── rules/                 # Antigravity, Context7, and SEO system rules
│   │   ├── workflows/             # 7 slash-command workflows
│   │   └── skills/                # 12 modern Agent Skills with SKILL.md frontmatter
│   ├── docs/
│   │   ├── templates/             # 15 standardized documentation templates (PRD, TRD, etc.)
│   │   ├── standards/             # Architecture, Development, and Production Standards
│   │   └── reference/            # 15 reference guides, prompt libraries, and checklists
│   └── seo-rules/                 # 6 web, accessibility, and SEO rule standards
│
├── tests/                         # Master automated test suite (Pester + Native)
│   ├── Run-Tests.ps1              # Dual-mode test runner & evidence generator
│   ├── Test-ReleaseIntegrity.ps1  # Deterministic release manifest validator (-StrictInventory)
│   ├── Unit.Tests.ps1             # AST syntax, template integrity, atomic replace, manifest tests
│   ├── Security.Tests.ps1         # Reparse point boundary, AST zero-iex, system guards, injection
│   ├── Compatibility.Tests.ps1    # PowerShell 5.1/7+, Unicode, strict mode 2.0, atomic file replace
│   └── Integration.Tests.ps1      # Project lifecycle, idempotency, verify, restore, rollback
│
├── .github/workflows/
│   └── ci.yml                     # GitHub Actions CI/CD release-gating workflow
│
├── logs/                          # Machine-readable test run evidence and MCP logs
└── audit-reports/                 # Formal audit evidence and release certification reports
```

---

## 4. Key Architectural Guarantees

1. **Reparse Point Boundary Protection:** Prevents NTFS directory junction and symbolic link traversal attacks using strict path containment (`Test-ReparsePointSafe`).
2. **Zero Dynamic Execution:** Built entirely on Win32 process execution with strict argument escaping. Zero `Invoke-Expression` or `iex` usage.
3. **Genuine JSON-RPC Protocol Verification:** Probes MCP servers with live `initialize` and `tools/list` protocol exchanges rather than naive string matching.
4. **Deterministic Cryptographic Gating:** Releases are verified bit-for-bit against `SHA256SUMS.txt` with strict bidirectional inventory checks.

