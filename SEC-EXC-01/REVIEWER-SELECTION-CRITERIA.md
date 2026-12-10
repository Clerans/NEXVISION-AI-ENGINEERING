# SEC-EXC-01 REVIEWER SELECTION CRITERIA

## 1. Mandatory Disqualification Filters (Pass / Fail)

A candidate **cannot** be appointed if any of the following fail:
1. **Independence & Conflict of Interest:** Assessor was involved in writing, reviewing, or operating ANTIGRAVITY SETUP, or has an undisclosed financial/personal conflict.
2. **Technical Fit Beyond Web Scanning:** Provider only performs automated DAST/Nessus/OWASP ZAP web scans rather than manual source-code inspection and Node.js / PowerShell / JSON-RPC testing.
3. **Written Scope & Reproduction Commitment:** Assessor refuses to independently reproduce `SEC-FIND-01`, `SEC-FIND-02`, `SEC-FIND-03`, and 24-tool MCP allowlist tests in an isolated environment, offering only a paper attestation based on our internal logs.
4. **Credential / Data Hygiene:** Provider refuses standard confidentiality/non-disclosure terms or requests live production keys.

## 2. Weighted Technical Scoring Model (100 Points)

| Criterion | Weight | Scoring Guidance |
|---|---:|---|
| Application security & secure code review | 20 | 16–20: Proven manual code audit reports & OSS tools; 10–15: Verified code review service; 0–9: General/unverified |
| Node.js & process execution security | 15 | 12–15: Published Node/Electron/IPC isolation audits or tools; 6–11: General JS/Node backend audits; 0–5: `UNKNOWN` |
| Windows PowerShell security | 15 | 12–15: Published PowerShell/Windows internals security research; 6–11: Windows endpoint/host reviews; 0–5: `UNKNOWN` |
| API, MCP & JSON-RPC security | 15 | 12–15: Published MCP/AI-agent security research or explicit MCP audits; 6–11: General API/RPC audits; 0–5: `UNKNOWN` |
| Penetration-testing experience | 10 | 8–10: Proven manual exploitation / PoC development; 0–7: Automated/limited or `UNKNOWN` |
| Independent assessment capability | 10 | 8–10: Established third-party audit methodology & signed attestations |
| Verifiable credentials & experience | 10 | Public audit repos, OSCP/CREST/CISSP/ISO 27001/SOC 2, or peer-reviewed research |
| Remote engagement & communication | 5 | Clear remote intake, timezone/communication workflow, secure transfer options |

## 3. Recommended Minimum Technical Threshold

- Minimum overall score **>= 65 / 100** for a sole assessor, OR a **paired engagement** combining:
  - A high-tier MCP / Node.js specialist (e.g., Trail of Bits, Doyensec, 7ASecurity, Radically Open Security, or Zealynx), **plus** explicit verification of Windows PowerShell test coverage before kickoff.
- Any `UNKNOWN` technical criteria must be explicitly tested during the vendor scoping call prior to contract signature.
