# SEC-EXC-01 INDEPENDENT SECURITY REVIEWER SHORTLIST

- **Project:** ANTIGRAVITY SETUP (`Clerans/NEXVISION-AI-ENGINEERING`)
- **Branch / Commit Baseline:** `Clerans` / `08c96df04c0b4aa6353d1ee1ee7bce495678b2a1`
- **Outstanding Finding:** `SEC-FIND-04 — Independent Security Assessment Required`
- **Appointment Status:** `PENDING — REVIEWER APPOINTMENT REQUIRED` (No provider has been contacted, selected, or appointed)

---

## 1. Executive Summary of Shortlist

Because ANTIGRAVITY SETUP spans three distinct technical layers—**Node.js child-process isolation (`scripts/playwright-mcp-safe-proxy.js`)**, **Model Context Protocol (MCP) / JSON-RPC 2.0 tool-boundary filtering**, and **Windows PowerShell 5.1/7.x automation (`verify-setup.ps1`)**—no single generic web vulnerability scanner or standard website VAPT vendor covers every control natively. Unverified claims are explicitly marked `UNKNOWN`.

| Rank | Provider / Candidate | Category | Score / 100 | Primary Strength | Pricing / Quote Status |
|---:|---|---|---:|---|---|
| **1** | **Trail of Bits** | International AppSec | **89** | MCP protocol research (`mcp-context-protector`), multi-stack OSS audits | `QUOTE REQUIRED` (Enterprise tier) |
| **2** | **Doyensec** | International AppSec | **79** | Deepest Node.js / IPC / process-isolation & desktop security (`Electronegativity`) | `QUOTE REQUIRED` (Boutique OSS/custom; market context \$15k–\$50k+) |
| **3** | **7ASecurity** | International AppSec | **78** | ISO 27001 / SOC 2 certified, explicit JavaScript desktop/CLI & OSS audits | `QUOTE REQUIRED` (Custom fixed-price) |
| **4** | **Cure53** | International AppSec | **74** | White-box client/extension/JS source audits & custom work-package scoping | `QUOTE REQUIRED` (Man-day / work-package) |
| **5** | **Radically Open Security (ROS)** | International AppSec (Non-profit) | **70** | Non-profit OSS CLI/code auditing with transparent competitive rates | `QUOTE REQUIRED` (Non-profit market rates) |
| **6** | **Zealynx Security** | International MCP Specialist | **64** | Explicit MCP Server & AI-agent trust-boundary audits + published entry tiers | Published guidance: ~\$6,000/auditor-week; \$1,500 Founder Sprint (`QUOTE REQUIRED`) |
| **7** | **Liran Tal** | Independent Consultant | **58** | Recognized Node.js security authority & OWASP contributor (`nodejs-security.com`) | `QUOTE REQUIRED` |
| **8** | **SpecterOps** | International Windows/PS | **55** | Authoritative Windows & PowerShell offensive/defensive engineering (*Adversary Tactics: PowerShell*) | `QUOTE REQUIRED` |
| **9** | **TechCERT** | Sri Lankan Provider | **49** | Largest local CERT (`techcert.lk`), explicit Security Code Review + VAPT | `QUOTE REQUIRED` |
| **10** | **CryptoGen (Pvt) Ltd** | Sri Lankan Provider | **45** | Colombo 08, ISO/IEC 27001 & 22301, Offensive Security / CISSP / Tiger Scheme credentials | `QUOTE REQUIRED` |

---

## 2. Detailed Provider Profiles (Verified Facts vs. Unverified Gaps)

### A. International Application Security Companies (Top 5 Overall + MCP & Windows Specialists)

#### 1. Trail of Bits (Score: 89/100) — Strongest Technical Candidate
- **Official Website:** `https://www.trailofbits.com`
- **Country & Operating Location:** New York City, NY, USA (`228 Park Ave S #80688, New York, NY 10003`); distributed global remote team.
- **Relevant Security Services:** Manual source-code security reviews, software assurance, AI/ML and MCP security research, application & API security engineering.
- **Verified AppSec & Code Review Evidence:** Publishes client audit reports openly via `github.com/trailofbits/publications`; maintains 100+ open-source security analysis tools (including IDE/review tools such as `weAudit`).
- **Verified MCP & Node/Process Evidence:** Published dedicated MCP security research (*line jumping*, ANSI escape injection, plaintext credential exposure) and built open-source `mcp-context-protector` specifically to harden MCP clients/servers.
- **Unverified (`UNKNOWN`) Areas:** Publicly indexed PowerShell-specific audit reports (`verify-setup.ps1` equivalent) were not confirmed in search results (`UNKNOWN`).
- **Contact:** `info@trailofbits.com` | `https://www.trailofbits.com/contact` (supports SendSafely/PGP).
- **Engagement Model & Pricing:** Custom threat-model-sized person-week engagements (`QUOTE REQUIRED`; pricing not publicly listed).
- **Remote Assessment Support:** Yes (remote distributed global delivery).

#### 2. Doyensec (Score: 79/100) — Best for Node.js Process Isolation
- **Official Website:** `https://doyensec.com`
- **Country & Operating Location:** San Francisco, CA, USA (`350 Townsend Street, Suite 840`) and EU presence.
- **Relevant Security Services:** White-box source-code security audits, desktop/Node.js/Electron penetration testing, API/protocol reviews, remediation retesting.
- **Verified AppSec & Node/Process Evidence:** Pioneered Electron/Node.js process-isolation research since 2017; Black Hat and OWASP AppSec speakers; authors of `Electronegativity` (static analysis for Node.js/Electron IPC, `nodeIntegration`, sandbox bypasses, custom protocol handlers).
- **Unverified (`UNKNOWN`) Areas:** Organizational ISO/CREST certificates (`UNKNOWN`); dedicated Windows PowerShell or MCP-specific published audits (`UNKNOWN`).
- **Contact:** `info@doyensec.com` | `+1 (628) 333 9093`.
- **Engagement Model & Pricing:** Custom white-box source review + dynamic penetration testing (`QUOTE REQUIRED`; boutique Node/desktop market range typically \$15,000–\$50,000+).
- **Remote Assessment Support:** Yes.

#### 3. 7ASecurity (Score: 78/100) — Certified Open-Source & CLI/Desktop Boutique
- **Official Website:** `https://7asecurity.com`
- **Country & Operating Location:** International / remote boutique consultancy.
- **Relevant Security Services:** Manual penetration testing, secure source-code audits, JavaScript desktop/CLI application assessments, API security.
- **Verified Credentials & Evidence:** **ISO 27001** and **SOC 2** certified; conducts open-source audits for OSTIF, Linux Foundation, and Mozilla; publishes reports at `7asecurity.com/publications`; delivers *Hacking JavaScript Desktop Apps* focusing on local caches, IPC, and Node.js dependencies.
- **Unverified (`UNKNOWN`) Areas:** Dedicated Windows PowerShell or MCP-specific public reports (`UNKNOWN`).
- **Contact:** `sales@7asecurity.com` | `https://7asecurity.com/#contact`.
- **Engagement Model & Pricing:** Custom fixed-price quote following scoping call (`QUOTE REQUIRED`).
- **Remote Assessment Support:** Yes.

#### 4. Cure53 (Score: 74/100)
- **Official Website:** `https://cure53.de`
- **Country & Operating Location:** Berlin, Germany (global remote delivery).
- **Relevant Security Services:** White-box penetration testing, manual source-code audits, browser/JS/Node.js/client-side application reviews, protocol audits.
- **Verified Evidence:** Broadly published open-source white-box audit history across web extensions, desktop clients, and JavaScript codebases.
- **Unverified (`UNKNOWN`) Areas:** Formal ISO/CREST organizational accreditation (`UNKNOWN`), Windows PowerShell audits (`UNKNOWN`), MCP-specific track record (`UNKNOWN`).
- **Contact:** Inquiry form / contact channels at `https://cure53.de`.
- **Engagement Model & Pricing:** Work-package / man-day custom scoping (`QUOTE REQUIRED`).
- **Remote Assessment Support:** Yes.

#### 5. Radically Open Security (Score: 70/100) — Not-for-Profit Cost-Effective Option
- **Official Website:** `https://www.radicallyopensecurity.com`
- **Country & Operating Location:** Netherlands (distributed remote consultants).
- **Relevant Security Services:** Penetration testing, source-code audits, CLI and open-source software assessments, infrastructure reviews.
- **Verified Evidence:** Not-for-profit consultancy directing surpluses to charitable open-source foundations (e.g., Stichting NLnet); publishes transparent audit methodologies for CLI and OSS tools.
- **Unverified (`UNKNOWN`) Areas:** Formal ISO/CREST certification (`UNKNOWN`), dedicated Windows PowerShell or MCP portfolio (`UNKNOWN`).
- **Contact:** `info@radicallyopensecurity.com`.
- **Engagement Model & Pricing:** Scoped project / competitive non-profit market rates (`QUOTE REQUIRED`).
- **Remote Assessment Support:** Yes.

#### 6. Zealynx Security (Score: 64/100) — Dedicated MCP Audit & Small-Budget Entry
- **Official Website:** `https://www.zealynx.io`
- **Country & Operating Location:** Wrocław, Poland (`github.com/ZealynxSecurity`, led by Carlos Vendrell Felici).
- **Relevant Security Services:** Model Context Protocol (MCP) security audits, AI-agent red teaming, full-stack application penetration testing, Web3 audits.
- **Verified Evidence:** Documented MCP review methodology covering tool authorization, schema injection, prompt boundary confusion, and client-server trust boundaries.
- **Unverified (`UNKNOWN`) Areas:** Windows PowerShell security experience (`UNKNOWN`), formal ISO/CREST accreditation (`UNKNOWN`), deep Windows `process.env` / `taskkill` tree-isolation track record (`UNKNOWN`).
- **Contact:** Project brief intake on `https://www.zealynx.io`.
- **Engagement Model & Published Pricing Guidance:** Starting guidance ~\$6,000 per auditor-week; \$1,500 *Founder Security Sprint* (credited toward full audit); subscriptions from \$1,500/month (`QUOTE REQUIRED` for exact fixed brief).
- **Remote Assessment Support:** Yes.

---

### B. Sri Lankan Cybersecurity Companies

Because ANTIGRAVITY SETUP is authored and governed from a Sri Lankan / regional context or requires local coordination alongside technical depth, four Sri Lankan firms were evaluated:

1. **TechCERT** (`https://www.techcert.lk`, Dehiwala/Kohuwala, Sri Lanka; `services@techcert.lk`; `+94 11 422 5005`) — **Score: 49/100**
   - Sri Lanka's first/largest CERT (TF-CSIRT / LK Domain Registry affiliated). Explicitly offers **Security Code Review** alongside Web/Mobile/API VAPT aligned with OWASP and NIST SP 800-115, plus PCI-DSS (via SISA) and SWIFT CSP.
   - *Verified vs. Unknown:* General AppSec, VAPT, API reviews, and Security Code Review are verified; specialized Node.js child-process isolation (`UNKNOWN`), Windows PowerShell source review depth (`UNKNOWN`), and MCP/JSON-RPC auditing (`UNKNOWN`) require technical verification during scoping.
   - *Pricing:* `QUOTE REQUIRED`. Remote/local hybrid supported.

2. **CryptoGen (Pvt) Ltd** (`https://www.crypto-gen.com`, Colombo 08, Sri Lanka; `info@crypto-gen.com`; `+94 11 592 8888`) — **Score: 45/100**
   - Holds organizational **ISO/IEC 27001** and **ISO 22301** certifications; team credentials include Offensive Security, ISC2 (CISSP), EC-Council (CEH), ISACA, and Tiger Scheme. Offers penetration testing and red teaming.
   - *Verified vs. Unknown:* Offensive testing and organizational ISO 27001 verified; manual source-code review depth (`UNKNOWN`), Node.js isolation (`UNKNOWN`), PowerShell defensive review (`UNKNOWN`), and MCP/JSON-RPC auditing (`UNKNOWN`).
   - *Pricing:* `QUOTE REQUIRED`. Remote/local supported.

3. **CICRA Consultancies** (`https://cicra.lk`, Colombo 07, Sri Lanka; `secure@cicra.lk` / `info@cicra.lk`) — **Score: 42/100**
   - Offers VAPT (web, mobile, API, network, configuration reviews) and ISO 27001 / GRC consulting.
   - *Unknowns:* Manual Node.js/PowerShell source-code auditing and MCP security (`UNKNOWN`). `QUOTE REQUIRED`.

4. **Cyber Labs Services (Pvt) Ltd** (`https://www.cyber-labs.biz`, Sri Lanka & Australia; `info@cyber-labs.biz`) — **Score: 38/100**
   - Offers web/mobile/API/cloud VAPT and ISO 27001 / PDPA compliance consulting.
   - *Unknowns:* Source-code review, Node.js process isolation, PowerShell, and MCP auditing (`UNKNOWN`). `QUOTE REQUIRED`.

*Note on Sri Lankan Options:* None of the Sri Lankan firms publish verified track records in MCP server auditing or Node.js sandbox/child-process isolation. If a Sri Lankan vendor is preferred for cost or local legal jurisdiction, require an explicit pre-engagement technical interview proving Node.js `child_process`, Windows PowerShell strict-mode, and JSON-RPC 2.0 code-review capability, or pair a Sri Lankan VAPT vendor with an international specialist.

---

### C. Independent Security Professionals & Curated Independent Networks

1. **Liran Tal** (`https://lirantal.com` / `https://www.nodejs-security.com`, `liran@lirantal.com`, `linkedin.com/in/lirantal`) — **Score: 58/100**
   - *Verified:* Globally recognized Node.js security researcher, OWASP contributor, former Director of Developer Advocacy at Snyk, author of Node.js security books.
   - *Unknowns:* Direct availability for paid third-party audit engagements (`QUOTE REQUIRED`), Windows PowerShell expertise (`UNKNOWN`), MCP-specific auditing (`UNKNOWN`), and formal independent penetration-test reporting infrastructure (`UNKNOWN`).

2. **SpecterOps** (`https://specterops.io`) — **Score: 55/100** *(Specialist Windows / PowerShell Firm rather than solo consultant)*
   - *Verified:* Industry-defining Windows & PowerShell security research (*Adversary Tactics: PowerShell*), BloodHound/Seatbelt authors. Best suited if an engagement focuses heavily on Windows endpoint/PowerShell execution abuse, though enterprise pricing (`QUOTE REQUIRED`) and Node.js/MCP coverage (`UNKNOWN`) make them stronger as a Windows co-reviewer than sole auditor for a Node MCP proxy.

3. **Curated Independent AppSec Engineers (e.g., ConsultingHeads / Arc.dev)** — **Score: N/A (Candidate-Specific)**
   - Pre-vetted independent senior AppSec engineers filtered specifically for OWASP Code Review Guide / OWASP ASVS, Node.js, and PowerShell (`QUOTE REQUIRED` — hourly consulting rates vary by engineer). Requires independent conflict-of-interest screening and CV/portfolio verification per `SEC-EXC-01/REVIEWER-SELECTION-CRITERIA.md`.
