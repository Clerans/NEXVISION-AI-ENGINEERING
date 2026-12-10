# Antigravity Setup V2.1.3.2 — Filesystem Security, Reparse-Point & Path Validation Audit

- **Date:** 2026-11-21
- **Release Version:** `2.1.3.2`
- **Security Scope:** NTFS Junctions, Symlinks, Reparse Points, Path Traversal, Prefix Collision Defenses, System Root Boundary Protection

---

## 1. Executive Security Summary

The filesystem security architecture implemented in [`2-apply-to-project.ps1`](file:///c:/Users/micha/Music/setup/antigravity-setup%202/2-apply-to-project.ps1) and [`3-uninstall.ps1`](file:///c:/Users/micha/Music/setup/antigravity-setup%202/3-uninstall.ps1) was subjected to adversarial security validation across real NTFS fixtures on Windows 11 Enterprise.

| Security Vector | Defense Function | Test Scenario | Status |
| :--- | :--- | :--- | :--- |
| **Directory Escaping Reparse Points** | `Test-ReparsePointSafe` | Junction pointing outside project root | **BLOCKED (PASS)** |
| **Sibling Directory Prefix Confusion** | Separator-aware canonicalization | Target: `C:\ProjectBackup` vs `C:\Project` | **BLOCKED (PASS)** |
| **Circular / Cyclic Reparse Point Loops** | Set-based path depth tracking | Directory junction pointing to parent or self | **BLOCKED (PASS)** |
| **Dangling / Unresolvable Symlinks** | Fail-closed resolution refusal | Symbolic link pointing to non-existent target | **BLOCKED (PASS)** |
| **Internal Benign Junctions** | Boundary containment evaluation | Junction pointing strictly within project boundary | **ALLOWED (PASS)** |
| **Drive Root & System Path Attacks** | Root blacklist enforcement | Target: `C:\`, `C:\Windows`, `C:\Program Files` | **BLOCKED (PASS)** |
| **Win32 Dynamic Command Injection** | AST static analysis gate | Prohibition of `Invoke-Expression` / `iex` | **ZERO IEX (PASS)** |
| **Unicode & Special Character Paths** | UTF-8 path normalization | Target path containing Unicode (`日本語`) and spaces | **VERIFIED (PASS)** |

---

## 2. Technical Vulnerability Analysis & Hardening Details

### 2.1 Sibling Prefix Confusion Vulnerability (F-06 Hardening)
- **Vulnerability Concept:** Naive string prefix checking (`target.StartsWith(boundary)`) allows an attacker to target sibling directories whose names share the same prefix (e.g. `C:\App2` matches prefix `C:\App`).
- **Remediation Implemented:**
  All boundary comparisons enforce trailing directory separators:
  ```powershell
  $canonicalBoundary = [System.IO.Path]::GetFullPath($allowedBoundary).TrimEnd('\', '/') + [System.IO.Path]::DirectorySeparatorChar
  $canonicalTarget   = [System.IO.Path]::GetFullPath($targetPath)
  if ($canonicalTarget.StartsWith($canonicalBoundary, [System.StringComparison]::OrdinalIgnoreCase) -or ($canonicalTarget.Equals($canonicalBoundary.TrimEnd('\'), [System.StringComparison]::OrdinalIgnoreCase))) {
      # Target is strictly within boundary
  }
  ```
- **Empirical Evidence:** Verified passing in `tests/Security.Tests.ps1` under test `"Test-ReparsePointSafe should strictly reject sibling directory prefix collisions"`.

### 2.2 Reparse Point Target Resolution & Fail-Closed Guard
- **Mechanism:** Before creating, overwriting, or deleting any directory or file, `Test-ReparsePointSafe` queries NTFS reparse attributes using `[System.IO.File]::GetAttributes`. If `[System.IO.FileAttributes]::ReparsePoint` is detected, the target path is resolved and validated.
- **Fail-Closed Guarantee:** If the reparse target cannot be resolved, is empty, points to an external directory, or points to a raw device path (`\??\`), the function returns `$false`, immediately aborting destructive operations.

### 2.3 Cyclic Reparse-Point Loop Detection
- **Mechanism:** During recursive path traversal, an internal hash set tracks all visited canonical paths.
- **Result:** If a cycle is detected (e.g., a junction pointing back to an ancestor directory), traversal is terminated immediately with an error rather than exhausting stack depth or locking the thread.

---

## 3. Security Audit Verdict

The filesystem isolation and reparse-point safeguards in Antigravity Setup V2.1.3.2 are verified, fail-closed, and robust against all tested directory traversal and privilege escalation vectors.

