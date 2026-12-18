# 3-uninstall.ps1
# Production-Hardened Uninstaller for Google Antigravity Setup Toolkit (V2.1.3.2.6 Master Edition)
# Safely removes toolkit-managed resources from projects or global environment.
# Manifest-driven, protects user-modified files, creates backups, prevents junction traversal.
<#
.SYNOPSIS
    Uninstalls Antigravity configuration files from a project or cleans global registrations.

.DESCRIPTION
    Safely removes Antigravity rules, workflows, skills, templates, standards, and SEO assets
    from a project using the cryptographic manifest (.agents/manifest.json). Never deletes
    user-modified files without confirmation, removes only empty directories, enforces strict
    reparse-point boundaries to prevent traversal attacks, and deregisters global MCP servers atomically.

.PARAMETER ProjectPath
    The target project path to uninstall toolkit files from.

.PARAMETER Global
    Removes global MCP server entries (playwright, ScraplingServer) from mcp_config.json.

.PARAMETER DryRun
    Simulates uninstallation without modifying or deleting any files.

.PARAMETER Force
    Allows deletion of user-modified files after safely backing them up.

.PARAMETER RemoveScraplingVenv
    When combined with -Global, deletes the isolated Python virtual environment at ~/scrapling-mcp.

.PARAMETER McpConfigPath
    Optional custom path to mcp_config.json.
#>

[CmdletBinding(DefaultParameterSetName = 'Project')]
param(
    [Alias('TargetProjectDirectory')]
    [Parameter(ParameterSetName = 'Project', Mandatory = $true, Position = 0)][string]$ProjectPath,
    [Parameter(ParameterSetName = 'Project')][switch]$CleanProject,
    [Parameter(ParameterSetName = 'Global', Mandatory = $true)][switch]$Global,
    [Parameter()][switch]$DryRun,
    [Parameter()][switch]$Force,
    [Parameter()][switch]$RemoveScraplingVenv,
    [Parameter()][string]$McpConfigPath
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

function Get-FileSha256 {
    param([Parameter(Mandatory = $true)][string]$FilePath)
    if (-not (Test-Path $FilePath -PathType Leaf)) { return $null }
    return (Get-FileHash -Path $FilePath -Algorithm SHA256).Hash.ToLowerInvariant()
}

function Test-ReparsePointSafe {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$RootBoundary
    )
    $canonicalBoundary = [System.IO.Path]::GetFullPath($RootBoundary).TrimEnd('\', '/')
    $current = [System.IO.Path]::GetFullPath($Path).TrimEnd('\', '/')

    if ($current.StartsWith('\\.\') -or $current.StartsWith('\\?\')) {
        return $false
    }

    $boundaryPrefix = $canonicalBoundary + [System.IO.Path]::DirectorySeparatorChar

    $isPathContained = $current.Equals($canonicalBoundary, [System.StringComparison]::OrdinalIgnoreCase) -or `
                       $current.StartsWith($boundaryPrefix, [System.StringComparison]::OrdinalIgnoreCase)
    if (-not $isPathContained) {
        return $false
    }

    $visited = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)

    while ($current -and $current.Length -ge $canonicalBoundary.Length) {
        if (-not $visited.Add($current)) {
            # Circular path or loop detected: fail closed
            return $false
        }

        if (Test-Path -LiteralPath $current) {
            $item = Get-Item -LiteralPath $current -Force -ErrorAction SilentlyContinue
            if ($item -and ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint)) {
                $target = $item.Target
                if ($target -is [array]) { $target = $target[0] }
                if ([string]::IsNullOrWhiteSpace($target)) {
                    # Reparse point exists but target cannot be resolved: fail closed
                    return $false
                }

                $parentDir = if ($item.PSIsContainer) { $item.Parent.FullName } else { $item.DirectoryName }
                if (-not $parentDir) { $parentDir = Split-Path $item.FullName -Parent }

                $canonicalTarget = $null
                try {
                    $canonicalTarget = if ([System.IO.Path]::IsPathRooted($target)) {
                        [System.IO.Path]::GetFullPath($target).TrimEnd('\', '/')
                    } else {
                        [System.IO.Path]::GetFullPath([System.IO.Path]::Combine($parentDir, $target)).TrimEnd('\', '/')
                    }
                } catch {
                    return $false
                }

                $isTargetContained = $canonicalTarget.Equals($canonicalBoundary, [System.StringComparison]::OrdinalIgnoreCase) -or `
                                     $canonicalTarget.StartsWith($boundaryPrefix, [System.StringComparison]::OrdinalIgnoreCase)
                if (-not $isTargetContained) {
                    return $false # Reparse point target escapes the project boundary!
                }
            }
        }
        if ($current -eq $canonicalBoundary) { break }
        $parent = Split-Path $current -Parent
        if ($parent -eq $current) { break }
        $current = $parent
    }
    return $true
}

# ==============================================================================
# 1. PROJECT UNINSTALLATION (Manifest-Driven)
# ==============================================================================

if ($PSCmdlet.ParameterSetName -eq 'Project') {
    # Normalize drive-relative paths (e.g. C:folder -> C:\folder)
    if ($ProjectPath -match '^[A-Za-z]:[^\\]') {
        $drive = $ProjectPath.Substring(0, 2)
        $rest = $ProjectPath.Substring(2)
        $ProjectPath = "$drive\$rest"
    }
    $CanonicalTarget = [System.IO.Path]::GetFullPath($ProjectPath)
    if (-not (Test-Path $CanonicalTarget -PathType Container)) {
        throw "Target project directory does not exist: $CanonicalTarget"
    }

    $ManifestPath = Join-Path $CanonicalTarget '.agents\manifest.json'
    Write-Host "================================================================================" -ForegroundColor Cyan
    Write-Host " ANTIGRAVITY PROJECT UNINSTALLATION (V2.1 Master Edition)" -ForegroundColor Cyan
    Write-Host " Target: $CanonicalTarget" -ForegroundColor Cyan
    Write-Host " Mode:   $(if ($DryRun) { 'DRY-RUN' } elseif ($CleanProject) { 'CLEAN-PROJECT' } else { 'LIVE' })" -ForegroundColor Cyan
    Write-Host "================================================================================" -ForegroundColor Cyan

    if (-not (Test-Path $ManifestPath)) {
        Write-Host "[-] No .agents/manifest.json found in $CanonicalTarget." -ForegroundColor Yellow
        Write-Host "    Cannot verify ownership. Refusing to delete untracked files to protect user data." -ForegroundColor Yellow
        exit 1
    }

    $manifest = $null
    try {
        $raw = [System.IO.File]::ReadAllText($ManifestPath, [System.Text.Encoding]::UTF8)
        $manifest = $raw | ConvertFrom-Json
    } catch {
        throw "Failed to parse manifest at $($ManifestPath): $($_.Exception.Message)"
    }

    $deleted = 0; $preserved = 0; $missing = 0
    $backupDir = Join-Path $CanonicalTarget ".agents\.backups\uninstall-$(Get-Date -Format 'yyyyMMdd-HHmmss')"

    foreach ($entry in $manifest.files) {
        $fullPath = Join-Path $CanonicalTarget $entry.path

        # Reparse point traversal guard
        if (-not (Test-ReparsePointSafe -Path $fullPath -RootBoundary $CanonicalTarget)) {
            Write-Host "  [-] Security violation: Refusing to delete file escaping project boundary via reparse point: $($entry.path)" -ForegroundColor Red
            continue
        }

        if (-not (Test-Path $fullPath)) {
            $missing++
            continue
        }

        $currHash = Get-FileSha256 $fullPath
        $isUnmodified = ($currHash -eq $entry.sha256)

        if ($isUnmodified) {
            if ($DryRun) {
                Write-Host "  [-] [DRY-RUN] Would remove toolkit file: $($entry.path)" -ForegroundColor Green
                $deleted++
            } else {
                Remove-Item -Path $fullPath -Force
                Write-Host "  [-] Removed: $($entry.path)" -ForegroundColor Green
                $deleted++
            }
        } else {
            # File was modified by user!
            if ($Force) {
                if ($DryRun) {
                    Write-Host "  [!] [DRY-RUN] Would backup and remove modified file (-Force): $($entry.path)" -ForegroundColor Yellow
                    $deleted++
                } else {
                    $bakFile = Join-Path $backupDir $entry.path
                    $bakDir = Split-Path $bakFile -Parent
                    if (-not (Test-Path $bakDir)) { New-Item -ItemType Directory -Path $bakDir -Force | Out-Null }
                    Copy-Item -Path $fullPath -Destination $bakFile -Force
                    Remove-Item -Path $fullPath -Force
                    Write-Host "  [~] Backed up and removed modified file (-Force): $($entry.path)" -ForegroundColor Yellow
                    $deleted++
                }
            } else {
                Write-Host "  [!] PRESERVED (User-modified): $($entry.path) (Pass -Force to remove with backup)" -ForegroundColor Cyan
                $preserved++
            }
        }
    }

    # Remove manifest itself only if all tracked files were removed (no preserved user-modified files)
    if (-not $DryRun -and $preserved -eq 0) {
        Remove-Item -Path $ManifestPath -Force -ErrorAction SilentlyContinue
        Write-Host "  [-] Removed manifest: .agents/manifest.json" -ForegroundColor Green
    }

    # Clean empty toolkit directories safely
    $candidateDirs = @(
        (Join-Path $CanonicalTarget '.agents\rules'),
        (Join-Path $CanonicalTarget '.agents\workflows'),
        (Join-Path $CanonicalTarget '.agents\skills'),
        (Join-Path $CanonicalTarget '.agents'),
        (Join-Path $CanonicalTarget 'docs\templates'),
        (Join-Path $CanonicalTarget 'docs\standards'),
        (Join-Path $CanonicalTarget 'docs\reference'),
        (Join-Path $CanonicalTarget 'docs'),
        (Join-Path $CanonicalTarget 'seo-rules')
    )
    foreach ($d in $candidateDirs) {
        if (Test-Path $d -PathType Container) {
            if (-not (Test-ReparsePointSafe -Path $d -RootBoundary $CanonicalTarget)) {
                continue
            }
            $remaining = Get-ChildItem -Path $d -Force -ErrorAction SilentlyContinue
            if ($null -eq $remaining -or @($remaining).Count -eq 0) {
                if ($DryRun) {
                    Write-Host "  [-] [DRY-RUN] Would remove empty folder: $d" -ForegroundColor DarkGray
                } else {
                    Remove-Item -Path $d -Force -ErrorAction SilentlyContinue
                    Write-Host "  [-] Removed empty folder: $d" -ForegroundColor DarkGray
                }
            }
        }
    }

    Write-Host "`nSummary: $deleted files removed, $preserved preserved (user-modified), $missing already missing." -ForegroundColor Green
    if ($preserved -gt 0) {
        Write-Host "Note: User-modified files were safely kept intact." -ForegroundColor Cyan
    }
    exit 0
}

# ==============================================================================
# 2. GLOBAL UNINSTALLATION
# ==============================================================================

if ($Global) {
    $UserHome = $env:USERPROFILE
    if ([string]::IsNullOrWhiteSpace($UserHome)) {
        $UserHome = [System.Environment]::GetFolderPath([System.Environment+SpecialFolder]::UserProfile)
    }
    $TargetMcpConfig = if (-not [string]::IsNullOrWhiteSpace($McpConfigPath)) {
        $McpConfigPath
    } else {
        Join-Path $UserHome '.gemini\config\mcp_config.json'
    }

    Write-Host "================================================================================" -ForegroundColor Cyan
    Write-Host " ANTIGRAVITY GLOBAL UNINSTALLATION & CLEANUP (V2.1 Master Edition)" -ForegroundColor Cyan
    Write-Host " Target Config: $TargetMcpConfig" -ForegroundColor Cyan
    Write-Host " Mode:          $(if ($DryRun) { 'DRY-RUN' } else { 'LIVE' })" -ForegroundColor Cyan
    Write-Host "================================================================================" -ForegroundColor Cyan

    # 1. MCP Server Removal (playwright, ScraplingServer)
    if (Test-Path $TargetMcpConfig) {
        try {
            $raw = [System.IO.File]::ReadAllText($TargetMcpConfig, [System.Text.Encoding]::UTF8)
            $cfg = $raw | ConvertFrom-Json
            if ($cfg.mcpServers) {
                $serversToRemove = @('playwright', 'ScraplingServer')
                $modified = $false
                foreach ($s in $serversToRemove) {
                    if ($cfg.mcpServers.PSObject.Properties[$s]) {
                        if ($DryRun) {
                            Write-Host "  [-] [DRY-RUN] Would deregister MCP server: $s" -ForegroundColor Yellow
                        } else {
                            $cfg.mcpServers.PSObject.Properties.Remove($s)
                            Write-Host "  [-] Deregistered MCP server: $s" -ForegroundColor Green
                            $modified = $true
                        }
                    }
                }

                if ($modified -and -not $DryRun) {
                    $timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
                    Copy-Item $TargetMcpConfig "$TargetMcpConfig.bak-pre-uninstall-$timestamp" -Force
                    $newJson = $cfg | ConvertTo-Json -Depth 20
                    $tempFile = "$TargetMcpConfig.tmp-$timestamp"
                    [System.IO.File]::WriteAllText($tempFile, $newJson, [System.Text.UTF8Encoding]::new($false))
                    $replaceBak = "$TargetMcpConfig.bak-rep-$timestamp"
                    [System.IO.File]::Replace($tempFile, $TargetMcpConfig, $replaceBak)
                    Remove-Item $replaceBak -Force -ErrorAction SilentlyContinue
                    Write-Host "[+] Updated $TargetMcpConfig atomically (backup saved)." -ForegroundColor Green
                }
            }
        } catch {
            Write-Host "[-] Failed to update MCP configuration: $($_.Exception.Message)" -ForegroundColor Red
        }
    }

    # 2. Virtual Environment Removal
    if ($RemoveScraplingVenv) {
        $venvDir = Join-Path $UserHome 'scrapling-mcp'
        if (Test-Path $venvDir) {
            if ($DryRun) {
                Write-Host "  [-] [DRY-RUN] Would delete virtual environment: $venvDir" -ForegroundColor Yellow
            } else {
                Remove-Item -Path $venvDir -Recurse -Force -ErrorAction SilentlyContinue
                Write-Host "  [-] Removed Scrapling virtual environment: $venvDir" -ForegroundColor Green
            }
        }
    }

    Write-Host "`n[+] Global cleanup complete." -ForegroundColor Green
    exit 0
}
