# tests/Integration.Tests.ps1
# Automated Integration Test Suite for Antigravity Setup Toolkit (V2.1.3.2.6 Master Edition)

$RepoRoot = if ($PSScriptRoot) { Split-Path $PSScriptRoot -Parent } else { (Get-Location).Path }
$ProjectApplier  = Join-Path $RepoRoot '2-apply-to-project.ps1'
$Uninstaller     = Join-Path $RepoRoot '3-uninstall.ps1'
$GlobalInstaller = Join-Path $RepoRoot '1-install-global.ps1'

Describe "Antigravity Setup - Integration Lifecycle Tests" {

    BeforeAll {
        $script:RepoRoot = if ($PSScriptRoot) { Split-Path $PSScriptRoot -Parent } else { (Get-Location).Path }
        $script:ProjectApplier  = Join-Path $script:RepoRoot '2-apply-to-project.ps1'
        $script:Uninstaller     = Join-Path $script:RepoRoot '3-uninstall.ps1'
        $script:GlobalInstaller = Join-Path $script:RepoRoot '1-install-global.ps1'
        $script:currentPsExe = (Get-Process -Id $PID).Path
        if (-not $script:currentPsExe -or -not (Test-Path -LiteralPath $script:currentPsExe)) {
            $script:currentPsExe = if ($PSVersionTable.PSEdition -eq 'Core') { 'pwsh.exe' } else { 'powershell.exe' }
        }
    }

    Context "1. Fresh Project Application Lifecycle" {
        BeforeAll {
            $script:testProj = Join-Path ([System.IO.Path]::GetTempPath()) ("agy-it-" + [System.Guid]::NewGuid().ToString('N'))
        }

        AfterAll {
            if ($script:testProj -and (Test-Path $script:testProj)) {
                Remove-Item -Path $script:testProj -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "Should apply all 63 template files and generate manifest.json" {
            $output = & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $script:ProjectApplier -ProjectPath $script:testProj | Out-String
            $output | Should -Not -BeNullOrEmpty
            $manifestPath = Join-Path $script:testProj '.agents\manifest.json'

            (Test-Path $manifestPath) | Should -Be $true
            $manifest = Get-Content $manifestPath -Raw | ConvertFrom-Json
            $manifest.toolkitVersion | Should -Be '2.1.3.2.6'
            $manifest.totalFiles | Should -Be 63
            $manifest.files.Count | Should -Be 63
        }

        It "Should be idempotent: applying again skips all 63 files without error" {
            $output = & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $script:ProjectApplier -ProjectPath $script:testProj | Out-String
            $output | Should -Match "63 skipped"
            $LASTEXITCODE | Should -Be 0
        }

        It "Status check should verify 63 files as matching and uncorrupted" {
            $output = & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $script:ProjectApplier -ProjectPath $script:testProj -Status | Out-String
            $output | Should -Match "63 verified, 0 user-modified, 0 missing"
            $LASTEXITCODE | Should -Be 0
        }

        It "Verify mode should return exit code 0 when all 63 files are intact" {
            $output = & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $script:ProjectApplier -ProjectPath $script:testProj -Verify | Out-String
            $LASTEXITCODE | Should -Be 0
            $output | Should -Match "100% bit-for-bit integrity confirmed"
        }

        It "Should detect when a file is modified by a user" {
            $targetRule = Join-Path $script:testProj '.agents\rules\mcp-and-tool-safety.md'
            Add-Content -Path $targetRule -Value "`n# User added custom security rule"

            $output = & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $script:ProjectApplier -ProjectPath $script:testProj -Status | Out-String
            $output | Should -Match "1 user-modified"
            $output | Should -Match "62 verified"
        }

        It "Verify mode should fail with exit code 1 when a file is modified" {
            $output = & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $script:ProjectApplier -ProjectPath $script:testProj -Verify | Out-String
            $output | Should -Match "Verification failed"
            $LASTEXITCODE | Should -Be 1
        }

        It "Force mode should backup modified file before overwriting" {
            $output = & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $script:ProjectApplier -ProjectPath $script:testProj -Force | Out-String
            $output | Should -Match "Backed up:"
            $output | Should -Match "1 backed up"

            $backups = @(Get-ChildItem -Path (Join-Path $script:testProj '.agents\.backups') -Recurse -File -ErrorAction SilentlyContinue)
            @($backups).Count | Should -BeGreaterThan 0
        }

        It "Restore mode should restore backed up files safely" {
            # Modify a file again
            $targetRule = Join-Path $script:testProj '.agents\rules\mcp-and-tool-safety.md'
            Set-Content -Path $targetRule -Value "# Tampered file before restore"

            $output = & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $script:ProjectApplier -ProjectPath $script:testProj -Restore | Out-String
            $LASTEXITCODE | Should -Be 0
            $output | Should -Match "Restore complete"
        }

        It "Uninstall should safely remove all toolkit files and clean directories" {
            $output = & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $script:Uninstaller -ProjectPath $script:testProj -Force | Out-String
            $output | Should -Match "Removed manifest"

            # Verify manifest is gone
            (Test-Path (Join-Path $script:testProj '.agents\manifest.json')) | Should -Be $false
        }
    }

    Context "2. Paths With Spaces and Unicode Characters" {
        BeforeAll {
            $script:unicodeProj = Join-Path ([System.IO.Path]::GetTempPath()) ("agy-space-unicode 🚀 " + [System.Guid]::NewGuid().ToString('N'))
        }

        AfterAll {
            if ($script:unicodeProj -and (Test-Path $script:unicodeProj)) {
                Remove-Item -Path $script:unicodeProj -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "Should successfully apply template to path containing spaces and Unicode" {
            $output = & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $script:ProjectApplier -ProjectPath $script:unicodeProj | Out-String
            $output | Should -Not -BeNullOrEmpty
            $LASTEXITCODE | Should -Be 0

            $manifestPath = Join-Path $script:unicodeProj '.agents\manifest.json'
            (Test-Path $manifestPath) | Should -Be $true

            $manifest = Get-Content $manifestPath -Raw | ConvertFrom-Json
            $manifest.totalFiles | Should -Be 63
        }

        It "Should verify status on path containing spaces and Unicode" {
            $output = & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $script:ProjectApplier -ProjectPath $script:unicodeProj -Status | Out-String
            $output | Should -Match "63 verified, 0 user-modified, 0 missing"
            $LASTEXITCODE | Should -Be 0
        }

        It "Should safely uninstall from path containing spaces and Unicode" {
            $output = & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $script:Uninstaller -ProjectPath $script:unicodeProj | Out-String
            $output | Should -Not -BeNullOrEmpty
            $LASTEXITCODE | Should -Be 0

            (Test-Path (Join-Path $script:unicodeProj '.agents\manifest.json')) | Should -Be $false
        }
    }

    Context "3. Global Installer Dry-Run and Status Operations" {
        It "1-install-global.ps1 -Status should exit with code 0" {
            $output = & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $script:GlobalInstaller -Status | Out-String
            $LASTEXITCODE | Should -Be 0
            $output | Should -Match "ALL REQUESTED ANTIGRAVITY GLOBAL COMPONENTS INSTALLED & VERIFIED"
        }

        It "1-install-global.ps1 -DryRun should simulate without error" {
            $output = & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $script:GlobalInstaller -DryRun | Out-String
            $LASTEXITCODE | Should -Be 0
            $output | Should -Match "DRY-RUN"
        }
    }
}
