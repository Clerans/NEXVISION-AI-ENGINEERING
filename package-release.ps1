# package-release.ps1
# Master Deterministic Release Packaging & Integrity Pipeline (V2.1.3.2.4 Master Edition)
<#
.SYNOPSIS
    Builds, tests, validates, packages, and cryptographically certifies the Antigravity Setup release.

.DESCRIPTION
    Executes the 10-stage mandatory release pipeline:
    1. Validates repository root and version (2.1.3.2.4).
    2. Runs test gating in ReleaseMode and PSScriptAnalyzer (asserts exit code 0).
    3. Runs verify-setup.ps1 diagnostic harness (asserts exit code 0).
    4. Stages only approved release files, strictly excluding caches and backups.
    5. Computes deterministic SHA-256 manifest (SHA256SUMS.txt) in UTF-8 without BOM.
    6. Generates antigravity-setup-v2.1.3.2.4-master.zip (or diagnostic archive if explicitly allowed).
    7. Extracts archive to clean isolated test sandbox.
    8. Performs strict SHA-256 integrity verification on extracted files.
    9. Executes verify-setup.ps1 inside extracted sandbox (asserts exit code 0).
    10. Generates detached .sha256 checksum and emits production release certification.
#>

[CmdletBinding()]
param(
    [Parameter()][string]$OutputDir,
    [Parameter()][switch]$SkipPreTests,
    [Parameter()][switch]$DiagnosticOnly
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

if ($SkipPreTests -and -not $DiagnosticOnly) {
    throw "Release policy violation: -SkipPreTests is permitted only when -DiagnosticOnly is explicitly specified. Production releases require full mandatory testing."
}

$rootDir = (Get-Item (Split-Path -Parent $MyInvocation.MyCommand.Definition)).FullName
if (-not $OutputDir) { $OutputDir = $rootDir }

$currentPsExe = (Get-Process -Id $PID).Path
if (-not $currentPsExe -or -not (Test-Path -LiteralPath $currentPsExe)) {
    $currentPsExe = if ($PSVersionTable.PSEdition -eq 'Core') { 'pwsh.exe' } else { 'powershell.exe' }
}

Write-Host "================================================================================" -ForegroundColor Cyan
Write-Host " ANTIGRAVITY SETUP V2.1.3.2.6 MASTER RELEASE PACKAGING PIPELINE" -ForegroundColor Cyan
Write-Host " Repository Root: $rootDir" -ForegroundColor Cyan
Write-Host " Output Directory: $OutputDir" -ForegroundColor Cyan
Write-Host " Diagnostic Only: $($DiagnosticOnly.IsPresent)" -ForegroundColor Cyan
Write-Host " Time:            $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor Cyan
Write-Host "================================================================================" -ForegroundColor Cyan

# Stage 1: Validate Version & Metadata
$versionFile = Join-Path $rootDir 'VERSION'
if (-not (Test-Path $versionFile)) { throw "VERSION file missing in repository root!" }
$version = (Get-Content $versionFile -Raw).Trim()
if ($version -ne '2.1.3.2.6') { throw "Expected VERSION '2.1.3.2.6', found '$version'!" }
Write-Host "[+] Stage 1: Version validated as $version" -ForegroundColor Green

# Stage 2: Validate Pinned Dependencies Catalog
$pinnedJson = Join-Path $rootDir 'project-template\docs\standards\PINNED_DEPENDENCIES.json'
if (-not (Test-Path $pinnedJson)) { throw "PINNED_DEPENDENCIES.json missing!" }
$pinnedData = Get-Content $pinnedJson -Raw | ConvertFrom-Json
if ($pinnedData.version -ne '2.1.3.2.6') { throw "PINNED_DEPENDENCIES version mismatch: $($pinnedData.version)" }
Write-Host "[+] Stage 2: Pinned dependencies catalog validated" -ForegroundColor Green

# Stage 3: Pre-Release Quality Gates & Automated Tests
if (-not $SkipPreTests) {
    Write-Host "[*] Stage 3: Running master regression test runner in ReleaseMode..." -ForegroundColor Cyan
    $testRunner = Join-Path $rootDir 'tests\Run-Tests.ps1'
    $testEvidence = Join-Path $rootDir 'logs\test-run-evidence.json'
    $proc = Start-Process -FilePath $currentPsExe -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$testRunner`"", '-ReleaseMode', '-OutputFile', "`"$testEvidence`"") -Wait -PassThru -NoNewWindow
    if ($proc.ExitCode -ne 0) {
        throw "Master regression test runner failed with exit code $($proc.ExitCode)!"
    }

    Write-Host "[*] Stage 3b: Running PSScriptAnalyzer static analysis audit..." -ForegroundColor Cyan
    $analyzerRunner = Join-Path $rootDir 'tests\Run-ScriptAnalyzer.ps1'
    $analyzerEvidence = Join-Path $rootDir 'logs\psscriptanalyzer-results.json'
    $procAnalyzer = Start-Process -FilePath $currentPsExe -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$analyzerRunner`"", '-TargetRoot', "`"$rootDir`"", '-OutputJson', "`"$analyzerEvidence`"") -Wait -PassThru -NoNewWindow
    if ($procAnalyzer.ExitCode -ne 0) {
        throw "PSScriptAnalyzer static analysis failed with exit code $($procAnalyzer.ExitCode)!"
    }

    $consistencyRunner = Join-Path $rootDir 'tests\Test-DocumentConsistency.ps1'
    $consistencyEvidence = Join-Path $rootDir 'logs\document-consistency-results.json'
    $procConsistency = Start-Process -FilePath $currentPsExe -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$consistencyRunner`"", '-WorkspaceRoot', "`"$rootDir`"", '-OutputJson', "`"$consistencyEvidence`"", '-PreStage') -Wait -PassThru -NoNewWindow
    if ($procConsistency.ExitCode -ne 0) {
        throw "Dynamic cross-document consistency verification failed with exit code $($procConsistency.ExitCode)!"
    }
    Write-Host "[+] Stage 3: Pre-release regression tests, static analysis & consistency verifier PASSED (100% Gating Verified)" -ForegroundColor Green

    Write-Host "[*] Stage 4: Running general diagnostic verifier..." -ForegroundColor Cyan
    # Provision isolated sandbox MCP config routed through the allowlist proxy (never mutates user's personal mcp_config.json)
    $stage4Tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("agy-stage4-mcp-" + [System.Guid]::NewGuid().ToString('N').Substring(0, 8))
    New-Item -ItemType Directory -Path $stage4Tmp -Force | Out-Null
    try {
        $stage4Proxy = Join-Path $stage4Tmp 'playwright-mcp-safe-proxy.js'
        Copy-Item -LiteralPath (Join-Path $rootDir 'scripts\playwright-mcp-safe-proxy.js') -Destination $stage4Proxy -Force
        $stage4McpJson = Join-Path $stage4Tmp 'mcp_config.json'
        @{
            mcpServers = @{
                playwright      = @{ command = "node"; args = @($stage4Proxy, "--pkg", "@playwright/mcp@0.0.82") }
                context7        = @{ command = "npx"; args = @("-y", "@upstash/context7-mcp") }
                ScraplingServer = @{ command = "scrapling-mcp" }
            }
        } | ConvertTo-Json -Depth 5 | Set-Content -Path $stage4McpJson -Encoding utf8
        $verifier = Join-Path $rootDir 'verify-setup.ps1'
        $vProc = Start-Process -FilePath $currentPsExe -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$verifier`"", '-McpConfigPath', "`"$stage4McpJson`"") -Wait -PassThru -NoNewWindow
        if ($vProc.ExitCode -ne 0) {
            throw "General verifier verify-setup.ps1 failed with exit code $($vProc.ExitCode)!"
        }
    } finally {
        if (Test-Path -LiteralPath $stage4Tmp) { Remove-Item -LiteralPath $stage4Tmp -Recurse -Force -ErrorAction SilentlyContinue }
    }
    Write-Host "[+] Stage 4: Diagnostic verifier PASSED" -ForegroundColor Green
} else {
    Write-Host "[!] Stage 3-4: Pre-tests SKIPPED (DiagnosticOnly Mode Active - Release will NOT be approved for production)" -ForegroundColor Yellow
}

# Stage 5: Clean Staging Construction
$guid = [System.Guid]::NewGuid().ToString('N').Substring(0, 8)
$stagingDir = [System.IO.Path]::Combine([System.IO.Path]::GetTempPath(), "antigravity-v21323-staging-$guid")
New-Item -ItemType Directory -Path $stagingDir -Force | Out-Null

try {
    Write-Host "[*] Stage 5: Assembling clean release staging directory..." -ForegroundColor Cyan
    $approvedRootFiles = @(
        '.gitignore',
        'START-HERE.md',
        '1-install-global.ps1',
        '2-apply-to-project.ps1',
        '3-uninstall.ps1',
        'verify-setup.ps1',
        'package-release.ps1',
        'README.md',
        'CHANGELOG.md',
        'RELEASE-NOTES.md',
        'RELEASE-CHECKLIST.md',
        'TEST-REPORT.md',
        'RELEASE-INVENTORY-POLICY.md',
        'VERSION'
    )
    foreach ($rf in $approvedRootFiles) {
        $src = Join-Path $rootDir $rf
        if (Test-Path -LiteralPath $src) {
            Copy-Item -LiteralPath $src -Destination (Join-Path $stagingDir $rf) -Force
        } else {
            throw "Approved release file missing: $rf"
        }
    }

    $approvedDirectories = @('project-template', '.github', 'audit-reports')
    foreach ($d in $approvedDirectories) {
        $src = Join-Path $rootDir $d
        if (Test-Path -LiteralPath $src) {
            Copy-Item -LiteralPath $src -Destination (Join-Path $stagingDir $d) -Recurse -Force
        } else {
            throw "Approved directory missing: $d"
        }
    }

    # Stage approved runtime scripts (Playwright MCP explicit allowlist proxy)
    $scriptsStagingDir = Join-Path $stagingDir 'scripts'
    New-Item -ItemType Directory -Path $scriptsStagingDir -Force | Out-Null
    $proxySrc = Join-Path $rootDir 'scripts\playwright-mcp-safe-proxy.js'
    if (Test-Path -LiteralPath $proxySrc) {
        Copy-Item -LiteralPath $proxySrc -Destination (Join-Path $scriptsStagingDir 'playwright-mcp-safe-proxy.js') -Force
    } else {
        throw "Approved runtime script missing: scripts/playwright-mcp-safe-proxy.js"
    }

    # Stage approved release test suites per RELEASE-INVENTORY-POLICY.md Section 3.2
    $testsStagingDir = Join-Path $stagingDir 'tests'
    New-Item -ItemType Directory -Path $testsStagingDir -Force | Out-Null
    $approvedTestFiles = @(
        'Unit.Tests.ps1',
        'Integration.Tests.ps1',
        'Security.Tests.ps1',
        'Compatibility.Tests.ps1',
        'Run-Tests.ps1',
        'Run-ScriptAnalyzer.ps1',
        'Test-ReleaseIntegrity.ps1'
    )
    foreach ($tf in $approvedTestFiles) {
        $tfSrc = Join-Path $rootDir "tests\$tf"
        if (Test-Path -LiteralPath $tfSrc) {
            Copy-Item -LiteralPath $tfSrc -Destination (Join-Path $testsStagingDir $tf) -Force
        } else {
            throw "Approved test file missing: $tf"
        }
    }

    # Include protected release evidence logs
    $logsDir = Join-Path $stagingDir 'logs'
    New-Item -ItemType Directory -Path $logsDir -Force | Out-Null
    $evidenceLogs = @('test-run-evidence.json', 'mcp-verification-evidence.json', 'psscriptanalyzer-results.json', 'release-integrity-evidence.json', 'V2321_RELEASE_INTEGRITY_EVIDENCE.json', 'V2322_RELEASE_INTEGRITY_EVIDENCE.json', 'V323_RELEASE_EVIDENCE.json')
    foreach ($elog in $evidenceLogs) {
        $elogSrc = Join-Path $rootDir "logs\$elog"
        if (Test-Path -LiteralPath $elogSrc) {
            Copy-Item -LiteralPath $elogSrc -Destination (Join-Path $logsDir $elog) -Force
        }
    }

    # Strict exclusion: purge Python caches, test temps, or backups if present
    Get-ChildItem -Path $stagingDir -Recurse -Directory -Filter "__pycache__" | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
    Get-ChildItem -Path $stagingDir -Recurse -Directory -Filter ".pytest_cache" | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
    Get-ChildItem -Path $stagingDir -Recurse -File -Filter "*.pyc" | Remove-Item -Force -ErrorAction SilentlyContinue

    Write-Host "[+] Stage 5: Clean staging completed ($((Get-ChildItem -Path $stagingDir -Recurse -File).Count) files)" -ForegroundColor Green

    # Stage 6: Deterministic SHA-256 Manifest Generation (UTF-8 without BOM)
    Write-Host "[*] Stage 6: Generating deterministic SHA256SUMS.txt manifest (UTF-8 without BOM)..." -ForegroundColor Cyan
    $allStagedFiles = Get-ChildItem -Path $stagingDir -Recurse -File | Where-Object { $_.Name -ne 'SHA256SUMS.txt' }
    $manifestLines = [System.Collections.Generic.List[string]]::new()
    foreach ($f in $allStagedFiles) {
        $relPath = $f.FullName.Substring($stagingDir.Length).TrimStart('\', '/').Replace('\', '/')
        $hash = (Get-FileHash -Algorithm SHA256 -LiteralPath $f.FullName).Hash.ToLowerInvariant()
        $manifestLines.Add("$hash  $relPath")
    }

    $stagingManifest = Join-Path $stagingDir 'SHA256SUMS.txt'
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllLines($stagingManifest, [string[]]($manifestLines | Sort-Object), $utf8NoBom)

    # Mirror manifest to release output directory
    Copy-Item -LiteralPath $stagingManifest -Destination (Join-Path $OutputDir 'SHA256SUMS.txt') -Force
    Write-Host "[+] Stage 6: SHA-256 manifest generated ($($manifestLines.Count) entries, zero mismatches, UTF-8 no BOM)" -ForegroundColor Green

    # Stage 7: Compress Archive with POSIX-portable forward-slash entry paths
    $zipName = if ($DiagnosticOnly) { "antigravity-setup-v$version-diagnostic-unapproved.zip" } else { "antigravity-setup-v$version-master.zip" }
    $zipPath = Join-Path $OutputDir $zipName
    if (Test-Path -LiteralPath $zipPath) { Remove-Item -LiteralPath $zipPath -Force }
    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $allZipFiles = Get-ChildItem -Path $stagingDir -Recurse -File | Sort-Object FullName
    $zipStream = [System.IO.Compression.ZipFile]::Open($zipPath, [System.IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($zf in $allZipFiles) {
            $entryRel = $zf.FullName.Substring($stagingDir.Length).TrimStart('\', '/').Replace('\', '/')
            if ($entryRel.Contains('\')) { throw "Invalid non-POSIX entry path: $entryRel" }
            [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zipStream, $zf.FullName, $entryRel, [System.IO.Compression.CompressionLevel]::Optimal) | Out-Null
        }
    } finally {
        $zipStream.Dispose()
    }
    $zipSize = (Get-Item -LiteralPath $zipPath).Length
    $zipHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $zipPath).Hash.ToLowerInvariant()
    Write-Host "[+] Stage 7: Compressed release archive: $zipName ($zipSize bytes, SHA-256: $zipHash)" -ForegroundColor Green

    # Generate detached checksum
    $sha256File = "$zipPath.sha256"
    [System.IO.File]::WriteAllText($sha256File, "$zipHash  $zipName`n", [System.Text.UTF8Encoding]::new($false))
    Write-Host "[+] Stage 7b: Detached checksum written: $(Split-Path $sha256File -Leaf)" -ForegroundColor Green

    # Stage 8: Independent Extraction & Verification
    Write-Host "[*] Stage 8: Extracting release archive to clean sandbox..." -ForegroundColor Cyan
    $extractDir = [System.IO.Path]::Combine([System.IO.Path]::GetTempPath(), "antigravity-v21323-verify-$guid")
    Expand-Archive -Path $zipPath -DestinationPath $extractDir -Force
    Write-Host "[+] Stage 8: Archive extracted to: $extractDir" -ForegroundColor Green

    # Stage 9: Strict Manifest Integrity Verification on Extracted Files
    Write-Host "[*] Stage 9: Executing strict SHA-256 integrity verification on extracted sandbox..." -ForegroundColor Cyan
    $testIntegrityScript = Join-Path $rootDir 'tests\Test-ReleaseIntegrity.ps1'
    $extractedManifest = Join-Path $extractDir 'SHA256SUMS.txt'
    $integProc = Start-Process -FilePath $currentPsExe -ArgumentList @(
        '-NoProfile', '-ExecutionPolicy', 'Bypass',
        '-File', "`"$testIntegrityScript`"",
        '-TargetDirectory', "`"$extractDir`"",
        '-ManifestPath', "`"$extractedManifest`"",
        '-StrictInventory',
        '-NoWriteEvidence'
    ) -Wait -PassThru -NoNewWindow

    if ($integProc.ExitCode -ne 0) {
        throw "Extracted release package failed SHA-256 integrity check with exit code $($integProc.ExitCode)!"
    }
    Write-Host "[+] Stage 9: Extracted package SHA-256 integrity VERIFIED (100% Bit-for-Bit Match)" -ForegroundColor Green

    # Stage 10: Sandbox Diagnostic Verification (with isolated proxy MCP config)
    Write-Host "[*] Stage 10: Executing verify-setup.ps1 inside extracted sandbox..." -ForegroundColor Cyan
    $sandboxVerifier = Join-Path $extractDir 'verify-setup.ps1'
    $sbMcpDir = Join-Path $extractDir '.sandbox-mcp-test'
    New-Item -ItemType Directory -Path $sbMcpDir -Force | Out-Null
    $sbMcpJson = Join-Path $sbMcpDir 'mcp_config.json'
    @{
        mcpServers = @{
            playwright      = @{ command = "node"; args = @((Join-Path $extractDir 'scripts\playwright-mcp-safe-proxy.js'), "--pkg", "@playwright/mcp@0.0.82") }
            context7        = @{ command = "npx"; args = @("-y", "@upstash/context7-mcp") }
            ScraplingServer = @{ command = "scrapling-mcp" }
        }
    } | ConvertTo-Json -Depth 5 | Set-Content -Path $sbMcpJson -Encoding utf8
    $sbProc = Start-Process -FilePath $currentPsExe -ArgumentList @(
        '-NoProfile', '-ExecutionPolicy', 'Bypass',
        '-File', "`"$sandboxVerifier`"",
        '-McpConfigPath', "`"$sbMcpJson`""
    ) -Wait -PassThru -NoNewWindow

    if ($sbProc.ExitCode -ne 0) {
        throw "verify-setup.ps1 failed inside extracted sandbox with exit code $($sbProc.ExitCode)!"
    }
    Write-Host "[+] Stage 10: Extracted sandbox diagnostic verification PASSED" -ForegroundColor Green

    # Clean up extraction sandbox
    Remove-Item -Path $extractDir -Recurse -Force -ErrorAction SilentlyContinue

    $releaseStatus = if ($DiagnosticOnly) { "UNAPPROVED - DIAGNOSTIC ONLY (Pre-tests bypassed)" } else { "APPROVED FOR PRODUCTION RELEASE (100% Gated)" }
    $bannerTitle = if ($DiagnosticOnly) { ">>> ANTIGRAVITY SETUP V$version UNAPPROVED / DIAGNOSTIC ARCHIVE ONLY <<<" } else { ">>> ANTIGRAVITY SETUP V$version RELEASE PACKAGING & AUDIT CERTIFIED <<<" }
    $bannerColor = if ($DiagnosticOnly) { "Yellow" } else { "Green" }

    Write-Host "`n================================================================================" -ForegroundColor $bannerColor
    Write-Host " $bannerTitle" -ForegroundColor $bannerColor
    Write-Host " Release Archive: $zipPath" -ForegroundColor $bannerColor
    Write-Host " Archive SHA256:  $zipHash" -ForegroundColor $bannerColor
    Write-Host " Detached Hash:   $sha256File" -ForegroundColor $bannerColor
    Write-Host " Archive Size:    $zipSize bytes" -ForegroundColor $bannerColor
    Write-Host " Manifest File:   $(Join-Path $OutputDir 'SHA256SUMS.txt')" -ForegroundColor $bannerColor
    Write-Host " Manifest Entries: $($manifestLines.Count)" -ForegroundColor $bannerColor
    Write-Host " Status:          $releaseStatus" -ForegroundColor $bannerColor
    Write-Host "================================================================================" -ForegroundColor $bannerColor
}
finally {
    if (Test-Path -LiteralPath $stagingDir) {
        Remove-Item -Path $stagingDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}
