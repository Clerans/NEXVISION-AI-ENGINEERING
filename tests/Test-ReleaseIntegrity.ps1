# tests/Test-ReleaseIntegrity.ps1
# Master SHA-256 Release Manifest Verification Harness (V2.1.3.2.6 Master Edition)
<#
.SYNOPSIS
    Independently verifies SHA256SUMS.txt integrity across release staging or extracted archives.

.DESCRIPTION
    Enforces strict release integrity requirements:
    1. Validates hash format (64-character lowercase hex).
    2. Detects duplicate entries.
    3. Detects path traversal attempts (.. or absolute paths).
    4. Detects missing files.
    5. Detects hash mismatches.
    6. Enforces strict release inventory: detects unexpected/extraneous files.
    7. Returns exit code 0 if 100% verified; returns exit code 1 if any failure occurs.
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)][string]$TargetDirectory = '',
    [Parameter(Mandatory = $false)][string]$ManifestPath = '',
    [Parameter()][switch]$StrictInventory,
    [Parameter()][switch]$NoWriteEvidence
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($TargetDirectory)) {
    $TargetDirectory = if ($PSScriptRoot) { Split-Path $PSScriptRoot -Parent } else { (Get-Location).Path }
}

$canonicalTarget = [System.IO.Path]::GetFullPath($TargetDirectory).TrimEnd('\', '/')
if (-not $ManifestPath) {
    $ManifestPath = Join-Path $canonicalTarget 'SHA256SUMS.txt'
}

Write-Host "================================================================================" -ForegroundColor Cyan
Write-Host " RELEASE SHA-256 INTEGRITY & MANIFEST VERIFIER (V2.1.3.2.6)" -ForegroundColor Cyan
Write-Host " Target Directory: $canonicalTarget" -ForegroundColor Cyan
Write-Host " Manifest Path:    $ManifestPath" -ForegroundColor Cyan
Write-Host " Time:             $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor Cyan
Write-Host "================================================================================" -ForegroundColor Cyan

if (-not (Test-Path -LiteralPath $ManifestPath)) {
    Write-Error "CRITICAL: Manifest file does not exist: $ManifestPath"
    exit 1
}

$rawLines = @(Get-Content -LiteralPath $ManifestPath -Encoding utf8)
if ($rawLines.Count -eq 0) {
    Write-Error "CRITICAL: Manifest file is empty: $ManifestPath"
    exit 1
}

$seenPaths = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
$manifestFiles = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)

$totalEntries = 0
$matchedEntries = 0
$mismatchedEntries = 0
$missingEntries = 0
$malformedEntries = 0
$traversalEntries = 0
$duplicateEntries = 0

foreach ($line in $rawLines) {
    $trimmed = $line.Trim()
    # Strip UTF-8 BOM if present on any line
    if ($trimmed.Length -gt 0 -and [int]$trimmed[0] -eq 0xFEFF) {
        $trimmed = $trimmed.Substring(1).Trim()
    }
    if ([string]::IsNullOrWhiteSpace($trimmed) -or $trimmed.StartsWith('#')) { continue }

    $totalEntries++
    if ($trimmed -notmatch '^([a-fA-F0-9]{64})[\s*]+(.+)$') {
        Write-Host "  [-] MALFORMED LINE: $trimmed" -ForegroundColor Red
        $malformedEntries++
        continue
    }

    $expectedHash = $matches[1].ToLowerInvariant()
    $relPath = $matches[2].Trim()

    # Normalize relative path: remove leading ./ or .\
    if ($relPath.StartsWith('./') -or $relPath.StartsWith('.\')) {
        $relPath = $relPath.Substring(2).Trim()
    }

    # Path traversal detection
    if ($relPath.Contains('..') -or [System.IO.Path]::IsPathRooted($relPath) -or $relPath.StartsWith('/') -or $relPath.StartsWith('\')) {
        Write-Host "  [-] PATH TRAVERSAL DETECTED: $relPath" -ForegroundColor Red
        $traversalEntries++
        continue
    }

    $slashRel = $relPath.Replace('\', '/')
    $normRel = $relPath.Replace('/', [System.IO.Path]::DirectorySeparatorChar)

    # Duplicate detection
    if (-not $seenPaths.Add($slashRel)) {
        Write-Host "  [-] DUPLICATE MANIFEST ENTRY: $relPath" -ForegroundColor Red
        $duplicateEntries++
        continue
    }

    $manifestFiles.Add($slashRel) | Out-Null
    $fullPath = Join-Path $canonicalTarget $normRel

    if (-not (Test-Path -LiteralPath $fullPath)) {
        Write-Host "  [-] MISSING FILE: $normRel" -ForegroundColor Red
        $missingEntries++
        continue
    }

    $actualHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $fullPath).Hash.ToLowerInvariant()
    if ($actualHash -eq $expectedHash) {
        $matchedEntries++
    } else {
        Write-Host "  [-] HASH MISMATCH: $normRel" -ForegroundColor Red
        Write-Host "      Expected: $expectedHash" -ForegroundColor DarkRed
        Write-Host "      Actual:   $actualHash" -ForegroundColor DarkRed
        $mismatchedEntries++
    }
}

# Strict inventory verification (detect unexpected files)
$unexpectedEntries = 0
if ($StrictInventory) {
    # Explicit exclusions: version control, historical backups, Python bytecode caches.
    # Note: logs/ is NOT excluded; all release evidence logs are strictly inventoried.
    $excludePatterns = @('\.git\', '\.backups\', '__pycache__', '\.pytest_cache\')
    $allDiskFiles = @(Get-ChildItem -LiteralPath $canonicalTarget -Recurse -File | Where-Object {
        $fullName = $_.FullName
        $keep = $true
        foreach ($p in $excludePatterns) {
            if ($fullName -match [regex]::Escape($p)) { $keep = $false; break }
        }
        $keep
    })

    foreach ($df in $allDiskFiles) {
        $diskRel = $df.FullName.Substring($canonicalTarget.Length).TrimStart('\', '/').Replace('\', '/')
        if ($diskRel -eq 'SHA256SUMS.txt' -or $diskRel.EndsWith('.zip') -or $diskRel.EndsWith('.sha256')) { continue }
        # Transient installer run logs and verification logs generated during test execution are excluded from strict unexpected-file flagging
        if ($diskRel -match '^logs/install-global-\d{8}-\d{6}\.json$') { continue }
        if ($diskRel -eq 'logs/release-integrity-evidence.json' -or $diskRel -eq 'logs/V2321_RELEASE_INTEGRITY_EVIDENCE.json') { continue }

        if (-not $manifestFiles.Contains($diskRel)) {
            Write-Host "  [-] UNEXPECTED UNTRACKED FILE: $diskRel" -ForegroundColor Yellow
            $unexpectedEntries++
        }
    }
}

Write-Host "`n================================================================================" -ForegroundColor Cyan
Write-Host " INTEGRITY VERIFICATION SUMMARY:" -ForegroundColor Cyan
Write-Host "   Total Entries:      $totalEntries"
Write-Host "   Matched:            $matchedEntries" -ForegroundColor Green
Write-Host "   Mismatched:         $mismatchedEntries" -ForegroundColor $(if ($mismatchedEntries -eq 0) { 'Green' } else { 'Red' })
Write-Host "   Missing:            $missingEntries" -ForegroundColor $(if ($missingEntries -eq 0) { 'Green' } else { 'Red' })
Write-Host "   Malformed:          $malformedEntries" -ForegroundColor $(if ($malformedEntries -eq 0) { 'Green' } else { 'Red' })
Write-Host "   Path Traversal:     $traversalEntries" -ForegroundColor $(if ($traversalEntries -eq 0) { 'Green' } else { 'Red' })
Write-Host "   Duplicates:         $duplicateEntries" -ForegroundColor $(if ($duplicateEntries -eq 0) { 'Green' } else { 'Red' })
if ($StrictInventory) {
    Write-Host "   Unexpected Files:   $unexpectedEntries" -ForegroundColor $(if ($unexpectedEntries -eq 0) { 'Green' } else { 'Yellow' })
}
Write-Host "================================================================================" -ForegroundColor Cyan

$hasErrors = ($totalEntries -eq 0 -or $mismatchedEntries -gt 0 -or $missingEntries -gt 0 -or $malformedEntries -gt 0 -or $traversalEntries -gt 0 -or $duplicateEntries -gt 0)
if ($StrictInventory -and $unexpectedEntries -gt 0) {
    $hasErrors = $true
}

$evidenceObj = [PSCustomObject]@{
    Timestamp            = (Get-Date).ToUniversalTime().ToString('o')
    TargetDirectory      = $canonicalTarget
    ManifestPath         = $ManifestPath
    StrictInventory      = [bool]$StrictInventory
    TotalEntries         = $totalEntries
    MatchedEntries       = $matchedEntries
    MismatchedEntries    = $mismatchedEntries
    MissingEntries       = $missingEntries
    MalformedEntries     = $malformedEntries
    PathTraversalEntries = $traversalEntries
    DuplicateEntries     = $duplicateEntries
    UnexpectedEntries    = $unexpectedEntries
    Status               = if ($hasErrors) { 'FAIL' } else { 'PASS' }
}

if (-not $NoWriteEvidence) {
    # If the manifest tracks release-integrity-evidence.json, writing to it would mutate manifested files
    $manifestTracksEvidence = $false
    if (Test-Path -LiteralPath $ManifestPath) {
        $manifestTracksEvidence = (Select-String -LiteralPath $ManifestPath -Pattern 'logs/release-integrity-evidence\.json|logs/V2321_RELEASE_INTEGRITY_EVIDENCE\.json' -Quiet)
    }
    if (-not $manifestTracksEvidence) {
        try {
            $logsTarget = Join-Path $canonicalTarget 'logs'
            if (-not (Test-Path $logsTarget)) { New-Item -ItemType Directory -Path $logsTarget -Force | Out-Null }
            $evidenceJsonPath = Join-Path $logsTarget 'release-integrity-evidence.json'
            $v2321EvidenceJsonPath = Join-Path $logsTarget 'V2321_RELEASE_INTEGRITY_EVIDENCE.json'
            $evidenceJson = $evidenceObj | ConvertTo-Json -Depth 5
            [System.IO.File]::WriteAllText($evidenceJsonPath, $evidenceJson, [System.Text.UTF8Encoding]::new($false))
            [System.IO.File]::WriteAllText($v2321EvidenceJsonPath, $evidenceJson, [System.Text.UTF8Encoding]::new($false))
        } catch { $null = $_ }
    }
}

if ($hasErrors) {
    Write-Host ">>> INTEGRITY VERIFICATION FAILED <<<`n" -ForegroundColor Red
    exit 1
}

Write-Host ">>> INTEGRITY VERIFICATION PASSED (100% BIT-FOR-BIT MATCH) <<<`n" -ForegroundColor Green
exit 0
