# Git Provenance Reconciliation — V2.1.3.2.6

**Date:** 2026-12-10  
**Remediation Branch:** `remediation/v2.1.3.2.6-final-certification`  
**Freeze Commit:** `f25a6cb8a6c82a4d81bdbab811febef6e2585522` (`release(v2.1.3.2.6): freeze V2.1.3.2.6 Master Edition payload`)  
**Baseline HEAD:** `9a65d79` (`style(verify-setup): format PowerShell blocks and simplify mcpServers property checks`)  
**Ancestry Check:** `git merge-base --is-ancestor f25a6cb HEAD` → **PASS** (exit code `0`)

---

## 1. Separated Provenance Model

| Domain | Authoritative Artifact | Status | Verification |
|---|---|---|---|
| **A. Frozen Release Payload** | `antigravity-setup-v2.1.3.2.6-master.zip` & `SHA256SUMS.txt` | **PASS (UNCHANGED)** | SHA-256 `e2403abf63571d4c9a7da3076c8a668018e133abfc1d3c981618eca5de45c6f4` matches `f25a6cb` and `FINAL-RELEASE-CHECKSUM.txt`. |
| **B. Remediation Workspace** | `REMEDIATION-WORKSPACE-SHA256SUMS.txt` & `APPROVED-POST-FREEZE-CHANGES.json` | **PASS** | `241/241` workspace files match `REMEDIATION-WORKSPACE-SHA256SUMS.txt`; zero unapproved post-freeze payload changes. |
| **C. Historical Releases** | `antigravity-setup-v2.1.3.2*.zip` & `.sha256` | **PASS (UNCHANGED)** | Zero historical archives or checksums modified. |

---

## 2. Post-Freeze History & Approved Changes

1. **`verify-setup.ps1`**
   - **Original Freeze Hash (`f25a6cb` / `SHA256SUMS.txt`):** `1372cb72eab80ca6c3d7f9c5089043c5314be591ff2c14505ac8419b013b86fe`
   - **Remediation Hash:** `6332e523eda3585f1bba7088dde6e219e8f7c1887d56d2ad177dccf9c507d307`
   - **Origin & Reason:** Formatting commit `9a65d79` followed by strict-mode fix on `remediation/v2.1.3.2.6-final-certification` (line 128–129 `PSObject.Properties['mcpServers']` guard).
   - **Evidence:** `verify-setup.ps1 -SkipMcpLiveProbe` passed `21/21` on PS `5.1.26100.9818` and PS `7.7.0`; `Set-StrictMode -Version Latest` passed with `{}` and `{"mcpServers":{}}`.

2. **`.github/workflows/ci.yml`**
   - **Original Freeze Hash (`f25a6cb` / `SHA256SUMS.txt`):** `7630a03d715218429ed0febb0d392e697b980539d1b73b6d83d326b35fcc64a1`
   - **Remediation Hash:** `7802b403a33d0022ec6afca600d7ebe842b14fea9cc0ca3cdb55e87bf90c61fb`
   - **Origin & Reason:** Remediation working copy on `remediation/v2.1.3.2.6-final-certification` updating `lifecycle-verification` and `release-packaging-verification` to provision `playwright` with `node` + `playwright-mcp-safe-proxy.js` instead of direct `npx`.
   - **Evidence:** Verified against `verify-setup.ps1` `Test-PlaywrightProxyConfig`; remote execution remains `BLOCKED` (`G22`).

3. **Gitignored Runtime Logs (`logs/psscriptanalyzer-results.json`, `logs/mcp-verification-evidence.json`)**
   - Not present in `f25a6cb` Git tree because `logs/` is gitignored; original release hashes are recorded in `SHA256SUMS.txt` and refreshed hashes are tracked in `REMEDIATION-WORKSPACE-SHA256SUMS.txt`.
