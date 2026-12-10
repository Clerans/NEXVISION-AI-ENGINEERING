# SOURCE REMEDIATION REPORT

- **Timestamp:** 2026-12-10T21:15:00+05:30
- **Repository:** `Clerans/NEXVISION-AI-ENGINEERING`
- **Branch:** `Clerans`
- **Baseline Commit:** `b49c5141eb1fccbff3bd737bb2ff8524dcd3a3ce` (descendant of certified commit `6c9835a429b9a0f917ef972678b8950398b6cf57`)
- **Frozen Release Archive:** `antigravity-setup-v2.1.3.2.6-master.zip` (SHA-256: `e2403abf63571d4c9a7da3076c8a668018e133abfc1d3c981618eca5de45c6f4`, **UNCHANGED**)
- **External Assessment Package:** `SEC-EXC-01-EXTERNAL-ASSESSMENT-PACKAGE.zip` (SHA-256: `d60c09a05c4062696d82caba3e29da78cc52d599b39cf4e8f054e8980e6777f2`, **UNCHANGED**)

## 1. Confirmed Defect Remediated

### SEC-FIND-03 Residual Windows Shell Fallback
- **File:** `scripts/playwright-mcp-safe-proxy.js` (and synced global copy `C:\Users\micha\.gemini\config\playwright-mcp-safe-proxy.js`)
- **Defect:** When `npx-cli.js` was not found in the primary `node.exe` relative path, `scripts/playwright-mcp-safe-proxy.js` fell back to spawning `'npx.cmd'` with `shell: true`.
- **Remediation Implemented:**
  - Added `isReadableFile(filePath)` to verify that candidate CLI entry points exist, are regular files (`isFile()`), and are readable (`fs.accessSync(..., fs.constants.R_OK)`).
  - Added `findNpxCliScript(options)` to deterministically search supported Node/npm installation layouts:
    1. `<execDir>/node_modules/npm/bin/npx-cli.js` (standard Windows Node.js layout)
    2. `<execDir>/../lib/node_modules/npm/bin/npx-cli.js` (POSIX / portable Node.js layout)
    3. `<pathEntry>/node_modules/npm/bin/npx-cli.js` and `<pathEntry>/../lib/node_modules/npm/bin/npx-cli.js` across `PATH` entries
  - Added `resolveUpstreamCommand(opts, options)` which validates the package specification, locates a readable `npx-cli.js`, and returns `{ cmd: execPath, args: [npxCli, '-y', opts.pkg], shell: false, npxCli }`.
  - **Fail-Closed Behavior:** Removed the `npx.cmd` and `shell: true` fallback completely. If no readable `npx-cli.js` is resolved, `resolveUpstreamCommand` throws a descriptive error and `main()` exits nonzero without spawning any shell or child process.

## 2. Files Modified in Workspace

| File | Purpose |
|---|---|
| `scripts/playwright-mcp-safe-proxy.js` | Removed `npx.cmd` / `shell: true` fallback; added `isReadableFile`, `findNpxCliScript`, and fail-closed `resolveUpstreamCommand`. |
| `tests/Security.Tests.ps1` | Added `Context "7. SEC-FIND-01 / SEC-FIND-02 / SEC-FIND-03 Hardening Verification"` (5 Pester tests covering shell-free execution, missing/invalid CLI fail-closed behavior, env isolation, forced shutdown, and fail-closed MCP config). |
| `APPROVED-POST-FREEZE-CHANGES.json` | Updated `scripts/playwright-mcp-safe-proxy.js` hashes and added `tests/Security.Tests.ps1` (`remediationHash` and `gitBlobSha`). |
| `REMEDIATION-WORKSPACE-SHA256SUMS.txt` | Updated workspace SHA-256 entries for `scripts/playwright-mcp-safe-proxy.js`, `tests/Security.Tests.ps1`, `logs/psscriptanalyzer-results.json`, and `logs/mcp-verification-evidence.json`. |
| `BASELINE-VERIFICATION.md` | Recorded Phase 1 baseline state prior to source modifications. |

## 3. Limitations & Outstanding Actions

- **Independent Assessment:** Internal engineering verification and regression tests are complete, but `SEC-FIND-04` (`PENDING — INDEPENDENT SECURITY ASSESSMENT REQUIRED`) remains open until an external cybersecurity reviewer completes an independent assessment.
- **Supplementary Evidence:** Because `scripts/playwright-mcp-safe-proxy.js` changed after `SEC-EXC-01-EXTERNAL-ASSESSMENT-PACKAGE.zip` was frozen (`d60c09a05c4062696d82caba3e29da78cc52d599b39cf4e8f054e8980e6777f2`), this report and the updated commit on `Clerans` serve as supplementary remediation evidence without altering the approved external package.
