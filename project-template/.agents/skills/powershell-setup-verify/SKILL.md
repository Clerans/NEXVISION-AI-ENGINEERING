---
name: powershell-setup-verify
description: Validates Windows PowerShell environment prerequisites, script AST syntax, absence of Invoke-Expression, reparse point security boundaries, and project template integrity.
---

# PowerShell Setup Verification Skill

## 1. Description & Scope
Verifies the operational health, security, and integrity of the Google Antigravity Setup Toolkit on Windows. Executes AST syntax parsing across all PowerShell scripts, verifies strict absence of dynamic `Invoke-Expression` execution, audits reparse-point and junction path traversal guards, tests multi-root skill synchronization, and confirms template file counts.

## 2. Trigger Conditions
- Triggered after running setup scripts, before committing changes to PowerShell files, or during automated CI/CD.
- Triggered on commands: "verify setup", "check powershell health", "audit setup scripts".

## 3. Required Inputs
- Toolkit root path (`antigravity-setup`).
- Optional flag to skip live MCP process probing (`-SkipMcpLiveProbe`).

## 4. Tool Requirements
- Windows PowerShell 5.1 / PowerShell 7+ runtime.
- Terminal execution tools (`run_command`).

## 5. Execution Instructions
1. Run `verify-setup.ps1` to execute all 19+ diagnostic assertions.
2. Verify system prerequisites: Windows OS, PowerShell version ≥ 5.1, Node.js (v18+), npm, npx, Python launcher, Git.
3. Parse AST of `1-install-global.ps1`, `2-apply-to-project.ps1`, `3-uninstall.ps1`, and `verify-setup.ps1` for syntax errors.
4. Execute AST command AST inspection to verify zero calls to `Invoke-Expression` or `iex`.
5. Verify junction / reparse point boundary protection logic.
6. Verify global skill synchronization across `~/.gemini/config/skills/`, `~/.gemini/antigravity/skills/`, and `~/.agents/skills/`.
7. Verify project template integrity and character count constraints (< 12,000 characters).
8. Report pass/fail summary and exit code.

## 6. Expected Outputs
- Formatted console and JSON diagnostic summary.
- Pass/Fail scorecard covering prerequisites, security AST, MCP health, and template integrity.

## 7. Error Handling
- If any check fails, emit detailed error with failing component, command, and remediation steps.
- Ensure non-zero exit code (1) is returned on failure.

## 8. Safety Boundaries
- Read-only static analysis and diagnostic probing; does not mutate system configuration.

## 9. Verification Criteria
- 100% of diagnostic checks pass with exit code 0.

