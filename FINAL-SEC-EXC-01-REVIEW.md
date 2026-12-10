# ANTIGRAVITY SETUP V2.1.3.2.4 — SECURITY EXCEPTION SEC-EXC-01 DEEP REVIEW
## Playwright MCP `browser_run_code_unsafe` Risk, Enforcement & Options Assessment

- **Exception ID:** `SEC-EXC-01`
- **Affected Component:** `browser_run_code_unsafe` (`@playwright/mcp@0.0.82`, `playwright-core@1.64.0-alpha-1789764292000`)
- **Severity:** **HIGH** (Host Node.js MCP Server Process RCE-Equivalent)
- **Governance Status:** **OPEN — PENDING EXPLICIT OWNER RESIDUAL-RISK ACCEPTANCE OR CONTROL REMEDIATION**
- **Review Date:** `2026-11-29T17:00:00+05:30` (`2026-11-29T11:30:00Z`)
- **Freeze Constraint:** `1-install-global.ps1` belongs to the frozen 240-file V2.1.3.2.4 payload (`SHA256SUMS.txt`). No frozen script was modified; any script change requires a separately versioned post-V2.1.3.2.4 release.

---

## 1. Verified Technical Evidence

### 1.1 Installer & Workstation Configuration
1. **Frozen Installer (`1-install-global.ps1`):**
   - Line 80 pins `$Script:PinnedPlaywrightVersion = '0.0.82'`.
   - Lines 640–644 invoke `Add-TransactionalMcpServer -ServerName 'playwright' -ServerDefinition @{ command = 'npx'; args = @('-y', $playwrightPkg) }` (`npx -y @playwright/mcp@0.0.82` unless `-AllowDependencyUpgrade` selects `@latest`).
   - There are no tool-filtering arguments, prompt wrappers, or proxy shims configured.
2. **Active Workstation Config (`C:\Users\micha\.gemini\config\mcp_config.json`):**
   - Currently configures `playwright` as `npx -y @playwright/mcp@latest`, `context7` as `npx -y @upstash/context7-mcp`, and `ScraplingServer` as `C:\Users\micha\scrapling-mcp\.venv\Scripts\scrapling-mcp.exe`.

### 1.2 Upstream `@playwright/mcp@0.0.82` Code Inspection (`coreBundle.js` & `cli.js`)
Direct inspection of cached `@playwright/mcp@0.0.82` (`node_modules\@playwright\mcp\package.json`, `cli.js`, and `playwright-core\lib\coreBundle.js`) establishes:
1. **Tool Definition & Risk Declaration (`coreBundle.js` lines 68622–68662):**
   - Registered via `defineTabTool({ capability: "core", schema: { name: "browser_run_code_unsafe", title: "Run Playwright code (unsafe)", description: "Run a Playwright code snippet. Unsafe: executes arbitrary JavaScript in the Playwright server process and is RCE-equivalent.", inputSchema: codeSchema, type: "action" }, ... })`.
   - Accepts inline `code` or `filename` (`fs.promises.readFile(resolvedPath, "utf-8")` relative to workspace root, or unrestricted if `--allow-unrestricted-file-access` is passed).
   - Executes inside the **host Node.js `@playwright/mcp` server process** via `import_vm.default.createContext({ page, __end__ })` and `import_vm.default.runInContext(...)` (`coreBundle.js` lines 68643, 68650, 68652), NOT inside the isolated browser page DOM (`browser_evaluate`). Node.js `vm` is explicitly not a security boundary against arbitrary server-process execution, and `page` provides Playwright API + JS prototype access.
2. **Unconditional `core` Exposure (`coreBundle.js` lines 69420–69429 & 74985–75055):**
   - `filteredTools(config)` at line 69421 filters tools via:
     `tool.capability.startsWith("core") || config.capabilities?.includes(tool.capability)`
   - `decorateMCPCommand(command)` at line 74986 (`--help`) defines `--caps <caps>` only as *"comma-separated list of additional capabilities to enable, possible values: vision, pdf, devtools"*.
   - **Critical Finding:** There is **no CLI flag, `--caps` value, or config option in `@playwright/mcp@0.0.82`** (`cli.js` / `coreBundle.js`) to disable `browser_run_code_unsafe` while keeping `playwright` active!

---

## 2. Is "Explicit User Authorisation" Enforced in Code?

**NO.** Independent verification confirms that **"explicit user authorisation" is NOT enforced in code** anywhere inside the Antigravity Setup toolkit (`1-install-global.ps1`) or inside `@playwright/mcp@0.0.82`:
- `@playwright/mcp@0.0.82` advertises `browser_run_code_unsafe` unconditionally over stdio MCP `tools/list` and executes any received `tools/call` immediately.
- Enforcement rests **entirely on external host IDE / MCP client policies** (for example, Antigravity IDE tool-approval prompts or client-level tool denylists). If a user enables auto-approve / autonomous mode or runs an unattended agent client without a client-side blocklist, indirect prompt injection from web content could trigger server-process JavaScript execution without a technical barrier in this repository.

---

## 3. Remediation Options Analysis (Options A–D)

| Option | Mechanism | Security Benefit | Compatibility Impact | Implementation Requirements | Residual Risk | Status in V2.1.3.2.4 |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Option A: Disable `browser_run_code_unsafe` via upstream/server config** | Configure `@playwright/mcp` to exclude `browser_run_code_unsafe` | **High** (eliminates server-side VM RCE tool at protocol layer) | **Minimal** (keeps `browser_snapshot`, `browser_click`, `browser_navigate`, `browser_evaluate`) | **Blocked in `@playwright/mcp@0.0.82`:** inspected `filteredTools()` unconditionally enables `capability: "core"`; requires either upstream flag support or an MCP stdio proxy wrapper + new release (`1-install-global.ps1` frozen) | **Low** (zero exposure for `browser_run_code_unsafe` once filtered at wrapper/upstream) | **Not implemented** (upstream lacks flag; installer frozen) |
| **Option B: Host IDE / Client Tool Policy Gate** | Block or require per-call interactive approval for `browser_run_code_unsafe` in Antigravity IDE / MCP client settings | **Medium–High** (if strictly denied by client policy; **Low** if client allows auto-approve) | **Zero** impact on frozen V2.1.3.2.4 files; standard Playwright UI tools unaffected | Workstation/IDE client configuration outside repo (`mcp_config.json` still lists Playwright server; IDE policy enforces allow/deny) | **High if client runs auto-approved or policy is misconfigured**, because toolkit scripts do not enforce it | **Advisory only (external control, unverified in repo code)** |
| **Option C: Documented Exception + Formal Owner Acceptance + Post-V2.1.3.2.4 Patch Plan** | Maintain frozen 240-file V2.1.3.2.4 archive intact, disclose `browser_run_code_unsafe` transparently, require explicit owner risk acceptance, and target code hardening in a future version | **Governance clarity** (no hidden exposure; no false security sign-off) | **Zero** impact on frozen V2.1.3.2.4 release & checksums | Explicit formal sign-off by Release Owner / Security Authority accepting residual risk for V2.1.3.2.4, plus scheduled follow-up patch (`V2.1.3.2.5+`) | **High** on deployed workstations unless Option B client deny is enforced | **Selected Governance Path — Pending Owner Sign-off** |
| **Option D: Omit Playwright by Default / Opt-In or Stdio Filter Wrapper in Successor Release** | Change `1-install-global.ps1` to omit Playwright unless `-IncludePlaywright` is passed, or install a stdio JSON-RPC filter shim stripping `browser_run_code_unsafe` | **High** (eliminates default attack surface on clean installations) | **Medium** (changes default OOTB Playwright UX if omitted; **Low** if wrapped with stdio filter) | Requires editing `1-install-global.ps1` & Pester tests in a **separately versioned release** (`SHA256SUMS.txt` regenerated for new version) | **Minimal** (eliminated by default unless explicitly opted in) | **Deferred to Post-V2.1.3.2.4 Patch Proposal (§4)** |

---

## 4. Separately Versioned Post-V2.1.3.2.4 Patch Proposal (Design Only)

Because V2.1.3.2.4 scripts (`1-install-global.ps1`, `.github/workflows/ci.yml`) are frozen in `SHA256SUMS.txt`, the following remediation design is proposed for an authorized successor maintenance release (e.g., `V2.1.3.2.5`, NOT applied to V2.1.3.2.4):

1. **Stdio MCP Tool-Filter Wrapper or Opt-In Registration (`1-install-global.ps1`):**
   - Option D1 (recommended compatibility): Add an opt-in parameter `-AllowUnsafePlaywrightCode` (default `$false`). When `$false`, launch Playwright through a minimal repository-packaged Node stdio JSON-RPC filter script (validated by Pester + SHA-256) that strips `browser_run_code_unsafe` from `tools/list` responses and rejects `tools/call` for `browser_run_code_unsafe` with JSON-RPC error `-32601` (`Method disabled by workstation security policy`).
   - Option D2 (strict minimal footprint): Require `-IncludePlaywright` explicitly during `1-install-global.ps1` so browser automation servers with server-side VM execution are never registered unattended by default.
2. **Automated CI & Security Gate Enforcement (`tests/Security.Tests.ps1` & `.github/workflows/ci.yml`):**
   - Assert via live stdio MCP JSON-RPC initialization + `tools/list` test that `browser_run_code_unsafe` is absent when installed under default policy.
   - Simultaneously fix `.github/workflows/ci.yml` lines 303–307 dynamic artifact naming, `if-no-files-found: error`, and `pwsh` 7.4.6 pinning.

---

## 5. Formal Decision Boundary

- `SEC-EXC-01` **IS NOT CLOSED** by documentation updates alone.
- `SEC-EXC-01` **REMAINS OPEN** pending explicit written risk acceptance by the Release Owner / Security Approver for V2.1.3.2.4 (accepting Option B + Option C compensating governance for this frozen release) **OR** authorization to cut a separately versioned successor release (`V2.1.3.2.5`) implementing Option D / Option A.

