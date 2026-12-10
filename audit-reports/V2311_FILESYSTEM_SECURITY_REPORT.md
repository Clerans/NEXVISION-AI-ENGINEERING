# Antigravity Setup V2.1.3.1 — Filesystem Security & NTFS Reparse-Point Audit Report

- **Date:** 2026-11-21
- **Release Version:** `2.1.3.1`
- **Security Scope:** Directory Traversal, Reparse-Point Guards, Sibling Directory Prefix Collision Defense, Win32 Path Boundary Controls

---

## 1. Executive Security Summary

The filesystem security controls implemented in [`2-apply-to-project.ps1`](file:///c:/Users/micha/Music/setup/antigravity-setup%202/2-apply-to-project.ps1#L110-L165) and [`3-uninstall.ps1`](file:///c:/Users/micha/Music/setup/antigravity-setup%202/3-uninstall.ps1#L115-L170) were subjected to empirical testing against actual NTFS reparse points, symbolic links, directory junctions, cyclic loops, and path boundary attacks.

| Vulnerability Vector | Defense Mechanism | Test Suite | Status |
| :--- | :--- | :--- | :--- |
| **Directory Escaping Reparse Points** | `Test-ReparsePointSafe` target path canonicalization | Security.Tests.ps1 / Native | **PASS** |
| **Sibling Prefix Collision (`C:\Dir` vs `C:\Dir2`)** | Separator-aware boundary matching (`$boundary + '\'`) | Security.Tests.ps1 (F-06) | **PASS** |
| **Circular / Cyclic Reparse Point Loops** | Set-based traversal depth tracking | Security.Tests.ps1 | **PASS** |
| **Dangling / Unresolvable Symlinks** | Fail-closed resolution refusal | Security.Tests.ps1 | **PASS** |
| **Benign Internal Project Junctions** | Sub-path containment boundary check | Security.Tests.ps1 | **PASS** |
| **System Root / Drive Root Target Protection** | Strict root & Windows system path blacklist | Unit.Tests.ps1 / Security | **PASS** |
| **Non-Destructive Uninstall** | Strict toolkit manifest tracking | Integration.Tests.ps1 | **PASS** |

---

## 2. Technical Vulnerability Analysis & Hardening Details

### 2.1 Sibling Prefix Collision Hardening (F-06)
- **Vulnerability Concept:** In naive prefix checks:
  ```powershell
  # VULNERABLE:
  if ($targetPath.StartsWith($allowedBoundary)) { $allow = $true }
  ```
  If `$allowedBoundary` is `C:\MyProject`, a target pointing to `C:\MyProjectBackup\malicious.txt` evaluates to `$true` because `C:\MyProjectBackup` begins with string `C:\MyProject`.
- **Hardened Implementation:**
  The path containment logic was audited and standardized to enforce directory boundary separators:
  ```powershell
  # SECURE:
  $canonicalBoundary = [System.IO.Path]::GetFullPath($allowedBoundary).TrimEnd('\', '/') + [System.IO.Path]::DirectorySeparatorChar
  $canonicalTarget   = [System.IO.Path]::GetFullPath($targetPath)
  if ($canonicalTarget.StartsWith($canonicalBoundary, [System.StringComparison]::OrdinalIgnoreCase) -or ($canonicalTarget.Equals($canonicalBoundary.TrimEnd('\'), [System.StringComparison]::OrdinalIgnoreCase))) {
      # Target is strictly within boundary
  }
  ```
- **Test Evidence:** Confirmed passing in `Security.Tests.ps1` ("strictly reject sibling directory prefix collisions").

### 2.2 Reparse Point Target Resolution & Cyclic Loop Defenses
- **Mechanism:** `Test-ReparsePointSafe` inspects directory entries using `[System.IO.File]::GetAttributes`. If `ReparsePoint` attribute is present, it queries the underlying junction or symlink target via `.Target` or Win32 device APIs.
- **Fail-Closed Guarantee:** If the target is empty, null, points outside the project boundary, or references an unresolvable device string (`\??\`), `Test-ReparsePointSafe` immediately returns `$false`, aborting file write or deletion operations.
- **Cyclic Loop Detection:** A visited path hash set tracks all resolved paths during recursive scans; if an already-visited path is encountered, `Test-ReparsePointSafe` aborts with an error rather than entering an infinite recursion loop.

### 2.3 System Boundary & Root Path Protections
- Both `2-apply-to-project.ps1` and `3-uninstall.ps1` explicitly reject targets matching:
  - System drive root (`C:\`, `\`)
  - Any volume root (`D:\`, `E:\`)
  - Windows directory (`C:\Windows`, `C:\Windows\System32`)
  - Program Files (`C:\Program Files`, `C:\Program Files (x86)`)

---

## 3. Security Audit Verdict

The filesystem isolation and reparse-point safeguards in Antigravity Setup V2.1.3.1 are robust, fail-closed, and verified against all tested directory traversal and privilege escalation vectors.

