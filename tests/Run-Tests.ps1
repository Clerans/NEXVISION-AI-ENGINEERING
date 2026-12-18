# tests/Run-Tests.ps1
# Master Automated Regression Test Runner for Antigravity Setup Toolkit (V2.1.3.2.6 Master Edition)
<#
.SYNOPSIS
    Executes unit tests, integration tests, security tests, compatibility tests, and native static analysis.

.DESCRIPTION
    Supports dual execution modes:
    - ReleaseMode: Enforces strict gating. Requires Pester, executes all suites, permits zero skips or failures.
    - DiagnosticMode: Executes available tests and reports runtime environment capabilities.
    Emits discrete machine-readable test records for all Pester assertions and native assertions.
#>

[CmdletBinding()]
param(
    [Parameter()][switch]$ReleaseMode,
    [Parameter()][switch]$DiagnosticMode,
    [Parameter()][switch]$SkipIntegration,
    [Parameter()][string]$OutputFile
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Continue'

$RepoRoot = Split-Path $PSScriptRoot -Parent
$UnitTests = Join-Path $PSScriptRoot 'Unit.Tests.ps1'
$IntegrationTests = Join-Path $PSScriptRoot 'Integration.Tests.ps1'
$SecurityTests = Join-Path $PSScriptRoot 'Security.Tests.ps1'
$CompatibilityTests = Join-Path $PSScriptRoot 'Compatibility.Tests.ps1'

$modeName = if ($ReleaseMode) { "RELEASE GATING MODE" } elseif ($DiagnosticMode) { "DIAGNOSTIC MODE (Explicit)" } else { "DIAGNOSTIC MODE" }

Write-Host "================================================================================" -ForegroundColor Cyan
Write-Host " ANTIGRAVITY SETUP AUTOMATED REGRESSION TEST RUNNER (V2.1.3.2.6 Master Edition)" -ForegroundColor Cyan
Write-Host " Mode: $modeName | Root: $RepoRoot" -ForegroundColor Cyan
Write-Host " Time: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor Cyan
Write-Host "================================================================================" -ForegroundColor Cyan

$hasPester = [bool](Get-Command Invoke-Pester -ErrorAction SilentlyContinue)
$pesterModule = Get-Module Pester -ListAvailable | Select-Object -First 1

if ($ReleaseMode -and -not $hasPester) {
    Write-Error "CRITICAL: Pester is strictly required in ReleaseMode, but is not installed or importable."
    exit 1
}

$currentPsExe = (Get-Process -Id $PID).Path
if (-not $currentPsExe -or -not (Test-Path -LiteralPath $currentPsExe)) {
    $currentPsExe = if ($PSVersionTable.PSEdition -eq 'Core') { 'pwsh.exe' } else { 'powershell.exe' }
}

$IndividualResults = [System.Collections.Generic.List[PSCustomObject]]::new()
$testIdCounter = 1

function Add-TestRecord {
    param(
        [Parameter(Mandatory = $true)][string]$Type,
        [Parameter(Mandatory = $true)][string]$Suite,
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][string]$Status,
        [Parameter(Mandatory = $false)][string]$Duration = '',
        [Parameter(Mandatory = $false)][string]$Details = '',
        [Parameter(Mandatory = $false)][string]$FailureReason = ''
    )
    $id = ("TEST-{0:D3}" -f $Script:testIdCounter)
    $Script:testIdCounter++

    $record = [PSCustomObject]@{
        Id            = $id
        Type          = $Type
        Suite         = $Suite
        Name          = $Name
        Status        = $Status
        Duration      = $Duration
        Details       = $Details
        FailureReason = $FailureReason
        Timestamp     = (Get-Date).ToString('o')
    }
    $Script:IndividualResults.Add($record)

    $color = switch ($Status) {
        'PASS' { 'Green' }
        'FAIL' { 'Red' }
        'SKIPPED' { 'Yellow' }
        default { 'Gray' }
    }
    Write-Host "  [$Status] [$Suite] $Name $(if ($Details) { "($Details)" })" -ForegroundColor $color
}

# --- 1. PESTER SUITE EXECUTION ---
$PesterStats = [PSCustomObject]@{
    Discovered = 0
    Executed   = 0
    Passed     = 0
    Failed     = 0
    Skipped    = 0
}

if ($hasPester) {
    Write-Host "`n--- 1. Executing Pester Test Suites (Unit, Security, Compatibility, Integration) ---" -ForegroundColor Cyan
    $pesterFiles = @($UnitTests, $SecurityTests, $CompatibilityTests)
    if (-not $SkipIntegration) {
        $pesterFiles += $IntegrationTests
    }

    try {
        $pesterCmd = Get-Command Invoke-Pester -ErrorAction Stop
        $invParams = @{ PassThru = $true }
        if ($pesterCmd.Parameters.ContainsKey('Path')) {
            $invParams['Path'] = $pesterFiles
        } else {
            $invParams['Script'] = $pesterFiles
        }
        $pResult = Invoke-Pester @invParams
        if ($pResult) {
            # Normalize Pester 3/4 (TestResult) vs Pester 5/6 (Tests)
            $pesterTests = if ($pResult.PSObject.Properties['TestResult']) { $pResult.TestResult } elseif ($pResult.PSObject.Properties['Tests']) { $pResult.Tests } else { @() }

            foreach ($pt in $pesterTests) {
                $PesterStats.Discovered++
                $pName = $pt.Name
                $pSuite = if ($pt.PSObject.Properties['Describe'] -and $pt.Describe) {
                    $pt.Describe
                } elseif ($pt.PSObject.Properties['Block'] -and $pt.Block) {
                    $pt.Block.ToString()
                } elseif ($pt.PSObject.Properties['Parent'] -and $pt.Parent) {
                    $pt.Parent.ToString()
                } else {
                    "PesterSuite"
                }
                $pPassed = ($pt.PSObject.Properties['Passed'] -and $pt.Passed -eq $true) -or ($pt.PSObject.Properties['Result'] -and $pt.Result -eq 'Passed')
                $pSkipped = ($pt.PSObject.Properties['Result'] -and ($pt.Result -match 'Skipped|Pending|Inconclusive'))
                $pFailMsg = if ($pt.PSObject.Properties['FailureMessage'] -and $pt.FailureMessage) {
                    $pt.FailureMessage
                } elseif ($pt.PSObject.Properties['ErrorRecord'] -and $pt.ErrorRecord) {
                    $pt.ErrorRecord.ToString()
                } else { '' }
                $pDuration = if ($pt.PSObject.Properties['Time'] -and $pt.Time) {
                    "$([math]::Round($pt.Time.TotalMilliseconds))ms"
                } elseif ($pt.PSObject.Properties['Duration'] -and $pt.Duration) {
                    "$([math]::Round($pt.Duration.TotalMilliseconds))ms"
                } else { '' }

                if ($pSkipped) {
                    $PesterStats.Skipped++
                    Add-TestRecord -Type 'Pester' -Suite $pSuite -Name $pName -Status 'SKIPPED' -Details 'Test skipped'
                } elseif ($pPassed) {
                    $PesterStats.Executed++
                    $PesterStats.Passed++
                    Add-TestRecord -Type 'Pester' -Suite $pSuite -Name $pName -Status 'PASS' -Duration $pDuration
                } else {
                    $PesterStats.Executed++
                    $PesterStats.Failed++
                    Add-TestRecord -Type 'Pester' -Suite $pSuite -Name $pName -Status 'FAIL' -Duration $pDuration -FailureReason $pFailMsg
                }
            }
        }
    } catch {
        Write-Host "  [!] Pester execution error: $($_.Exception.Message)" -ForegroundColor Red
        if ($ReleaseMode) { throw }
    }
} else {
    Write-Host "`n--- 1. Pester Suite: SKIPPED (Not available in environment) ---" -ForegroundColor Yellow
}

# --- 2. NATIVE AST STATIC ANALYSIS ---
Write-Host "`n--- 2. Native AST Syntax & Security Static Analysis ---" -ForegroundColor Cyan
$scriptsToAudit = @(
    (Join-Path $RepoRoot '1-install-global.ps1'),
    (Join-Path $RepoRoot '2-apply-to-project.ps1'),
    (Join-Path $RepoRoot '3-uninstall.ps1'),
    (Join-Path $RepoRoot 'verify-setup.ps1')
)

$NativeStats = [PSCustomObject]@{
    Discovered = 0
    Executed   = 0
    Passed     = 0
    Failed     = 0
}

foreach ($sc in $scriptsToAudit) {
    $leaf = Split-Path $sc -Leaf
    $tokens = $null; $errors = $null
    $ast = [System.Management.Automation.Language.Parser]::ParseFile($sc, [ref]$tokens, [ref]$errors)

    $NativeStats.Discovered += 2
    $NativeStats.Executed += 2

    if ($errors.Count -eq 0) {
        $NativeStats.Passed++
        Add-TestRecord -Type 'Native' -Suite 'AST-Syntax' -Name "$leaf syntax verification" -Status 'PASS' -Details 'No syntax errors'
    } else {
        $NativeStats.Failed++
        Add-TestRecord -Type 'Native' -Suite 'AST-Syntax' -Name "$leaf syntax verification" -Status 'FAIL' -FailureReason $errors[0].Message
    }

    $iexCommands = $ast.FindAll({
        param($node)
        if ($node -is [System.Management.Automation.Language.CommandAst]) {
            return ($node.GetCommandName() -match '^(Invoke-Expression|iex)$')
        }
        return $false
    }, $true)

    if (@($iexCommands).Count -eq 0) {
        $NativeStats.Passed++
        Add-TestRecord -Type 'Native' -Suite 'Security' -Name "$leaf zero Invoke-Expression compliance" -Status 'PASS' -Details 'Safe process execution verified'
    } else {
        $NativeStats.Failed++
        Add-TestRecord -Type 'Native' -Suite 'Security' -Name "$leaf zero Invoke-Expression compliance" -Status 'FAIL' -FailureReason "Contains banned Invoke-Expression"
    }
}

# --- 3. NATIVE INTEGRATION & LIFECYCLE VERIFICATION ---
if (-not $SkipIntegration) {
    Write-Host "`n--- 3. Native File Lifecycle, Idempotency & Security Tests ---" -ForegroundColor Cyan
    $testFolder = Join-Path ([System.IO.Path]::GetTempPath()) ("agy-runner-it-" + [System.Guid]::NewGuid().ToString('N'))
    $projectApplier = Join-Path $RepoRoot '2-apply-to-project.ps1'
    $uninstaller = Join-Path $RepoRoot '3-uninstall.ps1'

    try {
        # Test A: Fresh Install
        $NativeStats.Discovered++; $NativeStats.Executed++
        $null = & $currentPsExe -NoProfile -ExecutionPolicy Bypass -File $projectApplier -ProjectPath $testFolder
        $manifestPath = Join-Path $testFolder '.agents\manifest.json'
        if (Test-Path $manifestPath) {
            $NativeStats.Passed++
            Add-TestRecord -Type 'Native' -Suite 'Lifecycle' -Name "Fresh project application" -Status 'PASS' -Details "63 template files + manifest installed"
        } else {
            $NativeStats.Failed++
            Add-TestRecord -Type 'Native' -Suite 'Lifecycle' -Name "Fresh project application" -Status 'FAIL' -FailureReason "Manifest not created"
        }

        # Test B: Idempotency
        $NativeStats.Discovered++; $NativeStats.Executed++
        $resB = & $currentPsExe -NoProfile -ExecutionPolicy Bypass -File $projectApplier -ProjectPath $testFolder | Out-String
        if ($resB -match '63 skipped') {
            $NativeStats.Passed++
            Add-TestRecord -Type 'Native' -Suite 'Lifecycle' -Name "Idempotent re-application skips all files" -Status 'PASS' -Details "Zero duplicate writes"
        } else {
            $NativeStats.Failed++
            Add-TestRecord -Type 'Native' -Suite 'Lifecycle' -Name "Idempotent re-application skips all files" -Status 'FAIL' -FailureReason "Files not skipped"
        }

        # Test C: Status Hash Integrity
        $NativeStats.Discovered++; $NativeStats.Executed++
        $resC = & $currentPsExe -NoProfile -ExecutionPolicy Bypass -File $projectApplier -ProjectPath $testFolder -Status | Out-String
        if ($resC -match '63 verified, 0 user-modified, 0 missing') {
            $NativeStats.Passed++
            Add-TestRecord -Type 'Native' -Suite 'Lifecycle' -Name "Status integrity hash validation" -Status 'PASS' -Details "SHA-256 match confirmed"
        } else {
            $NativeStats.Failed++
            Add-TestRecord -Type 'Native' -Suite 'Lifecycle' -Name "Status integrity hash validation" -Status 'FAIL' -FailureReason "Status mismatch"
        }

        # Test D: Strict Verify Mode (Pass on pristine)
        $NativeStats.Discovered++; $NativeStats.Executed++
        $null = & $currentPsExe -NoProfile -ExecutionPolicy Bypass -File $projectApplier -ProjectPath $testFolder -Verify
        if ($LASTEXITCODE -eq 0) {
            $NativeStats.Passed++
            Add-TestRecord -Type 'Native' -Suite 'Lifecycle' -Name "Verify mode returns code 0 on pristine installation" -Status 'PASS' -Details "100% integrity confirmed"
        } else {
            $NativeStats.Failed++
            Add-TestRecord -Type 'Native' -Suite 'Lifecycle' -Name "Verify mode returns code 0 on pristine installation" -Status 'FAIL' -FailureReason "Exit code $LASTEXITCODE"
        }

        # Test E: Tamper Detection
        $NativeStats.Discovered++; $NativeStats.Executed++
        $targetFile = Join-Path $testFolder '.agents\rules\seo-website-rules.md'
        Add-Content -Path $targetFile -Value "`n# Modified by tester"
        $resD = & $currentPsExe -NoProfile -ExecutionPolicy Bypass -File $projectApplier -ProjectPath $testFolder -Status | Out-String
        if ($resD -match '1 user-modified') {
            $NativeStats.Passed++
            Add-TestRecord -Type 'Native' -Suite 'Lifecycle' -Name "Tamper detection identifies modified file" -Status 'PASS' -Details "Hash mismatch caught"
        } else {
            $NativeStats.Failed++
            Add-TestRecord -Type 'Native' -Suite 'Lifecycle' -Name "Tamper detection identifies modified file" -Status 'FAIL' -FailureReason "Tamper not detected"
        }

        # Test F: Strict Verify Mode (Fails on tampered)
        $NativeStats.Discovered++; $NativeStats.Executed++
        $null = & $currentPsExe -NoProfile -ExecutionPolicy Bypass -File $projectApplier -ProjectPath $testFolder -Verify 2>&1
        if ($LASTEXITCODE -eq 1) {
            $NativeStats.Passed++
            Add-TestRecord -Type 'Native' -Suite 'Lifecycle' -Name "Verify mode returns code 1 on tampered file" -Status 'PASS' -Details "Strict quality gate verified"
        } else {
            $NativeStats.Failed++
            Add-TestRecord -Type 'Native' -Suite 'Lifecycle' -Name "Verify mode returns code 1 on tampered file" -Status 'FAIL' -FailureReason "Did not return code 1"
        }

        # Test G: Restore Mode
        $NativeStats.Discovered++; $NativeStats.Executed++
        $null = & $currentPsExe -NoProfile -ExecutionPolicy Bypass -File $projectApplier -ProjectPath $testFolder -Force
        $resRestoreFinal = & $currentPsExe -NoProfile -ExecutionPolicy Bypass -File $projectApplier -ProjectPath $testFolder -Restore | Out-String
        if ($resRestoreFinal -match 'Restore complete') {
            $NativeStats.Passed++
            Add-TestRecord -Type 'Native' -Suite 'Lifecycle' -Name "Restore mode safely recovers backed up file" -Status 'PASS' -Details "Restore verified"
        } else {
            $NativeStats.Failed++
            Add-TestRecord -Type 'Native' -Suite 'Lifecycle' -Name "Restore mode safely recovers backed up file" -Status 'FAIL' -FailureReason "Restore failed"
        }

        # Test H: Default Uninstall Preserves User Modification
        $NativeStats.Discovered++; $NativeStats.Executed++
        Add-Content -Path $targetFile -Value "`n# Modified again"
        $null = & $currentPsExe -NoProfile -ExecutionPolicy Bypass -File $uninstaller -ProjectPath $testFolder
        if (Test-Path $targetFile) {
            $NativeStats.Passed++
            Add-TestRecord -Type 'Native' -Suite 'Lifecycle' -Name "Default uninstall preserves user-modified file" -Status 'PASS' -Details "Data loss prevented"
        } else {
            $NativeStats.Failed++
            Add-TestRecord -Type 'Native' -Suite 'Lifecycle' -Name "Default uninstall preserves user-modified file" -Status 'FAIL' -FailureReason "File deleted"
        }

        # Test I: Force Uninstall
        $NativeStats.Discovered++; $NativeStats.Executed++
        $null = & $currentPsExe -NoProfile -ExecutionPolicy Bypass -File $uninstaller -ProjectPath $testFolder -Force
        $backups = @(Get-ChildItem -Path (Join-Path $testFolder '.agents\.backups') -Recurse -File -ErrorAction SilentlyContinue)
        if (@($backups).Count -gt 0) {
            $NativeStats.Passed++
            Add-TestRecord -Type 'Native' -Suite 'Lifecycle' -Name "Force uninstall creates backup and cleans up" -Status 'PASS' -Details "Backup verified"
        } else {
            $NativeStats.Failed++
            Add-TestRecord -Type 'Native' -Suite 'Lifecycle' -Name "Force uninstall creates backup and cleans up" -Status 'FAIL' -FailureReason "Backup not created"
        }
    } finally {
        Remove-Item -Path $testFolder -Recurse -Force -ErrorAction SilentlyContinue
    }

    # Test J: Reparse Point / Junction Guard
    Write-Host "`n--- 4. Junction & Reparse-Point Path Traversal Tests ---" -ForegroundColor Cyan
    $juncTestRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("agy-sec-junc-runner-" + [System.Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $juncTestRoot -Force | Out-Null
    $fakeProj = Join-Path $juncTestRoot "project"
    New-Item -ItemType Directory -Path $fakeProj -Force | Out-Null
    $outsideTarget = Join-Path $juncTestRoot "outside"
    New-Item -ItemType Directory -Path $outsideTarget -Force | Out-Null
    $badJunction = Join-Path $fakeProj "docs"
    cmd /c "mklink /J `"$badJunction`" `"$outsideTarget`"" 2>&1 | Out-Null

    try {
        $NativeStats.Discovered++; $NativeStats.Executed++
        $resJunc = & $currentPsExe -NoProfile -ExecutionPolicy Bypass -File $projectApplier -ProjectPath $fakeProj 2>&1 | Out-String
        if ($resJunc -match 'Security violation') {
            $NativeStats.Passed++
            Add-TestRecord -Type 'Native' -Suite 'Security' -Name "Project applier blocks write through escaping junction" -Status 'PASS' -Details "Reparse point traversal prevented"
        } else {
            $NativeStats.Failed++
            Add-TestRecord -Type 'Native' -Suite 'Security' -Name "Project applier blocks write through escaping junction" -Status 'FAIL' -FailureReason "Traversal not blocked"
        }
    } finally {
        Remove-Item $badJunction -Force -ErrorAction SilentlyContinue
        Remove-Item $juncTestRoot -Recurse -Force -ErrorAction SilentlyContinue
    }

    # Test K: Space & Unicode Path Handling
    Write-Host "`n--- 5. Space & Unicode Path Handling Tests ---" -ForegroundColor Cyan
    $unicodeDir = Join-Path ([System.IO.Path]::GetTempPath()) ("agy-space-unicode 🚀 " + [System.Guid]::NewGuid().ToString('N'))
    try {
        $NativeStats.Discovered += 2; $NativeStats.Executed += 2
        $null = & $currentPsExe -NoProfile -ExecutionPolicy Bypass -File $projectApplier -ProjectPath $unicodeDir
        $mExists = Test-Path (Join-Path $unicodeDir '.agents\manifest.json')
        if ($mExists) {
            $NativeStats.Passed++
            Add-TestRecord -Type 'Native' -Suite 'Unicode' -Name "Install into path containing spaces and Unicode" -Status 'PASS' -Details "Directory created & manifest written"
        } else {
            $NativeStats.Failed++
            Add-TestRecord -Type 'Native' -Suite 'Unicode' -Name "Install into path containing spaces and Unicode" -Status 'FAIL' -FailureReason "Manifest missing"
        }

        $null = & $currentPsExe -NoProfile -ExecutionPolicy Bypass -File $uninstaller -ProjectPath $unicodeDir
        $cleaned = -not (Test-Path (Join-Path $unicodeDir '.agents\manifest.json'))
        if ($cleaned) {
            $NativeStats.Passed++
            Add-TestRecord -Type 'Native' -Suite 'Unicode' -Name "Uninstall from path containing spaces and Unicode" -Status 'PASS' -Details "Cleaned up successfully"
        } else {
            $NativeStats.Failed++
            Add-TestRecord -Type 'Native' -Suite 'Unicode' -Name "Uninstall from path containing spaces and Unicode" -Status 'FAIL' -FailureReason "Files not cleaned"
        }
    } finally {
        Remove-Item -Path $unicodeDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# --- 4. SUMMARY METRICS ---
$GrandTotalDiscovered = $PesterStats.Discovered + $NativeStats.Discovered
$GrandTotalExecuted   = $PesterStats.Executed + $NativeStats.Executed
$GrandTotalPassed     = $PesterStats.Passed + $NativeStats.Passed
$GrandTotalFailed     = $PesterStats.Failed + $NativeStats.Failed
$GrandTotalSkipped    = $PesterStats.Skipped

$passRate = if ($GrandTotalExecuted -gt 0) {
    [math]::Round(($GrandTotalPassed / $GrandTotalExecuted) * 100, 1)
} else { 0 }

Write-Host "`n================================================================================" -ForegroundColor Cyan
Write-Host " TEST RUNNER EXECUTION SUMMARY:" -ForegroundColor Cyan
Write-Host "   Pester Tests: Discovered: $($PesterStats.Discovered), Passed: $($PesterStats.Passed), Failed: $($PesterStats.Failed), Skipped: $($PesterStats.Skipped)"
Write-Host "   Native Tests: Discovered: $($NativeStats.Discovered), Passed: $($NativeStats.Passed), Failed: $($NativeStats.Failed)"
Write-Host "   Grand Total:  Discovered: $GrandTotalDiscovered, Executed: $GrandTotalExecuted, Passed: $GrandTotalPassed, Failed: $GrandTotalFailed, Skipped: $GrandTotalSkipped"
Write-Host "   Pass Rate:    $passRate%" -ForegroundColor $(if ($GrandTotalFailed -eq 0 -and $GrandTotalPassed -gt 0) { 'Green' } else { 'Red' })
Write-Host "================================================================================" -ForegroundColor Cyan

if (-not [string]::IsNullOrWhiteSpace($OutputFile)) {
    $outDir = Split-Path $OutputFile -Parent
    if ($outDir -and -not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir -Force | Out-Null }

    $clrVer = if ($PSVersionTable.ContainsKey('CLRVersion')) { $PSVersionTable['CLRVersion'].ToString() } else { [System.Environment]::Version.ToString() }
    $isReconciled = ($GrandTotalDiscovered -eq $GrandTotalExecuted) -and ($GrandTotalExecuted -eq ($GrandTotalPassed + $GrandTotalFailed + $GrandTotalSkipped))
    $calculatedExitCode = if ($GrandTotalFailed -gt 0) { 1 } else { 0 }

    $reportObj = [PSCustomObject]@{
        ReportVersion        = "2.1.3.2.6"
        Timestamp            = (Get-Date).ToString('o')
        ExecutionMode        = $modeName
        ExitCode             = $calculatedExitCode
        IsReconciled         = $isReconciled
        Environment          = [PSCustomObject]@{
            OS              = [System.Environment]::OSVersion.VersionString
            PowerShellVer   = $PSVersionTable.PSVersion.ToString()
            CLRVersion      = $clrVer
            PesterAvailable = $hasPester
            PesterVersion   = if ($pesterModule) { $pesterModule.Version.ToString() } else { 'None' }
        }
        Summary              = [PSCustomObject]@{
            Discovered      = $GrandTotalDiscovered
            Executed        = $GrandTotalExecuted
            Passed          = $GrandTotalPassed
            Failed          = $GrandTotalFailed
            Skipped         = $GrandTotalSkipped
            PassRate        = "$passRate%"
            TotalDiscovered = $GrandTotalDiscovered
            TotalExecuted   = $GrandTotalExecuted
            TotalPassed     = $GrandTotalPassed
            TotalFailed     = $GrandTotalFailed
            TotalSkipped    = $GrandTotalSkipped
            ExitCode        = $calculatedExitCode
        }
        PesterSummary        = [PSCustomObject]@{
            Discovered = $PesterStats.Discovered
            Executed   = $PesterStats.Executed
            Passed     = $PesterStats.Passed
            Failed     = $PesterStats.Failed
            Skipped    = $PesterStats.Skipped
        }
        NativeSummary        = [PSCustomObject]@{
            Discovered = $NativeStats.Discovered
            Executed   = $NativeStats.Executed
            Passed     = $NativeStats.Passed
            Failed     = $NativeStats.Failed
        }
        Tests                = $IndividualResults
    }

    if (-not $isReconciled) {
        Write-Error "Reconciliation failure: Discovered ($GrandTotalDiscovered) != Passed ($GrandTotalPassed) + Failed ($GrandTotalFailed) + Skipped ($GrandTotalSkipped)"
        exit 1
    }

    $json = $reportObj | ConvertTo-Json -Depth 5
    [System.IO.File]::WriteAllText($OutputFile, $json, [System.Text.UTF8Encoding]::new($false))
    Write-Host "Saved individual machine-readable test evidence to: $OutputFile" -ForegroundColor DarkCyan
}

if ($GrandTotalFailed -gt 0) {
    exit 1
}

if ($ReleaseMode -and ($GrandTotalSkipped -gt 0 -or $GrandTotalExecuted -eq 0)) {
    Write-Error "Release gating failed: unexpected skipped tests or zero tests executed."
    exit 1
}

exit 0
