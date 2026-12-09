# Quality Assurance Report — V2.1.3.2.6

## Executed in this audit

| Test | Result |
|---|---|
| ZIP CRC and structure | PASS |
| Frozen archive SHA-256 | PASS |
| Embedded manifest | 241/241 PASS |
| Reconciled workspace manifest | 241/241 PASS |
| JSON parsing | 689 files parsed, 0 errors |
| Node.js proxy syntax | PASS |
| Proxy allowlist | 24 unique tools; unsafe tool excluded |

## Not executed here

- Windows PowerShell 5.1 test suites
- PowerShell 7.4.6 test suites
- PSScriptAnalyzer
- Authenticated GitHub Actions
- Git history and clean-working-tree verification

The historical 92/92 regression, 36/36 adversarial, 21/21 security, and 74/74 consistency results are retained as reported evidence only. They were not rerun in this audit environment.
