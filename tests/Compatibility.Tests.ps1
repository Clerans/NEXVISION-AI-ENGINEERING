# tests/Compatibility.Tests.ps1
# Master Compatibility Test Suite for Antigravity Setup Toolkit (V2.1 Master Edition)

$RepoRoot = if ($PSScriptRoot) { Split-Path $PSScriptRoot -Parent } else { (Get-Location).Path }
$ProjectApplier  = Join-Path $RepoRoot '2-apply-to-project.ps1'
$Uninstaller     = Join-Path $RepoRoot '3-uninstall.ps1'
$GlobalInstaller = Join-Path $RepoRoot '1-install-global.ps1'
$Verifier        = Join-Path $RepoRoot 'verify-setup.ps1'

Describe "Antigravity Setup - Compatibility Tests" {

    BeforeAll {
        $script:RepoRoot = if ($PSScriptRoot) { Split-Path $PSScriptRoot -Parent } else { (Get-Location).Path }
        $script:ProjectApplier  = Join-Path $script:RepoRoot '2-apply-to-project.ps1'
        $script:Uninstaller     = Join-Path $script:RepoRoot '3-uninstall.ps1'
        $script:GlobalInstaller = Join-Path $script:RepoRoot '1-install-global.ps1'
        $script:Verifier        = Join-Path $script:RepoRoot 'verify-setup.ps1'
        $script:currentPsExe    = (Get-Process -Id $PID).Path
        if (-not $script:currentPsExe -or -not (Test-Path -LiteralPath $script:currentPsExe)) {
            $script:currentPsExe = if ($PSVersionTable.PSEdition -eq 'Core') { 'pwsh.exe' } else { 'powershell.exe' }
        }
    }

    Context "1. Windows & PowerShell Runtime Compatibility" {
        It "Should run on Windows operating system" {
            $isWin = [System.Environment]::OSVersion.Platform -match 'Win'
            $isWin | Should -Be $true
        }

        It "Current PowerShell version must be >= 5.1" {
            $psVer = $PSVersionTable.PSVersion
            $isCompatible = ($psVer.Major -gt 5) -or ($psVer.Major -eq 5 -and $psVer.Minor -ge 1)
            $isCompatible | Should -Be $true
        }

        It "Scripts must parse cleanly under strict mode 2.0" {
            $scripts = @($script:GlobalInstaller, $script:ProjectApplier, $script:Uninstaller, $script:Verifier)
            foreach ($s in $scripts) {
                $content = Get-Content $s -Raw
                $content | Should -Match 'Set-StrictMode -Version 2\.0'
            }
        }
    }

    Context "2. UTF-8 Encoding & Multilingual Path Handling" {
        BeforeAll {
            $script:unicodeTestDir = Join-Path ([System.IO.Path]::GetTempPath()) ("agy-compat-測試-한국어-🚀-" + [System.Guid]::NewGuid().ToString('N'))
        }

        AfterAll {
            if ($script:unicodeTestDir -and (Test-Path $script:unicodeTestDir)) {
                Remove-Item -Path $script:unicodeTestDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "Should apply project template to complex multilingual path" {
            $output = & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $script:ProjectApplier -ProjectPath $script:unicodeTestDir | Out-String
            $output | Should -Not -BeNullOrEmpty
            $LASTEXITCODE | Should -Be 0

            $manifestPath = Join-Path $script:unicodeTestDir '.agents\manifest.json'
            (Test-Path $manifestPath) | Should -Be $true

            $manifest = Get-Content $manifestPath -Raw | ConvertFrom-Json
            $manifest.totalFiles | Should -Be 63
        }

        It "Status check should succeed on complex multilingual path" {
            $output = & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $script:ProjectApplier -ProjectPath $script:unicodeTestDir -Status | Out-String
            $output | Should -Match "63 verified"
            $LASTEXITCODE | Should -Be 0
        }

        It "Uninstaller should cleanly remove files from complex multilingual path" {
            $output = & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $script:Uninstaller -ProjectPath $script:unicodeTestDir -Force | Out-String
            $output | Should -Not -BeNullOrEmpty
            $LASTEXITCODE | Should -Be 0

            (Test-Path (Join-Path $script:unicodeTestDir '.agents\manifest.json')) | Should -Be $false
        }
    }

    Context "3. Win32 Atomic File Replacement Support" {
        It "Target filesystem must support System.IO.File.Replace" {
            $testDir = Join-Path ([System.IO.Path]::GetTempPath()) ("agy-atomic-" + [System.Guid]::NewGuid().ToString('N'))
            New-Item -ItemType Directory -Path $testDir -Force | Out-Null
            try {
                $fileA = Join-Path $testDir "orig.json"
                $fileB = Join-Path $testDir "new.json"
                $fileBak = Join-Path $testDir "orig.bak"

                Set-Content -Path $fileA -Value '{"version": "1.0"}'
                Set-Content -Path $fileB -Value '{"version": "2.0"}'

                [System.IO.File]::Replace($fileB, $fileA, $fileBak)

                (Test-Path $fileA) | Should -Be $true
                (Test-Path $fileBak) | Should -Be $true
                (Test-Path $fileB) | Should -Be $false

                (Get-Content $fileA -Raw) | Should -Match '"version": "2.0"'
                (Get-Content $fileBak -Raw) | Should -Match '"version": "1.0"'
            } finally {
                Remove-Item -Path $testDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }
    }
}
