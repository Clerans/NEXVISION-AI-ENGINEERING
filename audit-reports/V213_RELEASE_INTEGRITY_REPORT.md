# Antigravity Setup V2.1.3 — Release Integrity & Deterministic Packaging Report

**Release:** Antigravity Setup V2.1.3 Master Engineering Edition  
**Date:** 2026-11-21  
**Auditor:** Software Supply Chain & Release Verification Engineer  
**Status:** 100% DETERMINISTIC & CRYPTOGRAPHICALLY CERTIFIED

---

## 1. Executive Summary

Antigravity Setup V2.1.3 implements a deterministic, multi-stage release packaging pipeline in `package-release.ps1`. The pipeline guarantees that release artifacts cannot be produced with unverified tests, contains zero transient development caches or backups, and can be extracted and executed in an isolated clean sandbox with 100% bit-for-bit SHA-256 integrity.

---

## 2. Release Pipeline Architecture (10 Stages)

```
[ Stage 1: Validate Version & Metadata ('2.1.3') ]
                      │
[ Stage 2: Validate Pinned Dependencies Schema & Versions ]
                      │
[ Stage 3: Master Automated Test Suite (-ReleaseMode, Exit Code 0) ]
                      │
[ Stage 4: Diagnostic Health Verification (verify-setup.ps1, Exit Code 0) ]
                      │
[ Stage 5: Clean Staging Construction (Excludes .git, .backups, caches) ]
                      │
[ Stage 6: Deterministic SHA-256 Manifest Generation (UTF-8 No BOM) ]
                      │
[ Stage 7: Optimal Archive Compression (antigravity-setup-v2.1.3-master.zip) ]
                      │
[ Stage 8: Sandbox Extraction (Clean Isolated Temp Directory) ]
                      │
[ Stage 9: Strict Manifest Integrity Verification on Extracted Files ]
                      │
[ Stage 10: Extracted Sandbox Diagnostic Verification (Exit Code 0) ]
                      │
[ >>> PRODUCTION RELEASE CERTIFICATION <<< ]
```

---

## 3. Release Bypass Hardening (Issue E)

In V2.1.2, passing `-SkipPreTests` allowed skipping pre-tests while still emitting a release archive named `antigravity-setup-v2.1.2-master.zip`.
In V2.1.3, this security vulnerability has been completely resolved:
1. **Mandatory Gating**: `-SkipPreTests` is strictly prohibited for production releases.
2. **Fail-Closed Validation**: If `-SkipPreTests` is supplied without `-DiagnosticOnly`, `package-release.ps1` throws an immediate terminating exception:
   ```powershell
   if ($SkipPreTests -and -not $DiagnosticOnly) {
       throw "Release policy violation: -SkipPreTests is permitted only when -DiagnosticOnly is explicitly specified. Production releases require full mandatory testing."
   }
   ```
3. **Diagnostic Archive Isolation**: If `-DiagnosticOnly` is explicitly passed alongside `-SkipPreTests`, the generated archive is strictly quarantined as `antigravity-setup-v2.1.3-diagnostic-unapproved.zip` and the output banner explicitly states `UNAPPROVED - DIAGNOSTIC ONLY (Pre-tests bypassed)`.

---

## 4. Manifest Format & Integrity Specifications

- **File Name**: `SHA256SUMS.txt`
- **Encoding**: UTF-8 without Byte Order Mark (`[System.Text.UTF8Encoding]($false)`)
- **Format**: `<64-character-hex-sha256>  <normalized-relative-unix-path>`
- **Sort Order**: Case-insensitive alphabetical sort on relative path.
- **Verification Tool**: `tests/Test-ReleaseIntegrity.ps1`
  - Validates hash format.
  - Detects duplicate manifest entries.
  - Detects directory traversal attempts (`..` or absolute paths).
  - Detects missing files.
  - Detects hash mismatches.
  - Enforces strict inventory (detects unexpected unmanifested files).

---

## 5. Clean Staging Exclusions

To eliminate supply chain pollution, staging strictly excludes:
- Git metadata (`.git/`)
- Backup directories (`.backups/`)
- Python bytecode and caches (`__pycache__/`, `*.pyc`, `.pytest_cache/`)
- Temporary diagnostic test directories

---

## 6. Verification Status

The release packaging pipeline produces an independently verifiable artifact that matches its manifest bit-for-bit upon extraction in a clean sandbox.

