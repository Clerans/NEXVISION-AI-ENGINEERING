# NEXVISION Antigravity Setup · 2.1.3.2.6-rc1

Windows toolkit for deploying a shared set of rules, workflows, 12 agent skills and documentation templates. The source includes a global installer, a per-project installer, a verifier and an uninstaller.

**For evaluation in a disposable Windows environment.** Read [Start here](START-HERE.md) before running scripts. The [project status](PROJECT-STATUS.md) records which checks remain open.

| Task | Entry point |
|---|---|
| Check the unpacked files and preview global setup | CHECK-WINDOWS.cmd |
| Check the source offline with Node.js | node scripts/check-candidate.js |
| Preview or install global components | 1-install-global.ps1 |
| Apply, verify or restore a project | 2-apply-to-project.ps1 |
| Preview removal | 3-uninstall.ps1 |
| Check installed MCP servers | verify-setup.ps1 |
| Run Windows tests and build a candidate | package-release.ps1 |

[Verification record](TEST-REPORT.md) · [Changes](CHANGELOG.md) · [Release checks](RELEASE-CHECKLIST.md) · [Packaging rules](RELEASE-INVENTORY-POLICY.md)
