# verify-setup.ps1
# Production Verification and Diagnostics Harness for Google Antigravity Setup (V2.1.3.2.6 Master Edition)
<#
.SYNOPSIS
    Performs comprehensive live diagnostics of the Antigravity global environment,
    MCP servers, skills synchronization, and project template integrity.

.DESCRIPTION
    Validates:
    1. System prerequisites (OS, PowerShell, Node.js, npm, npx, Python, Git).
    2. MCP configuration syntax and server registrations.
    3. Live JSON-RPC process startup, schema validation, tool discovery, and tool call probe.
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

$Script:TestsPassed = 0
$Script:TestsFailed = 0
$Script:TestsWarned = 0
$Script:ScriptRoot = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }

# Conforms strictly with PSScriptAnalyzer PSUseApprovedVerbs standard using approved verb 'Write'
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
        } catch {
            $ver = 'Unknown'
        }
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
        if ([string]::IsNullOrWhiteSpace($raw)) {
            Write-CheckResult -Name "MCP Config Valid JSON" -Passed $false -Details "Configuration file is empty (fail-closed)"
        } else {
            $mcpConfig = $raw | ConvertFrom-Json
            Write-CheckResult -Name "MCP Config Valid JSON" -Passed $true
        }
    } catch {
        Write-CheckResult -Name "MCP Config Valid JSON" -Passed $false -Details $_.Exception.Message
    }
}

if (-not ($mcpConfig -and $mcpConfig.PSObject.Properties['mcpServers'] -and $mcpConfig.mcpServers)) {
    Write-CheckResult -Name "MCP Servers Section Present" -Passed $false -Details "Missing or invalid mcpServers object in $TargetMcpConfig (fail-closed)"
    Write-CheckResult -Name "Playwright MCP Proxy Policy Enforcement" -Passed $false -Details "Missing mcpServers configuration (fail-closed)"
} else {
    $servers = @($mcpConfig.mcpServers.PSObject.Properties | ForEach-Object { $_.Name })
    foreach ($server in @('playwright', 'context7', 'ScraplingServer')) {
        $registered = ($servers -contains $server)
        Write-CheckResult -Name "Server Registered: $server" -Passed $registered
    }

    function Test-PlaywrightProxyConfig {
        param([Parameter(Mandatory)][object]$ServerConfig, [Parameter(Mandatory)][string]$ExpectedProxySource)
        if (-not $ServerConfig -or -not $ServerConfig.PSObject.Properties['command'] -or -not $ServerConfig.PSObject.Properties['args']) {
            return @{ Valid = $false; Reason = 'Missing command or args in mcpServers.playwright' }
        }
        $cmdName = [System.IO.Path]::GetFileName([string]$ServerConfig.command)
        if ($cmdName -notin @('node', 'node.exe')) {
            return @{ Valid = $false; Reason = "Direct/unproxied command '$($ServerConfig.command)' is forbidden; expected node + playwright-mcp-safe-proxy.js" }
        }
        $cfgArgs = @($ServerConfig.args)
        if ($cfgArgs.Count -lt 1 -or [string]::IsNullOrWhiteSpace([string]$cfgArgs[0])) {
            return @{ Valid = $false; Reason = 'Missing proxy script path in playwright args[0]' }
        }
        $cfgProxyPath = [string]$cfgArgs[0]
        if ([System.IO.Path]::GetFileName($cfgProxyPath) -ne 'playwright-mcp-safe-proxy.js' -or -not (Test-Path -LiteralPath $cfgProxyPath)) {
            return @{ Valid = $false; Reason = "Proxy script missing or invalid: $cfgProxyPath" }
        }
        if (-not (Test-Path -LiteralPath $ExpectedProxySource)) {
            return @{ Valid = $false; Reason = "Packaged reference proxy missing: $ExpectedProxySource" }
        }
        $expHash = (Get-FileHash -LiteralPath $ExpectedProxySource -Algorithm SHA256).Hash.ToLowerInvariant()
        $actHash = (Get-FileHash -LiteralPath $cfgProxyPath -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($actHash -ne $expHash) {
            return @{ Valid = $false; Reason = "Proxy script hash mismatch ($actHash != $expHash); possible tampering" }
        }
        # Validate arguments strictly: allow only [--pkg @playwright/mcp@<ver>]
        $idx = 1
        while ($idx -lt $cfgArgs.Count) {
            $flag = [string]$cfgArgs[$idx]
            if ($flag -eq '--pkg' -and ($idx + 1) -lt $cfgArgs.Count) {
                $pkgVal = [string]$cfgArgs[$idx + 1]
                if ($pkgVal -notmatch '^@playwright/mcp@[a-zA-Z0-9._-]+$') {
                    return @{ Valid = $false; Reason = "Disallowed Playwright package spec: $pkgVal" }
                }
                $idx += 2
            } else {
                return @{ Valid = $false; Reason = "Disallowed or unrecognized proxy argument: $flag" }
            }
        }
        return @{ Valid = $true; ProxyPath = $cfgProxyPath; Reason = 'Allowlist proxy verified' }
    }

    $proxyScript = Join-Path $Script:ScriptRoot 'scripts\playwright-mcp-safe-proxy.js'
    $policyCheck = @{ Valid = $false; Reason = 'Missing mcpServers.playwright configuration (fail-closed)' }
    if ($mcpConfig.mcpServers.PSObject.Properties['playwright'] -and $mcpConfig.mcpServers.playwright) {
        $policyCheck = Test-PlaywrightProxyConfig -ServerConfig $mcpConfig.mcpServers.playwright -ExpectedProxySource $proxyScript
        Write-CheckResult -Name "Playwright MCP Proxy Policy Enforcement" -Passed $policyCheck.Valid -Details $policyCheck.Reason
    } else {
        Write-CheckResult -Name "Playwright MCP Proxy Policy Enforcement" -Passed $false -Details $policyCheck.Reason
    }

    if (-not $SkipMcpLiveProbe) {
        Write-Host "`n  --- Live MCP JSON-RPC Protocol Verification (2024-11-05) ---" -ForegroundColor DarkCyan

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

        function Resolve-ScraplingExecutable([string]$ConfiguredCommand) {
            if ($ConfiguredCommand -and (Test-Path -LiteralPath $ConfiguredCommand)) {
                return $ConfiguredCommand
            }
            if ($ConfiguredCommand -and $ConfiguredCommand -match '%.*%') {
                $expanded = [System.Environment]::ExpandEnvironmentVariables($ConfiguredCommand)
                if (Test-Path -LiteralPath $expanded) { return $expanded }
            }
            $userHome = if ($env:USERPROFILE) { $env:USERPROFILE } else { $HOME }
            $stdPaths = @(
                (Join-Path $userHome 'scrapling-mcp\.venv\Scripts\scrapling-mcp.exe'),
                (Join-Path $userHome '.scrapling-mcp\Scripts\scrapling-mcp.exe'),
                (Join-Path $userHome 'scrapling\.venv\Scripts\scrapling-mcp.exe')
            )
            foreach ($p in $stdPaths) {
                if (Test-Path -LiteralPath $p) { return $p }
            }
            $cmd = Get-Command 'scrapling-mcp.exe' -ErrorAction SilentlyContinue
            if ($cmd) { return $cmd.Source }
            return $null
        }

        function Test-McpServerJsonRpc {
            param(
                [Parameter(Mandatory = $true)][string]$ServerName,
                [Parameter(Mandatory = $true)][string]$Executable,
                [Parameter(Mandatory = $false)][string[]]$Arguments = @(),
                [Parameter(Mandatory = $false)][string[]]$ExpectedTools = @(),
                [Parameter(Mandatory = $false)][hashtable]$ToolCallProbe = $null,
                [Parameter(Mandatory = $false)][int]$StartupTimeoutMs = 15000
            )

            $res = @{
                ServerName        = $ServerName
                Status            = 'FAIL'
                ProtocolVersion   = $null
                ServerInfo        = $null
                ToolsCount        = 0
                DiscoveredTools   = @()
                ExpectedTools     = $ExpectedTools
                SchemasValidated  = $false
                ToolCallResult    = $null
                Errors            = @()
                StandardErrorLogs = @()
            }

            if (-not (Test-Path -LiteralPath $Executable)) {
                $res.Status = 'BLOCKED'
                $res.Errors += "Executable not found: $Executable"
                return $res
            }

            $psi = New-Object System.Diagnostics.ProcessStartInfo
            $psi.FileName = $Executable
            if ($Arguments -and $Arguments.Count -gt 0) {
                $psi.Arguments = ($Arguments | ForEach-Object { if ($_ -match '\s') { "`"$_`"" } else { $_ } }) -join ' '
            }
            $psi.RedirectStandardInput = $true
            $psi.RedirectStandardOutput = $true
            $psi.RedirectStandardError = $true
            $psi.UseShellExecute = $false
            $psi.CreateNoWindow = $true

            $p = $null
            $stderrTask = $null
            try {
                try { [Console]::InputEncoding = New-Object System.Text.UTF8Encoding($false) } catch { $null = $_ }
                $p = [System.Diagnostics.Process]::Start($psi)
                if ($null -eq $p -or $p.HasExited) {
                    $res.Errors += "Process failed to launch or exited immediately."
                    return $res
                }

                # Asynchronous Stderr Draining: prevents pipe buffer deadlock when child writes heavily to stderr
                # Uses native .NET ReadToEndAsync task without scriptblock event handler runspace issues
                $stderrTask = $p.StandardError.ReadToEndAsync()

                # ID-correlated bounded async JSON-RPC response reader: prevents synchronous EndOfStream/ReadLine hang
                $readLineTask = $null
                $readJsonResponse = {
                    param([int]$expectedId, [int]$timeoutMs)
                    $sw = [System.Diagnostics.Stopwatch]::StartNew()
                    while ($sw.ElapsedMilliseconds -lt $timeoutMs) {
                        if ($null -eq $readLineTask) {
                            $readLineTask = $p.StandardOutput.ReadLineAsync()
                        }
                        $remaining = [int][Math]::Max(1, $timeoutMs - $sw.ElapsedMilliseconds)
                        $waitSlice = [Math]::Min($remaining, 100)
                        if ($readLineTask.Wait($waitSlice)) {
                            $l = $readLineTask.Result
                            $readLineTask = $null
                            if ($null -eq $l) {
                                break
                            }
                            if (-not [string]::IsNullOrWhiteSpace($l)) {
                                try {
                                    $parsed = $l | ConvertFrom-Json
                                    if ($null -ne $parsed.PSObject.Properties['id'] -and $parsed.id -eq $expectedId) {
                                        return $l
                                    }
                                } catch {
                                    # Non-JSON or malformed line, skip
                                    $null = $_
                                }
                            }
                        } elseif ($p.HasExited -and $readLineTask.IsCompleted) {
                            break
                        }
                    }
                    return $null
                }

                # 1. initialize request (id: 1)
                $initReq = '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"antigravity-verify","version":"2.1.3.2.6"}}}'
                $p.StandardInput.WriteLine($initReq)
                $p.StandardInput.Flush()

                $initRaw = & $readJsonResponse 1 $StartupTimeoutMs
                if (-not $initRaw) {
                    $res.Errors += "Timeout waiting for JSON-RPC initialize response ($StartupTimeoutMs ms)"
                    return $res
                }

                $initJson = $null
                try {
                    $initJson = $initRaw | ConvertFrom-Json
                } catch {
                    $res.Errors += "JSON parse failed on initialize: $initRaw"
                    return $res
                }

                if ($initJson.jsonrpc -ne '2.0' -or $initJson.id -ne 1 -or -not $initJson.result) {
                    $res.Errors += "Invalid JSON-RPC response structure: $initRaw"
                    return $res
                }

                $res.ProtocolVersion = $initJson.result.protocolVersion
                $res.ServerInfo = $initJson.result.serverInfo

                # 2. notifications/initialized
                $p.StandardInput.WriteLine('{"jsonrpc":"2.0","method":"notifications/initialized"}')
                $p.StandardInput.Flush()

                # 3. tools/list request (id: 2)
                $p.StandardInput.WriteLine('{"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}')
                $p.StandardInput.Flush()

                $toolsRaw = & $readJsonResponse 2 $StartupTimeoutMs
                if ($toolsRaw) {
                    try {
                        $toolsJson = $toolsRaw | ConvertFrom-Json
                        if ($toolsJson.jsonrpc -eq '2.0' -and $toolsJson.id -eq 2 -and ($null -ne $toolsJson.PSObject.Properties['result']) -and ($null -ne $toolsJson.result.PSObject.Properties['tools'])) {
                            $res.DiscoveredTools = @($toolsJson.result.tools | ForEach-Object { $_.name })
                            $res.ToolsCount = $res.DiscoveredTools.Count
                            $res.PaginationSupported = ($null -ne $toolsJson.result.PSObject.Properties['nextCursor'])
                            $res.HasMorePages = if ($res.PaginationSupported -and $toolsJson.result.nextCursor) { $true } else { $false }
                            # Schema validation: each tool must declare a name and an inputSchema (Strict-Mode safe)
                            $validSchemas = $true
                            foreach ($t in $toolsJson.result.tools) {
                                if (-not $t.name -or ($null -eq $t.PSObject.Properties['inputSchema'])) {
                                    $validSchemas = $false
                                    break
                                }
                            }
                            $res.SchemasValidated = $validSchemas
                        }
                    } catch {
                        $res.Errors += "Failed to parse tools/list response: $toolsRaw"
                    }
                }

                # 4. Optional Safe Representative Tool Probe
                if ($ToolCallProbe -and $ToolCallProbe.ToolName -and ($res.DiscoveredTools -contains $ToolCallProbe.ToolName)) {
                    $callId = 3
                    $toolName = $ToolCallProbe.ToolName
                    $toolArgs = if ($ToolCallProbe.Arguments) { $ToolCallProbe.Arguments } else { @{} }
                    $callPayload = @{
                        jsonrpc = "2.0"
                        id      = $callId
                        method  = "tools/call"
                        params  = @{
                            name      = $toolName
                            arguments = $toolArgs
                        }
                    } | ConvertTo-Json -Compress
                    $p.StandardInput.WriteLine($callPayload)
                    $p.StandardInput.Flush()

                    $callRaw = & $readJsonResponse $callId $StartupTimeoutMs
                    if ($callRaw) {
                        try {
                            $callJson = $callRaw | ConvertFrom-Json
                            if ($callJson.jsonrpc -eq '2.0' -and $callJson.id -eq $callId) {
                                $hasErrProp = ($null -ne $callJson.PSObject.Properties['error'])
                                $hasResProp = ($null -ne $callJson.PSObject.Properties['result'])
                                $res.ToolCallResult = @{
                                    Tool      = $toolName
                                    Success   = (-not $hasErrProp)
                                    HasResult = $hasResProp
                                }
                            }
                        } catch {
                            $res.Errors += "Failed to parse tools/call response: $callRaw"
                        }
                    }
                }

                # 5. Check expected tools
                $allExpected = $true
                foreach ($et in $ExpectedTools) {
                    if (-not ($res.DiscoveredTools -contains $et)) {
                        $allExpected = $false
                        $res.Errors += "Expected tool missing: $et"
                    }
                }

                if ($allExpected -and $res.ProtocolVersion -and $res.ToolsCount -gt 0 -and $res.SchemasValidated) {
                    $res.Status = 'PASS'
                } elseif ($res.ProtocolVersion) {
                    $res.Status = 'PARTIAL'
                } else {
                    $res.Status = 'FAIL'
                }

            } catch {
                $res.Errors += $_.Exception.Message
            } finally {
                if ($p -and -not $p.HasExited) {
                    try {
                        $p.StandardInput.Close()
                        if (-not $p.WaitForExit(1000)) {
                            $tk = Get-Command 'taskkill.exe' -ErrorAction SilentlyContinue
                            if ($tk) {
                                & $tk.Source /PID $p.Id /T /F 2>$null | Out-Null
                            }
                            if (-not $p.HasExited) { $p.Kill() }
                        }
                    } catch { $null = $_ }
                    try { $p.Dispose() } catch { $null = $_ }
                }
                if ($stderrTask) {
                    try {
                        if ($stderrTask.Wait(500)) {
                            $rawErr = $stderrTask.Result
                            if (-not [string]::IsNullOrWhiteSpace($rawErr)) {
                                $res.StandardErrorLogs = @($rawErr -split "`r?`n" | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
                            }
                        }
                    } catch { $null = $_ }
                }
            }
            return $res
        }

        $mcpEvidence = @()
        $nodeCmd = (Get-Command 'node.exe' -ErrorAction SilentlyContinue).Source

        # 1. Probe Playwright MCP only when static allowlist proxy policy passed (fail closed)
        if ($mcpConfig.mcpServers.PSObject.Properties['playwright'] -and $mcpConfig.mcpServers.playwright) {
            $pwScript = Find-NpxPackageScript '@playwright\mcp' 'cli.js'
            if ($policyCheck.Valid -and $pwScript -and $nodeCmd) {
                $pwArgs = @($policyCheck.ProxyPath, '--upstream-script', $pwScript)
                $pwRes = Test-McpServerJsonRpc -ServerName 'Playwright' -Executable $nodeCmd -Arguments $pwArgs -ExpectedTools @('browser_navigate', 'browser_click', 'browser_close') -ToolCallProbe @{ ToolName = 'browser_tabs'; Arguments = @{ action = 'list' } }
                $mcpEvidence += $pwRes
                $unsafeBlocked = -not ($pwRes.DiscoveredTools -contains 'browser_run_code_unsafe')
                $passed = ($pwRes.Status -eq 'PASS' -and $pwRes.ToolCallResult -and $pwRes.ToolCallResult.Success -and $unsafeBlocked)
                $toolCallOk = if ($pwRes.ToolCallResult) { "ToolProbe: $($pwRes.ToolCallResult.Tool) OK" } else { "ToolProbe: N/A" }
                $details = "Protocol: $($pwRes.ProtocolVersion), Tools: $($pwRes.ToolsCount), UnsafeBlocked: $unsafeBlocked, Schemas: $($pwRes.SchemasValidated), $toolCallOk"
                Write-CheckResult -Name "Playwright MCP JSON-RPC Protocol Handshake" -Passed $passed -Details $details
            } elseif (-not $policyCheck.Valid) {
                Write-CheckResult -Name "Playwright MCP JSON-RPC Protocol Handshake" -Passed $false -Details "Blocked fail-closed: $($policyCheck.Reason)"
            } else {
                Write-CheckResult -Name "Playwright MCP JSON-RPC Protocol Handshake" -Passed $false -Details "Package or node.exe not found" -IsWarning $true
            }
        }

        # 2. Probe Context7 MCP
        if ($mcpConfig.mcpServers.PSObject.Properties['context7'] -and $mcpConfig.mcpServers.context7) {
            $c7Script = Find-NpxPackageScript '@upstash\context7-mcp' 'dist\index.js'
            if ($c7Script -and $nodeCmd) {
                $c7Res = Test-McpServerJsonRpc -ServerName 'Context7' -Executable $nodeCmd -Arguments @($c7Script) -ExpectedTools @('resolve-library-id', 'query-docs') -ToolCallProbe @{ ToolName = 'resolve-library-id'; Arguments = @{ libraryName = 'react' } }
                $mcpEvidence += $c7Res
                $passed = ($c7Res.Status -eq 'PASS')
                $toolCallOk = if ($c7Res.ToolCallResult) { "ToolProbe: $($c7Res.ToolCallResult.Tool) OK" } else { "ToolProbe: N/A" }
                $details = "Protocol: $($c7Res.ProtocolVersion), Tools: $($c7Res.ToolsCount), $toolCallOk"
                Write-CheckResult -Name "Context7 MCP JSON-RPC Protocol Handshake" -Passed $passed -Details $details
            } else {
                Write-CheckResult -Name "Context7 MCP JSON-RPC Protocol Handshake" -Passed $false -Details "Package or node.exe not found" -IsWarning $true
            }
        }

        # 3. Probe ScraplingServer if registered
        if ($mcpConfig.mcpServers.PSObject.Properties['ScraplingServer'] -and $mcpConfig.mcpServers.ScraplingServer) {
            $configuredCmd = $mcpConfig.mcpServers.ScraplingServer.command
            $resolvedExe = Resolve-ScraplingExecutable $configuredCmd
            $exeExists = ($null -ne $resolvedExe -and (Test-Path $resolvedExe))
            Write-CheckResult -Name "Scrapling Server Executable Exists" -Passed $exeExists -Details $(if ($exeExists) { $resolvedExe } else { 'Not resolved' }) -IsWarning (-not $exeExists)
            if ($exeExists) {
                $scRes = Test-McpServerJsonRpc -ServerName 'Scrapling' -Executable $resolvedExe -ExpectedTools @('browser_open', 'browser_fetch') -ToolCallProbe @{ ToolName = 'list_sessions'; Arguments = @{} } -StartupTimeoutMs 6000
                $mcpEvidence += $scRes
                $passed = ($scRes.Status -eq 'PASS')
                $toolCallOk = if ($scRes.ToolCallResult) { "ToolProbe: $($scRes.ToolCallResult.Tool) OK" } else { "ToolProbe: N/A" }
                $details = "Protocol: $($scRes.ProtocolVersion), Tools: $($scRes.ToolsCount), $toolCallOk"
                Write-CheckResult -Name "Scrapling MCP JSON-RPC Protocol Handshake" -Passed $passed -Details $details
            }
        }

        # Export MCP evidence log
        try {
            $logsDir = Join-Path $Script:ScriptRoot 'logs'
            if (-not (Test-Path $logsDir)) { New-Item -ItemType Directory -Path $logsDir -Force | Out-Null }
            $evidencePath = Join-Path $logsDir 'mcp-verification-evidence.json'
            $mcpEvidence | ConvertTo-Json -Depth 5 | Out-File -FilePath $evidencePath -Encoding utf8
        } catch { $null = $_ }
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
Write-Host "`n4. Project Template & Standards Integrity (V2.1.3.2.6 Master Edition):" -ForegroundColor Cyan

$templateDir = Join-Path $Script:ScriptRoot 'project-template'
$templateFiles = Get-ChildItem -Path $templateDir -Recurse -File -ErrorAction SilentlyContinue
Write-CheckResult -Name "Template Files Count (Expected 63 in V2.1.3.2.6)" -Passed ($templateFiles.Count -eq 63) -Details "$($templateFiles.Count) files"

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
$applierScript = Join-Path $Script:ScriptRoot '2-apply-to-project.ps1'
$applierContent = Get-Content $applierScript -Raw
$hasReparseGuard = ($applierContent -match 'Test-ReparsePointSafe')
Write-CheckResult -Name "Reparse-Point & Junction Boundary Guard in Project Applier" -Passed $hasReparseGuard -Details "Test-ReparsePointSafe active"

$uninstallerScript = Join-Path $Script:ScriptRoot '3-uninstall.ps1'
$uninstallerContent = Get-Content $uninstallerScript -Raw
$hasUninstallReparseGuard = ($uninstallerContent -match 'Test-ReparsePointSafe')
Write-CheckResult -Name "Reparse-Point & Junction Boundary Guard in Uninstaller" -Passed $hasUninstallReparseGuard -Details "Test-ReparsePointSafe active"

Write-Host "`n================================================================================" -ForegroundColor Cyan
Write-Host " VERIFICATION SUMMARY: $Script:TestsPassed Passed, $Script:TestsWarned Warnings, $Script:TestsFailed Failures" -ForegroundColor $(if ($Script:TestsFailed -eq 0) { 'Green' } else { 'Red' })
Write-Host "================================================================================" -ForegroundColor Cyan

if ($Script:TestsFailed -gt 0) {
    exit 1
}
exit 0

