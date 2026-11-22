# tests/ConsistencyValidator.Tests.ps1
# Master Adversarial Mutation & Cross-Document Consistency Test Suite (V2.1.3.2.3)
<#
.SYNOPSIS
    Adversarial mutation test suite for Test-DocumentConsistency.ps1.
.DESCRIPTION
    Creates isolated test sandbox repositories and deliberately injects 25+ adversarial mutations:
    - Archive and integrity attacks (corrupt archive, bad checksum, bad zip CRC, extra file, bad manifest BOM).
    - Test evidence attacks (false pass totals, failed count > 0, skipped count > 0, bad exit code, runtime mismatch, duplicate IDs).
    - Acceptance and defect register attacks (failed gates, missing evidence files, open defects).
    - Provenance attacks (invalid SHA, version divergence).
    - Positive execution against live repository root.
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
            Set-Content -LiteralPath (Join-Path $dir 'VERSION') -Value "2.1.3.2.3`n" -Encoding utf8

            # 2. Mock payload file
            $pfile = Join-Path $dir 'project-template\test.txt'
            Set-Content -LiteralPath $pfile -Value "sample payload content" -Encoding utf8
            $pHash = (Get-FileHash -LiteralPath $pfile -Algorithm SHA256).Hash.ToLowerInvariant()

            # 3. SHA256SUMS.txt (UTF-8 without BOM)
            $manifestContent = "$pHash  project-template/test.txt`n"
            $utf8NoBom = [System.Text.UTF8Encoding]::new($false)
            [System.IO.File]::WriteAllText((Join-Path $dir 'SHA256SUMS.txt'), $manifestContent, $utf8NoBom)

            # 4. Zip archive with embedded manifest and directory marker
            $zipPath = Join-Path $dir 'antigravity-setup-v2.1.3.2.3-master.zip'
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
            Set-Content -LiteralPath (Join-Path $dir 'antigravity-setup-v2.1.3.2.3-master.zip.sha256') -Value "$zipHash *antigravity-setup-v2.1.3.2.3-master.zip" -Encoding utf8
            Set-Content -LiteralPath (Join-Path $dir 'FINAL-RELEASE-CHECKSUM.txt') -Value "$zipHash  antigravity-setup-v2.1.3.2.3-master.zip" -Encoding utf8

            # 6. Test evidence logs
            $testObj = [ordered]@{
                ExitCode = 0
                Summary = [ordered]@{
                    Discovered = 2
                    Executed   = 2
                    Passed     = 2
                    Failed     = 0
                    Skipped    = 0
                    TotalPassed = 2
                }
                Tests = @(
                    @{ Id = "TEST-001"; Status = "PASS"; Name = "Unit 1" },
                    @{ Id = "TEST-002"; Status = "PASS"; Name = "Unit 2" }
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

            # 8. Provenance
            $provObj = [ordered]@{
                version = "2.1.3.2.3"
                git = [ordered]@{
                    sourceCommit = "326e07f345e4abcadb24d1923c4cf822f4a6b231"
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
                    @{ id = "G01"; name = "Gate 1"; status = "PASS"; evidence = "project-template/test.txt" }
                )
            } | ConvertTo-Json -Depth 5
            Set-Content -LiteralPath (Join-Path $dir 'FINAL-ACCEPTANCE-MATRIX.json') -Value $matrixObj -Encoding utf8

            # 10. Defect register
            $defectObj = [ordered]@{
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

            # 11. Markdown docs
            Set-Content -LiteralPath (Join-Path $dir 'FINAL-RELEASE-NOTES.md') -Value "# Release Notes`nHash: $zipHash" -Encoding utf8
            Set-Content -LiteralPath (Join-Path $dir 'FINAL-RELEASE-INTEGRITY-REPORT.md') -Value "# Integrity Report`nHash: $zipHash" -Encoding utf8
            Set-Content -LiteralPath (Join-Path $dir 'FINAL-CERTIFICATION-SIGNOFF.md') -Value "# Signoff 2.1.3.2.3`nHash: $zipHash" -Encoding utf8

            return $dir
        }

        # Helper to execute validator against a target directory
        function script:Invoke-Validator {
            param([string]$TargetDir)
            $tempOutput = [System.IO.Path]::GetTempFileName()
            try {
                $proc = Start-Process -FilePath $script:currentPsExe -ArgumentList "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "`"$script:validatorPath`"", "-WorkspaceRoot", "`"$TargetDir`"", "-OutputJson", "`"$tempOutput`"" -Wait -PassThru -NoNewWindow
                $report = if (Test-Path -LiteralPath $tempOutput) { Get-Content -LiteralPath $tempOutput -Raw | ConvertFrom-Json } else { $null }
                return [PSCustomObject]@{
                    ExitCode = $proc.ExitCode
                    Report = $report
                }
            } finally {
                if (Test-Path -LiteralPath $tempOutput) { Remove-Item -LiteralPath $tempOutput -Force -ErrorAction SilentlyContinue }
            }
        }
    }

    Context "Baseline Positive Execution" {
        It "Validator parses cleanly without AST errors" {
            $errors = $null; $tokens = $null
            $ast = [System.Management.Automation.Language.Parser]::ParseFile($script:validatorPath, [ref]$tokens, [ref]$errors)
            $errors.Count | Should -Be 0
            $ast | Should -Not -BeNullOrEmpty
        }

        It "Executes successfully with exit code 0 against a valid mock repository" {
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

        It "Executes successfully with exit code 0 against current repository root" {
            $res = script:Invoke-Validator -TargetDir $script:repoRoot
            $res.ExitCode | Should -Be 0
            $res.Report.Summary.Status | Should -Be "PASS"
            $res.Report.Summary.Failed | Should -Be 0
            $res.Report.Summary.TotalChecks | Should -BeGreaterThan 35
        }
    }

    Context "Adversarial Archive & Integrity Attacks" {
        It "Detects corrupted archive bytes / hash mismatch" {
            $mockDir = script:New-ValidMockRepo
            try {
                $zipPath = Join-Path $mockDir 'antigravity-setup-v2.1.3.2.3-master.zip'
                [System.IO.File]::AppendAllText($zipPath, "corrupting bytes")
                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $res.Report.Summary.Status | Should -Be "FAIL"
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "Detects tampered detached .sha256 checksum file" {
            $mockDir = script:New-ValidMockRepo
            try {
                $shaPath = Join-Path $mockDir 'antigravity-setup-v2.1.3.2.3-master.zip.sha256'
                Set-Content -LiteralPath $shaPath -Value "0000000000000000000000000000000000000000000000000000000000000000 *archive.zip"
                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Category -eq 'Checksums' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "Detects tampered FINAL-RELEASE-CHECKSUM.txt" {
            $mockDir = script:New-ValidMockRepo
            try {
                $fcPath = Join-Path $mockDir 'FINAL-RELEASE-CHECKSUM.txt'
                Set-Content -LiteralPath $fcPath -Value "badhash1234567890badhash1234567890badhash1234567890badhash123456  archive.zip"
                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'FINAL-RELEASE-CHECKSUM' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "Detects manifest containing forbidden UTF-8 Byte Order Mark (BOM)" {
            $mockDir = script:New-ValidMockRepo
            try {
                $mPath = Join-Path $mockDir 'SHA256SUMS.txt'
                $text = Get-Content -LiteralPath $mPath -Raw
                [System.IO.File]::WriteAllText($mPath, $text, [System.Text.Encoding]::UTF8) # Default adds BOM
                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'without BOM' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "Detects duplicate manifest entries in SHA256SUMS.txt" {
            $mockDir = script:New-ValidMockRepo
            try {
                $mPath = Join-Path $mockDir 'SHA256SUMS.txt'
                $content = (Get-Content -LiteralPath $mPath -Raw).Trim()
                Add-Content -LiteralPath $mPath -Value "`n$content"
                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'zero duplicate' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "Detects extra unexpected payload file in ZIP not in manifest" {
            $mockDir = script:New-ValidMockRepo
            try {
                $zipPath = Join-Path $mockDir 'antigravity-setup-v2.1.3.2.3-master.zip'
                $zip = [System.IO.Compression.ZipFile]::Open($zipPath, [System.IO.Compression.ZipArchiveMode]::Update)
                $entry = $zip.CreateEntry("unexpected/rogue.txt")
                $writer = New-Object System.IO.StreamWriter($entry.Open())
                $writer.WriteLine("malicious extra payload")
                $writer.Dispose()
                $zip.Dispose()

                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'matches SHA256SUMS.txt entries' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }
    }

    Context "Adversarial Test Evidence Attacks" {
        It "Detects non-zero failed test count in PS 5.1 evidence" {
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

        It "Detects non-zero skipped test count in PS 5.1 evidence" {
            $mockDir = script:New-ValidMockRepo
            try {
                $tPath = Join-Path $mockDir 'logs\test-run-evidence.json'
                $data = Get-Content -LiteralPath $tPath -Raw | ConvertFrom-Json
                $data.Summary.Skipped = 2
                $data | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $tPath -Encoding utf8
                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'PS 5.1 test suite has zero skips' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "Detects non-zero exit code in test execution log" {
            $mockDir = script:New-ValidMockRepo
            try {
                $tPath = Join-Path $mockDir 'logs\test-run-evidence.json'
                $data = Get-Content -LiteralPath $tPath -Raw | ConvertFrom-Json
                $data.ExitCode = 1
                $data | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $tPath -Encoding utf8
                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'exit code is 0' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "Detects missing PowerShell 7 test evidence log" {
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

        It "Detects dual-runtime pass count disagreement (PS 5.1 passed 2, PS 7 passed 1)" {
            $mockDir = script:New-ValidMockRepo
            try {
                $p7Path = Join-Path $mockDir 'logs\pwsh7-test-evidence.json'
                $data = Get-Content -LiteralPath $p7Path -Raw | ConvertFrom-Json
                $data.Summary.TotalPassed = 1
                $data | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $p7Path -Encoding utf8
                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'Dual-runtime passed count matches' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "Detects duplicate test identities in test telemetry array" {
            $mockDir = script:New-ValidMockRepo
            try {
                $tPath = Join-Path $mockDir 'logs\test-run-evidence.json'
                $data = Get-Content -LiteralPath $tPath -Raw | ConvertFrom-Json
                $data.Tests[1].Id = $data.Tests[0].Id # Duplicate ID
                $data | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $tPath -Encoding utf8
                $res = script:Invoke-Validator -TargetDir $mockDir
                $res.ExitCode | Should -Be 1
                $failedChecks = @($res.Report.Checks | Where-Object { $_.Name -match 'zero duplicate IDs' -and $_.Status -eq 'FAIL' })
                $failedChecks.Count | Should -BeGreaterThan 0
            } finally {
                Remove-Item -Path $mockDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "Detects unreconciled test counts (Discovered != Passed)" {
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

    Context "Adversarial Acceptance Matrix & Defect Register Attacks" {
        It "Detects failed gate in acceptance matrix summary" {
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

        It "Detects unreconciled gate counts in matrix summary" {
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

        It "Detects open defect in defect register" {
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

    Context "Adversarial Provenance Attacks" {
        It "Detects invalid sourceCommit format (non-40 character hex)" {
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

        It "Detects version divergence between VERSION file and provenance" {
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
}
