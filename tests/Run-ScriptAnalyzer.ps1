# tests/Run-ScriptAnalyzer.ps1
# PSScriptAnalyzer Automated Execution & Audit Harness (V2.1.3.2.6 Master Edition)
<#
.SYNOPSIS
    Executes real PSScriptAnalyzer rules against all repository PowerShell scripts,
    enforcing zero mandatory errors and exporting machine-readable audit evidence.
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)][string]$TargetRoot = '',
    [Parameter(Mandatory = $false)][string]$OutputJson = ''
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

$ScriptRoot = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$repoRoot = if (-not [string]::IsNullOrWhiteSpace($TargetRoot)) {
    [System.IO.Path]::GetFullPath($TargetRoot)
} else {
    Split-Path $ScriptRoot -Parent
}

if ([string]::IsNullOrWhiteSpace($OutputJson)) {
    $OutputJson = Join-Path $repoRoot 'logs\psscriptanalyzer-results.json'
}

Write-Host "================================================================================" -ForegroundColor Cyan
Write-Host " PSSCRIPTANALYZER STATIC ANALYSIS & AUDIT HARNESS (V2.1.3.2.6)" -ForegroundColor Cyan
Write-Host " Target Root: $repoRoot" -ForegroundColor Cyan
Write-Host " Time:        $((Get-Date).ToUniversalTime().ToString('yyyy-MM-dd HH:mm:ss')) UTC" -ForegroundColor Cyan
Write-Host "================================================================================" -ForegroundColor Cyan

# 1. Verify PSScriptAnalyzer Module Availability
$psaModule = Get-Module -ListAvailable -Name PSScriptAnalyzer | Select-Object -First 1
if (-not $psaModule) {
    Write-Error "CRITICAL: PSScriptAnalyzer module is not installed or available on PSModulePath."
    exit 1
}

Import-Module -Name PSScriptAnalyzer -ErrorAction Stop

# 2. Discover Approved Release PowerShell Scripts (15 scripts per RELEASE-INVENTORY-POLICY.md)
$approvedScripts = @(
    '1-install-global.ps1',
    '2-apply-to-project.ps1',
    '3-uninstall.ps1',
    'verify-setup.ps1',
    'package-release.ps1',
    'tests\Run-Tests.ps1',
    'tests\Run-ScriptAnalyzer.ps1',
    'tests\Test-ReleaseIntegrity.ps1',
    'tests\Unit.Tests.ps1',
    'tests\Integration.Tests.ps1',
    'tests\Security.Tests.ps1',
    'tests\Run-AdversarialTests.ps1',
    'tests\ConsistencyValidator.Tests.ps1',
    'tests\Test-DocumentConsistency.ps1',
    'tests\Compatibility.Tests.ps1'
)

$psFiles = @()
foreach ($s in $approvedScripts) {
    $p = Join-Path $repoRoot $s
    if (Test-Path -LiteralPath $p) {
        $psFiles += Get-Item -LiteralPath $p
    }
}

Write-Host "[*] Discovered $($psFiles.Count) PowerShell scripts for analysis." -ForegroundColor Cyan

# 3. Execute Script Analyzer
$allFindings = [System.Collections.Generic.List[PSCustomObject]]::new()
$errorsCount = 0
$warningsCount = 0
$infoCount = 0

foreach ($file in $psFiles) {
    $relName = $file.FullName.Substring($repoRoot.Length).TrimStart('\', '/')
    $results = @(Invoke-ScriptAnalyzer -Path $file.FullName -ErrorAction SilentlyContinue)

    foreach ($r in $results) {
        $severityStr = $r.Severity.ToString()
        if ($severityStr -eq 'Error') { $errorsCount++ }
        elseif ($severityStr -eq 'Warning') { $warningsCount++ }
        else { $infoCount++ }

        $finding = [PSCustomObject]@{
            File        = $relName
            Line        = $r.Line
            Column      = $r.Column
            RuleName    = $r.RuleName
            Severity    = $severityStr
            Message     = $r.Message
            SuggestedCorrection = if ($r.SuggestedCorrections) { $r.SuggestedCorrections[0] } else { $null }
        }
        $allFindings.Add($finding)
    }
}

# 4. Group findings by rule and severity
$grouped = $allFindings | Group-Object Severity, RuleName | Select-Object Count, Name | Sort-Object Count -Descending

Write-Host "`n--- Analysis Results Summary ---" -ForegroundColor Cyan
foreach ($g in $grouped) {
    Write-Host "  $($g.Count) finding(s) under $($g.Name)" -ForegroundColor Yellow
}

Write-Host "`n================================================================================" -ForegroundColor Cyan
Write-Host " PSSCRIPTANALYZER EXECUTION SUMMARY:" -ForegroundColor Cyan
Write-Host "   Scripts Analyzed: $($psFiles.Count)"
Write-Host "   Total Findings:   $($allFindings.Count)"
Write-Host "   Errors:           $errorsCount" -ForegroundColor $(if ($errorsCount -eq 0) { 'Green' } else { 'Red' })
Write-Host "   Warnings:         $warningsCount" -ForegroundColor $(if ($warningsCount -eq 0) { 'Green' } else { 'Yellow' })
Write-Host "   Information:      $infoCount" -ForegroundColor Gray
Write-Host "================================================================================" -ForegroundColor Cyan

# 5. Export machine-readable evidence
$outDir = Split-Path $OutputJson -Parent
if ($outDir -and -not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir -Force | Out-Null }

$evidencePayload = [PSCustomObject]@{
    TimestampUtc      = (Get-Date).ToUniversalTime().ToString('o')
    PSScriptAnalyzer  = [PSCustomObject]@{
        Version = $psaModule.Version.ToString()
        Path    = $psaModule.Path
    }
    Summary           = [PSCustomObject]@{
        ScriptsAnalyzed = $psFiles.Count
        TotalFindings   = $allFindings.Count
        Errors          = $errorsCount
        Warnings        = $warningsCount
        Information     = $infoCount
        Status          = if ($errorsCount -eq 0) { 'PASS' } else { 'FAIL' }
    }
    Findings          = $allFindings
}

$json = $evidencePayload | ConvertTo-Json -Depth 6
[System.IO.File]::WriteAllText($OutputJson, $json, [System.Text.UTF8Encoding]::new($false))
Write-Host "Machine-readable analysis evidence saved to: $OutputJson" -ForegroundColor DarkCyan

if ($errorsCount -gt 0) {
    Write-Host ">>> PSSCRIPTANALYZER FAILED (Mandatory error violations found) <<<`n" -ForegroundColor Red
    exit 1
}

Write-Host ">>> PSSCRIPTANALYZER PASSED (Zero mandatory rule errors) <<<`n" -ForegroundColor Green
exit 0

