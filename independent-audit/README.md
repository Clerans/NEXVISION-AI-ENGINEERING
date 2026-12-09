# Independent Audit Overlay

This folder contains a read-only audit overlay for the uploaded Antigravity Setup V2.1.3.2.6 workspace.

- `FINAL-INDEPENDENT-AUDIT-REPORT.md` — findings, verified facts and limitations.
- `FINAL-INDEPENDENT-AUDIT-REPORT.json` — machine-readable audit result.
- `PROVENANCE-RECONCILIATION.md` / `.json` — commit claims and verification limits.
- `evidence/verify-setup.workspace-variant.ps1` — exact uploaded workspace version preserved before restoring the frozen release version in the audit copy.
- `evidence/ORIGINAL-FINAL-PACKAGING-VERIFICATION.json` — original stale packaging document preserved.
- `evidence/ORIGINAL-FINAL-RELEASE-INVENTORY.json` — original inventory document preserved.
- `evidence/ORIGINAL-FINAL-RELEASE-PROVENANCE.json` — original provenance document preserved.

The audit overlay is not a new official release. The frozen V2.1.3.2.6 archive remains byte-for-byte unchanged. PowerShell tests and authenticated GitHub Actions checks were not executable in this environment.
