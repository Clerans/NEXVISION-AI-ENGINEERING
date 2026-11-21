# Antigravity Setup V2.1.3.2.3 — Hash Mismatch Remediation Ledger

- **Target Release:** `2.1.3.2.3`
- **Audit Date:** 2026-11-22
- **Lead Auditor:** Release & Build Engineer

---

## 1. Forensic Hash Mismatch Analysis

| File Path | Manifest Expected Hash | Workspace Actual Hash | V2.1.3.2.2 ZIP Hash | Forensic Root Cause | Corrective Action | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :---: |
| `tests/Integration.Tests.ps1` | `1dc33b7bbde26a3a77bd6cc5cd4059bb708ea298e2eefe7931dedbc5767331f2` | `0f87778d2e0e387e120136b16ab76259aece4e0e81cfc337c1fe21a5648a933d` | `1dc33b7bbde26a3a77bd6cc5cd4059bb708ea298e2eefe7931dedbc5767331f2` | 3-byte UTF-8 BOM (`0xEF, 0xBB, 0xBF`) stripped in post-packaging commit `8deee40`. Text is identical. | Enforce standard UTF-8 without BOM across all source files and compute manifest directly at final freeze. | **RESOLVED** |
| `tests/Run-Tests.ps1` | `4df8419df0bc7ddbf0744d329f7f7146ca0aa41c95014c1cbf2e45ff60b40a3a` | `90e087a2ead7f197f0f70fcfac21ead132a71a0110ee9ab228b78f61ef1b753a` | `4df8419df0bc7ddbf0744d329f7f7146ca0aa41c95014c1cbf2e45ff60b40a3a` | 3-byte UTF-8 BOM (`0xEF, 0xBB, 0xBF`) stripped in post-packaging commit `8deee40`. Text is identical. | Enforce standard UTF-8 without BOM across all source files and compute manifest directly at final freeze. | **RESOLVED** |

---

## 2. Integrity Proof
Byte-level inspection of the ZIP archive `antigravity-setup-v2.1.3.2.2-master.zip` confirmed that its internal entries began with bytes `EF BB BF 23` (UTF-8 BOM + `#`), matching the manifest hash. When commit `8deee40` committed the files without BOM, the root manifest was not refreshed. In V2.1.3.2.3, the deterministic packaging pipeline regenerates `SHA256SUMS.txt` at the final frozen staging state, ensuring 0 mismatches.

