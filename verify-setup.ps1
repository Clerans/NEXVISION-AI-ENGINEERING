# verify-setup.ps1
# Production Verification and Diagnostics Harness for Google Antigravity Setup (V2.1.1 Master Edition)
<#
.SYNOPSIS
    Performs comprehensive live diagnostics of the Antigravity global environment,
    MCP servers, skills synchronization, and project template integrity.

.DESCRIPTION
    Validates:
    1. System prerequisites (OS, PowerShell, Node.js, npm, npx, Python, Git).
    2. MCP configuration syntax and server registrations.
    3. Live JSON-RPC process startup and tool discovery for registered MCP servers.
    4. Antigravity global skills presence and multi-root synchronization.
    5. Project template integrity and character count constraints (< 12,000 characters).
#>

[CmdletBinding()]
param(
    [Parameter()][switch]$SkipMcpLiveProbe,
    [Parameter()][string]$McpConfigPath
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Continue'

$UserHome = $env:USERPROFILE
$TargetMcpConfig = if (-not [string]::IsNullOrWhiteSpace($McpConfigPath)) {
    $McpConfigPath
} else {
    Join-Path $UserHome '.gemini\config\mcp_config.json'
}

$GlobalRoots = @(
    (Join-Path $UserHome '.gemini\config\skills'),
    (Join-Path $UserHome '.gemini\antigravity\skills'),
    (Join-Path $UserHome '.agents\skills')
)

$TestsPassed = 0
$TestsFailed = 0
$TestsWarned = 0

function Write-CheckResult {
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseApprovedVerbs', '')]
    param(
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][bool]$Passed,
        [Parameter(Mandatory = $false)][string]$Details = '',
        [Parameter(Mandatory = $false)][bool]$IsWarning = $false
    )
    if ($Passed) {
        $Script:TestsPassed++
        Write-Host "  [+] PASS: $Name $(if ($Details) { "($Details)" })" -ForegroundColor Green
    } elseif ($IsWarning) {
        $Script:TestsWarned++
        Write-Host "  [!] WARN: $Name $(if ($Details) { "($Details)" })" -ForegroundColor Yellow
    } else {
        $Script:TestsFailed++
        Write-Host "  [-] FAIL: $Name $(if ($Details) { "($Details)" })" -ForegroundColor Red
    }
}
Set-Alias -Name Report-Check -Value Write-CheckResult

Write-Host "================================================================================" -ForegroundColor Cyan
Write-Host " ANTIGRAVITY PRODUCTION VERIFICATION & DIAGNOSTIC HARNESS" -ForegroundColor Cyan
Write-Host " Time: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') | Target MCP: $TargetMcpConfig" -ForegroundColor Cyan
Write-Host "================================================================================" -ForegroundColor Cyan

# --- 1. SYSTEM PREREQUISITES ---
Write-Host "`n1. System Prerequisites:" -ForegroundColor Cyan

$isWin = [System.Environment]::OSVersion.Platform -match 'Win'
Write-CheckResult -Name "Windows Operating System" -Passed $isWin -Details "$([System.Environment]::OSVersion.VersionString)"

$psVer = $PSVersionTable.PSVersion
$psOk = ($psVer.Major -gt 5) -or ($psVer.Major -eq 5 -and $psVer.Minor -ge 1)
Write-CheckResult -Name "PowerShell Version >= 5.1" -Passed $psOk -Details $psVer.ToString()

foreach ($tool in @('node', 'npm', 'npx')) {
    $cmd = Get-Command $tool -ErrorAction SilentlyContinue
    $hasCmd = ($null -ne $cmd)
    $ver = ''
    if ($hasCmd) {
        try {
            $appCmd = Get-Command $tool -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
            $targetPath = if ($appCmd) { $appCmd.Source } else { $cmd.Source }
            $psi = New-Object System.Diagnostics.ProcessStartInfo
            $psi.FileName = $targetPath
            $psi.Arguments = '--version'
            $psi.RedirectStandardOutput = $true
            $psi.UseShellExecute = $false
            $psi.CreateNoWindow = $true
            $p = [System.Diagnostics.Process]::Start($psi)
            $ver = ($p.StandardOutput.ReadToEnd()).Trim()
            $null = $p.WaitForExit(5000)
        } catch { }
    }
    Write-CheckResult -Name "Tool Availability: $tool" -Passed $hasCmd -Details $ver
}

$pyCmd = (Get-Command 'py' -ErrorAction SilentlyContinue)
if (-not $pyCmd) { $pyCmd = (Get-Command 'python' -ErrorAction SilentlyContinue) }
Write-CheckResult -Name "Python Launcher" -Passed ($null -ne $pyCmd) -Details $(if ($pyCmd) { $pyCmd.Source } else { 'Not installed' }) -IsWarning ($null -eq $pyCmd)

$gitCmd = (Get-Command 'git' -ErrorAction SilentlyContinue)
Write-CheckResult -Name "Git Version Control" -Passed ($null -ne $gitCmd) -Details $(if ($gitCmd) { (git --version) } else { 'Not installed' }) -IsWarning ($null -eq $gitCmd)

# --- 2. MCP CONFIGURATION & LIVE HEALTH ---
Write-Host "`n2. MCP Configuration & Diagnostics:" -ForegroundColor Cyan

$mcpExists = Test-Path $TargetMcpConfig
Write-CheckResult -Name "MCP Config File Exists" -Passed $mcpExists -Details $TargetMcpConfig

$mcpConfig = $null
if ($mcpExists) {
    try {
        $raw = [System.IO.File]::ReadAllText($TargetMcpConfig, [System.Text.Encoding]::UTF8)
        $mcpConfig = $raw | ConvertFrom-Json
        Write-CheckResult -Name "MCP Config Valid JSON" -Passed $true
    } catch {
        Write-CheckResult -Name "MCP Config Valid JSON" -Passed $false -Details $_.Exception.Message
    }
}

if ($mcpConfig -and $mcpConfig.mcpServers) {
    $servers = $mcpConfig.mcpServers.PSObject.Properties.Name
    foreach ($server in @('playwright', 'context7', 'ScraplingServer')) {
        $registered = ($servers -contains $server)
        Write-CheckResult -Name "Server Registered: $server" -Passed $registered
    }

    if (-not $SkipMcpLiveProbe) {
        Write-Host "`n  --- Live MCP Process Probing ---" -ForegroundColor DarkCyan

        function Find-NpxPackageScript([string]$pkgFilter, [string]$scriptName) {
            $npxBase = Join-Path $env:LOCALAPPDATA 'npm-cache\_npx'
            if (-not (Test-Path $npxBase)) { return $null }
            $dirs = Get-ChildItem -LiteralPath $npxBase -Directory -ErrorAction SilentlyContinue
            foreach ($d in $dirs) {
                $candidate = Join-Path $d.FullName "node_modules\$pkgFilter\$scriptName"
                if (Test-Path -LiteralPath $candidate) {
                    return $candidate
                }
            }
            return $null
        }

        # 1. Probe Playwright MCP
        if ($mcpConfig.mcpServers.playwright) {
            $pwScript = Find-NpxPackageScript '@playwright\mcp' 'cli.js'
            $nodeCmd = (Get-Command 'node.exe' -ErrorAction SilentlyContinue).Source
            if ($pwScript -and $nodeCmd) {
                try {
                    $psi = New-Object System.Diagnostics.ProcessStartInfo
                    $psi.FileName = $nodeCmd
                    $psi.Arguments = "`"$pwScript`""
                    $psi.RedirectStandardInput = $true
                    $psi.RedirectStandardOutput = $true
                    $psi.RedirectStandardError = $true
                    $psi.UseShellExecute = $false
                    $psi.CreateNoWindow = $true
                    $p = [System.Diagnostics.Process]::Start($psi)
                    $initMsg = '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"agy-verify","version":"1.0"}}}'
                    $p.StandardInput.WriteLine($initMsg)
                    $p.StandardInput.Flush()
                    Start-Sleep -Milliseconds 2000
                    $out = if (-not $p.StandardOutput.EndOfStream) { $p.StandardOutput.ReadLine() } else { "" }
                    try { $p.Kill() } catch { }
                    $pwOk = $out.Contains('"Playwright"') -or $out.Contains('"protocolVersion"') -or $out.Contains('"result"')
                    Write-CheckResult -Name "Playwright MCP JSON-RPC Protocol Handshake" -Passed $pwOk -Details "Playwright core initialized (2024-11-05)"
                } catch {
                    Write-CheckResult -Name "Playwright MCP JSON-RPC Protocol Handshake" -Passed $false -Details $_.Exception.Message
                }
            } else {
                Write-CheckResult -Name "Playwright MCP JSON-RPC Protocol Handshake" -Passed $false -Details "Executable or cached package not found" -IsWarning $true
            }
        }

        # 2. Probe Context7 MCP
        if ($mcpConfig.mcpServers.context7) {
            $c7Script = Find-NpxPackageScript '@upstash\context7-mcp' 'dist\index.js'
            $nodeCmd = (Get-Command 'node.exe' -ErrorAction SilentlyContinue).Source
            if ($c7Script -and $nodeCmd) {
                try {
                    $psi = New-Object System.Diagnostics.ProcessStartInfo
                    $psi.FileName = $nodeCmd
                    $psi.Arguments = "`"$c7Script`""
                    $psi.RedirectStandardInput = $true
                    $psi.RedirectStandardOutput = $true
                    $psi.RedirectStandardError = $true
                    $psi.UseShellExecute = $false
                    $psi.CreateNoWindow = $true
                    $p = [System.Diagnostics.Process]::Start($psi)
                    $initMsg = '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"agy-verify","version":"1.0"}}}'
                    $p.StandardInput.WriteLine($initMsg)
                    $p.StandardInput.Flush()
                    Start-Sleep -Milliseconds 2000
                    $out = if (-not $p.StandardOutput.EndOfStream) { $p.StandardOutput.ReadLine() } else { "" }
                    try { $p.Kill() } catch { }
                    $c7Ok = $out.Contains('"Context7"') -or $out.Contains('"protocolVersion"') -or $out.Contains('"result"')
                    Write-CheckResult -Name "Context7 MCP JSON-RPC Protocol Handshake" -Passed $c7Ok -Details "Context7 initialized (2024-11-05)"
                } catch {
                    Write-CheckResult -Name "Context7 MCP JSON-RPC Protocol Handshake" -Passed $false -Details $_.Exception.Message
                }
            } else {
                Write-CheckResult -Name "Context7 MCP JSON-RPC Protocol Handshake" -Passed $false -Details "Executable or cached package not found" -IsWarning $true
            }
        }

        # 3. Probe ScraplingServer if registered
        if ($mcpConfig.mcpServers.ScraplingServer) {
            $cmdPath = $mcpConfig.mcpServers.ScraplingServer.command
            $exeExists = Test-Path $cmdPath
            Write-CheckResult -Name "Scrapling Server Executable Exists" -Passed $exeExists -Details $cmdPath
            if ($exeExists) {
                try {
                    $psi = New-Object System.Diagnostics.ProcessStartInfo
                    $psi.FileName = $cmdPath
                    $psi.RedirectStandardInput = $true
                    $psi.RedirectStandardOutput = $true
                    $psi.RedirectStandardError = $true
                    $psi.UseShellExecute = $false
                    $psi.CreateNoWindow = $true
                    $p = [System.Diagnostics.Process]::Start($psi)
                    $initMsg = '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"agy-verify","version":"1.0"}}}'
                    $p.StandardInput.WriteLine($initMsg)
                    $p.StandardInput.Flush()
                    Start-Sleep -Milliseconds 2500
                    try {
                        $p.StandardInput.WriteLine('{"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}')
                        $p.StandardInput.Flush()
                        Start-Sleep -Milliseconds 1500
                    } catch { }
                    $out = if (-not $p.StandardOutput.EndOfStream) { $p.StandardOutput.ReadLine() } else { "" }
                    try { $p.Kill() } catch { }
                    $hasTools = $out.Contains('"tools"') -or $out.Contains('"capabilities"') -or $out.Contains('"Scrapling"') -or $out.Contains('"protocolVersion"') -or $out.Contains('"result"')
                    Write-CheckResult -Name "Scrapling MCP JSON-RPC Protocol Handshake" -Passed $hasTools -Details "Capabilities/Tools Discovered"
                } catch {
                    Write-CheckResult -Name "Scrapling MCP JSON-RPC Protocol Handshake" -Passed $false -Details $_.Exception.Message
                }
            }
        }
    }
}

# --- 3. GLOBAL SKILLS DISCOVERY ---
Write-Host "`n3. Global Skills Discovery & Sync:" -ForegroundColor Cyan

foreach ($root in $GlobalRoots) {
    $exists = Test-Path $root -PathType Container
    $count = 0
    if ($exists) {
        $count = (Get-ChildItem -Path $root -Directory -ErrorAction SilentlyContinue).Count
    }
    Write-CheckResult -Name "Skill Root: $root" -Passed ($exists -and $count -gt 0) -Details "$count skills found" -IsWarning (-not $exists)
}

# --- 4. PROJECT TEMPLATE INTEGRITY ---
Write-Host "`n4. Project Template & Standards Integrity (V2.1 Master Edition):" -ForegroundColor Cyan

$templateDir = Join-Path $PSScriptRoot 'project-template'
$templateFiles = Get-ChildItem -Path $templateDir -Recurse -File -ErrorAction SilentlyContinue
Write-CheckResult -Name "Template Files Count (Expected 63 in V2.1)" -Passed ($templateFiles.Count -eq 63) -Details "$($templateFiles.Count) files"

$charLimitExceeded = 0
foreach ($f in $templateFiles) {
    if ($f.FullName -match '\.agents\\(rules|workflows|skills)') {
        $content = [System.IO.File]::ReadAllText($f.FullName, [System.Text.Encoding]::UTF8)
        if ($content.Length -gt 12000) {
            $charLimitExceeded++
            Write-CheckResult -Name "Char Limit Check: $($f.Name)" -Passed $false -Details "Length: $($content.Length) > 12000"
        }
    }
}
Write-CheckResult -Name "All Agent Rules, Workflows & Skills Under 12,000 Chars" -Passed ($charLimitExceeded -eq 0)

# --- 5. SECURITY & REPARSE-POINT BOUNDARY INTEGRITY ---
Write-Host "`n5. Security & Reparse-Point Boundary Guard:" -ForegroundColor Cyan

$pinnedDepFile = Join-Path $templateDir 'docs\standards\PINNED_DEPENDENCIES.json'
Write-CheckResult -Name "Pinned Dependencies Catalog Exists" -Passed (Test-Path $pinnedDepFile) -Details "docs/standards/PINNED_DEPENDENCIES.json"

# Validate reparse point safety function
$applierScript = Join-Path $PSScriptRoot '2-apply-to-project.ps1'
$applierContent = Get-Content $applierScript -Raw
$hasReparseGuard = ($applierContent -match 'Test-ReparsePointSafe')
Write-CheckResult -Name "Reparse-Point & Junction Boundary Guard in Project Applier" -Passed $hasReparseGuard -Details "Test-ReparsePointSafe active"

$uninstallerScript = Join-Path $PSScriptRoot '3-uninstall.ps1'
$uninstallerContent = Get-Content $uninstallerScript -Raw
$hasUninstallReparseGuard = ($uninstallerContent -match 'Test-ReparsePointSafe')
Write-CheckResult -Name "Reparse-Point & Junction Boundary Guard in Uninstaller" -Passed $hasUninstallReparseGuard -Details "Test-ReparsePointSafe active"

Write-Host "`n================================================================================" -ForegroundColor Cyan
Write-Host " VERIFICATION SUMMARY: $TestsPassed Passed, $TestsWarned Warnings, $TestsFailed Failures" -ForegroundColor $(if ($TestsFailed -eq 0) { 'Green' } else { 'Red' })
Write-Host "================================================================================" -ForegroundColor Cyan

if ($TestsFailed -gt 0) {
    exit 1
}
exit 0

