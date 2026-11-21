# tests/Test-ReleaseIntegrity.ps1
# Master SHA-256 Release Manifest Verification Harness (V2.1.3 Master Edition)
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
    [Parameter()][switch]$StrictInventory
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
Write-Host " RELEASE SHA-256 INTEGRITY & MANIFEST VERIFIER (V2.1.3)" -ForegroundColor Cyan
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

    $normRel = $relPath.Replace('/', [System.IO.Path]::DirectorySeparatorChar)

    # Duplicate detection
    if (-not $seenPaths.Add($normRel)) {
        Write-Host "  [-] DUPLICATE MANIFEST ENTRY: $normRel" -ForegroundColor Red
        $duplicateEntries++
        continue
    }

    $manifestFiles.Add($normRel) | Out-Null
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
    $excludePatterns = @('\.git\', '\.backups\', '\logs\', '__pycache__', '\.pytest_cache\')
    $allDiskFiles = @(Get-ChildItem -LiteralPath $canonicalTarget -Recurse -File | Where-Object {
        $fullName = $_.FullName
        $keep = $true
        foreach ($p in $excludePatterns) {
            if ($fullName -match [regex]::Escape($p)) { $keep = $false; break }
        }
        $keep
    })

    foreach ($df in $allDiskFiles) {
        $diskRel = $df.FullName.Substring($canonicalTarget.Length).TrimStart('\', '/')
        if ($diskRel -eq 'SHA256SUMS.txt' -or $diskRel.EndsWith('.zip')) { continue }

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

if ($hasErrors) {
    Write-Host ">>> INTEGRITY VERIFICATION FAILED <<<`n" -ForegroundColor Red
    exit 1
}

Write-Host ">>> INTEGRITY VERIFICATION PASSED (100% BIT-FOR-BIT MATCH) <<<`n" -ForegroundColor Green
exit 0
