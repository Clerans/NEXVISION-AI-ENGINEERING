# 08: Installation, Repair, Rollback & Uninstallation Report

**Date:** 2026-11-15  
**Auditor:** Senior QA Automation & Site Reliability Engineer  
**Scope:** Complete Lifecycle of `1-install-global.ps1`, `2-apply-to-project.ps1`, and `3-uninstall.ps1`

---

## 1. Lifecycle Verification Summary

The complete lifecycle was tested across multiple test projects, validating clean install, idempotent re-apply, user modification detection, force overwrite with backup, and uninstallation.

```mermaid
flowchart TD
    A[Start: Fresh Project] -->|2-apply-to-project.ps1| B[Installed: 31 Files + manifest.json]
    B -->|Re-apply| C[Idempotent: 31 Skipped, 0 Writes]
    B -->|User Edits File| D[Tamper Detected via SHA-256]
    D -->|3-uninstall.ps1| E[Safe Uninstall: Modified File Preserved]
    D -->|2-apply-to-project.ps1 -Force| F[Auto-Backup to .agents/.backups/]
    F -->|3-uninstall.ps1 -Force| G[Complete Clean Removal: 0 Leftovers]
```

---

## 2. Test Execution Details

### Test Scenario A: Fresh Project Installation
* **Command:** `powershell -ExecutionPolicy Bypass -File .\2-apply-to-project.ps1 -ProjectPath <tempDir>`
* **Result:** 31 files copied. Post-copy SHA-256 hashes verified. Generated `.agents/manifest.json`.
* **Exit Code:** `0` (Success).

### Test Scenario B: Idempotency (Consecutive Re-application)
* **Command:** `powershell -ExecutionPolicy Bypass -File .\2-apply-to-project.ps1 -ProjectPath <tempDir>`
* **Result:** Detected all 31 files identical in destination. Skipped all 31 files. Zero redundant disk writes.
* **Exit Code:** `0` (Success).

### Test Scenario C: User Modification & Tamper Detection
* **Action:** Modified `.agents/rules/mcp-and-tool-safety.md` with additional rule.
* **Status Command:** `powershell -ExecutionPolicy Bypass -File .\2-apply-to-project.ps1 -ProjectPath <tempDir> -Status`
* **Result:** Accurately reported: `30 verified, 1 user-modified, 0 missing files`.
* **Exit Code:** `0` (Success).

### Test Scenario D: Safe Overwrite Protection (`-Force`)
* **Command:** `powershell -ExecutionPolicy Bypass -File .\2-apply-to-project.ps1 -ProjectPath <tempDir> -Force`
* **Result:** Modified file backed up to `.agents/.backups/<timestamp>/.agents/rules/mcp-and-tool-safety.md`. Template version restored.
* **Exit Code:** `0` (Success).

### Test Scenario E: Safe Default Uninstallation
* **Command:** `powershell -ExecutionPolicy Bypass -File .\3-uninstall.ps1 -ProjectPath <tempDir>`
* **Result:** Removed unmodified files. Automatically detected and preserved user-modified file. Manifest retained to track remaining file.
* **Exit Code:** `0` (Success).

### Test Scenario F: Force Uninstallation
* **Command:** `powershell -ExecutionPolicy Bypass -File .\3-uninstall.ps1 -ProjectPath <tempDir> -Force`
* **Result:** Backed up modified file, removed all files, deleted `manifest.json`, and pruned empty directories. Zero orphan files remaining.
* **Exit Code:** `0` (Success).

### Test Scenario G: Global Deregistration (`3-uninstall.ps1 -Global`)
* **Action:** Atomically removed `playwright` and `ScraplingServer` from `mcp_config.json`.
* **Backup:** `mcp_config.json.bak-pre-uninstall-<timestamp>` verified.
* **Exit Code:** `0` (Success).

**Verdict:** The installation and uninstallation lifecycle is robust, verified, and completely protects user data.

