# Candidate verification and release decision

1. Run CHECK-WINDOWS.cmd on a clean extraction. Confirm checksums using the detached digest supplied separately.
2. Run the five-job GitHub Actions workflow in a clean candidate branch or use workflow_dispatch. The full suite needs both Windows PowerShell 5.1 and PowerShell 7, Pester, PSScriptAnalyzer, Node with npm, Python, Git and network access. The workflow prepares modules, the Scrapling executable and the npm cache. For a prepared Windows host use powershell.exe -NoProfile -File .\package-release.ps1.
3. Review logs, including test identities, warnings and live Playwright, Context7 and Scrapling results. Confirm a clean installation, project verification, backup, restore and removal. Keep the exact commit, workflow run, ZIP and checksum together. A failed run does not invalidate or remove files left in dist by an older run.
4. Arrange independent review against that exact candidate. Record findings, resolve them and obtain independent retesting and formal closure of SEC-EXC-01.
5. Obtain the release owner's decision before a production release, new stable version or merge. Keep reviewer correspondence private.
