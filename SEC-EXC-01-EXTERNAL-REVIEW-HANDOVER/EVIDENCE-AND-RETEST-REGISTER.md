# Reviewer Evidence and Retest Tracking Register — SEC-EXC-01

**Approved Baseline Package:** `SEC-EXC-01-EXTERNAL-ASSESSMENT-PACKAGE.zip` (`d60c09a05c4062696d82caba3e29da78cc52d599b39cf4e8f054e8980e6777f2`)  
**Certified Commit:** `6c9835a429b9a0f917ef972678b8950398b6cf57` (`Clerans`)

| Test / Control Area | Internal Baseline | Independent Reproduction Status | Reviewer Evidence / Log Ref | Retest Required? | Retest Result |
|---|---|---|---|---|---|
| `CTRL-01` 24-tool allowlist | `20/20` internal | `PENDING` | `[...]` | `[Y/N]` | `[PASS/FAIL]` |
| `CTRL-02` `browser_run_code_unsafe` block | `PASS` internal | `PENDING` | `[...]` | `[Y/N]` | `[PASS/FAIL]` |
| `CTRL-03` Environment isolation (`ALLOWED_ENV_KEYS`) | `envInherited=false` internal | `PENDING` | `[...]` | `[Y/N]` | `[PASS/FAIL]` |
| `CTRL-04` Fail-closed `mcp_config.json` (`SEC-E01`..`SEC-E07`) | `9/9` internal | `PENDING` | `[...]` | `[Y/N]` | `[PASS/FAIL]` |
| `CTRL-05` JSON-RPC 2.0 validation | `PASS` internal | `PENDING` | `[...]` | `[Y/N]` | `[PASS/FAIL]` |
| `CTRL-06` Direct `npx-cli.js` (`shell: false`) & `--pkg` | `PASS` internal | `PENDING` | `[...]` | `[Y/N]` | `[PASS/FAIL]` |
| `CTRL-07` Bounded cleanup & timeout (`1.5s` / `15s`) | `1881 ms` internal | `PENDING` | `[...]` | `[Y/N]` | `[PASS/FAIL]` |
| `CTRL-08` Secret exposure prevention | `0` hits internal | `PENDING` | `[...]` | `[Y/N]` | `[PASS/FAIL]` |
| `CTRL-09` Live MCP verification (`25/25`) & CI (`48456371439`) | `PASS` internal | `PENDING` | `[...]` | `[Y/N]` | `[PASS/FAIL]` |
