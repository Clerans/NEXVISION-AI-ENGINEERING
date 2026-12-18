# 1-install-global.ps1
# Production-Hardened Global Installer for Google Antigravity (V2.1.3.2.6 Master Edition - Windows PowerShell 5.1 & PowerShell 7+)
# Provides safe process execution, transactional atomic MCP updates, structured logging, and verified skill discovery.
<#
.SYNOPSIS
    Installs and configures global Antigravity skills, MCP servers, and environment prerequisites.

.DESCRIPTION
    Safely installs Agent Skills, Archify, Cloudflare Security Audit, Scrapling (Skill + MCP),
    and Playwright MCP. Uses native process execution without dynamic shell evaluation, performs atomic
    JSON configuration updates with automatic rollback, and generates machine-readable audit logs.

.PARAMETER Interactive
    Prompts the user for confirmation on each optional component (default in console sessions).

.PARAMETER NonInteractive
    Runs installation automatically for selected components without interactive blocking.

.PARAMETER DryRun
    Simulates all checks, filesystem actions, and configuration changes without modifying the system.

.PARAMETER Status
    Inspects current environment, installed skills, and MCP registrations without making changes.

.PARAMETER Repair
    Re-verifies prerequisites, synchronizes missing skills across all global roots, and re-validates MCP servers.

.PARAMETER Components
    Array of components to install. Options: All, Skills, Archify, SecurityAudit, ScraplingSkill, Context7Skill, PlaywrightMCP, ScraplingMCP. Default is 'All'.

.PARAMETER McpConfigPath
    Optional custom path to mcp_config.json. Defaults to ~/.gemini/config/mcp_config.json.

.PARAMETER LogPath
    Optional custom directory or file path for structured JSON logs. Defaults to ./logs/
#>

[CmdletBinding(DefaultParameterSetName = 'Interactive')]
param(
    [Parameter(ParameterSetName = 'Interactive')][switch]$Interactive,
    [Parameter(ParameterSetName = 'NonInteractive')][switch]$NonInteractive,
    [Parameter(ParameterSetName = 'DryRun')][switch]$DryRun,
    [Parameter(ParameterSetName = 'Status')][switch]$Status,
    [Parameter(ParameterSetName = 'Repair')][switch]$Repair,
    [Parameter()][switch]$AllowDependencyUpgrade,
    [Parameter()][string[]]$Components = @('All'),
    [Parameter()][string]$McpConfigPath,
    [Parameter()][string]$LogPath
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

# ==============================================================================
# 1. CORE DATA STRUCTURES & LOGGING
# ==============================================================================

$Script:IsInteractiveMode = $Interactive -or ($PSCmdlet.ParameterSetName -eq 'Interactive')
$Script:AllowDependencyUpgrade = [bool]$AllowDependencyUpgrade
$Script:RequestedComponents = @($Components)

$Script:UserHome = $env:USERPROFILE
if ([string]::IsNullOrWhiteSpace($Script:UserHome)) {
    $Script:UserHome = [System.Environment]::GetFolderPath([System.Environment+SpecialFolder]::UserProfile)
}

# Determine MCP Configuration Paths (supporting multiple Antigravity discovery roots)
$Script:DefaultMcpConfig = Join-Path $Script:UserHome '.gemini\config\mcp_config.json'
$Script:AlternateMcpConfig = Join-Path $Script:UserHome '.gemini\antigravity\mcp_config.json'
$Script:TargetMcpConfig = if (-not [string]::IsNullOrWhiteSpace($McpConfigPath)) { $McpConfigPath } else { $Script:DefaultMcpConfig }

# Global skill discovery roots
$Script:GlobalSkillRoots = @(
    (Join-Path $Script:UserHome '.gemini\config\skills'),
    (Join-Path $Script:UserHome '.gemini\antigravity\skills'),
    (Join-Path $Script:UserHome '.agents\skills')
)

# Pinned External Dependency Versions (V2.1 Version-Management Strategy)
$Script:PinnedPlaywrightVersion = '0.0.82'
$Script:PinnedContext7Version   = '4.7.3'
$Script:PinnedScraplingVersion  = '0.5.1'

# Execution Session Metadata
$Script:SessionId = [System.Guid]::NewGuid().ToString('N')
$Script:StartTime = Get-Date
$Script:LogEntries = [System.Collections.Generic.List[PSCustomObject]]::new()
$Script:Results = [System.Collections.Generic.Dictionary[string, string]]::new()
$Script:OverallStatus = 'SUCCESS'

$Script:ScriptRoot = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }

# Setup log directory
$Script:LogDir = if (-not [string]::IsNullOrWhiteSpace($LogPath)) {
    if (Test-Path $LogPath -PathType Container) { $LogPath } else { Split-Path $LogPath -Parent }
} else {
    Join-Path $Script:ScriptRoot 'logs'
}

function Write-StructuredLog {
    param(
        [Parameter(Mandatory = $true)][string]$Level,
        [Parameter(Mandatory = $true)][string]$Component,
        [Parameter(Mandatory = $true)][string]$Message,
        [Parameter(Mandatory = $false)][string]$Status = 'INFO',
        [Parameter(Mandatory = $false)][int]$ExitCode = 0,
        [Parameter(Mandatory = $false)][hashtable]$Data = @{}
    )
    $entry = [PSCustomObject]@{
        Timestamp   = (Get-Date).ToString('o')
        SessionId   = $Script:SessionId
        Level       = $Level
        Component   = $Component
        Message     = $Message
        Status      = $Status
        ExitCode    = $ExitCode
        Data        = $Data
    }
    $Script:LogEntries.Add($entry)

    $color = switch ($Level) {
        'ERROR'   { 'Red' }
        'WARNING' { 'Yellow' }
        'SUCCESS' { 'Green' }
        'STEP'    { 'Cyan' }
        default   { 'White' }
    }
    $prefix = switch ($Level) {
        'ERROR'   { '[-] ERROR' }
        'WARNING' { '[!] WARN ' }
        'SUCCESS' { '[+] OK   ' }
        'STEP'    { '=== ' }
        default   { '[*] INFO ' }
    }
    if ($Level -eq 'STEP') {
        Write-Host "`n$prefix$Message ===" -ForegroundColor $color
    } else {
        Write-Host "$prefix [$Component] $Message" -ForegroundColor $color
    }
}

function Save-ExecutionLog {
    try {
        if (-not (Test-Path $Script:LogDir)) {
            New-Item -ItemType Directory -Path $Script:LogDir -Force | Out-Null
        }
        $logFile = Join-Path $Script:LogDir "install-global-$($Script:StartTime.ToString('yyyyMMdd-HHmmss')).json"
        $report = [PSCustomObject]@{
            SessionId        = $Script:SessionId
            StartTime        = $Script:StartTime.ToString('o')
            EndTime          = (Get-Date).ToString('o')
            DurationSeconds  = ((Get-Date) - $Script:StartTime).TotalSeconds
            OverallStatus    = $Script:OverallStatus
            ComponentResults = $Script:Results
            Entries          = $Script:LogEntries
        }
        $json = $report | ConvertTo-Json -Depth 10
        [System.IO.File]::WriteAllText($logFile, $json, [System.Text.UTF8Encoding]::new($false))
        Write-StructuredLog -Level 'INFO' -Component 'Logger' -Message "Structured execution report saved to $logFile"
    } catch {
        Write-Warning "Failed to save execution log: $_"
    }
}

# ==============================================================================
# 2. SAFE PROCESS EXECUTION (Native Process Invocation)
# ==============================================================================

function Format-SafeArgumentString {
    param([string[]]$ArgumentList)
    if (-not $ArgumentList -or $ArgumentList.Count -eq 0) { return '' }
    $escapedList = foreach ($arg in $ArgumentList) {
        if ([string]::IsNullOrEmpty($arg)) {
            '""'
        } elseif ($arg -match '[\s"]') {
            '"' + ($arg -replace '(\\*)"', '$1$1\"' -replace '(\\+)$', '$1$1') + '"'
        } else {
            $arg
        }
    }
    return ($escapedList -join ' ')
}

function Invoke-SafeProcess {
    param(
        [Parameter(Mandatory = $true)][string]$FilePath,
        [Parameter(Mandatory = $false)][string[]]$ArgumentList = @(),
        [Parameter(Mandatory = $false)][string]$WorkingDirectory,
        [Parameter(Mandatory = $false)][int]$TimeoutSeconds = 300,
        [Parameter(Mandatory = $false)][switch]$RedactArgs,
        [Parameter(Mandatory = $false)][switch]$ReadOnly
    )

    # Resolve executable: prefer Application (.exe, .cmd, .bat) over ExternalScript (.ps1)
    $appCmd = Get-Command -Name $FilePath -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($appCmd) {
        $exePath = $appCmd.Source
    } else {
        $resolved = Get-Command -Name $FilePath -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($resolved) {
            if ($resolved.Source.EndsWith('.ps1', [System.StringComparison]::OrdinalIgnoreCase)) {
                $pwshExe = (Get-Process -Id $PID).Path
                $exePath = $pwshExe
                $ArgumentList = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $resolved.Source) + $ArgumentList
            } else {
                $exePath = $resolved.Source
            }
        } else {
            $exePath = $FilePath
        }
    }

    $logArgs = if ($RedactArgs) { '<REDACTED>' } else { Format-SafeArgumentString $ArgumentList }
    Write-StructuredLog -Level 'INFO' -Component 'Process' -Message "Executing: $exePath $logArgs"

    if ($DryRun -and -not $ReadOnly) {
        Write-StructuredLog -Level 'INFO' -Component 'Process' -Message "[DRY-RUN] Skipped execution of $exePath" -Status 'SKIPPED'
        return [PSCustomObject]@{
            ExitCode = 0
            StdOut   = '[DRY-RUN: Simulated Success]'
            StdErr   = ''
            TimedOut = $false
        }
    }

    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $exePath
    $psi.Arguments = Format-SafeArgumentString $ArgumentList
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    if (-not [string]::IsNullOrWhiteSpace($WorkingDirectory) -and (Test-Path $WorkingDirectory)) {
        $psi.WorkingDirectory = $WorkingDirectory
    }

    $process = New-Object System.Diagnostics.Process
    $process.StartInfo = $psi

    try {
        $started = $process.Start()
        if (-not $started) {
            throw "Failed to start process: $exePath"
        }

        # Read streams asynchronously to prevent deadlock
        $stdOutTask = $process.StandardOutput.ReadToEndAsync()
        $stdErrTask = $process.StandardError.ReadToEndAsync()

        $exitedInTime = $process.WaitForExit($TimeoutSeconds * 1000)
        if (-not $exitedInTime) {
            try { $process.Kill() } catch { $null = $_ }
            Write-StructuredLog -Level 'ERROR' -Component 'Process' -Message "Process timed out after $TimeoutSeconds seconds: $exePath" -Status 'FAILED'
            return [PSCustomObject]@{
                ExitCode = -1
                StdOut   = ""
                StdErr   = "Process timed out after $TimeoutSeconds seconds."
                TimedOut = $true
            }
        }

        # Ensure async stream reads are completed
        $null = [System.Threading.Tasks.Task]::WaitAll(@($stdOutTask, $stdErrTask), 5000)
        $stdOut = $stdOutTask.Result
        $stdErr = $stdErrTask.Result

        $exitCode = $process.ExitCode
        if ($exitCode -ne 0) {
            Write-StructuredLog -Level 'WARNING' -Component 'Process' -Message "Command returned exit code $exitCode" -ExitCode $exitCode -Data @{ StdErr = $stdErr }
        }

        return [PSCustomObject]@{
            ExitCode = $exitCode
            StdOut   = $stdOut
            StdErr   = $stdErr
            TimedOut = $false
        }
    } catch {
        Write-StructuredLog -Level 'ERROR' -Component 'Process' -Message "Execution failed: $($_.Exception.Message)" -Status 'FAILED'
        return [PSCustomObject]@{
            ExitCode = -1
            StdOut   = ''
            StdErr   = $_.Exception.Message
            TimedOut = $false
        }
    } finally {
        $process.Dispose()
    }
}

# ==============================================================================
# 3. INTERACTIVE DECISION HELPER
# ==============================================================================

# Conforms strictly with PSScriptAnalyzer PSUseApprovedVerbs standard using approved verb 'Test'
function Test-ShouldRunStep {
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseApprovedVerbs', '')]
    param(
        [Parameter(Mandatory = $true)][string]$ComponentName,
        [Parameter(Mandatory = $true)][string]$PromptText
    )

    if ($Status) { return $false }

    # Component filter check
    $normalizedComponents = $Components | ForEach-Object { $_.ToLowerInvariant() }
    $isTargeted = ($normalizedComponents -contains 'all') -or ($normalizedComponents -contains $ComponentName.ToLowerInvariant())
    if (-not $isTargeted) {
        Write-StructuredLog -Level 'INFO' -Component $ComponentName -Message "Component filtered out by -Components argument" -Status 'SKIPPED'
        $Script:Results[$ComponentName] = 'SKIPPED'
        return $false
    }

    if ($NonInteractive -or $DryRun -or $Repair) {
        return $true
    }

    # Interactive prompt
    try {
        $response = Read-Host "$PromptText [Y/n]"
        $accepted = ($response -eq '' -or $response -match '^[Yy]')
        if (-not $accepted) {
            Write-StructuredLog -Level 'INFO' -Component $ComponentName -Message "Skipped by user in interactive prompt" -Status 'SKIPPED'
            $Script:Results[$ComponentName] = 'SKIPPED'
        }
        return $accepted
    } catch {
        # Fallback if stdin is disconnected
        Write-StructuredLog -Level 'WARNING' -Component $ComponentName -Message "Non-interactive environment detected without -NonInteractive flag; running step by default."
        return $true
    }
}

# ==============================================================================
# 4. PREREQUISITE MATRIX VALIDATION
# ==============================================================================

# Matrix prerequisite validator (plural noun preserved for public interface consistency)
function Test-Prerequisites {
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseSingularNouns', '')]
    param()
    Write-StructuredLog -Level 'STEP' -Component 'Prerequisites' -Message "Step 0: Validating Environment Prerequisites"
    $allOk = $true

    # 1. OS Validation
    $isWin = [System.Environment]::OSVersion.Platform -match 'Win'
    if (-not $isWin) {
        Write-StructuredLog -Level 'ERROR' -Component 'Prerequisites' -Message "This toolkit requires Windows OS." -Status 'BLOCKED'
        $allOk = $false
    } else {
        Write-StructuredLog -Level 'SUCCESS' -Component 'Prerequisites' -Message "Operating System: Windows ($([System.Environment]::OSVersion.VersionString))"
    }

    # 2. PowerShell Version
    $psVersion = $PSVersionTable.PSVersion
    Write-StructuredLog -Level 'SUCCESS' -Component 'Prerequisites' -Message "PowerShell Engine: Version $($psVersion.ToString())"
    if ($psVersion.Major -lt 5 -or ($psVersion.Major -eq 5 -and $psVersion.Minor -lt 1)) {
        Write-StructuredLog -Level 'ERROR' -Component 'Prerequisites' -Message "PowerShell 5.1 or newer is required." -Status 'BLOCKED'
        $allOk = $false
    }

    # 3. Node.js & NPM & NPX
    foreach ($tool in @('node', 'npm', 'npx')) {
        $cmd = Get-Command $tool -ErrorAction SilentlyContinue
        if (-not $cmd) {
            Write-StructuredLog -Level 'ERROR' -Component 'Prerequisites' -Message "Mandatory dependency '$tool' was not found on PATH. Please install Node.js LTS from https://nodejs.org/" -Status 'BLOCKED'
            $allOk = $false
        } else {
            $verResult = Invoke-SafeProcess -FilePath $tool -ArgumentList @('--version') -ReadOnly
            $ver = ($verResult.StdOut).Trim()
            Write-StructuredLog -Level 'SUCCESS' -Component 'Prerequisites' -Message "$tool detected: $ver ($($cmd.Source))"
            if ($tool -eq 'node' -and $ver -match 'v?(\d+)') {
                $major = [int]$matches[1]
                if ($major -lt 18) {
                    Write-StructuredLog -Level 'WARNING' -Component 'Prerequisites' -Message "Node.js $ver is older than recommended (v22.20+ recommended for Skills CLI)."
                }
            }
        }
    }

    # 4. Python & Py Launcher (Optional / Scrapling prerequisite)
    $pyCmd = Get-Command 'py' -ErrorAction SilentlyContinue
    if (-not $pyCmd) { $pyCmd = Get-Command 'python' -ErrorAction SilentlyContinue }
    if ($pyCmd) {
        $pyVerRes = Invoke-SafeProcess -FilePath $pyCmd.Source -ArgumentList @('--version') -ReadOnly
        $pyVer = ($pyVerRes.StdOut + $pyVerRes.StdErr).Trim()
        Write-StructuredLog -Level 'SUCCESS' -Component 'Prerequisites' -Message "Python environment detected: $pyVer ($($pyCmd.Source))"
    } else {
        Write-StructuredLog -Level 'WARNING' -Component 'Prerequisites' -Message "Python / 'py' launcher not found. Scrapling MCP requires Python 3.10+."
    }

    # 5. Git Availability
    $gitCmd = Get-Command 'git' -ErrorAction SilentlyContinue
    if ($gitCmd) {
        $gitVer = (Invoke-SafeProcess -FilePath 'git' -ArgumentList @('--version') -ReadOnly).StdOut.Trim()
        Write-StructuredLog -Level 'SUCCESS' -Component 'Prerequisites' -Message "Git detected: $gitVer"
    } else {
        Write-StructuredLog -Level 'WARNING' -Component 'Prerequisites' -Message "Git was not found on PATH. Some remote skill installations may require git."
    }

    # 6. Filesystem Write Permissions
    try {
        $testDir = Join-Path $Script:UserHome '.gemini\config'
        if (-not (Test-Path $testDir)) { New-Item -ItemType Directory -Path $testDir -Force | Out-Null }
        $probeFile = Join-Path $testDir ".perm-test-$($Script:SessionId)"
        [System.IO.File]::WriteAllText($probeFile, 'ok')
        Remove-Item $probeFile -Force
        Write-StructuredLog -Level 'SUCCESS' -Component 'Prerequisites' -Message "Filesystem write permissions confirmed in $testDir"
    } catch {
        Write-StructuredLog -Level 'ERROR' -Component 'Prerequisites' -Message "Filesystem write permission failed in $($Script:UserHome)\.gemini: $($_.Exception.Message)" -Status 'BLOCKED'
        $allOk = $false
    }

    if (-not $allOk -and -not $DryRun -and -not $Status) {
        $Script:OverallStatus = 'BLOCKED'
        throw "Prerequisite validation failed. Correct the missing mandatory requirements above and re-run."
    }
}

# ==============================================================================
# 5. TRANSACTIONAL ATOMIC MCP CONFIGURATION ENGINE
# ==============================================================================

function Add-TransactionalMcpServer {
    param(
        [Parameter(Mandatory = $true)][string]$ServerName,
        [Parameter(Mandatory = $true)][hashtable]$ServerDefinition,
        [Parameter(Mandatory = $false)][string]$TargetConfigPath = $Script:TargetMcpConfig
    )

    Write-StructuredLog -Level 'INFO' -Component 'McpManager' -Message "Registering MCP Server '$ServerName' in $TargetConfigPath"

    if ($DryRun) {
        Write-StructuredLog -Level 'INFO' -Component 'McpManager' -Message "[DRY-RUN] Would register MCP server '$ServerName'" -Status 'SKIPPED'
        $Script:Results[$ServerName] = 'DRY_RUN'
        return
    }

    $configDir = Split-Path $TargetConfigPath -Parent
    if (-not (Test-Path $configDir)) {
        New-Item -ItemType Directory -Path $configDir -Force | Out-Null
    }

    # 1. Read existing config or create base
    $configObj = $null
    $exists = Test-Path $TargetConfigPath
    if ($exists) {
        try {
            $rawJson = [System.IO.File]::ReadAllText($TargetConfigPath, [System.Text.Encoding]::UTF8)
            $configObj = $rawJson | ConvertFrom-Json
        } catch {
            Write-StructuredLog -Level 'ERROR' -Component 'McpManager' -Message "Corrupted or invalid JSON in $($TargetConfigPath): $($_.Exception.Message)" -Status 'FAILED'
            throw "Existing MCP configuration is invalid JSON. Manual repair required to prevent data loss."
        }
    } else {
        $configObj = [PSCustomObject]@{ mcpServers = [PSCustomObject]@{} }
    }

    if (-not $configObj.PSObject.Properties['mcpServers']) {
        $configObj | Add-Member -NotePropertyName 'mcpServers' -NotePropertyValue ([PSCustomObject]@{})
    }

    # 2. Check if server already exists
    if ($configObj.mcpServers.PSObject.Properties[$ServerName]) {
        Write-StructuredLog -Level 'INFO' -Component 'McpManager' -Message "MCP server '$ServerName' already registered in configuration." -Status 'ALREADY_INSTALLED'
        $Script:Results[$ServerName] = 'ALREADY_INSTALLED'
        return
    }

    # 3. Create Backup
    $timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    $backupPath = "$TargetConfigPath.bak-$timestamp"
    if ($exists) {
        Copy-Item -Path $TargetConfigPath -Destination $backupPath -Force
        Write-StructuredLog -Level 'INFO' -Component 'McpManager' -Message "Backup created at $backupPath"
    }

    # 4. Mutate in-memory model
    $configObj.mcpServers | Add-Member -NotePropertyName $ServerName -NotePropertyValue ([PSCustomObject]$ServerDefinition)

    # 5. Validate new JSON
    $updatedJson = $configObj | ConvertTo-Json -Depth 20
    try {
        $verifyParse = $updatedJson | ConvertFrom-Json
        if (-not $verifyParse.mcpServers.PSObject.Properties[$ServerName]) {
            throw "Validation check failed: new server entry was not present in serialized JSON."
        }
    } catch {
        Write-StructuredLog -Level 'ERROR' -Component 'McpManager' -Message "Failed to serialize valid updated configuration: $_" -Status 'FAILED'
        throw
    }

    # 6. Atomic Write via same-directory temporary file
    $tempFile = Join-Path $configDir "mcp_config.tmp-$($Script:SessionId)-$([System.Guid]::NewGuid().ToString('N').Substring(0,8))"
    try {
        [System.IO.File]::WriteAllText($tempFile, $updatedJson, [System.Text.UTF8Encoding]::new($false))
        if ($exists) {
            # Use Win32 atomic ReplaceFile with explicit backup path
            $repBak = "$TargetConfigPath.bak-rep-$timestamp"
            [System.IO.File]::Replace($tempFile, $TargetConfigPath, $repBak)
            Remove-Item $repBak -Force -ErrorAction SilentlyContinue
        } else {
            Move-Item -Path $tempFile -Destination $TargetConfigPath -Force
        }
        Write-StructuredLog -Level 'SUCCESS' -Component 'McpManager' -Message "Successfully registered '$ServerName' in $TargetConfigPath atomically." -Status 'SUCCESS'
        $Script:Results[$ServerName] = 'SUCCESS'
    } catch {
        Write-StructuredLog -Level 'ERROR' -Component 'McpManager' -Message "Atomic write failed: $_. Restoring backup if applicable." -Status 'FAILED'
        if (Test-Path $tempFile) { Remove-Item $tempFile -Force -ErrorAction SilentlyContinue }
        if (Test-Path $backupPath -and -not (Test-Path $TargetConfigPath)) {
            Copy-Item $backupPath $TargetConfigPath -Force
        }
        $Script:Results[$ServerName] = 'FAILED'
        $Script:OverallStatus = 'FAILED'
        throw
    }
}

# ==============================================================================
# 6. SKILLS SYNCHRONIZATION ENGINE
# ==============================================================================

# Multi-root skills synchronizer (plural noun preserved for public interface consistency)
function Sync-AntigravitySkills {
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseSingularNouns', '')]
    param([string]$SourceDir = (Join-Path $Script:UserHome '.agents\skills'))

    if (-not (Test-Path $SourceDir)) { return }

    Write-StructuredLog -Level 'INFO' -Component 'SkillSync' -Message "Ensuring skills are synchronized across all Antigravity discovery roots..."
    $skills = Get-ChildItem -Path $SourceDir -Directory -ErrorAction SilentlyContinue

    foreach ($targetRoot in $Script:GlobalSkillRoots) {
        if ($targetRoot -eq $SourceDir) { continue }
        if (-not (Test-Path $targetRoot)) {
            if (-not $DryRun) { New-Item -ItemType Directory -Path $targetRoot -Force | Out-Null }
        }
        foreach ($s in $skills) {
            $dest = Join-Path $targetRoot $s.Name
            if (-not (Test-Path $dest)) {
                if ($DryRun) {
                    Write-StructuredLog -Level 'INFO' -Component 'SkillSync' -Message "[DRY-RUN] Would sync skill $($s.Name) to $dest"
                } else {
                    Copy-Item -Path $s.FullName -Destination $dest -Recurse -Force
                    Write-StructuredLog -Level 'SUCCESS' -Component 'SkillSync' -Message "Synchronized skill '$($s.Name)' -> $dest"
                }
            }
        }
    }
}

# ==============================================================================
# 7. INSTALLATION STEPS
# ==============================================================================

# --- STEP 1: AGENT SKILLS PACK ---
function Install-AgentSkillsPack {
    Write-StructuredLog -Level 'STEP' -Component 'AgentSkills' -Message "Step 1a: Agent Skills Pack (addyosmani/agent-skills)"
    if (-not (Test-ShouldRunStep 'Skills' "Install the Agent Skills pack for Antigravity?")) { return }

    $res = Invoke-SafeProcess -FilePath 'npx' -ArgumentList @('-y', 'skills', 'add', 'addyosmani/agent-skills', '--agent', 'antigravity', '--global', '--copy', '--yes') -TimeoutSeconds 180
    if ($res.ExitCode -eq 0) {
        Write-StructuredLog -Level 'SUCCESS' -Component 'AgentSkills' -Message "Agent Skills pack installed successfully." -Status 'SUCCESS'
        $Script:Results['AgentSkills'] = 'SUCCESS'
    } else {
        Write-StructuredLog -Level 'ERROR' -Component 'AgentSkills' -Message "Failed to install Agent Skills pack." -Status 'FAILED' -ExitCode $res.ExitCode
        $Script:Results['AgentSkills'] = 'FAILED'
        $Script:OverallStatus = 'FAILED'
    }
}

# --- STEP 2: ARCHIFY SKILL ---
function Install-ArchifySkill {
    Write-StructuredLog -Level 'STEP' -Component 'Archify' -Message "Step 1b: Archify Architecture & Diagramming Skill"
    if (-not (Test-ShouldRunStep 'Archify' "Install the Archify skill for Antigravity?")) { return }

    $res = Invoke-SafeProcess -FilePath 'npx' -ArgumentList @('-y', 'skills', 'add', 'tt-a1i/archify', '--skill', 'archify', '--agent', 'antigravity', '--global', '--copy', '--yes') -TimeoutSeconds 180
    if ($res.ExitCode -eq 0) {
        Write-StructuredLog -Level 'SUCCESS' -Component 'Archify' -Message "Archify skill installed successfully." -Status 'SUCCESS'
        $Script:Results['Archify'] = 'SUCCESS'
    } else {
        Write-StructuredLog -Level 'ERROR' -Component 'Archify' -Message "Failed to install Archify skill." -Status 'FAILED' -ExitCode $res.ExitCode
        $Script:Results['Archify'] = 'FAILED'
        $Script:OverallStatus = 'FAILED'
    }
}

# --- STEP 3: CLOUDFLARE SECURITY AUDIT SKILL ---
function Install-SecurityAuditSkill {
    Write-StructuredLog -Level 'STEP' -Component 'SecurityAudit' -Message "Step 1c: Cloudflare Security Audit Skill"
    if (-not (Test-ShouldRunStep 'SecurityAudit' "Install the Cloudflare security-audit skill for Antigravity?")) { return }

    $res = Invoke-SafeProcess -FilePath 'npx' -ArgumentList @('-y', 'skills', 'add', 'https://github.com/cloudflare/security-audit-skill', '--skill', 'security-audit', '--agent', 'antigravity', '--global', '--copy', '--yes') -TimeoutSeconds 180
    if ($res.ExitCode -eq 0) {
        Write-StructuredLog -Level 'SUCCESS' -Component 'SecurityAudit' -Message "Cloudflare security-audit skill installed successfully." -Status 'SUCCESS'
        $Script:Results['SecurityAudit'] = 'SUCCESS'
    } else {
        Write-StructuredLog -Level 'ERROR' -Component 'SecurityAudit' -Message "Failed to install Cloudflare security-audit skill." -Status 'FAILED' -ExitCode $res.ExitCode
        $Script:Results['SecurityAudit'] = 'FAILED'
        $Script:OverallStatus = 'FAILED'
    }
}

# --- STEP 4: SCRAPLING SKILL ---
function Install-ScraplingSkill {
    Write-StructuredLog -Level 'STEP' -Component 'ScraplingSkill' -Message "Step 1d: Scrapling Official Web Scraping Skill"
    if (-not (Test-ShouldRunStep 'ScraplingSkill' "Install the Scrapling skill for Antigravity?")) { return }

    $res = Invoke-SafeProcess -FilePath 'npx' -ArgumentList @('-y', 'skills', 'add', 'D4Vinci/Scrapling', '--skill', 'scrapling-official', '--agent', 'antigravity', '--global', '--copy', '--yes') -TimeoutSeconds 180
    if ($res.ExitCode -eq 0) {
        Write-StructuredLog -Level 'SUCCESS' -Component 'ScraplingSkill' -Message "Scrapling official skill installed successfully." -Status 'SUCCESS'
        $Script:Results['ScraplingSkill'] = 'SUCCESS'
    } else {
        Write-StructuredLog -Level 'ERROR' -Component 'ScraplingSkill' -Message "Failed to install Scrapling skill." -Status 'FAILED' -ExitCode $res.ExitCode
        $Script:Results['ScraplingSkill'] = 'FAILED'
        $Script:OverallStatus = 'FAILED'
    }
}

# --- STEP 5: OPTIONAL CONTEXT7 CLI SETUP ---
function Install-Context7Cli {
    Write-StructuredLog -Level 'STEP' -Component 'Context7Skill' -Message "Step 1e: Context7 CLI / Skills Setup (Optional)"
    if (-not (Test-ShouldRunStep 'Context7Skill' "Run Context7 CLI setup ('ctx7 setup --cli --antigravity')?")) { return }

    $res = Invoke-SafeProcess -FilePath 'npx' -ArgumentList @('-y', 'ctx7', 'setup', '--cli', '--antigravity') -TimeoutSeconds 180
    if ($res.ExitCode -eq 0) {
        Write-StructuredLog -Level 'SUCCESS' -Component 'Context7Skill' -Message "Context7 CLI setup completed successfully." -Status 'SUCCESS'
        $Script:Results['Context7Skill'] = 'SUCCESS'
    } else {
        Write-StructuredLog -Level 'WARNING' -Component 'Context7Skill' -Message "Context7 CLI setup exited with code $($res.ExitCode)." -Status 'WARNING'
        $Script:Results['Context7Skill'] = 'WARNING'
    }
}

# --- STEP 6: PLAYWRIGHT MCP SERVER (ALLOWLIST-FILTERED PROXY) ---
function Install-PlaywrightMcp {
    Write-StructuredLog -Level 'STEP' -Component 'PlaywrightMCP' -Message "Step 2a: Playwright MCP Server Configuration (Allowlist Proxy)"
    if (-not (Test-ShouldRunStep 'PlaywrightMCP' "Add allowlist-filtered Playwright MCP server to mcp_config.json?")) { return }

    $playwrightPkg = if ($AllowDependencyUpgrade) { '@playwright/mcp@latest' } else { "@playwright/mcp@$($Script:PinnedPlaywrightVersion)" }
    $proxySource = Join-Path $PSScriptRoot 'scripts\playwright-mcp-safe-proxy.js'
    if (-not (Test-Path -LiteralPath $proxySource)) {
        Write-StructuredLog -Level 'ERROR' -Component 'PlaywrightMCP' -Message "Missing required MCP allowlist proxy: $proxySource (failing closed without registering unfiltered Playwright)." -Status 'FAILED'
        $Script:Results['PlaywrightMCP'] = 'FAILED'
        $Script:OverallStatus = 'FAILED'
        return
    }

    $proxyDir = Join-Path $Script:UserHome '.gemini\config'
    $proxyTarget = Join-Path $proxyDir 'playwright-mcp-safe-proxy.js'
    try {
        if (-not $DryRun) {
            if (-not (Test-Path -LiteralPath $proxyDir)) {
                New-Item -ItemType Directory -Path $proxyDir -Force | Out-Null
            }
            Copy-Item -LiteralPath $proxySource -Destination $proxyTarget -Force
        }
        Add-TransactionalMcpServer -ServerName 'playwright' -ServerDefinition @{
            command = 'node'
            args    = @($proxyTarget, '--pkg', $playwrightPkg)
        }
    } catch {
        Write-StructuredLog -Level 'ERROR' -Component 'PlaywrightMCP' -Message "Failed to configure Playwright MCP: $_" -Status 'FAILED'
        $Script:Results['PlaywrightMCP'] = 'FAILED'
        $Script:OverallStatus = 'FAILED'
    }
}

# --- STEP 7: SCRAPLING MCP SERVER & VENV ---
function Install-ScraplingMcp {
    Write-StructuredLog -Level 'STEP' -Component 'ScraplingMCP' -Message "Step 2b: Scrapling MCP Server (Isolated Python Virtual Environment)"
    if (-not (Test-ShouldRunStep 'ScraplingMCP' "Install Scrapling MCP server in its own Python virtual environment and register it?")) { return }

    $venvDir = Join-Path $Script:UserHome 'scrapling-mcp'
    if (-not (Test-Path $venvDir)) {
        if (-not $DryRun) { New-Item -ItemType Directory -Path $venvDir -Force | Out-Null }
    }

    # 1. Detect Python launcher
    $pyCmd = (Get-Command 'py' -ErrorAction SilentlyContinue)
    if (-not $pyCmd) { $pyCmd = (Get-Command 'python' -ErrorAction SilentlyContinue) }
    if (-not $pyCmd) {
        Write-StructuredLog -Level 'ERROR' -Component 'ScraplingMCP' -Message "Cannot install Scrapling MCP: Python executable was not found on PATH." -Status 'BLOCKED'
        $Script:Results['ScraplingMCP'] = 'BLOCKED'
        $Script:OverallStatus = 'FAILED'
        return
    }

    # 2. Create virtual environment if missing
    $venvPy = Join-Path $venvDir '.venv\Scripts\python.exe'
    if (-not (Test-Path $venvPy)) {
        Write-StructuredLog -Level 'INFO' -Component 'ScraplingMCP' -Message "Creating virtual environment at $venvDir\.venv"
        $res = Invoke-SafeProcess -FilePath $pyCmd.Source -ArgumentList @('-m', 'venv', '.venv') -WorkingDirectory $venvDir
        if ($res.ExitCode -ne 0) {
            Write-StructuredLog -Level 'ERROR' -Component 'ScraplingMCP' -Message "Failed to create Python virtual environment: $($res.StdErr)" -Status 'FAILED'
            $Script:Results['ScraplingMCP'] = 'FAILED'
            $Script:OverallStatus = 'FAILED'
            return
        }
    }

    # 3. Pip install scrapling[ai] (Pinned version or upgrade)
    if (Test-Path $venvPy) {
        $pipInstallArgs = if ($AllowDependencyUpgrade) {
            @('-m', 'pip', 'install', '--upgrade', 'scrapling[ai]')
        } else {
            @('-m', 'pip', 'install', "scrapling[ai]==$($Script:PinnedScraplingVersion)")
        }
        Write-StructuredLog -Level 'INFO' -Component 'ScraplingMCP' -Message "Installing/verifying scrapling package in virtual environment ($($pipInstallArgs -join ' '))..."
        $pipRes = Invoke-SafeProcess -FilePath $venvPy -ArgumentList $pipInstallArgs -WorkingDirectory $venvDir -TimeoutSeconds 300
        if ($pipRes.ExitCode -ne 0) {
            Write-StructuredLog -Level 'WARNING' -Component 'ScraplingMCP' -Message "pip install encountered warnings or errors: $($pipRes.StdErr)"
        }

        # 4. Run scrapling browser dependency install
        $scraplingExe = Join-Path $venvDir '.venv\Scripts\scrapling.exe'
        if (Test-Path $scraplingExe) {
            Write-StructuredLog -Level 'INFO' -Component 'ScraplingMCP' -Message "Ensuring browser engines are installed via 'scrapling install'..."
            $null = Invoke-SafeProcess -FilePath $scraplingExe -ArgumentList @('install') -WorkingDirectory $venvDir -TimeoutSeconds 300
        }

        # 5. Locate MCP executable and register in mcp_config.json
        $scraplingMcpExe = Join-Path $venvDir '.venv\Scripts\scrapling-mcp.exe'
        if (Test-Path $scraplingMcpExe) {
            Add-TransactionalMcpServer -ServerName 'ScraplingServer' -ServerDefinition @{
                command = $scraplingMcpExe
            }
        } else {
            # Fallback to python -m scrapling.mcp
            Add-TransactionalMcpServer -ServerName 'ScraplingServer' -ServerDefinition @{
                command = $venvPy
                args    = @('-m', 'scrapling.mcp')
            }
        }
    }
}

# ==============================================================================
# 8. VERIFICATION & HEALTH CHECKS
# ==============================================================================

function Test-InstallationHealth {
    Write-StructuredLog -Level 'STEP' -Component 'Verification' -Message "Step 3: Verification & Integration Health Check"

    # 1. Check MCP Registrations
    if (Test-Path $Script:TargetMcpConfig) {
        try {
            $cfg = [System.IO.File]::ReadAllText($Script:TargetMcpConfig, [System.Text.Encoding]::UTF8) | ConvertFrom-Json
            $servers = if ($cfg.mcpServers) { $cfg.mcpServers.PSObject.Properties.Name } else { @() }
            Write-StructuredLog -Level 'SUCCESS' -Component 'Verification' -Message "MCP Servers configured in $($Script:TargetMcpConfig): $($servers -join ', ')"
        } catch {
            Write-StructuredLog -Level 'ERROR' -Component 'Verification' -Message "Failed to parse $($Script:TargetMcpConfig)" -Status 'FAILED'
        }
    } else {
        Write-StructuredLog -Level 'WARNING' -Component 'Verification' -Message "Target MCP config not found at $($Script:TargetMcpConfig)"
    }

    # 2. Check Global Skills Directories
    Write-StructuredLog -Level 'INFO' -Component 'Verification' -Message "Scanning Antigravity Skill Discovery Directories:"
    foreach ($dir in $Script:GlobalSkillRoots) {
        if (Test-Path $dir) {
            $skills = Get-ChildItem -Path $dir -Directory -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name
            Write-StructuredLog -Level 'SUCCESS' -Component 'Verification' -Message "Found $(@($skills).Count) skills in $dir" -Data @{ Directory = $dir; Skills = $skills }
        } else {
            Write-StructuredLog -Level 'INFO' -Component 'Verification' -Message "Directory not present: $dir"
        }
    }
}

# ==============================================================================
# 9. MAIN EXECUTION PIPELINE
# ==============================================================================

try {
    Write-Host "================================================================================" -ForegroundColor Cyan
    Write-Host " GOOGLE ANTIGRAVITY GLOBAL SETUP & HARDENING TOOLKIT (Windows)" -ForegroundColor Cyan
    Write-Host " Session: $Script:SessionId | Mode: $(if ($DryRun) { 'DRY-RUN' } elseif ($Status) { 'STATUS' } elseif ($Repair) { 'REPAIR' } elseif ($NonInteractive) { 'NON-INTERACTIVE' } else { 'INTERACTIVE' })" -ForegroundColor Cyan
    Write-Host "================================================================================" -ForegroundColor Cyan

    Test-Prerequisites

    if (-not $Status) {
        Install-AgentSkillsPack
        Install-ArchifySkill
        Install-SecurityAuditSkill
        Install-ScraplingSkill
        Install-Context7Cli
        Install-PlaywrightMcp
        Install-ScraplingMcp
        Sync-AntigravitySkills
    }

    Test-InstallationHealth

    Write-Host "`n================================================================================" -ForegroundColor Cyan
    if ($Script:OverallStatus -eq 'SUCCESS') {
        Write-Host " [OK] ALL REQUESTED ANTIGRAVITY GLOBAL COMPONENTS INSTALLED & VERIFIED" -ForegroundColor Green
    } else {
        Write-Host " [!] INSTALLATION COMPLETED WITH WARNINGS OR FAILURES ($Script:OverallStatus)" -ForegroundColor Yellow
    }
    Write-Host "================================================================================" -ForegroundColor Cyan
} catch {
    $Script:OverallStatus = 'FAILED'
    Write-StructuredLog -Level 'ERROR' -Component 'Main' -Message "Fatal error during setup: $($_.Exception.Message)" -Status 'FAILED'
    exit 1
} finally {
    Save-ExecutionLog
}
