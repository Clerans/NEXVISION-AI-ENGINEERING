# tests/ConsistencyValidator.Tests.ps1
# Master Adversarial Mutation & Cross-Document Consistency Test Suite (V2.1.3.2.4)
<#
.SYNOPSIS
    Adversarial mutation test suite for Test-DocumentConsistency.ps1.
.DESCRIPTION
    Creates isolated test sandbox repositories and deliberately injects 30 adversarial mutations:
    - D1: Archive and integrity attacks (corrupt archive, bad checksum, bad zip CRC, extra file, bad manifest BOM, workspace file hash mismatch, missing workspace file, path traversal).
    - D2: Evidence attacks (non-existent evidence file, zero-byte empty evidence, empty evidence string).
    - D3: Test telemetry attacks (false pass totals, failed count > 0, skipped count > 0, bad exit code, runtime mismatch, duplicate IDs, test identity divergence).
    - D4: Acceptance matrix attacks (failed gates, summary mismatch against recalculated gate status counts, duplicate gate IDs, open defects).
    - D5: Provenance attacks (invalid SHA, version divergence).
    - Baseline: AST parsing and valid mock repository execution.
    Proves that Test-DocumentConsistency.ps1 deterministically detects every adversarial condition.
#>

Describe "Master Document Consistency & Adversarial Mutation Testing" {
    BeforeAll {
        $scriptRoot = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
        $script:repoRoot = Split-Path -Path $scriptRoot -Parent
        $script:validatorPath = Join-Path -Path $scriptRoot -ChildPath "Test-DocumentConsistency.ps1"
        $script:currentPsExe = (Get-Process -Id $PID).Path
        if (-not $script:currentPsExe -or -not (Test-Path -LiteralPath $script:currentPsExe)) {
            $script:currentPsExe = if ($PSVersionTable.PSEdition -eq 'Core') { 'pwsh.exe' } else { 'powershell.exe' }
        }

        Add-Type -AssemblyName System.IO.Compression
        Add-Type -AssemblyName System.IO.Compression.FileSystem

        # Helper to create a fully consistent minimal mock repository
        function script:New-ValidMockRepo {
            $dir = Join-Path ([System.IO.Path]::GetTempPath()) ("agy-mock-repo-" + [System.Guid]::NewGuid().ToString('N'))
            New-Item -ItemType Directory -Path $dir -Force | Out-Null
            New-Item -ItemType Directory -Path (Join-Path $dir 'logs') -Force | Out-Null
            New-Item -ItemType Directory -Path (Join-Path $dir 'project-template') -Force | Out-Null

            # 1. VERSION
            Set-Content -LiteralPath (Join-Path $dir 'VERSION') -Value "2.1.3.2.4`n" -Encoding utf8

            # 2. Mock payload file
            $pfile = Join-Path $dir 'project-template\test.txt'
            Set-Content -LiteralPath $pfile -Value "sample payload content" -Encoding utf8
            $pHash = (Get-FileHash -LiteralPath $pfile -Algorithm SHA256).Hash.ToLowerInvariant()

            # 3. SHA256SUMS.txt (UTF-8 without BOM)
            $manifestContent = "$pHash  project-template/test.txt`n"
            $utf8NoBom = [System.Text.UTF8Encoding]::new($false)
            [System.IO.File]::WriteAllText((Join-Path $dir 'SHA256SUMS.txt'), $manifestContent, $utf8NoBom)

            # 4. Zip archive with embedded manifest and directory marker
            $zipPath = Join-Path $dir 'antigravity-setup-v2.1.3.2.4-master.zip'
            $stagingDir = Join-Path $dir 'staging'
            New-Item -ItemType Directory -Path $stagingDir -Force | Out-Null
            New-Item -ItemType Directory -Path (Join-Path $stagingDir 'project-template') -Force | Out-Null
            Copy-Item -LiteralPath $pfile -Destination (Join-Path $stagingDir 'project-template\test.txt') -Force
            Copy-Item -LiteralPath (Join-Path $dir 'SHA256SUMS.txt') -Destination (Join-Path $stagingDir 'SHA256SUMS.txt') -Force
            [System.IO.Compression.ZipFile]::CreateFromDirectory($stagingDir, $zipPath)
            Remove-Item -Path $stagingDir -Recurse -Force

            $zipHash = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash.ToLowerInvariant()
            $zipSize = (Get-Item -LiteralPath $zipPath).Length

            # 5. Detached checksums
            Set-Content -LiteralPath (Join-Path $dir 'antigravity-setup-v2.1.3.2.4-master.zip.sha256') -Value "$zipHash *antigravity-setup-v2.1.3.2.4-master.zip" -Encoding utf8
            Set-Content -LiteralPath (Join-Path $dir 'FINAL-RELEASE-CHECKSUM.txt') -Value "$zipHash  antigravity-setup-v2.1.3.2.4-master.zip" -Encoding utf8

            # 6. Test evidence logs
            $testObj = [ordered]@{
                ExitCode = 0
                Summary = [ordered]@{
                    Discovered = 2
                    Executed = 2
                    Passed = 2
                    TotalPassed = 2
                    Failed = 0
                    Skipped = 0
                }
                Tests = @(
                    @{ Id = "T01"; Name = "Test 1"; Status = "Passed" },
                    @{ Id = "T02"; Name = "Test 2"; Status = "Passed" }
                )
            }
            $testJson = $testObj | ConvertTo-Json -Depth 5
            Set-Content -LiteralPath (Join-Path $dir 'logs\test-run-evidence.json') -Value $testJson -Encoding utf8
            Set-Content -LiteralPath (Join-Path $dir 'logs\pwsh7-test-evidence.json') -Value $testJson -Encoding utf8
            Set-Content -LiteralPath (Join-Path $dir 'FINAL-TEST-RESULTS.json') -Value $testJson -Encoding utf8

            # 7. Static analysis
            $psaObj = @{ Summary = @{ Errors = 0; Warnings = 0 } } | ConvertTo-Json
            Set-Content -LiteralPath (Join-Path $dir 'logs\psscriptanalyzer-results.json') -Value $psaObj -Encoding utf8
            $psaExc = @{ TotalExceptionsGranted = 0; RuleExceptions = @{} } | ConvertTo-Json
            Set-Content -LiteralPath (Join-Path $dir 'FINAL-ANALYZER-EXCEPTIONS.json') -Value $psaExc -Encoding utf8

            # 8. Git setup for mock repo
            & git -C $dir init -q
            & git -C $dir config user.email "test@example.com"
            & git -C $dir config user.name "Test User"
            & git -C $dir add -A
            & git -C $dir commit -q -m "initial commit"
            $mockCommit = (& git -C $dir rev-parse HEAD).Trim()

            # Provenance
            $provObj = [ordered]@{
                version = "2.1.3.2.4"
                git = [ordered]@{
                    sourceCommit = $mockCommit
                }
                cicd = [ordered]@{
                    runId = 45027907902
                }
                releasePackage = [ordered]@{
                    sizeBytes = $zipSize
                    sha256 = $zipHash
                    manifestEntries = 1
                }
            } | ConvertTo-Json -Depth 5
            Set-Content -LiteralPath (Join-Path $dir 'FINAL-RELEASE-PROVENANCE.json') -Value $provObj -Encoding utf8

            # 9. Acceptance matrix
            $matrixObj = [ordered]@{
                summary = [ordered]@{
                    totalGates = 1
                    passed = 1
                    blocked = 0
                    acceptedWithJustification = 0
                    failed = 0
                }
                gates = @(
                    @{ id = "G01"; name = "Gate 1"; status = "PASS"; evidence = "project-template/test.txt"; notes = "Valid evidence" }
                )
            } | ConvertTo-Json -Depth 5
            Set-Content -LiteralPath (Join-Path $dir 'FINAL-ACCEPTANCE-MATRIX.json') -Value $matrixObj -Encoding utf8

            # 10. Defect register
            $defectObj = [ordered]@{
                version = "2.1.3.2.4"
                summary = [ordered]@{
                    totalDefects = 1
                    closedDefects = 1
                    openDefects = 0
                }
                defects = @(
                    @{ id = "F-01"; status = "CLOSED"; remediation = "Fixed"; testProof = "project-template/test.txt" }
                )
            } | ConvertTo-Json -Depth 5
            Set-Content -LiteralPath (Join-Path $dir 'FINAL-DEFECT-REGISTER.json') -Value $defectObj -Encoding utf8

            # 11. Packaging verification
            $packObj = [ordered]@{
                version = "2.1.3.2.4"
                releaseArchive = [ordered]@{
                    fileName = "antigravity-setup-v2.1.3.2.4-master.zip"
                    sizeBytes = $zipSize
                    sha256 = $zipHash
                }
                manifest = [ordered]@{
                    entriesCount = 1
                }
            } | ConvertTo-Json -Depth 5
            Set-Content -LiteralPath (Join-Path $dir 'FINAL-PACKAGING-VERIFICATION.json') -Value $packObj -Encoding utf8

            # 12. Markdown docs
            Set-Content -LiteralPath (Join-Path $dir 'FINAL-RELEASE-NOTES.md') -Value "# Release Notes`nHash: $zipHash" -Encoding utf8
            Set-Content -LiteralPath (Join-Path $dir 'FINAL-RELEASE-INTEGRITY-REPORT.md') -Value "# Integrity Report`nHash: $zipHash" -Encoding utf8
            Set-Content -LiteralPath (Join-Path $dir 'FINAL-CERTIFICATION-SIGNOFF.md') -Value "# Signoff`nVersion: 2.1.3.2.4`nHash: $zipHash" -Encoding utf8

            # 13. MCP & Secondary Deliverables (Pillars 12-14)
            $mcpInv = @{ version = "2.1.3.2.4"; totalTools = 44; tools = @() } | ConvertTo-Json -Depth 3
            Set-Content -LiteralPath (Join-Path $dir 'FINAL-MCP-TOOL-INVENTORY.json') -Value $mcpInv -Encoding utf8

            $mcpMat = @{ version = "2.1.3.2.4"; summary = @{ totalTools = 44; liveFunctionalProbesPassed = 13; technicalExemptionCount = 31; status = "PASS" } } | ConvertTo-Json -Depth 3
            Set-Content -LiteralPath (Join-Path $dir 'FINAL-MCP-VERIFICATION-MATRIX.json') -Value $mcpMat -Encoding utf8

            $mcpCov = @{ Version = "2.1.3.2.4"; AuditSummary = @{ TotalToolsDiscovered = 44; TotalToolsLiveProbed = 13; TotalToolsSchemaOnly = 31 } } | ConvertTo-Json -Depth 3
            Set-Content -LiteralPath (Join-Path $dir 'FINAL-MCP-TOOL-COVERAGE.json') -Value $mcpCov -Encoding utf8

            $psaSec = @{ ReportVersion = "2.1.3.2.4" } | ConvertTo-Json
            Set-Content -LiteralPath (Join-Path $dir 'FINAL-POWERSHELL-STATIC-ANALYSIS.json') -Value $psaSec -Encoding utf8

            $depInv = @{ version = "2.1.3.2.4" } | ConvertTo-Json
            Set-Content -LiteralPath (Join-Path $dir 'FINAL-DEPENDENCY-INVENTORY.json') -Value $depInv -Encoding utf8

            $relInv = @{
                version = "2.1.3.2.4"
                releaseArchive = @{
                    fileName = "antigravity-setup-v2.1.3.2.4-master.zip"
                    sizeBytes = $zipSize
                    sha256 = $zipHash
                }
            } | ConvertTo-Json -Depth 3
            Set-Content -LiteralPath (Join-Path $dir 'FINAL-RELEASE-INVENTORY.json') -Value $relInv -Encoding utf8

            $trSec = @{ ReportVersion = "2.1.3.2.4"; Summary = @{ TotalPassed = 2; Failed = 0 } } | ConvertTo-Json -Depth 3
            Set-Content -LiteralPath (Join-Path $dir 'FINAL-TEST-REPORT.json') -Value $trSec -Encoding utf8

            $fileInv = @{ version = "2.1.3.2.4" } | ConvertTo-Json
            Set-Content -LiteralPath (Join-Path $dir 'FINAL-FILE-INVENTORY.json') -Value $fileInv -Encoding utf8

            return $dir
        }

        # Helper to execute the validator on a target directory
        function script:Invoke-Validator {
            param([string]$TargetDir)
            $tempOutput = [System.IO.Path]::GetTempFileName()
            $proc = Start-Process -FilePath $script:currentPsExe -ArgumentList @(
                '-NoProfile', '-ExecutionPolicy', 'Bypass',
                '-File', "`"$script:validatorPath`"",
                '-WorkspaceRoot', "`"$TargetDir`"",
                '-OutputJson', "`"$tempOutput`""
            ) -Wait -PassThru -NoNewWindow

            $report = if (Test-Path $tempOutput) {
                Get-Content -LiteralPath $tempOutput -Raw | ConvertFrom-Json
            } else {
                $null
            }
            Remove-Item -LiteralPath $tempOutput -Force -ErrorAction SilentlyContinue

            return [PSCustomObject]@{
                ExitCode = $proc.ExitCode
                Report = $report
            }
        }
    }

    Context "Baseline Positive Execution" {
        It "ADV-01: Validator parses cleanly without AST errors" {
            $tokens = $null
            $errors = $null
            $null = [System.Management.Automation.Language.Parser]::ParseFile($script:validatorPath, [ref]$tokens, [ref]$errors)
            $errors.Count | Should -Be 0
        }

        It "ADV-02: Executes successfully with exit code 0 against a valid mock repository" {
            $mockDir = script:New-ValidMockRepo
            try {
                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 0
                $res.Report.Summary.Status | Should -Be "PASS"
                $res.Report.Summary.Failed | Should -Be 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }
    }

    Context "Adversarial Archive & Checksum Attacks (D1)" {
        It "ADV-03: Detects corrupted archive bytes / hash mismatch" {
            $mockDir = script:New-ValidMockRepo
            try {
                $zPath = Join-Path $mockDir 'antigravity-setup-v2.1.3.2.4-master.zip'
                $bytes = [System.IO.File]::ReadAllBytes($zPath)
                $bytes[0] = ($bytes[0] -bxor 0xFF) # Bit-flip first byte
                [System.IO.File]::WriteAllBytes($zPath, $bytes)

                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'Release archive has valid SHA-256 hash|matches computed archive hash' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "ADV-04: Detects tampered detached .sha256 checksum file" {
            $mockDir = script:New-ValidMockRepo
            try {
                $shaPath = Join-Path $mockDir 'antigravity-setup-v2.1.3.2.4-master.zip.sha256'
                Set-Content -LiteralPath $shaPath -Value "0000000000000000000000000000000000000000000000000000000000000000 *archive.zip" -Encoding utf8

                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'Detached .sha256 matches computed' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "ADV-05: Detects tampered FINAL-RELEASE-CHECKSUM.txt" {
            $mockDir = script:New-ValidMockRepo
            try {
                $fcPath = Join-Path $mockDir 'FINAL-RELEASE-CHECKSUM.txt'
                Set-Content -LiteralPath $fcPath -Value "1111111111111111111111111111111111111111111111111111111111111111  archive.zip" -Encoding utf8

                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'FINAL-RELEASE-CHECKSUM.txt matches computed' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "ADV-06: Detects manifest containing forbidden UTF-8 Byte Order Mark (BOM)" {
            $mockDir = script:New-ValidMockRepo
            try {
                $mPath = Join-Path $mockDir 'SHA256SUMS.txt'
                $text = Get-Content -LiteralPath $mPath -Raw
                # Write with UTF-8 BOM
                [System.IO.File]::WriteAllText($mPath, $text, [System.Text.Encoding]::UTF8)

                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'without BOM' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "ADV-07: Detects duplicate manifest entries in SHA256SUMS.txt" {
            $mockDir = script:New-ValidMockRepo
            try {
                $mPath = Join-Path $mockDir 'SHA256SUMS.txt'
                $line = (Get-Content -LiteralPath $mPath -Raw).Trim()
                $dupContent = "$line`n$line`n"
                $utf8NoBom = [System.Text.UTF8Encoding]::new($false)
                [System.IO.File]::WriteAllText($mPath, $dupContent, $utf8NoBom)

                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'zero duplicate entries' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "ADV-08: Detects extra unexpected payload file in ZIP not in manifest" {
            $mockDir = script:New-ValidMockRepo
            try {
                $zPath = Join-Path $mockDir 'antigravity-setup-v2.1.3.2.4-master.zip'
                $zip = [System.IO.Compression.ZipFile]::Open($zPath, [System.IO.Compression.ZipArchiveMode]::Update)
                $entry = $zip.CreateEntry("project-template/unmanifested_extra.txt")
                $writer = [System.IO.StreamWriter]::new($entry.Open())
                $writer.WriteLine("malicious unexpected content")
                $writer.Dispose()
                $zip.Dispose()

                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'Zip payload matches SHA256SUMS.txt' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "ADV-09: Detects physical workspace file hash mismatch against SHA256SUMS.txt" {
            $mockDir = script:New-ValidMockRepo
            try {
                $pfile = Join-Path $mockDir 'project-template\test.txt'
                Set-Content -LiteralPath $pfile -Value "tampered workspace payload" -Encoding utf8

                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'Physical workspace files match' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "ADV-10: Detects missing physical workspace file that is listed in manifest" {
            $mockDir = script:New-ValidMockRepo
            try {
                $pfile = Join-Path $mockDir 'project-template\test.txt'
                Remove-Item -LiteralPath $pfile -Force

                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'Physical workspace files match' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "ADV-11: Detects missing release archive file" {
            $mockDir = script:New-ValidMockRepo
            try {
                Remove-Item -LiteralPath (Join-Path $mockDir 'antigravity-setup-v2.1.3.2.4-master.zip') -Force
                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'Physical release archive exists' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "ADV-12: Detects path traversal sequence in manifest entries" {
            $mockDir = script:New-ValidMockRepo
            try {
                $mPath = Join-Path $mockDir 'SHA256SUMS.txt'
                $traversalLine = "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855  ../../etc/passwd`n"
                Add-Content -LiteralPath $mPath -Value $traversalLine -Encoding utf8

                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }
    }

    Context "Adversarial Test Telemetry Attacks (D3)" {
        It "ADV-13: Detects non-zero failed test count in PS 5.1 evidence" {
            $mockDir = script:New-ValidMockRepo
            try {
                $tPath = Join-Path $mockDir 'logs\test-run-evidence.json'
                $data = Get-Content -LiteralPath $tPath -Raw | ConvertFrom-Json
                $data.Summary.Failed = 1
                $data | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $tPath -Encoding utf8
                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'PS 5.1 test suite has zero failures' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "ADV-14: Detects non-zero skipped test count in PS 5.1 evidence" {
            $mockDir = script:New-ValidMockRepo
            try {
                $tPath = Join-Path $mockDir 'logs\test-run-evidence.json'
                $data = Get-Content -LiteralPath $tPath -Raw | ConvertFrom-Json
                $data.Summary.Skipped = 1
                $data | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $tPath -Encoding utf8
                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'PS 5.1 test suite has zero skips' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "ADV-15: Detects non-zero exit code in test execution log" {
            $mockDir = script:New-ValidMockRepo
            try {
                $tPath = Join-Path $mockDir 'logs\test-run-evidence.json'
                $data = Get-Content -LiteralPath $tPath -Raw | ConvertFrom-Json
                $data.ExitCode = 1
                $data | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $tPath -Encoding utf8
                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'PS 5.1 test exit code is 0' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "ADV-16: Detects missing PowerShell 7 test evidence log" {
            $mockDir = script:New-ValidMockRepo
            try {
                Remove-Item -LiteralPath (Join-Path $mockDir 'logs\pwsh7-test-evidence.json') -Force
                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'PowerShell 7 test evidence exists' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "ADV-17: Detects dual-runtime pass count disagreement (PS 5.1 passed 2, PS 7 passed 1)" {
            $mockDir = script:New-ValidMockRepo
            try {
                $tPath = Join-Path $mockDir 'logs\pwsh7-test-evidence.json'
                $data = Get-Content -LiteralPath $tPath -Raw | ConvertFrom-Json
                $data.Summary.TotalPassed = 1
                $data.Summary.Passed = 1
                $data.Summary.Executed = 1
                $data.Summary.Discovered = 1
                $data.Tests = @($data.Tests[0])
                $data | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $tPath -Encoding utf8
                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'Dual-runtime passed count matches exactly' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "ADV-18: Detects duplicate test identities in test telemetry array" {
            $mockDir = script:New-ValidMockRepo
            try {
                $tPath = Join-Path $mockDir 'logs\test-run-evidence.json'
                $data = Get-Content -LiteralPath $tPath -Raw | ConvertFrom-Json
                $data.Tests = @(
                    @{ Id = "DUP01"; Name = "Test Duplicate"; Status = "Passed" },
                    @{ Id = "DUP01"; Name = "Test Duplicate"; Status = "Passed" }
                )
                $data | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $tPath -Encoding utf8
                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'zero duplicate IDs' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "ADV-19: Detects dual-runtime test identity set divergence between PS 5.1 and PS 7" {
            $mockDir = script:New-ValidMockRepo
            try {
                $tPath = Join-Path $mockDir 'logs\pwsh7-test-evidence.json'
                $data = Get-Content -LiteralPath $tPath -Raw | ConvertFrom-Json
                $data.Tests[1].Id = "T99" # Divergent test ID in PS 7
                $data | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $tPath -Encoding utf8

                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'test identities match 100% symmetrically' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "ADV-20: Detects unreconciled test counts (Discovered != Passed)" {
            $mockDir = script:New-ValidMockRepo
            try {
                $tPath = Join-Path $mockDir 'logs\test-run-evidence.json'
                $data = Get-Content -LiteralPath $tPath -Raw | ConvertFrom-Json
                $data.Summary.Discovered = 99 # Mismatched discovered
                $data | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $tPath -Encoding utf8
                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'reconciliation' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }
    }

    Context "Adversarial Acceptance Matrix & Evidence Attacks (D2, D4)" {
        It "ADV-21: Detects failed gate in acceptance matrix summary" {
            $mockDir = script:New-ValidMockRepo
            try {
                $mPath = Join-Path $mockDir 'FINAL-ACCEPTANCE-MATRIX.json'
                $data = Get-Content -LiteralPath $mPath -Raw | ConvertFrom-Json
                $data.summary.failed = 1
                $data | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $mPath -Encoding utf8
                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'Zero failed acceptance gates' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "ADV-22: Detects unreconciled gate counts in matrix summary" {
            $mockDir = script:New-ValidMockRepo
            try {
                $mPath = Join-Path $mockDir 'FINAL-ACCEPTANCE-MATRIX.json'
                $data = Get-Content -LiteralPath $mPath -Raw | ConvertFrom-Json
                $data.summary.totalGates = 10 # Summary claimed 10, but array has 1
                $data | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $mPath -Encoding utf8
                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'summary matches gate array count' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "ADV-23: Detects acceptance matrix summary mismatch against recalculated gate status counts" {
            $mockDir = script:New-ValidMockRepo
            try {
                $mPath = Join-Path $mockDir 'FINAL-ACCEPTANCE-MATRIX.json'
                $data = Get-Content -LiteralPath $mPath -Raw | ConvertFrom-Json
                # Individual gate is PASS, but summary claims 0 passed and 1 blocked
                $data.summary.passed = 0
                $data.summary.blocked = 1
                $data | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $mPath -Encoding utf8

                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'matches recalculated gate counts' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "ADV-24: Detects duplicate gate ID in acceptance matrix" {
            $mockDir = script:New-ValidMockRepo
            try {
                $mPath = Join-Path $mockDir 'FINAL-ACCEPTANCE-MATRIX.json'
                $data = Get-Content -LiteralPath $mPath -Raw | ConvertFrom-Json
                $data.gates = @(
                    @{ id = "G01"; name = "Gate 1"; status = "PASS"; evidence = "project-template/test.txt" },
                    @{ id = "G01"; name = "Duplicate Gate 1"; status = "PASS"; evidence = "project-template/test.txt" }
                )
                $data.summary.totalGates = 2
                $data.summary.passed = 2
                $data | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $mPath -Encoding utf8

                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'unique IDs and valid statuses' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "ADV-25: Detects PASS acceptance gate citing non-existent evidence file" {
            $mockDir = script:New-ValidMockRepo
            try {
                $mPath = Join-Path $mockDir 'FINAL-ACCEPTANCE-MATRIX.json'
                $data = Get-Content -LiteralPath $mPath -Raw | ConvertFrom-Json
                $data.gates[0].evidence = "nonexistent-evidence-file.json"
                $data | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $mPath -Encoding utf8

                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'valid non-empty evidence' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "ADV-26: Detects PASS acceptance gate citing zero-byte empty evidence file" {
            $mockDir = script:New-ValidMockRepo
            try {
                $emptyFile = Join-Path $mockDir 'empty-evidence.json'
                [System.IO.File]::WriteAllBytes($emptyFile, @())
                $mPath = Join-Path $mockDir 'FINAL-ACCEPTANCE-MATRIX.json'
                $data = Get-Content -LiteralPath $mPath -Raw | ConvertFrom-Json
                $data.gates[0].evidence = "empty-evidence.json"
                $data | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $mPath -Encoding utf8

                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'valid non-empty evidence' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "ADV-27: Detects PASS acceptance gate with empty evidence string" {
            $mockDir = script:New-ValidMockRepo
            try {
                $mPath = Join-Path $mockDir 'FINAL-ACCEPTANCE-MATRIX.json'
                $data = Get-Content -LiteralPath $mPath -Raw | ConvertFrom-Json
                $data.gates[0].evidence = ""
                $data.gates[0].notes = ""
                $data | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $mPath -Encoding utf8

                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'valid non-empty evidence' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "ADV-28: Detects open defect in defect register" {
            $mockDir = script:New-ValidMockRepo
            try {
                $dPath = Join-Path $mockDir 'FINAL-DEFECT-REGISTER.json'
                $data = Get-Content -LiteralPath $dPath -Raw | ConvertFrom-Json
                $data.summary.openDefects = 1
                $data | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $dPath -Encoding utf8
                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'reports zero open defects' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }
    }

    Context "Adversarial Provenance Attacks (D5)" {
        It "ADV-29: Detects invalid sourceCommit format (non-40 character hex)" {
            $mockDir = script:New-ValidMockRepo
            try {
                $pPath = Join-Path $mockDir 'FINAL-RELEASE-PROVENANCE.json'
                $data = Get-Content -LiteralPath $pPath -Raw | ConvertFrom-Json
                $data.git.sourceCommit = "invalid_abbreviated_sha"
                $data | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $pPath -Encoding utf8
                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'valid 40-char SHA' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "ADV-30: Detects version divergence between VERSION file and provenance" {
            $mockDir = script:New-ValidMockRepo
            try {
                Set-Content -LiteralPath (Join-Path $mockDir 'VERSION') -Value "3.0.0.0`n" -Encoding utf8
                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'declared version matches VERSION' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }
    }

    Context "Adversarial Packaging & Static Analysis Attacks (D6, D7)" {
        It "ADV-31: Detects stale packaging verification report (size/hash mismatch)" {
            $mockDir = script:New-ValidMockRepo
            try {
                $pPath = Join-Path $mockDir 'FINAL-PACKAGING-VERIFICATION.json'
                $data = Get-Content -LiteralPath $pPath -Raw | ConvertFrom-Json
                $data.releaseArchive.sizeBytes = 497196
                $data.releaseArchive.sha256 = "e0b64a7b924f87d7c333bc7960ee3c4a47ed2ea08943fac53f6567188eb96a93"
                $data | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $pPath -Encoding utf8
                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Category -eq 'Packaging' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "ADV-32: Detects static analysis error count greater than zero" {
            $mockDir = script:New-ValidMockRepo
            try {
                $psaPath = Join-Path $mockDir 'logs\psscriptanalyzer-results.json'
                $data = Get-Content -LiteralPath $psaPath -Raw | ConvertFrom-Json
                $data.Summary.Errors = 1
                $data | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $psaPath -Encoding utf8
                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'zero mandatory errors' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }
    }

    Context "Adversarial MCP, Defect & Inventory Attacks (D8)" {
        It "ADV-33: Detects MCP liveProbed count tampering in TOOL-COVERAGE" {
            $mockDir = script:New-ValidMockRepo
            try {
                $mcpInv = @{ totalTools = 44; version = "2.1.3.2.4"; tools = @() } | ConvertTo-Json -Depth 3
                Set-Content -LiteralPath (Join-Path $mockDir 'FINAL-MCP-TOOL-INVENTORY.json') -Value $mcpInv -Encoding utf8

                $mcpMat = @{ version = "2.1.3.2.4"; summary = @{ totalTools = 44; liveFunctionalProbesPassed = 13; technicalExemptionCount = 31; status = "PASS" } } | ConvertTo-Json -Depth 3
                Set-Content -LiteralPath (Join-Path $mockDir 'FINAL-MCP-VERIFICATION-MATRIX.json') -Value $mcpMat -Encoding utf8

                $mcpCov = @{ Version = "2.1.3.2.4"; AuditSummary = @{ TotalToolsDiscovered = 44; TotalToolsLiveProbed = 5; TotalToolsSchemaOnly = 31 } } | ConvertTo-Json -Depth 3
                Set-Content -LiteralPath (Join-Path $mockDir 'FINAL-MCP-TOOL-COVERAGE.json') -Value $mcpCov -Encoding utf8

                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'liveProbed count consistent' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "ADV-34: Detects defect register version divergence from VERSION" {
            $mockDir = script:New-ValidMockRepo
            try {
                $dPath = Join-Path $mockDir 'FINAL-DEFECT-REGISTER.json'
                $data = Get-Content -LiteralPath $dPath -Raw | ConvertFrom-Json
                $data | Add-Member -NotePropertyName 'version' -NotePropertyValue '3.0.0' -Force
                $data | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $dPath -Encoding utf8
                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'Defect register version matches VERSION' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "ADV-35: Detects defect register array count vs summary mismatch" {
            $mockDir = script:New-ValidMockRepo
            try {
                $dPath = Join-Path $mockDir 'FINAL-DEFECT-REGISTER.json'
                $data = Get-Content -LiteralPath $dPath -Raw | ConvertFrom-Json
                $data | Add-Member -NotePropertyName 'version' -NotePropertyValue '2.1.3.2.4' -Force
                $data.summary.totalDefects = 99
                $data.summary.closedDefects = 99
                $data | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $dPath -Encoding utf8
                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'array count matches summary' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "ADV-36: Detects stale release archive hash in RELEASE-INVENTORY" {
            $mockDir = script:New-ValidMockRepo
            try {
                $riObj = @{
                    version = "2.1.3.2.4"
                    releaseArchive = @{
                        fileName = "antigravity-setup-v2.1.3.2.4-master.zip"
                        sizeBytes = 497196
                        sha256 = "e0b64a7b924f87d7c333bc7960ee3c4a47ed2ea08943fac53f6567188eb96a93"
                    }
                } | ConvertTo-Json -Depth 3
                Set-Content -LiteralPath (Join-Path $mockDir 'FINAL-RELEASE-INVENTORY.json') -Value $riObj -Encoding utf8

                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'RELEASE-INVENTORY archive hash matches' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }
    }
}
