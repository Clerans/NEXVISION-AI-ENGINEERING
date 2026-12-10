# SEC-EXC-01 INDEPENDENT ASSESSMENT SCOPE

- **Repository:** `Clerans/NEXVISION-AI-ENGINEERING`
- **Branch:** `Clerans`
- **Current Source Commit:** `08c96df04c0b4aa6353d1ee1ee7bce495678b2a1`
- **Prior Baseline Commit:** `6c9835a429b9a0f917ef972678b8950398b6cf57`
- **Baseline Package:** `SEC-EXC-01-EXTERNAL-ASSESSMENT-PACKAGE.zip` (`d60c09a05c4062696d82caba3e29da78cc52d599b39cf4e8f054e8980e6777f2`)
- **Supplemental Package:** `SEC-EXC-01-SUPPLEMENTAL-EVIDENCE-08c96df.zip` (`2eb2bc78300dbb3b7f168276affdb2c0a433face331f375483ccff363a954d51`)

> **Important:** All existing test evidence in both packages is **internally tested** only. The independent reviewer must independently inspect the source, reproduce security tests, and submit new findings even if all internal tests pass.

## 1. SEC-FIND-01 — Environment Isolation (`scripts/playwright-mcp-safe-proxy.js`)
- Environment variable allowlisting (`ALLOWED_ENV_KEYS` and `buildSanitizedEnv()`).
- Prevention of secret exposure (`GITHUB_TOKEN`, `OPENAI_API_KEY`, `AWS_SECRET_ACCESS_KEY`, etc.).
- Required environment variable validation (`PATH`, and `SystemRoot` / `WINDIR` on Windows).
- Child process environment inheritance (`envInherited: false`).
- Fail-closed behavior when required environment variables are missing.

## 2. SEC-FIND-02 — Configuration Validation (`verify-setup.ps1`)
- Missing `mcp_config.json`.
- Empty / zero-byte configuration.
- Invalid / malformed JSON.
- Missing or null `mcpServers`.
- Invalid proxy configuration or direct `npx` bypass attempts.
- Argument injection in server definitions.
- Nonzero exit-code behavior across Windows PowerShell 5.1 and PowerShell 7.x.

## 3. SEC-FIND-03 — Process Execution and Cleanup (`scripts/playwright-mcp-safe-proxy.js`)
- Direct Node.js execution (`process.execPath`).
- `shell: false` across all execution paths.
- Complete absence of `npx.cmd`, `cmd.exe`, PowerShell, or other shell fallbacks.
- `npm` CLI (`npx-cli.js`) resolution via `findNpxCliScript()` and `isReadableFile()`.
- Fail-closed behavior when `npx-cli.js` is missing, unreadable, or a directory.
- Graceful shutdown, bounded forced termination (`taskkill` / `SIGKILL`), timeout handling, and orphan process prevention.

## 4. SEC-FIND-04 — Independent Assessment & Governance
- Evaluate the outstanding assurance limitation (internal verification vs. independent external assurance).
- Determine whether the implemented controls and reproduced evidence provide sufficient independent security assurance.
- Report any newly discovered vulnerabilities, bypasses, or residual risks using `INDEPENDENT-FINDINGS-REGISTER.json` / `FINDINGS-SUBMISSION-TEMPLATE.json`.
