# package-release.ps1
# Master Deterministic Release Packaging & Integrity Pipeline (V2.1.3.2.6 Master Edition)
# Build a candidate only. External approval remains a separate decision.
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
if (-not $OutputDir) { $OutputDir = Join-Path $rootDir 'dist' }
if ([IO.Path]::GetFullPath($OutputDir).TrimEnd('\','/') -eq $rootDir) { throw 'Use a separate output directory.' }
New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
$checker = Join-Path $rootDir 'scripts\check-candidate.js'
& node $checker
if ($LASTEXITCODE -ne 0) { throw 'Candidate inventory failed.' }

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
    $logDir = Join-Path $rootDir 'logs'
    New-Item -ItemType Directory -Path $logDir -Force | Out-Null
    foreach ($engine in @('powershell.exe','pwsh.exe')) {
        $report = if ($engine -eq 'pwsh.exe') { 'pwsh7-test-evidence.json' } else { 'test-run-evidence.json' }
        $target = Join-Path $logDir $report
        if (Test-Path -LiteralPath $target) { Remove-Item -LiteralPath $target -Force }
        & $engine -NoProfile -File $testRunner -ReleaseMode -OutputFile $target
        if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $target)) { throw "Regression failed on $engine" }
        & $engine -NoProfile -File (Join-Path $rootDir 'tests\Run-AdversarialTests.ps1')
        if ($LASTEXITCODE -ne 0) { throw "Consistency fixture suite failed on $engine" }
    }
    Write-Host "[*] Stage 3b: Running PSScriptAnalyzer static analysis audit..." -ForegroundColor Cyan
    $analyzerRunner = Join-Path $rootDir 'tests\Run-ScriptAnalyzer.ps1'
    $analyzerEvidence = Join-Path $rootDir 'logs\psscriptanalyzer-results.json'
    if (Test-Path -LiteralPath $analyzerEvidence) { Remove-Item -LiteralPath $analyzerEvidence -Force }
    $procAnalyzer = Start-Process -FilePath $currentPsExe -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$analyzerRunner`"", '-TargetRoot', "`"$rootDir`"", '-OutputJson', "`"$analyzerEvidence`"") -Wait -PassThru -NoNewWindow
    if ($procAnalyzer.ExitCode -ne 0) {
        throw "PSScriptAnalyzer static analysis failed with exit code $($procAnalyzer.ExitCode)!"
    }

    & node $checker --evidence
    if ($LASTEXITCODE -ne 0) { throw 'Source or dual-runtime evidence check failed.' }
    $liveLog = Join-Path $logDir 'mcp-verification-evidence.json'
    if (Test-Path -LiteralPath $liveLog) { Remove-Item -LiteralPath $liveLog -Force }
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
                context7        = @{ command = "npx"; args = @("-y", "@upstash/context7-mcp@4.7.3") }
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
    & node $checker --live
    if ($LASTEXITCODE -ne 0) { throw 'Incomplete MCP checks.' }
    Write-Host "[+] Stage 4: Diagnostic verifier PASSED" -ForegroundColor Green
} else {
    Write-Host "[!] Stage 3-4: Pre-tests SKIPPED (DiagnosticOnly Mode Active - Release will NOT be approved for production)" -ForegroundColor Yellow
}

# Stage 5: Clean Staging Construction
$guid = [System.Guid]::NewGuid().ToString('N').Substring(0, 8)
$stagingDir = [System.IO.Path]::Combine([System.IO.Path]::GetTempPath(), "antigravity-v21323-staging-$guid")
New-Item -ItemType Directory -Path $stagingDir -Force | Out-Null

$workOutput = Join-Path ([IO.Path]::GetTempPath()) "agy-output-$guid"
$extractDir = $null
New-Item -ItemType Directory -Path $workOutput -Force | Out-Null
try {
    Write-Host "[*] Stage 5: Assembling clean release staging directory..." -ForegroundColor Cyan
    & node $checker
    if ($LASTEXITCODE -ne 0) { throw 'Source changed during testing.' }
    $sourceManifest = Join-Path $rootDir 'SHA256SUMS.txt'
    foreach ($row in (Get-Content -LiteralPath $sourceManifest -Encoding utf8)) {
        $relative = $row.Substring(66)
        $destination = Join-Path $stagingDir $relative
        New-Item -ItemType Directory -Path (Split-Path -Parent $destination) -Force | Out-Null
        Copy-Item -LiteralPath (Join-Path $rootDir $relative) -Destination $destination -Force
    }

    # Stage 6: Deterministic SHA-256 Manifest Generation (UTF-8 without BOM)
    Write-Host "[*] Stage 6: Generating deterministic SHA256SUMS.txt manifest (UTF-8 without BOM)..." -ForegroundColor Cyan
    $allStagedFiles = Get-ChildItem -Path $stagingDir -Recurse -File -Force | Where-Object { $_.Name -ne 'SHA256SUMS.txt' }
    $manifestLines = [System.Collections.Generic.List[string]]::new()
    foreach ($f in $allStagedFiles) {
        $relPath = $f.FullName.Substring($stagingDir.Length).TrimStart('\', '/').Replace('\', '/')
        $hash = (Get-FileHash -Algorithm SHA256 -LiteralPath $f.FullName).Hash.ToLowerInvariant()
        $manifestLines.Add("$hash  $relPath")
    }

    $stagingManifest = Join-Path $stagingDir 'SHA256SUMS.txt'
    $expected = @(Get-Content -LiteralPath $sourceManifest -Encoding utf8)
    if (Compare-Object -ReferenceObject $expected -DifferenceObject ($manifestLines.ToArray())) { throw 'Staging differs from source.' }
    Copy-Item -LiteralPath $sourceManifest -Destination $stagingManifest
    # Stage 7: Compress Archive with POSIX-portable forward-slash entry paths
    $zipName = if ($DiagnosticOnly) { "antigravity-setup-v$version-diagnostic-unapproved.zip" } else { "antigravity-setup-v$version-rc1.zip" }
    $zipPath = Join-Path $workOutput $zipName
    if (Test-Path -LiteralPath $zipPath) { Remove-Item -LiteralPath $zipPath -Force }
    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $allZipFiles = Get-ChildItem -Path $stagingDir -Recurse -File -Force | Sort-Object FullName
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
            context7        = @{ command = "npx"; args = @("-y", "@upstash/context7-mcp@4.7.3") }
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

    & node (Join-Path $extractDir 'scripts\check-candidate.js') --live
    if ($LASTEXITCODE -ne 0) { throw 'Extracted MCP checks incomplete.' }
    Copy-Item -LiteralPath $stagingManifest -Destination (Join-Path $OutputDir 'SHA256SUMS.txt') -Force
    Copy-Item -LiteralPath $sha256File -Destination $OutputDir -Force
    Copy-Item -LiteralPath $zipPath -Destination $OutputDir -Force
    $zipPath = Join-Path $OutputDir $zipName
    $sha256File = "$zipPath.sha256"
    # Clean up extraction sandbox
    Remove-Item -Path $extractDir -Recurse -Force -ErrorAction SilentlyContinue

    $releaseStatus = if ($DiagnosticOnly) { "UNAPPROVED - DIAGNOSTIC ONLY (Pre-tests bypassed)" } else { "CANDIDATE ONLY - external assessment and owner decision pending" }
    $bannerTitle = if ($DiagnosticOnly) { ">>> ANTIGRAVITY SETUP V$version UNAPPROVED / DIAGNOSTIC ARCHIVE ONLY <<<" } else { ">>> ANTIGRAVITY SETUP V$version CANDIDATE PACKAGING CHECKS PASSED <<<" }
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
    foreach ($tmp in @($extractDir,$workOutput)) {
        if ($tmp -and (Test-Path -LiteralPath $tmp)) { Remove-Item -LiteralPath $tmp -Recurse -Force }
    }
    if (Test-Path -LiteralPath $stagingDir) {
        Remove-Item -Path $stagingDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}
