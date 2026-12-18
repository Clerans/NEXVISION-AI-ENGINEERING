# 2-apply-to-project.ps1
# Production-Hardened Project Template Installer for Google Antigravity (V2.1.3.2.6 Master Edition)
# Copies rules, workflows, agent skills, SEO standards, documentation templates, and reference guides
# with cryptographic SHA-256 hash tracking, transactional backups, reparse-point boundary security,
# dry-run simulation, verify mode, restore mode, and integrity validation.
<#
.SYNOPSIS
    Applies or verifies the Antigravity project configuration template in a target project.

.DESCRIPTION
    Safely installs or updates .agents/rules, .agents/workflows, .agents/skills, docs/templates,
    docs/standards, docs/reference, and seo-rules into a target project.
    Tracks all applied files in .agents/manifest.json with SHA-256 hashes, protects user-modified
    files, backs up overwritten files prior to modification, enforces strict reparse-point boundary
    guards to prevent directory junction traversal attacks, supports dry-run inspection, and verifies
    post-copy integrity.

.PARAMETER ProjectPath
    The target directory where the Antigravity configuration template should be applied.

.PARAMETER Force
    Overwrites existing files after safely backing up previous versions to .agents/.backups/<timestamp>/.

.PARAMETER DryRun
    Simulates the file installation without writing or modifying any files on disk.

.PARAMETER Status
    Inspects target project against the template and manifest, reporting matching, modified, and missing files.

.PARAMETER Verify
    Strict integrity verification mode. Exits with code 0 if all manifest files are intact; exits with code 1 if any file is missing or modified.

.PARAMETER Repair
    Re-copies missing or modified toolkit files while safely preserving timestamped backups of user modifications.

.PARAMETER Restore
    Restores files from a previous backup in .agents/.backups/.

.PARAMETER BackupTimestamp
    Optional specific timestamp folder to restore from when using -Restore. If omitted, restores from the latest backup.

.PARAMETER TemplatePath
    Optional custom template directory. Defaults to ./project-template.
#>

[CmdletBinding()]
param(
    [Alias('TargetProjectDirectory')]
    [Parameter(Mandatory = $true, Position = 0)][string]$ProjectPath,
    [Parameter()][switch]$Install,
    [Parameter()][switch]$Force,
    [Parameter()][switch]$DryRun,
    [Parameter()][switch]$Status,
    [Parameter()][switch]$Verify,
    [Parameter()][switch]$Repair,
    [Parameter()][switch]$Restore,
    [Parameter()][string]$BackupTimestamp,
    [Parameter()][string]$TemplatePath
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

# ==============================================================================
# 1. PATH SANITIZATION & WINDOWS REPARSE POINT / JUNCTION GUARDS
# ==============================================================================

function Resolve-CanonicalPath {
    param([Parameter(Mandatory = $true)][string]$Path)
    try {
        # Normalize drive-relative paths (e.g. C:folder -> C:\folder)
        if ($Path -match '^[A-Za-z]:[^\\]') {
            $drive = $Path.Substring(0, 2)
            $rest = $Path.Substring(2)
            $Path = "$drive\$rest"
        }
        $resolved = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path)
        return [System.IO.Path]::GetFullPath($resolved)
    } catch {
        throw "Failed to resolve path: $Path. $($_.Exception.Message)"
    }
}

function Test-ReparsePointSafe {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$RootBoundary
    )
    $canonicalBoundary = [System.IO.Path]::GetFullPath($RootBoundary).TrimEnd('\', '/')
    $current = [System.IO.Path]::GetFullPath($Path).TrimEnd('\', '/')

    # Disallow direct device or raw disk paths
    if ($current.StartsWith('\\.\') -or $current.StartsWith('\\?\')) {
        return $false
    }

    $boundaryPrefix = $canonicalBoundary + [System.IO.Path]::DirectorySeparatorChar

    # Path must be equal to root boundary or strictly inside boundaryPrefix
    $isPathContained = $current.Equals($canonicalBoundary, [System.StringComparison]::OrdinalIgnoreCase) -or `
                       $current.StartsWith($boundaryPrefix, [System.StringComparison]::OrdinalIgnoreCase)
    if (-not $isPathContained) {
        return $false
    }

    $visited = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)

    while ($current -and $current.Length -ge $canonicalBoundary.Length) {
        if (-not $visited.Add($current)) {
            # Circular path or reparse point loop detected: fail closed
            return $false
        }

        if (Test-Path -LiteralPath $current) {
            $item = Get-Item -LiteralPath $current -Force -ErrorAction SilentlyContinue
            if ($item -and ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint)) {
                $target = $item.Target
                if ($target -is [array]) { $target = $target[0] }
                if ([string]::IsNullOrWhiteSpace($target)) {
                    # Reparse point target cannot be safely resolved: fail closed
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

$CanonicalTarget = Resolve-CanonicalPath -Path $ProjectPath
$ResolvedTemplate = if (-not [string]::IsNullOrWhiteSpace($TemplatePath)) {
    Resolve-CanonicalPath -Path $TemplatePath
} else {
    Join-Path $PSScriptRoot 'project-template'
}

# Validate Source Template
if (-not (Test-Path $ResolvedTemplate -PathType Container)) {
    throw "Template folder not found at: $ResolvedTemplate"
}

# Validate Target Path Boundaries
$forbiddenRoots = @(
    [System.Environment]::GetFolderPath([System.Environment+SpecialFolder]::Windows),
    [System.Environment]::GetFolderPath([System.Environment+SpecialFolder]::System),
    [System.Environment]::GetFolderPath([System.Environment+SpecialFolder]::ProgramFiles),
    [System.Environment]::GetFolderPath([System.Environment+SpecialFolder]::ProgramFilesX86)
)
$targetDriveRoot = [System.IO.Path]::GetPathRoot($CanonicalTarget)
if ($CanonicalTarget.TrimEnd('\') -eq $targetDriveRoot.TrimEnd('\')) {
    throw "Security violation: Refusing to apply project template directly to a drive root ($CanonicalTarget)."
}

foreach ($fRoot in $forbiddenRoots) {
    if (-not [string]::IsNullOrWhiteSpace($fRoot) -and $CanonicalTarget.StartsWith($fRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw "Security violation: Refusing to apply project template to a protected system folder ($CanonicalTarget)."
    }
}

# Reparse point check on the target project itself
if (Test-Path -LiteralPath $CanonicalTarget) {
    $targetItem = Get-Item -LiteralPath $CanonicalTarget -Force -ErrorAction SilentlyContinue
    if ($targetItem -and ($targetItem.Attributes -band [System.IO.FileAttributes]::ReparsePoint)) {
        $realTarget = [System.IO.Path]::GetFullPath($targetItem.Target).TrimEnd('\')
        foreach ($fRoot in $forbiddenRoots) {
            if (-not [string]::IsNullOrWhiteSpace($fRoot) -and $realTarget.StartsWith($fRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
                throw "Security violation: Target directory is a reparse point resolving to protected system folder ($realTarget)."
            }
        }
    }
}

if (-not (Test-Path $CanonicalTarget)) {
    if ($DryRun) {
        Write-Host "[DRY-RUN] Would create directory: $CanonicalTarget" -ForegroundColor Yellow
    } else {
        New-Item -ItemType Directory -Path $CanonicalTarget -Force | Out-Null
    }
}

# ==============================================================================
# 2. HASH & BACKUP HELPERS
# ==============================================================================

function Get-FileSha256 {
    param([Parameter(Mandatory = $true)][string]$FilePath)
    if (-not (Test-Path $FilePath -PathType Leaf)) { return $null }
    $hash = (Get-FileHash -Path $FilePath -Algorithm SHA256).Hash.ToLowerInvariant()
    return $hash
}

$Timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$AgentsDir = Join-Path $CanonicalTarget '.agents'
$BackupBaseDir = Join-Path $AgentsDir '.backups'
$BackupDir = Join-Path $BackupBaseDir $Timestamp
$ManifestPath = Join-Path $AgentsDir 'manifest.json'

# Load existing manifest if present
$ExistingManifest = $null
if (Test-Path $ManifestPath) {
    try {
        $raw = [System.IO.File]::ReadAllText($ManifestPath, [System.Text.Encoding]::UTF8)
        $ExistingManifest = $raw | ConvertFrom-Json
    } catch {
        Write-Warning "Could not parse existing manifest at $ManifestPath. Proceeding with caution."
    }
}

# ==============================================================================
# 3. RESTORE MODE
# ==============================================================================

if ($Restore) {
    Write-Host "`n=== ANTIGRAVITY PROJECT BACKUP RESTORE ===" -ForegroundColor Cyan
    Write-Host "Target: $CanonicalTarget" -ForegroundColor Cyan

    if (-not (Test-Path $BackupBaseDir)) {
        throw "No backup directory found at: $BackupBaseDir"
    }

    $targetBackupFolder = $null
    if (-not [string]::IsNullOrWhiteSpace($BackupTimestamp)) {
        $targetBackupFolder = Join-Path $BackupBaseDir $BackupTimestamp
        if (-not (Test-Path $targetBackupFolder)) {
            throw "Requested backup timestamp folder not found: $targetBackupFolder"
        }
    } else {
        # Select latest backup
        $latest = Get-ChildItem -Path $BackupBaseDir -Directory | Sort-Object LastWriteTime -Descending | Select-Object -First 1
        if (-not $latest) {
            throw "No timestamped backup folders exist in $BackupBaseDir"
        }
        $targetBackupFolder = $latest.FullName
    }

    Write-Host "Restoring from: $targetBackupFolder" -ForegroundColor Yellow
    $backupFiles = Get-ChildItem -Path $targetBackupFolder -Recurse -File

    $restored = 0
    foreach ($bf in $backupFiles) {
        $rel = $bf.FullName.Substring($targetBackupFolder.Length).TrimStart('\')
        $dest = Join-Path $CanonicalTarget $rel
        $destDir = Split-Path $dest -Parent

        if (-not (Test-ReparsePointSafe -Path $dest -RootBoundary $CanonicalTarget)) {
            throw "Security violation: Restore path escapes project boundary via reparse point: $dest"
        }

        if ($DryRun) {
            Write-Host "  [~] [DRY-RUN] Would restore: $rel" -ForegroundColor Green
            $restored++
            continue
        }

        if (-not (Test-Path $destDir)) { New-Item -ItemType Directory -Path $destDir -Force | Out-Null }
        Copy-Item -Path $bf.FullName -Destination $dest -Force
        Write-Host "  [~] Restored: $rel" -ForegroundColor Green
        $restored++
    }

    Write-Host "`nRestore complete: $restored files restored." -ForegroundColor Green
    exit 0
}

# ==============================================================================
# 4. STATUS & VERIFY MODES
# ==============================================================================

if ($Status -or $Verify) {
    $modeTitle = if ($Verify) { "VERIFY (Strict Quality Gate)" } else { "STATUS INSPECTION" }
    Write-Host "`n=== ANTIGRAVITY PROJECT INTEGRITY ${modeTitle} - $CanonicalTarget ===" -ForegroundColor Cyan

    if (-not (Test-Path $ManifestPath)) {
        Write-Host "[-] No .agents/manifest.json found. Toolkit may not be installed or was applied by an older version." -ForegroundColor Yellow
        exit 1
    }

    Write-Host "Manifest Version: $($ExistingManifest.toolkitVersion) (Applied: $($ExistingManifest.appliedAt))" -ForegroundColor Green
    $matching = 0; $modified = 0; $missing = 0

    foreach ($item in $ExistingManifest.files) {
        $fullPath = Join-Path $CanonicalTarget $item.path

        if (-not (Test-ReparsePointSafe -Path $fullPath -RootBoundary $CanonicalTarget)) {
            Write-Host "  [-] SECURITY VIOLATION: Reparse point traversal detected at $($item.path)" -ForegroundColor Red
            $modified++
            continue
        }

        if (-not (Test-Path $fullPath)) {
            Write-Host "  [-] MISSING: $($item.path)" -ForegroundColor Red
            $missing++
        } else {
            $currHash = Get-FileSha256 $fullPath
            if ($currHash -eq $item.sha256) {
                $matching++
            } else {
                Write-Host "  [!] MODIFIED: $($item.path) (Current: $currHash vs Manifest: $($item.sha256))" -ForegroundColor Yellow
                $modified++
            }
        }
    }

    Write-Host "`nSummary: $matching verified, $modified user-modified, $missing missing files." -ForegroundColor $(if ($missing -eq 0 -and $modified -eq 0) { 'Green' } else { 'Yellow' })

    if ($Verify) {
        if ($missing -gt 0 -or $modified -gt 0) {
            Write-Host "[-] Verification failed: project files modified or missing." -ForegroundColor Red
            exit 1
        }
        Write-Host "[+] Verification passed: 100% bit-for-bit integrity confirmed." -ForegroundColor Green
        exit 0
    }
    exit 0
}

# ==============================================================================
# 5. TEMPLATE APPLICATION PIPELINE
# ==============================================================================

Write-Host "================================================================================" -ForegroundColor Cyan
Write-Host " APPLYING ANTIGRAVITY PROJECT TEMPLATE (V2.1 Master Edition)" -ForegroundColor Cyan
Write-Host " Target: $CanonicalTarget" -ForegroundColor Cyan
Write-Host " Mode:   $(if ($DryRun) { 'DRY-RUN' } elseif ($Repair) { 'REPAIR' } elseif ($Force) { 'FORCE (with auto-backup)' } elseif ($Install) { 'INSTALL' } else { 'STANDARD' })" -ForegroundColor Cyan
Write-Host "================================================================================" -ForegroundColor Cyan

$TemplateFiles = Get-ChildItem -Path $ResolvedTemplate -Recurse -File
$InstalledManifestEntries = [System.Collections.Generic.List[PSCustomObject]]::new()

$Stats = @{
    Copied    = 0
    Skipped   = 0
    BackedUp  = 0
    Verified  = 0
    Errors    = 0
}

foreach ($srcFile in $TemplateFiles) {
    $relative = $srcFile.FullName.Substring($ResolvedTemplate.Length).TrimStart('\')
    $destFile = Join-Path $CanonicalTarget $relative
    $destDir = Split-Path $destFile -Parent

    # Reparse point traversal guard
    if (-not (Test-ReparsePointSafe -Path $destFile -RootBoundary $CanonicalTarget)) {
        Write-Host "  [-] Security violation: Refusing to copy to path escaping boundary via reparse point: $relative" -ForegroundColor Red
        $Stats.Errors++
        continue
    }

    $srcHash = Get-FileSha256 $srcFile.FullName
    $destExists = Test-Path $destFile

    if ($destExists) {
        $destHash = Get-FileSha256 $destFile
        if ($destHash -eq $srcHash) {
            Write-Host "  [=] Identical (up to date): $relative" -ForegroundColor DarkGray
            $Stats.Skipped++
            $InstalledManifestEntries.Add([PSCustomObject]@{
                path      = $relative
                sha256    = $srcHash
                sizeBytes = $srcFile.Length
            })
            continue
        }

        # Destination exists and differs
        if ($Force -or $Repair) {
            if ($DryRun) {
                Write-Host "  [!] [DRY-RUN] Would backup and overwrite: $relative" -ForegroundColor Yellow
                $Stats.Copied++
                continue
            }

            # Create safe backup before overwrite
            $backupDest = Join-Path $BackupDir $relative
            $backupDestDir = Split-Path $backupDest -Parent
            if (-not (Test-Path $backupDestDir)) {
                New-Item -ItemType Directory -Path $backupDestDir -Force | Out-Null
            }
            Copy-Item -Path $destFile -Destination $backupDest -Force
            Write-Host "  [~] Backed up: $relative -> $backupDest" -ForegroundColor Yellow
            $Stats.BackedUp++
        } else {
            Write-Host "  [-] Skipped existing (preserve user changes): $relative" -ForegroundColor DarkYellow
            $Stats.Skipped++
            $InstalledManifestEntries.Add([PSCustomObject]@{
                path      = $relative
                sha256    = $destHash
                sizeBytes = (Get-Item $destFile).Length
            })
            continue
        }
    }

    # Perform Copy
    if ($DryRun) {
        Write-Host "  [+] [DRY-RUN] Would copy: $relative" -ForegroundColor Green
        $Stats.Copied++
        continue
    }

    if (-not (Test-Path $destDir)) {
        New-Item -ItemType Directory -Path $destDir -Force | Out-Null
    }

    try {
        Copy-Item -Path $srcFile.FullName -Destination $destFile -Force
        # Post-copy integrity verification
        $verifyHash = Get-FileSha256 $destFile
        if ($verifyHash -ne $srcHash) {
            throw "Integrity error: Destination hash $verifyHash does not match source hash $srcHash for $relative"
        }
        Write-Host "  [+] Copied & verified: $relative" -ForegroundColor Green
        $Stats.Copied++
        $Stats.Verified++
        $InstalledManifestEntries.Add([PSCustomObject]@{
            path      = $relative
            sha256    = $verifyHash
            sizeBytes = $srcFile.Length
        })
    } catch {
        Write-Host "  [-] Failed copying $($relative): $_" -ForegroundColor Red
        $Stats.Errors++
    }
}

# ==============================================================================
# 6. TRANSACTIONAL MANIFEST GENERATION
# ==============================================================================

if (-not $DryRun -and $Stats.Errors -eq 0) {
    if (-not (Test-Path $AgentsDir)) {
        New-Item -ItemType Directory -Path $AgentsDir -Force | Out-Null
    }
    $scriptRoot = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Definition }
    if (-not $scriptRoot) { $scriptRoot = (Get-Location).Path }
    $versionFile = Join-Path $scriptRoot 'VERSION'
    $resolvedVer = if (Test-Path $versionFile) { (Get-Content $versionFile -Raw).Trim() } else { '2.1.3.2.6' }
    $manifestData = [PSCustomObject]@{
        toolkitVersion = $resolvedVer
        appliedAt      = (Get-Date).ToString('o')
        projectPath    = $CanonicalTarget
        totalFiles     = $InstalledManifestEntries.Count
        files          = $InstalledManifestEntries
    }
    $manifestJson = $manifestData | ConvertTo-Json -Depth 5

    # Atomic write for manifest
    $tempManifest = Join-Path $AgentsDir "manifest.tmp-$Timestamp-$([System.Guid]::NewGuid().ToString('N').Substring(0,6))"
    [System.IO.File]::WriteAllText($tempManifest, $manifestJson, [System.Text.UTF8Encoding]::new($false))
    if (Test-Path $ManifestPath) {
        $manifestBak = "$ManifestPath.bak-$Timestamp"
        [System.IO.File]::Replace($tempManifest, $ManifestPath, $manifestBak)
        Remove-Item $manifestBak -Force -ErrorAction SilentlyContinue
    } else {
        Move-Item -Path $tempManifest -Destination $ManifestPath -Force
    }
    Write-Host "`n[+] Generated installation manifest at $ManifestPath (toolkit v$resolvedVer)" -ForegroundColor Green
}

Write-Host "`n================================================================================" -ForegroundColor Cyan
Write-Host " Results: $($Stats.Copied) copied, $($Stats.Skipped) skipped, $($Stats.BackedUp) backed up, $($Stats.Errors) errors." -ForegroundColor $(if ($Stats.Errors -eq 0) { 'Green' } else { 'Red' })
if ($Stats.BackedUp -gt 0) {
    Write-Host " Automatic backups preserved at: $BackupDir" -ForegroundColor Yellow
}
Write-Host " Reminder: Do NOT put '.agents/' in .gitignore if you want Antigravity to index workflows and skills." -ForegroundColor DarkCyan
Write-Host " (To keep .agents/ out of git commits without disabling discovery, add '.agents/' to .git/info/exclude)." -ForegroundColor DarkGray
Write-Host "================================================================================" -ForegroundColor Cyan

if ($Stats.Errors -gt 0) {
    exit 1
}
exit 0
