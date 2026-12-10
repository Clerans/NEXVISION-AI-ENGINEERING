# SEC-EXC-01 ASSESSMENT COST AND SCOPE OPTIONS

> **Budget Notice:** No budget has been authorized and no vendor has been selected. Except where explicitly published on a provider's official site, pricing is recorded as `QUOTE REQUIRED`.

---

## 1. Market & Provider Pricing Landscape

| Option / Tier | Representative Providers | Pricing Model | Published Pricing / Market Status | Pros & Cons for ANTIGRAVITY SETUP |
|---|---|---|---|---|
| **Tier 1: Flagship MCP + Software Assurance** | Trail of Bits, Doyensec | Custom fixed-price / person-week teams | `QUOTE REQUIRED` (Market context for boutique US/EU Node/desktop audits: \$15,000–\$50,000+) | Highest technical credibility for closing `SEC-FIND-04`; high cost for a small codebase. |
| **Tier 2: Certified Open-Source / Non-Profit Boutiques** | 7ASecurity, Cure53, Radically Open Security (ROS) | Fixed-price work packages or non-profit market rates | `QUOTE REQUIRED` (Custom quote; ROS offers non-profit commercial pricing; OSS ecosystem grants may be explored separately via OSTIF if eligible) | Strong manual white-box audit rigor + ISO 27001 / OSS credibility at potentially lower overhead than US enterprise firms. |
| **Tier 3: Focused MCP Boutique** | Zealynx Security | Scoped auditor-week / Sprint / Subscription | Published guidance: **~\$6,000 / auditor-week**; **\$1,500 Founder Security Sprint** (credited toward full audit); \$1,500+/mo subscription (`QUOTE REQUIRED` for exact brief) | Purpose-built for MCP tool/schema boundaries & accessible entry pricing; Windows PowerShell depth `UNKNOWN` and must be verified or supplemented. |
| **Tier 4: Independent Node.js / AppSec Consultants** | Liran Tal (`QUOTE REQUIRED`), or vetted independent engineers via ConsultingHeads / Arc.dev | Hourly consulting or small-scope fixed review | `QUOTE REQUIRED` | Lowest overhead for targeted manual Node.js code review; verify formal independent signed report & Windows PowerShell capability before appointing. |
| **Tier 5: Sri Lankan Providers** | TechCERT, CryptoGen (Pvt) Ltd, CICRA Consultancies, Cyber Labs | Fixed-scope VAPT / code review engagement | `QUOTE REQUIRED` (typically regional pricing, must request formal LKR/USD quote) | Local timezone, ISO 27001 / CERT credibility (TechCERT, CryptoGen); verify Node.js `child_process`, PowerShell, and MCP competence during pre-bid technical interview. |

---

## 2. Recommended Minimum Assessment Scope (Cost vs. Technical Depth Balance)

Rather than commissioning a broad enterprise organizational audit, request quotes for a **Targeted 1-to-2 Auditor-Week Focused Scope** (~3–8 auditor-days) covering only the security boundary:

1. **White-Box Code Review (2–4 days):**
   - `scripts/playwright-mcp-safe-proxy.js` (focusing on `ALLOWED_ENV_KEYS`, `resolveUpstreamCommand()`, `findNpxCliScript()`, JSON-RPC 2.0 validation, 24-tool allowlist bypass vectors, and child-process tree cleanup).
   - `verify-setup.ps1` (focusing on fail-closed JSON/config checks, `Test-ReparsePointSafe`, strict mode, and MCP probe execution).
   - Git diff review between `6c9835a` and `08c96df`.
2. **Independent Adversarial Reproduction & Dynamic Testing (1–2 days):**
   - Isolated Windows VM test execution reproducing `CTRL-01` through `CTRL-09` plus custom bypass attempts (UTF-8 BOM, symlink/junction escapes, path normalization edge cases, signal/zombie process tests).
3. **Reporting & One Retest Window (1 day):**
   - Formal signed `EXTERNAL-ASSESSMENT-REPORT-TEMPLATE.md`, `FINDINGS-SUBMISSION-TEMPLATE.json`, and 1 round of retesting if findings are identified.

**Recommended Shortlist to Request Quotes From (pending owner approval):**
1. **7ASecurity** & **Radically Open Security** (strongest technical-depth-to-cost candidates for a focused white-box code + CLI/desktop review)
2. **Doyensec** (benchmark boutique quote specifically for Node.js process isolation)
3. **Trail of Bits** (benchmark gold-standard quote given their `mcp-context-protector` expertise)
4. **Zealynx Security** (focused MCP audit option if budget is constrained, subject to verifying Windows/PowerShell coverage)
5. **TechCERT** or **CryptoGen (Pvt) Ltd** (Sri Lankan quote benchmark, subject to passing a Node.js + PowerShell + MCP technical screening call)
