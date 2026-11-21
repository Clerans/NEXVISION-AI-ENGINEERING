# tests/Unit.Tests.ps1
# Automated Unit Test Suite for Antigravity Setup Toolkit (V2.1.3.2.2 Master Edition)

$RepoRoot = if ($PSScriptRoot) { Split-Path $PSScriptRoot -Parent } else { (Get-Location).Path }
$GlobalInstaller = Join-Path $RepoRoot '1-install-global.ps1'
$ProjectApplier  = Join-Path $RepoRoot '2-apply-to-project.ps1'
$Uninstaller     = Join-Path $RepoRoot '3-uninstall.ps1'
$Verifier        = Join-Path $RepoRoot 'verify-setup.ps1'

Describe "Antigravity Setup - Unit Tests" {
    
    Context "1. Static Analysis & PowerShell AST Syntax Parsing" {
        $scripts = @($GlobalInstaller, $ProjectApplier, $Uninstaller, $Verifier)
        
        foreach ($s in $scripts) {
            It "Should parse $(Split-Path $s -Leaf) without syntax or token errors" {
                $tokens = $null; $errors = $null
                $ast = [System.Management.Automation.Language.Parser]::ParseFile($s, [ref]$tokens, [ref]$errors)
                $errors.Count | Should Be 0
            }

            It "Should NOT contain dangerous Invoke-Expression in $(Split-Path $s -Leaf)" {
                $tokens = $null; $errors = $null
                $ast = [System.Management.Automation.Language.Parser]::ParseFile($s, [ref]$tokens, [ref]$errors)
                $iexCommands = $ast.FindAll({
                    param($node)
                    if ($node -is [System.Management.Automation.Language.CommandAst]) {
                        return ($node.GetCommandName() -match '^(Invoke-Expression|iex)$')
                    }
                    return $false
                }, $true)
                (@($iexCommands).Count) | Should Be 0
            }
        }
    }

    Context "2. Project Template Structure & Constraints" {
        $templateDir = Join-Path $RepoRoot 'project-template'

        It "Should contain exactly 63 template files in V2.1.3.2.2 Master Edition" {
            $files = Get-ChildItem -Path $templateDir -Recurse -File
            $files.Count | Should Be 63
        }

        It "All workflow, rule, and skill files must be under 12,000 characters limit" {
            $agentFiles = Get-ChildItem -Path (Join-Path $templateDir '.agents') -Recurse -File
            foreach ($af in $agentFiles) {
                $len = (Get-Content $af.FullName -Raw).Length
                $len | Should BeLessThan 12000
            }
        }

        It "Should contain valid PINNED_DEPENDENCIES.json catalog" {
            $depFile = Join-Path $templateDir 'docs\standards\PINNED_DEPENDENCIES.json'
            (Test-Path $depFile) | Should Be $true
            $json = Get-Content $depFile -Raw | ConvertFrom-Json
            $json.version | Should Be '2.1.3.2.2'
            $json.dependencies.playwrightMcp.pinnedVersion | Should Be '0.0.82'
            $json.dependencies.context7Mcp.pinnedVersion | Should Be '4.7.3'
            $json.dependencies.scraplingAi.pinnedVersion | Should Be '0.5.1'
        }

        It "Should contain all 15 standardized documentation templates" {
            $templatesDir = Join-Path $templateDir 'docs\templates'
            $expectedTemplates = @(
                'PRD.md', 'TRD.md', 'ARCHITECTURE.md', 'APP_FLOW.md', 'UI_UX_DESIGN.md',
                'BACKEND_SCHEMA.md', 'API_SPECIFICATION.md', 'IMPLEMENTATION_PLAN.md',
                'SECURITY.md', 'TEST_PLAN.md', 'DEPLOYMENT.md', 'DECISIONS.md',
                'MEMORY.md', 'TASKS.md', 'CHANGELOG.md'
            )
            foreach ($t in $expectedTemplates) {
                (Test-Path (Join-Path $templatesDir $t)) | Should Be $true
            }
        }

        It "Should contain all 12 modern Agent Skills" {
            $skillsDir = Join-Path $templateDir '.agents\skills'
            $expectedSkills = @(
                'project-init', 'project-docs', 'architecture-review', 'ui-review',
                'security-audit', 'playwright-testing', 'seo-audit', 'performance-audit',
                'accessibility-audit', 'release-readiness', 'mcp-diagnostics', 'powershell-setup-verify'
            )
            foreach ($sk in $expectedSkills) {
                (Test-Path (Join-Path $skillsDir "$sk\SKILL.md")) | Should Be $true
            }
        }
    }

    Context "3. MCP Configuration Atomic Replacement Logic" {
        It "Should atomically replace target file and create backup without data loss" {
            $tmpDir = Join-Path ([System.IO.Path]::GetTempPath()) ("agy-unit-mcp-" + [System.Guid]::NewGuid().ToString('N'))
            New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null
            try {
                $target = Join-Path $tmpDir "mcp_config.json"
                $backup = Join-Path $tmpDir "mcp_config.json.bak"
                $tempFile = Join-Path $tmpDir "mcp_config.json.tmp"

                Set-Content -Path $target -Value '{"mcpServers":{"context7":{"command":"test"}}}'
                Set-Content -Path $tempFile -Value '{"mcpServers":{"context7":{"command":"test"},"playwright":{"command":"npx"}}}'

                [System.IO.File]::Replace($tempFile, $target, $backup)

                (Test-Path $target) | Should Be $true
                (Test-Path $backup) | Should Be $true
                (Test-Path $tempFile) | Should Be $false

                $finalJson = Get-Content $target -Raw | ConvertFrom-Json
                $finalJson.mcpServers.PSObject.Properties['playwright'] | Should Not Be $null
                $finalJson.mcpServers.PSObject.Properties['context7'] | Should Not Be $null
            } finally {
                Remove-Item -Path $tmpDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }
    }

    Context "4. Security & Path Boundary Validation" {
        It "Should reject drive root as a target path in 2-apply-to-project.ps1" {
            $rootPath = "$($env:SystemDrive)\"
            $res = powershell -ExecutionPolicy Bypass -File $ProjectApplier -ProjectPath $rootPath -DryRun 2>&1
            $resString = ($res | Out-String)
            $resString | Should Match "Security violation"
        }

        It "Should reject Windows system directory as a target path in 2-apply-to-project.ps1" {
            $winPath = [System.Environment]::GetFolderPath([System.Environment+SpecialFolder]::Windows)
            $res = powershell -ExecutionPolicy Bypass -File $ProjectApplier -ProjectPath $winPath -DryRun 2>&1
            $resString = ($res | Out-String)
            $resString | Should Match "Security violation"
        }
    }

    Context "5. Release Manifest SHA-256 Integrity Verification" {
        $testsDir = if ($PSScriptRoot) { $PSScriptRoot } else { Join-Path (Get-Location).Path 'tests' }
        $integrityScript = Join-Path $testsDir 'Test-ReleaseIntegrity.ps1'
        $testEnvDir = Join-Path ([System.IO.Path]::GetTempPath()) ("agy-manifest-test-" + [System.Guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Path $testEnvDir -Force | Out-Null

        $sampleFile = Join-Path $testEnvDir 'sample.txt'
        Set-Content -Path $sampleFile -Value 'hello world' -Encoding utf8
        $sampleHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $sampleFile).Hash.ToLowerInvariant()
        $manifestPath = Join-Path $testEnvDir 'SHA256SUMS.txt'

        It "All valid files pass verification" {
            Set-Content -Path $manifestPath -Value "$sampleHash  sample.txt" -Encoding utf8
            $null = powershell -ExecutionPolicy Bypass -File $integrityScript -TargetDirectory $testEnvDir -ManifestPath $manifestPath
            $LASTEXITCODE | Should Be 0
        }

        It "Modified file fails verification" {
            Set-Content -Path $sampleFile -Value 'tampered content' -Encoding utf8
            $null = powershell -ExecutionPolicy Bypass -File $integrityScript -TargetDirectory $testEnvDir -ManifestPath $manifestPath 2>&1
            $LASTEXITCODE | Should Be 1
            Set-Content -Path $sampleFile -Value 'hello world' -Encoding utf8
        }

        It "Missing file fails verification" {
            Set-Content -Path $manifestPath -Value "$sampleHash  nonexistent.txt" -Encoding utf8
            $null = powershell -ExecutionPolicy Bypass -File $integrityScript -TargetDirectory $testEnvDir -ManifestPath $manifestPath 2>&1
            $LASTEXITCODE | Should Be 1
        }

        It "Malformed hash fails verification" {
            Set-Content -Path $manifestPath -Value "123notahash  sample.txt" -Encoding utf8
            $null = powershell -ExecutionPolicy Bypass -File $integrityScript -TargetDirectory $testEnvDir -ManifestPath $manifestPath 2>&1
            $LASTEXITCODE | Should Be 1
        }

        It "Duplicate manifest entry fails verification" {
            Set-Content -Path $manifestPath -Value "$sampleHash  sample.txt`n$sampleHash  sample.txt" -Encoding utf8
            $null = powershell -ExecutionPolicy Bypass -File $integrityScript -TargetDirectory $testEnvDir -ManifestPath $manifestPath 2>&1
            $LASTEXITCODE | Should Be 1
        }

        It "Path traversal entry fails verification" {
            Set-Content -Path $manifestPath -Value "$sampleHash  ..\sample.txt" -Encoding utf8
            $null = powershell -ExecutionPolicy Bypass -File $integrityScript -TargetDirectory $testEnvDir -ManifestPath $manifestPath 2>&1
            $LASTEXITCODE | Should Be 1
        }

        It "Empty manifest fails verification" {
            Set-Content -Path $manifestPath -Value "" -Encoding utf8
            $null = powershell -ExecutionPolicy Bypass -File $integrityScript -TargetDirectory $testEnvDir -ManifestPath $manifestPath 2>&1
            $LASTEXITCODE | Should Be 1
        }

        It "Manifest encoded in UTF-8 WITH BOM passes verification" {
            $utf8Bom = New-Object System.Text.UTF8Encoding($true)
            [System.IO.File]::WriteAllLines($manifestPath, [string[]]@("$sampleHash  sample.txt"), $utf8Bom)
            $null = powershell -ExecutionPolicy Bypass -File $integrityScript -TargetDirectory $testEnvDir -ManifestPath $manifestPath
            $LASTEXITCODE | Should Be 0
        }

        It "Manifest encoded in UTF-8 WITHOUT BOM passes verification" {
            $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
            [System.IO.File]::WriteAllLines($manifestPath, [string[]]@("$sampleHash  sample.txt"), $utf8NoBom)
            $null = powershell -ExecutionPolicy Bypass -File $integrityScript -TargetDirectory $testEnvDir -ManifestPath $manifestPath
            $LASTEXITCODE | Should Be 0
        }

        It "Manifest with spaces and nested directories passes verification" {
            $nestedDir = Join-Path $testEnvDir 'nested subfolder'
            New-Item -ItemType Directory -Path $nestedDir -Force | Out-Null
            $nestedFile = Join-Path $nestedDir 'file with spaces.txt'
            Set-Content -Path $nestedFile -Value 'nested spaces' -Encoding utf8
            $nestedHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $nestedFile).Hash.ToLowerInvariant()
            $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
            [System.IO.File]::WriteAllLines($manifestPath, [string[]]@("$sampleHash  sample.txt", "$nestedHash  nested subfolder/file with spaces.txt"), $utf8NoBom)
            $null = powershell -ExecutionPolicy Bypass -File $integrityScript -TargetDirectory $testEnvDir -ManifestPath $manifestPath
            $LASTEXITCODE | Should Be 0
        }

        It "Strict inventory detects unexpected unmanifested files" {
            $unmanifested = Join-Path $testEnvDir 'extra-untracked.txt'
            Set-Content -Path $unmanifested -Value 'extra' -Encoding utf8
            $null = powershell -ExecutionPolicy Bypass -File $integrityScript -TargetDirectory $testEnvDir -ManifestPath $manifestPath -StrictInventory 2>&1
            $LASTEXITCODE | Should Be 1
            Remove-Item -Path $unmanifested -Force -ErrorAction SilentlyContinue
        }

        It "Strict inventory detects unexpected unmanifested log files in logs directory" {
            $testLogsDir = Join-Path $testEnvDir 'logs'
            New-Item -ItemType Directory -Path $testLogsDir -Force | Out-Null
            $unmanifestedLog = Join-Path $testLogsDir 'unmanifested-audit.json'
            Set-Content -Path $unmanifestedLog -Value '{"tampered":true}' -Encoding utf8
            $null = powershell -ExecutionPolicy Bypass -File $integrityScript -TargetDirectory $testEnvDir -ManifestPath $manifestPath -StrictInventory 2>&1
            $LASTEXITCODE | Should Be 1
            Remove-Item -Path $testLogsDir -Recurse -Force -ErrorAction SilentlyContinue
        }

        Remove-Item -Path $testEnvDir -Recurse -Force -ErrorAction SilentlyContinue
    }

    Context "6. Release Pipeline Bypass Protection" {
        $packagerScript = Join-Path $RepoRoot 'package-release.ps1'

        It "package-release.ps1 should throw and fail closed when -SkipPreTests is passed without -DiagnosticOnly" {
            $output = powershell -ExecutionPolicy Bypass -Command "& '$packagerScript' -SkipPreTests" 2>&1 | Out-String
            $output | Should Match "Release policy violation: -SkipPreTests is permitted only when -DiagnosticOnly is explicitly specified"
        }
    }

    Context "7. PSScriptAnalyzer Static Analysis Gating" {
        $analyzerScript = Join-Path $PSScriptRoot 'Run-ScriptAnalyzer.ps1'

        It "Run-ScriptAnalyzer.ps1 should pass with exit code 0 and zero mandatory errors" {
            $null = powershell -ExecutionPolicy Bypass -File $analyzerScript
            $LASTEXITCODE | Should Be 0
        }
    }
}
