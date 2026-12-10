# GIT PROVENANCE CURRENT STATE

- **Timestamp:** 2026-12-10T21:15:00+05:30
- **Repository:** `Clerans/NEXVISION-AI-ENGINEERING`
- **Authoritative Working Branch:** `Clerans`
- **Protected Default Branch:** `main` (**UNCHANGED / NOT MODIFIED**)
- **Baseline Pre-Remediation Commit:** `b49c5141eb1fccbff3bd737bb2ff8524dcd3a3ce`
- **Previously Certified Commit:** `6c9835a429b9a0f917ef972678b8950398b6cf57`
- **V2.1.3.2.6 Release Freeze Commit:** `f25a6cb8a6c82a4d81bdbab811febef6e2585522`

## 1. Frozen Release vs. Remediation Workspace Separation

| Artifact / Scope | Identity | Verification Evidence |
|---|---|---|
| **Frozen Release Archive** | `antigravity-setup-v2.1.3.2.6-master.zip` | SHA-256 `e2403abf63571d4c9a7da3076c8a668018e133abfc1d3c981618eca5de45c6f4` (**UNCHANGED**); clean extraction verified 241/241 against embedded `SHA256SUMS.txt`. |
| **Historical Checksum Manifest** | `SHA256SUMS.txt` | Preserved untouched from freeze commit `f25a6cb8a6c82a4d81bdbab811febef6e2585522`. |
| **Post-Freeze Approved Changes** | `APPROVED-POST-FREEZE-CHANGES.json` | Records 4 approved modified payload files (`verify-setup.ps1`, `.github/workflows/ci.yml`, `scripts/playwright-mcp-safe-proxy.js`, `tests/Security.Tests.ps1`) with `originalHash`, `remediationHash`, and `gitBlobSha`. |
| **Workspace Manifest** | `REMEDIATION-WORKSPACE-SHA256SUMS.txt` | 241/241 bit-for-bit match verified via `tests/Test-ReleaseIntegrity.ps1` (ExitCode 0). |

## 2. Historical Branch References

Earlier audit artifacts reference historical branches such as `remediation/v2.1.3.2.6-final-certification` and `fix/v2.1.3.2.3-ultimate-certification`. Those records are preserved intact as historical evidence. The current authoritative integration and CI certification branch is `Clerans`.

## 3. Limitations & Next Actions

- `Test-DocumentConsistency.ps1` passed 77/77 checks (ExitCode 0), confirming `f25a6cb8a6c82a4d81bdbab811febef6e2585522` is an ancestor of `HEAD` and zero unapproved payload files are modified.
- Changes must be committed to `Clerans` and pushed normally to `origin/Clerans` (no force-push, no merge into `main`).
