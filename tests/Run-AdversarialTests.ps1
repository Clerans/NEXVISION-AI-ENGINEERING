<#
.SYNOPSIS
    Cross-runtime runner for the 30 Adversarial Mutation & Dynamic Consistency Tests.
.DESCRIPTION
    Executes tests/ConsistencyValidator.Tests.ps1 using Pester across Windows PowerShell 5.1
    and PowerShell 7.x, capturing detailed test identities, telemetry, and writing a structured
    evidence JSON file.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$OutputFile = ''
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Definition }
$repoRoot = Split-Path $scriptDir -Parent
$testFile = Join-Path $scriptDir 'ConsistencyValidator.Tests.ps1'

$clrVersion = if ($PSVersionTable.ContainsKey('CLRVersion')) { $PSVersionTable.CLRVersion.ToString() } else { [System.Environment]::Version.ToString() }

if ([string]::IsNullOrWhiteSpace($OutputFile)) {
    $engineTag = if ($PSVersionTable.PSEdition -eq 'Core') { 'pwsh7' } else { 'ps51' }
    $OutputFile = Join-Path $repoRoot "logs\$engineTag-adversarial-test-evidence.json"
}

Write-Host "================================================================================" -ForegroundColor Cyan
Write-Host " ADVERSARIAL MUTATION TEST RUNNER" -ForegroundColor Cyan
Write-Host " Engine:  $($PSVersionTable.PSEdition) $($PSVersionTable.PSVersion) (CLR: $clrVersion)" -ForegroundColor Cyan
Write-Host " Harness: $testFile" -ForegroundColor Cyan
Write-Host " Output:  $OutputFile" -ForegroundColor Cyan
Write-Host " Time:    $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor Cyan
Write-Host "================================================================================" -ForegroundColor Cyan

if (-not (Get-Command Invoke-Pester -ErrorAction SilentlyContinue)) {
    Write-Error "CRITICAL: Pester module is not available in the current PowerShell session."
    exit 1
}

$startTime = (Get-Date).ToUniversalTime()
$pesterCmd = Get-Command Invoke-Pester -ErrorAction Stop
$invParams = @{ PassThru = $true }

if ($pesterCmd.Parameters.ContainsKey('Path')) {
    $invParams['Path'] = $testFile
} else {
    $invParams['Script'] = $testFile
}

$pResult = Invoke-Pester @invParams
$endTime = (Get-Date).ToUniversalTime()

$rawTests = if ($pResult.PSObject.Properties['TestResult']) {
    $pResult.TestResult
} elseif ($pResult.PSObject.Properties['Tests']) {
    $pResult.Tests
} else {
    @()
}

$testRecords = [System.Collections.Generic.List[PSCustomObject]]::new()
$passedCount = 0
$failedCount = 0
$skippedCount = 0
$idx = 1

foreach ($t in $rawTests) {
    $tName = if ($t.PSObject.Properties['Name']) { $t.Name } else { "Test-$idx" }
    $tResult = if ($t.PSObject.Properties['Result']) {
        $t.Result.ToString()
    } elseif ($t.PSObject.Properties['Passed'] -and $t.Passed) {
        'Passed'
    } else {
        'Failed'
    }

    $tDuration = if ($t.PSObject.Properties['Time']) {
        $t.Time.TotalMilliseconds
    } else {
        0.0
    }

    $tError = if ($t.PSObject.Properties['ErrorRecord'] -and $t.ErrorRecord) {
        $t.ErrorRecord.ToString()
    } else {
        ''
    }

    if ($tResult -eq 'Passed') { $passedCount++ }
    elseif ($tResult -eq 'Skipped') { $skippedCount++ }
    else { $failedCount++ }

    $testRecords.Add([PSCustomObject]@{
        Index         = $idx
        Name          = $tName
        Result        = $tResult
        DurationMs    = [Math]::Round($tDuration, 2)
        FailureReason = $tError
    })
    $idx++
}

$discoveredCount = $testRecords.Count
$executedCount = $passedCount + $failedCount + $skippedCount
$exitCode = if ($failedCount -eq 0 -and $discoveredCount -gt 0) { 0 } else { 1 }

$evidence = [PSCustomObject]@{
    ReportVersion   = "2.1.3.2.4"
    Runtime         = $PSVersionTable.PSVersion.ToString()
    PSEdition       = $PSVersionTable.PSEdition
    CLRVersion      = $clrVersion
    StartTimeUtc    = $startTime.ToString('o')
    EndTimeUtc      = $endTime.ToString('o')
    DurationSeconds = [Math]::Round(($endTime - $startTime).TotalSeconds, 2)
    Summary         = [PSCustomObject]@{
        Discovered = $discoveredCount
        Executed   = $executedCount
        Passed     = $passedCount
        Failed     = $failedCount
        Skipped    = $skippedCount
        PassRate   = if ($executedCount -gt 0) { "{0:P1}" -f ($passedCount / $executedCount) } else { "0%" }
        ExitCode   = $exitCode
        Status     = if ($exitCode -eq 0) { "PASS" } else { "FAIL" }
    }
    Tests           = $testRecords
}

$outParent = Split-Path $OutputFile -Parent
if ($outParent -and -not (Test-Path $outParent)) {
    New-Item -ItemType Directory -Path $outParent -Force | Out-Null
}

$json = $evidence | ConvertTo-Json -Depth 6
[System.IO.File]::WriteAllText($OutputFile, $json, [System.Text.UTF8Encoding]::new($false))

Write-Host "================================================================================" -ForegroundColor Cyan
Write-Host " EXECUTION SUMMARY:" -ForegroundColor Cyan
Write-Host "   Discovered: $discoveredCount" -ForegroundColor Cyan
Write-Host "   Executed:   $executedCount" -ForegroundColor Cyan
Write-Host "   Passed:     $passedCount" -ForegroundColor Green
Write-Host "   Failed:     $failedCount" -ForegroundColor $(if ($failedCount -gt 0) { 'Red' } else { 'Green' })
Write-Host "   Skipped:    $skippedCount" -ForegroundColor $(if ($skippedCount -gt 0) { 'Yellow' } else { 'Green' })
Write-Host "   Exit Code:  $exitCode" -ForegroundColor $(if ($exitCode -eq 0) { 'Green' } else { 'Red' })
Write-Host "   Saved To:   $OutputFile" -ForegroundColor Cyan
Write-Host "================================================================================" -ForegroundColor Cyan

if ($exitCode -eq 0) {
    Write-Host ">>> ALL $discoveredCount ADVERSARIAL MUTATION TESTS PASSED <<<`n" -ForegroundColor Green
} else {
    Write-Host ">>> ADVERSARIAL MUTATION TESTS FAILED <<<`n" -ForegroundColor Red
}

exit $exitCode

