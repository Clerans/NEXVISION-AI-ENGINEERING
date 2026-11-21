# Release Notes — Google Antigravity Setup V2.1.3.2 Master Edition

- **Release Version:** `2.1.3.2`
- **Release Date:** 2026-11-21
- **Target OS:** Microsoft Windows 10 / Windows 11
- **PowerShell Target:** Windows PowerShell 5.1 & PowerShell 7+
- **Release Artifact:** `antigravity-setup-v2.1.3.2-master.zip`
- **Release Status:** **PRODUCTION READY (100% Gated)**

---

## Highlights & Engineering Remediations

### 1. Genuine 3-Server Live MCP Protocol Probes
- Upgraded `verify-setup.ps1` with ID-correlated JSON-RPC response filtering (`Read-JsonResponse`), safely handling server-to-client notifications (`notifications/tools/list_changed`).
- Added live representative tool probe for **Playwright MCP** using `browser_tabs` with `action: list`, verifying end-to-end browser lifecycle and result streaming.
- Confirmed 100% live tool probe pass rate across all 3 servers:
  - **Playwright** (25 tools): `browser_tabs` probe OK.
  - **Context7** (2 tools): `resolve-library-id` probe OK.
  - **Scrapling** (17 tools): `list_sessions` probe OK.

### 2. Deterministic Manifest Generation & Parity
- Re-architected release packaging in `package-release.ps1` so that all source scripts, baseline documents, and test evidence files are finalized before the release manifest `SHA256SUMS.txt` is built.
- Achieved 100% bit-for-bit file verification with 0 mismatches and 0 unexpected files under `-StrictInventory`.

### 3. PSScriptAnalyzer Static Analysis & Quality Bar
- Audited all 12 PowerShell scripts using PSScriptAnalyzer 1.25.0.
- Confirmed **0 mandatory errors** and classified all 225 findings into formal categories (Fixed, Accepted with Justification, False Positive, Deferred, Unresolved).
- Eradicated all unapproved verbs (`Report-Check`, `Should-RunStep`) and legacy aliases.

### 4. Robust Filesystem Isolation & Reparse-Point Guards
- Standardized separator-aware path boundary matching (`$boundary + '\'`) across project application and uninstallation scripts, preventing sibling directory prefix collision attacks.
- Confirmed defenses against escaping directory junctions, circular loops, dangling symlinks, and root drive overwrites.

### 5. Multi-Runtime CI/CD Matrix
- Configured GitHub Actions workflow (`.github/workflows/ci.yml`) to enforce static analysis, Pester regression testing, and release packaging verification across both Windows PowerShell 5.1 and modern PowerShell 7.

