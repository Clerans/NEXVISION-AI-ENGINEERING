# Test Evidence Index & Provenance Classification

All evidence files in this folder are **internally generated** on commit `6c9835a429b9a0f917ef972678b8950398b6cf57` (`Clerans`) and **not yet independently verified** by an external reviewer (`SEC-FIND-04`).

| Evidence Item | Classification | Summary | Reference |
|---|---|---|---|
| Node.js Security Matrix (`SEC-A01`..`SEC-F01`) | Internally generated | `20/20` PASS (`envInherited=false`, `browser_run_code_unsafe` blocked) | `SEC-EXC-01-TEST-RESULTS.json` |
| Configuration Security (`SEC-E01`..`SEC-E07`) | Internally generated | `9/9` PASS (`ExitCode=1` fail-closed) | `SEC-EXC-01-TEST-RESULTS.json` |
| PowerShell 5.1 & 7.7.0 Regression (`Run-Tests.ps1`) | Internally generated | `92/92` PASS on PS `5.1.26100.9818` & `92/92` PASS on PS `7.7.0` | `SEC-EXC-01-TEST-RESULTS.json` |
| Adversarial Tests (`Run-AdversarialTests.ps1`) | Internally generated | `36/36` PASS | `SEC-EXC-01-TEST-RESULTS.json` |
| Live MCP Verification (`verify-setup.ps1`) | Internally generated | `25/25` PASS on PS 5.1 & PS 7.7.0 | `mcp-verification-evidence.json` |
| Static Analysis (`Run-ScriptAnalyzer.ps1`) | Internally generated | `12` scripts, `0` Errors, `196` approved warnings | `psscriptanalyzer-results.json` |
| Document Consistency (`Test-DocumentConsistency.ps1`) | Internally generated | `77/77` PASS | `document-consistency-results.json` |
| Workspace Integrity (`Test-ReleaseIntegrity.ps1`) | Internally generated | `241/241` PASS against `REMEDIATION-WORKSPACE-SHA256SUMS.txt` | `10-Integrity-and-Provenance/` |
| GitHub Actions CI (`G22`) | Internally generated (CI) | `5/5` jobs PASS on `Clerans` (`6c9835a`) | https://github.com/Clerans/NEXVISION-AI-ENGINEERING/actions/runs/48456371439 |
| Independent External Security Assessment | **Not yet verified** | `PENDING — INDEPENDENT SECURITY ASSESSMENT REQUIRED` | `09-Assessment-Report-Template/` |
