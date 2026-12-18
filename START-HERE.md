# Windows quick start · 2.1.3.2.6-rc1

1. Extract the entire ZIP into a new short folder such as C:\NexvisionRC. Do not merge it into the original repository or run it inside Explorer's ZIP view.
2. Use a disposable Windows 10 or 11 account with Windows PowerShell 5.1, Node.js with npm and npx, Python 3 and Git. Node 24 was used for the offline checks. Keep the ZIP and the checksum outside the extracted folder.
3. Double-click **CHECK-WINDOWS.cmd**. It checks the source inventory, runs the PowerShell checksum verifier and previews global setup. It does not run the actual installer. Stop on any error. If Windows policy blocks unsigned scripts, follow your organization's review process.
4. To evaluate only the project template, open PowerShell in the extracted folder and run the following commands one at a time. Use a fresh temporary project. Stop if any command fails.

~~~powershell
$trial = Join-Path $env:TEMP ("Nexvision-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $trial
powershell.exe -NoProfile -File .\2-apply-to-project.ps1 -ProjectPath $trial -DryRun
powershell.exe -NoProfile -File .\2-apply-to-project.ps1 -ProjectPath $trial
powershell.exe -NoProfile -File .\2-apply-to-project.ps1 -ProjectPath $trial -Verify
powershell.exe -NoProfile -File .\3-uninstall.ps1 -ProjectPath $trial -DryRun
~~~

### Optional global evaluation

Back up existing agent settings and MCP configurations first. The interactive installer can download third-party tools and change user-wide settings. Review the prompts. Some optional installers resolve packages online. The Context7 CLI setup and MCP server registration are separate operations.

~~~powershell
powershell.exe -NoProfile -File .\1-install-global.ps1 -Interactive
powershell.exe -NoProfile -File .\1-install-global.ps1 -Status
powershell.exe -NoProfile -File .\verify-setup.ps1
powershell.exe -NoProfile -File .\3-uninstall.ps1 -Global -DryRun
~~~

Review warnings and the files proposed for removal. To perform a reviewed removal, repeat the corresponding uninstall command without -DryRun. Keep your original backups. For project backups, use Get-Help .\2-apply-to-project.ps1 -Full before using -Restore.
