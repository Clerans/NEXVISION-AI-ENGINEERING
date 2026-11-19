# 10: Remaining Issues & Operational Notes

**Date:** 2026-11-15  
**Version:** `2.0.0-hardened`  
**Status:** Zero Blocking Defects

---

## 1. Unresolved Critical & High Severity Issues

* **Zero (0)** unresolved critical or high severity issues remain in the codebase.
* All identified security vulnerabilities (code injection, path traversal, data loss, JSON corruption) have been fully remediated and verified via automated regression tests.

---

## 2. Operational Notes & Environment Considerations

1. **Antigravity Process Restart:**
   * When registering or changing MCP servers in `mcp_config.json`, the Antigravity application reads the configuration upon startup.
   * *Action:* Fully close and restart Antigravity after initial machine setup to ensure the new MCP processes (`ScraplingServer`, `playwright`) are spawned.
2. **Git Tracking for `.agents/` in Client Projects:**
   * Antigravity discovers workspace workflows and rules from `.agents/`.
   * *Recommendation:* Do **not** add `.agents/` to `.gitignore` if team members should share workflows. If an individual developer wants to keep `.agents/` local without committing, add `.agents/` to `.git/info/exclude`.
3. **Cloudflare Security Audit OS Sandbox:**
   * The Cloudflare `security-audit` skill workflow notes that deep dynamic fixture execution requires an OS-enforced sandbox or container.
   * *Behavior:* On standard Windows workstations without containerized execution, the workflow safely defaults to source-only static review, marking dynamic leads as `needs-validation` per design.
4. **Node.js LTS Recommendation:**
   * While the scripts are compatible with Node.js 18+, the upstream Skills CLI (`npx skills`) recommends Node.js 22.20+ for optimal telemetry and fetch performance. Node.js v24 is installed and verified on this machine.

