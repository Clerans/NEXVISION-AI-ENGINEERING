# SEC-EXC-01 PROVIDER TECHNICAL COMPARISON MATRIX

- **Scoring Basis:** Evidence-backed scoring out of 100 using the eight required weighted criteria.
- **Strict Evidence Rule:** Where a capability could not be verified from official websites, published repositories, or reputable technical records, it is marked `UNKNOWN` and points are withheld rather than assumed from marketing claims.

## 1. Scored Technical Comparison Matrix

| Provider / Candidate | Category | AppSec & Code Review (20) | Node.js & Process Execution (15) | Windows PowerShell Security (15) | API, MCP & JSON-RPC (15) | Pentest Exp. (10) | Independent Capability (10) | Verifiable Credentials (10) | Remote & Comm. (5) | **Total (100)** |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| **Trail of Bits** | International | 20 | 12 | 7 *(OS internals only; PS specific UNKNOWN)* | 15 | 10 | 10 | 10 | 5 | **89** |
| **Doyensec** | International | 20 | 15 | 5 *(Win desktop yes; PS UNKNOWN)* | 9 *(API/IPC yes; MCP UNKNOWN)* | 10 | 10 | 5 | 5 | **79** |
| **7ASecurity** | International | 19 | 13 | 5 *(Win desktop yes; PS UNKNOWN)* | 9 *(API yes; MCP UNKNOWN)* | 9 | 10 | 8 | 5 | **78** |
| **Cure53** | International | 20 | 12 | 4 *(UNKNOWN)* | 10 *(Protocols/API; MCP UNKNOWN)* | 10 | 10 | 5 | 3 | **74** |
| **Radically Open Security** | International (Non-profit) | 18 | 10 | 5 *(CLI/Win UNKNOWN)* | 8 *(API yes; MCP UNKNOWN)* | 9 | 10 | 5 | 5 | **70** |
| **Zealynx Security** | International (MCP) | 14 | 7 | 0 *(UNKNOWN)* | 14 *(Explicit MCP audits)* | 7 | 8 | 9 | 5 | **64** |
| **Liran Tal** | Independent | 15 | 14 | 0 *(UNKNOWN)* | 6 *(Node APIs; MCP UNKNOWN)* | 4 *(UNKNOWN)* | 7 | 8 | 4 | **58** |
| **SpecterOps** | International (Win/PS) | 10 | 0 *(UNKNOWN)* | 15 *(Adversary Tactics: PowerShell)* | 2 *(UNKNOWN)* | 10 | 7 | 8 | 3 | **55** |
| **TechCERT** | Sri Lanka | 15 *(Security Code Review listed)* | 0 *(UNKNOWN)* | 0 *(UNKNOWN)* | 6 *(API VAPT; MCP UNKNOWN)* | 8 | 8 | 7 | 5 | **49** |
| **CryptoGen (Pvt) Ltd** | Sri Lanka | 9 *(Code review depth UNKNOWN)* | 0 *(UNKNOWN)* | 0 *(UNKNOWN)* | 5 *(API VAPT; MCP UNKNOWN)* | 9 | 8 | 9 *(ISO 27001/22301, OSCP/CISSP)* | 5 | **45** |
| **CICRA Consultancies** | Sri Lanka | 8 *(Config/VAPT)* | 0 *(UNKNOWN)* | 0 *(UNKNOWN)* | 5 *(API VAPT; MCP UNKNOWN)* | 7 | 7 | 6 | 5 | **38** |
| **Cyber Labs Services** | Sri Lanka | 7 *(App VAPT)* | 0 *(UNKNOWN)* | 0 *(UNKNOWN)* | 5 *(API VAPT; MCP UNKNOWN)* | 7 | 6 | 4 | 5 | **34** |

## 2. Sri Lankan vs. International Trade-Off Analysis

- **International Specialist Boutiques (`Trail of Bits`, `Doyensec`, `7ASecurity`, `Cure53`, `Radically Open Security`):**
  - *Pros:* Proven public white-box audit history across Node.js/JS desktop IPC sandbox isolation and/or MCP protocol research (`Trail of Bits`), directly addressing the risk class of `scripts/playwright-mcp-safe-proxy.js`.
  - *Cons:* Higher USD pricing (`QUOTE REQUIRED`, boutique tiers commonly \$15k–\$50k+); Windows PowerShell automation security track records vary and require confirmation.
- **Focused MCP Boutique (`Zealynx Security`):**
  - *Pros:* Explicit MCP Security Audits covering tool authorization, schema injection, and client-server trust boundaries; published starting guidance (~\$6,000/auditor-week; \$1,500 Founder Security Sprint).
  - *Cons:* Windows PowerShell capability is `UNKNOWN` and must be checked or supplemented.
- **Sri Lankan Cybersecurity Providers (`TechCERT`, `CryptoGen`, `CICRA`, `Cyber Labs`):**
  - *Pros:* Local legal jurisdiction and timezone, ISO 27001 / CERT / Offensive Security credentials, accessible regional scoping.
  - *Cons:* No publicly verified portfolio covering MCP protocol security, JSON-RPC allowlist proxies, or Node.js `child_process` isolation (`UNKNOWN`). Engaging a Sri Lankan vendor requires passing a pre-engagement technical screening interview on Node.js IPC/sandbox isolation and PowerShell strict-mode validation.
