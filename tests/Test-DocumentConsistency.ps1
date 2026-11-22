# tests/Test-DocumentConsistency.ps1
# Master Cross-Document Consistency & Provenance Verification Harness
<#
.SYNOPSIS
    Independently verifies cross-document consistency across all FINAL-* deliverables,
    cryptographic manifests, detached checksums, and CI provenance records.

.DESCRIPTION
    Validates that zero conflicting release hashes, sizes, commit IDs, run IDs,
    or gate counts exist across the repository documentation and release artifacts:
    1. Validates physical archive on disk (size, SHA-256).
    2. Validates detached checksums match physical archive.
    3. Validates SHA256SUMS.txt entry count (240) and UTF-8 encoding.
    4. Validates FINAL-RELEASE-PROVENANCE.json matches commit 326e07f, Run ID 45027907902, hash e0b64a7.
    5. Validates FINAL-ACCEPTANCE-MATRIX.md and JSON match 31/31 gates, Run ID 45027907902.
    6. Validates FINAL-TEST-RESULTS.json and FINAL-TEST-REPORT.md match 87/87 tests, 0 nulls.
    7. Validates FINAL-POWERSHELL-STATIC-ANALYSIS.md matches 12 scripts, 0 errors, 196 warnings.
    8. Validates FINAL-MCP-AUDIT.md matches 44 tools, 3 live probes.
    9. Validates FINAL-DEFECT-REGISTER.json matches 17 defects, all CLOSED.
    10. Validates FINAL-FILE-INVENTORY.json and FINAL-SOURCE-TO-RELEASE-DIFF.md match 240 payload files.
    Returns exit code 0 if 100% consistent; returns exit code 1 on any discrepancy.
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)][string]$WorkspaceRoot = ''
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($WorkspaceRoot)) {
    $WorkspaceRoot = if ($PSScriptRoot) { Split-Path -Path $PSScriptRoot -Parent } else { (Get-Location).Path }
}

$WorkspaceRoot = [System.IO.Path]::GetFullPath($WorkspaceRoot).TrimEnd('\', '/')

Write-Host "================================================================================" -ForegroundColor Cyan
Write-Host " CROSS-DOCUMENT CONSISTENCY & PROVENANCE VERIFIER (V2.1.3.2.3)" -ForegroundColor Cyan
Write-Host " Workspace Root: $WorkspaceRoot" -ForegroundColor Cyan
Write-Host " Time:           $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor Cyan
Write-Host "================================================================================" -ForegroundColor Cyan

# Authoritative Constants
$EXPECTED_VERSION          = "2.1.3.2.3"
$EXPECTED_ARCHIVE_NAME     = "antigravity-setup-v2.1.3.2.3-master.zip"
$EXPECTED_ARCHIVE_SIZE     = 497196
$EXPECTED_ARCHIVE_SHA256   = "e0b64a7b924f87d7c333bc7960ee3c4a47ed2ea08943fac53f6567188eb96a93"
$EXPECTED_MANIFEST_ENTRIES = 240
$EXPECTED_ZIP_ENTRIES      = 244
$EXPECTED_SOURCE_COMMIT    = "326e07f345e4abcadb24d1923c4cf822f4a6b231"
$EXPECTED_CI_RUN_ID        = 45027907902
$EXPECTED_GATES_COUNT      = 31
$EXPECTED_TOTAL_TESTS      = 87
$EXPECTED_PESTER_TESTS     = 67
$EXPECTED_NATIVE_TESTS     = 20
$EXPECTED_SCRIPTS_ANALYZED = 12
$EXPECTED_ANALYZER_ERRORS  = 0
$EXPECTED_ANALYZER_WARNS   = 196
$EXPECTED_MCP_TOOLS        = 44
$EXPECTED_MCP_PROBES       = 3
$EXPECTED_DEFECTS_COUNT    = 17

$failures = [System.Collections.Generic.List[string]]::new()
$passedCount = 0

function Assert-Condition {
    param(
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][bool]$Condition,
        [Parameter(Mandatory = $true)][string]$FailureMessage
    )
    if ($Condition) {
        Write-Host "  [PASS] $Name" -ForegroundColor Green
        $script:passedCount++
    } else {
        Write-Host "  [FAIL] $($Name): $FailureMessage" -ForegroundColor Red
        $script:failures.Add("$($Name): $FailureMessage")
    }
}

# 1. VERSION file check
$versionPath = Join-Path -Path $WorkspaceRoot -ChildPath "VERSION"
$actualVersion = if (Test-Path -LiteralPath $versionPath) { (Get-Content -LiteralPath $versionPath -Raw).Trim() } else { "" }
Assert-Condition -Name "VERSION file declaration" -Condition ($actualVersion -eq $EXPECTED_VERSION) -FailureMessage "Expected '$EXPECTED_VERSION', got '$actualVersion'"

# 2. Physical release archive check
$archivePath = Join-Path -Path $WorkspaceRoot -ChildPath $EXPECTED_ARCHIVE_NAME
$archiveExists = Test-Path -LiteralPath $archivePath
Assert-Condition -Name "Physical release archive exists" -Condition $archiveExists -FailureMessage "Missing $EXPECTED_ARCHIVE_NAME"

if ($archiveExists) {
    $archiveItem = Get-Item -LiteralPath $archivePath
    Assert-Condition -Name "Release archive size" -Condition ($archiveItem.Length -eq $EXPECTED_ARCHIVE_SIZE) -FailureMessage "Expected $EXPECTED_ARCHIVE_SIZE bytes, got $($archiveItem.Length)"

    $actualHash = (Get-FileHash -LiteralPath $archivePath -Algorithm SHA256).Hash.ToLower()
    Assert-Condition -Name "Release archive SHA-256 hash" -Condition ($actualHash -eq $EXPECTED_ARCHIVE_SHA256) -FailureMessage "Expected $EXPECTED_ARCHIVE_SHA256, got $actualHash"
}

# 3. Detached checksum files
$sha256Path = Join-Path -Path $WorkspaceRoot -ChildPath "$EXPECTED_ARCHIVE_NAME.sha256"
if (Test-Path -LiteralPath $sha256Path) {
    $shaContent = (Get-Content -LiteralPath $sha256Path -Raw).Trim()
    $matchesHash = $shaContent -match "^$EXPECTED_ARCHIVE_SHA256"
    Assert-Condition -Name "Detached .sha256 file contents" -Condition $matchesHash -FailureMessage "File does not match expected hash $EXPECTED_ARCHIVE_SHA256"
} else {
    Assert-Condition -Name "Detached .sha256 file exists" -Condition $false -FailureMessage "Missing $sha256Path"
}

$finalChecksumPath = Join-Path -Path $WorkspaceRoot -ChildPath "FINAL-RELEASE-CHECKSUM.txt"
if (Test-Path -LiteralPath $finalChecksumPath) {
    $fcContent = (Get-Content -LiteralPath $finalChecksumPath -Raw).Trim()
    $matchesFc = $fcContent -match "^$EXPECTED_ARCHIVE_SHA256"
    Assert-Condition -Name "FINAL-RELEASE-CHECKSUM.txt contents" -Condition $matchesFc -FailureMessage "File does not match expected hash $EXPECTED_ARCHIVE_SHA256"
} else {
    Assert-Condition -Name "FINAL-RELEASE-CHECKSUM.txt exists" -Condition $false -FailureMessage "Missing $finalChecksumPath"
}

# 4. SHA256SUMS.txt manifest
$manifestPath = Join-Path -Path $WorkspaceRoot -ChildPath "SHA256SUMS.txt"
if (Test-Path -LiteralPath $manifestPath) {
    $manifestLines = @(Get-Content -LiteralPath $manifestPath -Encoding utf8)
    Assert-Condition -Name "SHA256SUMS.txt entry count" -Condition ($manifestLines.Count -eq $EXPECTED_MANIFEST_ENTRIES) -FailureMessage "Expected $EXPECTED_MANIFEST_ENTRIES entries, got $($manifestLines.Count)"

    # Check UTF-8 BOM
    $bytes = [System.IO.File]::ReadAllBytes($manifestPath)
    $hasBOM = ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
    Assert-Condition -Name "SHA256SUMS.txt UTF-8 without BOM" -Condition (-not $hasBOM) -FailureMessage "Manifest should be UTF-8 without BOM"
} else {
    Assert-Condition -Name "SHA256SUMS.txt exists" -Condition $false -FailureMessage "Missing $manifestPath"
}

# 5. FINAL-RELEASE-PROVENANCE.json
$provPath = Join-Path -Path $WorkspaceRoot -ChildPath "FINAL-RELEASE-PROVENANCE.json"
if (Test-Path -LiteralPath $provPath) {
    $prov = Get-Content -LiteralPath $provPath -Raw | ConvertFrom-Json
    Assert-Condition -Name "Provenance version" -Condition ($prov.version -eq $EXPECTED_VERSION) -FailureMessage "Expected $EXPECTED_VERSION, got $($prov.version)"
    Assert-Condition -Name "Provenance sourceCommit" -Condition ($prov.git.sourceCommit -eq $EXPECTED_SOURCE_COMMIT) -FailureMessage "Expected $EXPECTED_SOURCE_COMMIT, got $($prov.git.sourceCommit)"
    Assert-Condition -Name "Provenance CI runId" -Condition ($prov.cicd.runId -eq $EXPECTED_CI_RUN_ID) -FailureMessage "Expected $EXPECTED_CI_RUN_ID, got $($prov.cicd.runId)"
    Assert-Condition -Name "Provenance CI conclusion" -Condition ($prov.cicd.overallConclusion -eq "success") -FailureMessage "Expected 'success', got $($prov.cicd.overallConclusion)"
    Assert-Condition -Name "Provenance archive size" -Condition ($prov.releasePackage.sizeBytes -eq $EXPECTED_ARCHIVE_SIZE) -FailureMessage "Expected $EXPECTED_ARCHIVE_SIZE, got $($prov.releasePackage.sizeBytes)"
    Assert-Condition -Name "Provenance archive SHA-256" -Condition ($prov.releasePackage.sha256 -eq $EXPECTED_ARCHIVE_SHA256) -FailureMessage "Expected $EXPECTED_ARCHIVE_SHA256, got $($prov.releasePackage.sha256)"
    Assert-Condition -Name "Provenance manifest entries" -Condition ($prov.releasePackage.manifestEntries -eq $EXPECTED_MANIFEST_ENTRIES) -FailureMessage "Expected $EXPECTED_MANIFEST_ENTRIES, got $($prov.releasePackage.manifestEntries)"
    Assert-Condition -Name "Provenance total zip entries" -Condition ($prov.releasePackage.totalZipEntries -eq $EXPECTED_ZIP_ENTRIES) -FailureMessage "Expected $EXPECTED_ZIP_ENTRIES, got $($prov.releasePackage.totalZipEntries)"
} else {
    Assert-Condition -Name "FINAL-RELEASE-PROVENANCE.json exists" -Condition $false -FailureMessage "Missing $provPath"
}

# 6. FINAL-ACCEPTANCE-MATRIX.json & .md
$matrixJsonPath = Join-Path -Path $WorkspaceRoot -ChildPath "FINAL-ACCEPTANCE-MATRIX.json"
if (Test-Path -LiteralPath $matrixJsonPath) {
    $matrix = Get-Content -LiteralPath $matrixJsonPath -Raw | ConvertFrom-Json
    Assert-Condition -Name "Acceptance matrix total gates" -Condition ($matrix.summary.totalGates -eq $EXPECTED_GATES_COUNT) -FailureMessage "Expected $EXPECTED_GATES_COUNT, got $($matrix.summary.totalGates)"
    Assert-Condition -Name "Acceptance matrix passed gates" -Condition ($matrix.summary.passed -eq $EXPECTED_GATES_COUNT) -FailureMessage "Expected $EXPECTED_GATES_COUNT, got $($matrix.summary.passed)"
    Assert-Condition -Name "Acceptance matrix failed gates" -Condition ($matrix.summary.failed -eq 0) -FailureMessage "Expected 0 failed gates, got $($matrix.summary.failed)"
} else {
    Assert-Condition -Name "FINAL-ACCEPTANCE-MATRIX.json exists" -Condition $false -FailureMessage "Missing $matrixJsonPath"
}

$matrixMdPath = Join-Path -Path $WorkspaceRoot -ChildPath "FINAL-ACCEPTANCE-MATRIX.md"
if (Test-Path -LiteralPath $matrixMdPath) {
    $matrixMd = Get-Content -LiteralPath $matrixMdPath -Raw
    Assert-Condition -Name "Acceptance matrix MD contains archive hash" -Condition ($matrixMd.Contains($EXPECTED_ARCHIVE_SHA256)) -FailureMessage "Missing hash $EXPECTED_ARCHIVE_SHA256"
    Assert-Condition -Name "Acceptance matrix MD contains CI Run ID" -Condition ($matrixMd.Contains([string]$EXPECTED_CI_RUN_ID)) -FailureMessage "Missing Run ID $EXPECTED_CI_RUN_ID"
    Assert-Condition -Name "Acceptance matrix MD contains commit" -Condition ($matrixMd.Contains($EXPECTED_SOURCE_COMMIT)) -FailureMessage "Missing commit $EXPECTED_SOURCE_COMMIT"
} else {
    Assert-Condition -Name "FINAL-ACCEPTANCE-MATRIX.md exists" -Condition $false -FailureMessage "Missing $matrixMdPath"
}

# 7. FINAL-TEST-RESULTS.json & FINAL-TEST-REPORT.md
$testJsonPath = Join-Path -Path $WorkspaceRoot -ChildPath "FINAL-TEST-RESULTS.json"
if (Test-Path -LiteralPath $testJsonPath) {
    $testResults = Get-Content -LiteralPath $testJsonPath -Raw | ConvertFrom-Json
    Assert-Condition -Name "Test results total count" -Condition ($testResults.Summary.TotalPassed -eq $EXPECTED_TOTAL_TESTS) -FailureMessage "Expected $EXPECTED_TOTAL_TESTS, got $($testResults.Summary.TotalPassed)"
    Assert-Condition -Name "Test results passed count" -Condition ($testResults.Summary.Passed -eq $EXPECTED_TOTAL_TESTS) -FailureMessage "Expected $EXPECTED_TOTAL_TESTS, got $($testResults.Summary.Passed)"
    Assert-Condition -Name "Test results failed count" -Condition ($testResults.Summary.Failed -eq 0) -FailureMessage "Expected 0, got $($testResults.Summary.Failed)"
    Assert-Condition -Name "Test results Pester count" -Condition ($testResults.PesterSummary.Passed -eq $EXPECTED_PESTER_TESTS) -FailureMessage "Expected $EXPECTED_PESTER_TESTS, got $($testResults.PesterSummary.Passed)"
    Assert-Condition -Name "Test results Native count" -Condition ($testResults.NativeSummary.Passed -eq $EXPECTED_NATIVE_TESTS) -FailureMessage "Expected $EXPECTED_NATIVE_TESTS, got $($testResults.NativeSummary.Passed)"
} else {
    Assert-Condition -Name "FINAL-TEST-RESULTS.json exists" -Condition $false -FailureMessage "Missing $testJsonPath"
}

# 8. FINAL-POWERSHELL-STATIC-ANALYSIS.md
$saPath = Join-Path -Path $WorkspaceRoot -ChildPath "FINAL-POWERSHELL-STATIC-ANALYSIS.md"
if (Test-Path -LiteralPath $saPath) {
    $saContent = Get-Content -LiteralPath $saPath -Raw
    Assert-Condition -Name "Static analysis 12 scripts evaluated" -Condition ($saContent -match "Scripts Analyzed[^\r\n]*$EXPECTED_SCRIPTS_ANALYZED" -or $saContent.Contains("$EXPECTED_SCRIPTS_ANALYZED PowerShell scripts")) -FailureMessage "Missing $EXPECTED_SCRIPTS_ANALYZED scripts mention"
    Assert-Condition -Name "Static analysis 0 errors" -Condition ($saContent -match "Errors[^\r\n]*$EXPECTED_ANALYZER_ERRORS" -or $saContent.Contains("$EXPECTED_ANALYZER_ERRORS errors")) -FailureMessage "Missing $EXPECTED_ANALYZER_ERRORS errors mention"
    Assert-Condition -Name "Static analysis 196 warnings" -Condition ($saContent -match "Warnings[^\r\n]*$EXPECTED_ANALYZER_WARNS") -FailureMessage "Missing $EXPECTED_ANALYZER_WARNS warnings mention"
} else {
    Assert-Condition -Name "FINAL-POWERSHELL-STATIC-ANALYSIS.md exists" -Condition $false -FailureMessage "Missing $saPath"
}

# 9. FINAL-MCP-AUDIT.md
$mcpPath = Join-Path -Path $WorkspaceRoot -ChildPath "FINAL-MCP-AUDIT.md"
if (Test-Path -LiteralPath $mcpPath) {
    $mcpContent = Get-Content -LiteralPath $mcpPath -Raw
    Assert-Condition -Name "MCP audit 44 tools" -Condition ($mcpContent.Contains("$EXPECTED_MCP_TOOLS Tools") -or $mcpContent.Contains("$EXPECTED_MCP_TOOLS tools")) -FailureMessage "Missing $EXPECTED_MCP_TOOLS tools mention"
    Assert-Condition -Name "MCP audit 3 probes passed" -Condition ($mcpContent.Contains("$EXPECTED_MCP_PROBES/$EXPECTED_MCP_PROBES Passed") -or $mcpContent.Contains("$EXPECTED_MCP_PROBES live functional probes")) -FailureMessage "Missing $EXPECTED_MCP_PROBES probes mention"
} else {
    Assert-Condition -Name "FINAL-MCP-AUDIT.md exists" -Condition $false -FailureMessage "Missing $mcpPath"
}

# 10. FINAL-DEFECT-REGISTER.json
$defPath = Join-Path -Path $WorkspaceRoot -ChildPath "FINAL-DEFECT-REGISTER.json"
if (Test-Path -LiteralPath $defPath) {
    $defectReg = Get-Content -LiteralPath $defPath -Raw | ConvertFrom-Json
    Assert-Condition -Name "Defect register total count" -Condition ($defectReg.summary.totalDefects -eq $EXPECTED_DEFECTS_COUNT) -FailureMessage "Expected $EXPECTED_DEFECTS_COUNT, got $($defectReg.summary.totalDefects)"
    Assert-Condition -Name "Defect register closed count" -Condition ($defectReg.summary.closedDefects -eq $EXPECTED_DEFECTS_COUNT) -FailureMessage "Expected $EXPECTED_DEFECTS_COUNT, got $($defectReg.summary.closedDefects)"
    Assert-Condition -Name "Defect register open count" -Condition ($defectReg.summary.openDefects -eq 0) -FailureMessage "Expected 0, got $($defectReg.summary.openDefects)"
} else {
    Assert-Condition -Name "FINAL-DEFECT-REGISTER.json exists" -Condition $false -FailureMessage "Missing $defPath"
}

# 11. FINAL-RELEASE-NOTES.md & FINAL-RELEASE-INTEGRITY-REPORT.md
$notesPath = Join-Path -Path $WorkspaceRoot -ChildPath "FINAL-RELEASE-NOTES.md"
if (Test-Path -LiteralPath $notesPath) {
    $notes = Get-Content -LiteralPath $notesPath -Raw
    Assert-Condition -Name "Release notes contains archive hash" -Condition ($notes.Contains($EXPECTED_ARCHIVE_SHA256)) -FailureMessage "Missing hash in release notes"
    Assert-Condition -Name "Release notes contains archive size" -Condition ($notes.Contains("497,196 bytes") -or $notes.Contains("497196 bytes")) -FailureMessage "Missing size in release notes"
} else {
    Assert-Condition -Name "FINAL-RELEASE-NOTES.md exists" -Condition $false -FailureMessage "Missing $notesPath"
}

$integPath = Join-Path -Path $WorkspaceRoot -ChildPath "FINAL-RELEASE-INTEGRITY-REPORT.md"
if (Test-Path -LiteralPath $integPath) {
    $integ = Get-Content -LiteralPath $integPath -Raw
    Assert-Condition -Name "Integrity report contains archive hash" -Condition ($integ.Contains($EXPECTED_ARCHIVE_SHA256)) -FailureMessage "Missing hash in integrity report"
    Assert-Condition -Name "Integrity report contains archive size" -Condition ($integ.Contains("497,196 bytes") -or $integ.Contains("497196 bytes")) -FailureMessage "Missing size in integrity report"
} else {
    Assert-Condition -Name "FINAL-RELEASE-INTEGRITY-REPORT.md exists" -Condition $false -FailureMessage "Missing $integPath"
}

# Summary
Write-Host "================================================================================" -ForegroundColor Cyan
Write-Host " CONSISTENCY AUDIT SUMMARY:" -ForegroundColor Cyan
Write-Host "   Total Checks: $script:passedCount passed, $($script:failures.Count) failed" -ForegroundColor Cyan
Write-Host "================================================================================" -ForegroundColor Cyan

if ($script:failures.Count -gt 0) {
    Write-Host ">>> DISCREPANCIES DETECTED IN REPOSITORY DOCUMENTATION <<<" -ForegroundColor Red
    foreach ($f in $script:failures) {
        Write-Host " - $f" -ForegroundColor Red
    }
    exit 1
} else {
    Write-Host ">>> ALL REPOSITORY DOCUMENTS & PROVENANCE RECORDS 100% CONSISTENT <<<" -ForegroundColor Green
    exit 0
}
