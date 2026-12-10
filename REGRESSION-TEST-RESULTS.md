# REGRESSION TEST RESULTS

- **Timestamp:** 2026-12-10T21:15:00+05:30
- **Repository:** `Clerans/NEXVISION-AI-ENGINEERING`
- **Branch:** `Clerans`
- **Environment:** Windows NT 10.0.26200.0 | Windows PowerShell `5.1.26100.9818` | PowerShell `7.7.0` | Node `v24.23.0` | npm `11.21.3`

## 1. Executed Local Test Suites

| Test Suite / Command | Environment | Result | Pass / Fail / Skip | Exit Code |
|---|---|---|---|---|
| `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tests\Run-Tests.ps1` | Windows PowerShell `5.1.26100.9818` | **PASS** | 97 Passed (77 Pester + 20 Native), 0 Failed, 0 Skipped | `0` |
| `pwsh.exe -NoProfile -ExecutionPolicy Bypass -File .\tests\Run-Tests.ps1` | PowerShell `7.7.0` | **PASS** | 97 Passed (77 Pester + 20 Native), 0 Failed, 0 Skipped | `0` |
| `pwsh.exe -NoProfile -ExecutionPolicy Bypass -Command "Invoke-Pester -Path .\tests\Security.Tests.ps1 -Output Detailed"` | PowerShell `7.7.0` | **PASS** | 26 Passed, 0 Failed, 0 Skipped | `0` |
| `pwsh.exe -NoProfile -ExecutionPolicy Bypass -File .\tests\Run-AdversarialTests.ps1` | PowerShell `7.7.0` | **PASS** | 36 Passed, 0 Failed, 0 Skipped | `0` |
| `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\verify-setup.ps1` | Windows PowerShell `5.1.26100.9818` | **PASS** | 25 Passed, 0 Warnings, 0 Failures | `0` |
| `pwsh.exe -NoProfile -ExecutionPolicy Bypass -File .\verify-setup.ps1` | PowerShell `7.7.0` | **PASS** | 25 Passed, 0 Warnings, 0 Failures | `0` |
| `pwsh.exe -NoProfile -ExecutionPolicy Bypass -File .\tests\Run-ScriptAnalyzer.ps1` | PowerShell `7.7.0` | **PASS** | 12 Scripts, 0 Errors, 196 Approved Warnings | `0` |
| `pwsh.exe -NoProfile -ExecutionPolicy Bypass -File .\tests\Test-ReleaseIntegrity.ps1 -ManifestPath .\REMEDIATION-WORKSPACE-SHA256SUMS.txt -NoWriteEvidence` | PowerShell `7.7.0` | **PASS** | 241/241 Matched, 0 Mismatched | `0` |
| `pwsh.exe -NoProfile -ExecutionPolicy Bypass -File .\tests\Test-DocumentConsistency.ps1` | PowerShell `7.7.0` | **PASS** | 77 Passed, 0 Failed | `0` |
| Clean extraction of `antigravity-setup-v2.1.3.2.6-master.zip` + `Test-ReleaseIntegrity.ps1` | PowerShell `7.7.0` | **PASS** | 241/241 Matched against embedded `SHA256SUMS.txt` | `0` |

## 2. Protected Artifact Checksums

- `antigravity-setup-v2.1.3.2.6-master.zip`: `e2403abf63571d4c9a7da3076c8a668018e133abfc1d3c981618eca5de45c6f4` (**UNCHANGED**)
- `SEC-EXC-01-EXTERNAL-ASSESSMENT-PACKAGE.zip`: `d60c09a05c4062696d82caba3e29da78cc52d599b39cf4e8f054e8980e6777f2` (**UNCHANGED**)

## 3. Limitations & Next Actions

- All local tests above are internal engineering verifications.
- Remote GitHub Actions G22 execution on the updated `Clerans` commit is pending Phase 7.
