# tests/Integration.Tests.ps1
# Automated Integration Test Suite for Antigravity Setup Toolkit (V2.1.3.2.3 Master Edition)

$RepoRoot = Split-Path $PSScriptRoot -Parent
$ProjectApplier  = Join-Path $RepoRoot '2-apply-to-project.ps1'
$Uninstaller     = Join-Path $RepoRoot '3-uninstall.ps1'
$GlobalInstaller = Join-Path $RepoRoot '1-install-global.ps1'

Describe "Antigravity Setup - Integration Lifecycle Tests" {

    Context "1. Fresh Project Application Lifecycle" {
        $testProj = Join-Path ([System.IO.Path]::GetTempPath()) ("agy-it-" + [System.Guid]::NewGuid().ToString('N'))
        
        It "Should apply all 63 template files and generate manifest.json" {
            $output = powershell -ExecutionPolicy Bypass -File $ProjectApplier -ProjectPath $testProj
            $manifestPath = Join-Path $testProj '.agents\manifest.json'
            
            (Test-Path $manifestPath) | Should Be $true
            $manifest = Get-Content $manifestPath -Raw | ConvertFrom-Json
            $manifest.toolkitVersion | Should Be '2.1.3.2.3'
            $manifest.totalFiles | Should Be 63
            $manifest.files.Count | Should Be 63
        }

        It "Should be idempotent: applying again skips all 63 files without error" {
            $output = powershell -ExecutionPolicy Bypass -File $ProjectApplier -ProjectPath $testProj | Out-String
            $output | Should Match "63 skipped"
            $LASTEXITCODE | Should Be 0
        }

        It "Status check should verify 63 files as matching and uncorrupted" {
            $output = powershell -ExecutionPolicy Bypass -File $ProjectApplier -ProjectPath $testProj -Status | Out-String
            $output | Should Match "63 verified, 0 user-modified, 0 missing"
            $LASTEXITCODE | Should Be 0
        }

        It "Verify mode should return exit code 0 when all 63 files are intact" {
            $output = powershell -ExecutionPolicy Bypass -File $ProjectApplier -ProjectPath $testProj -Verify | Out-String
            $LASTEXITCODE | Should Be 0
            $output | Should Match "100% bit-for-bit integrity confirmed"
        }

        It "Should detect when a file is modified by a user" {
            $targetRule = Join-Path $testProj '.agents\rules\mcp-and-tool-safety.md'
            Add-Content -Path $targetRule -Value "`n# User added custom security rule"
            
            $output = powershell -ExecutionPolicy Bypass -File $ProjectApplier -ProjectPath $testProj -Status | Out-String
            $output | Should Match "1 user-modified"
            $output | Should Match "62 verified"
        }

        It "Verify mode should fail with exit code 1 when a file is modified" {
            $output = powershell -ExecutionPolicy Bypass -File $ProjectApplier -ProjectPath $testProj -Verify | Out-String
            $LASTEXITCODE | Should Be 1
        }

        It "Force mode should backup modified file before overwriting" {
            $output = powershell -ExecutionPolicy Bypass -File $ProjectApplier -ProjectPath $testProj -Force | Out-String
            $output | Should Match "Backed up:"
            $output | Should Match "1 backed up"

            $backups = @(Get-ChildItem -Path (Join-Path $testProj '.agents\.backups') -Recurse -File -ErrorAction SilentlyContinue)
            @($backups).Count | Should BeGreaterThan 0
        }

        It "Restore mode should restore backed up files safely" {
            # Modify a file again
            $targetRule = Join-Path $testProj '.agents\rules\mcp-and-tool-safety.md'
            Set-Content -Path $targetRule -Value "# Tampered file before restore"
            
            $output = powershell -ExecutionPolicy Bypass -File $ProjectApplier -ProjectPath $testProj -Restore | Out-String
            $LASTEXITCODE | Should Be 0
            $output | Should Match "Restore complete"
        }

        It "Uninstall should safely remove all toolkit files and clean directories" {
            $output = powershell -ExecutionPolicy Bypass -File $Uninstaller -ProjectPath $testProj -Force | Out-String
            $output | Should Match "Removed manifest"
            
            # Verify manifest is gone
            (Test-Path (Join-Path $testProj '.agents\manifest.json')) | Should Be $false
        }

        # Cleanup test directory
        Remove-Item -Path $testProj -Recurse -Force -ErrorAction SilentlyContinue
    }

    Context "2. Paths With Spaces and Unicode Characters" {
        $unicodeProj = Join-Path ([System.IO.Path]::GetTempPath()) ("agy-space-unicode 🚀 " + [System.Guid]::NewGuid().ToString('N'))

        It "Should successfully apply template to path containing spaces and Unicode" {
            $output = powershell -ExecutionPolicy Bypass -File $ProjectApplier -ProjectPath $unicodeProj | Out-String
            $LASTEXITCODE | Should Be 0
            
            $manifestPath = Join-Path $unicodeProj '.agents\manifest.json'
            (Test-Path $manifestPath) | Should Be $true
            
            $manifest = Get-Content $manifestPath -Raw | ConvertFrom-Json
            $manifest.totalFiles | Should Be 63
        }

        It "Should verify status on path containing spaces and Unicode" {
            $output = powershell -ExecutionPolicy Bypass -File $ProjectApplier -ProjectPath $unicodeProj -Status | Out-String
            $output | Should Match "63 verified, 0 user-modified, 0 missing"
            $LASTEXITCODE | Should Be 0
        }

        It "Should safely uninstall from path containing spaces and Unicode" {
            $output = powershell -ExecutionPolicy Bypass -File $Uninstaller -ProjectPath $unicodeProj | Out-String
            $LASTEXITCODE | Should Be 0
            
            (Test-Path (Join-Path $unicodeProj '.agents\manifest.json')) | Should Be $false
        }

        Remove-Item -Path $unicodeProj -Recurse -Force -ErrorAction SilentlyContinue
    }

    Context "3. Global Installer Dry-Run and Status Operations" {
        It "1-install-global.ps1 -Status should exit with code 0" {
            $output = powershell -ExecutionPolicy Bypass -File $GlobalInstaller -Status | Out-String
            $LASTEXITCODE | Should Be 0
            $output | Should Match "ALL REQUESTED ANTIGRAVITY GLOBAL COMPONENTS INSTALLED & VERIFIED"
        }

        It "1-install-global.ps1 -DryRun should simulate without error" {
            $output = powershell -ExecutionPolicy Bypass -File $GlobalInstaller -DryRun | Out-String
            $LASTEXITCODE | Should Be 0
            $output | Should Match "DRY-RUN"
        }
    }
}
