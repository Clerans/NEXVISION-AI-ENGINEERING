# tests/ConsistencyValidator.Tests.ps1
# Unit Tests for Master Document Consistency Validator Harness

Describe "Master Document Consistency Validator Harness" {
    BeforeAll {
        $scriptRoot = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
        $script:repoRoot = Split-Path -Path $scriptRoot -Parent
        $script:validatorPath = Join-Path -Path $scriptRoot -ChildPath "Test-DocumentConsistency.ps1"
        $script:currentPsExe = (Get-Process -Id $PID).Path
    }

    It "Validator script exists and parses cleanly without AST errors" {
        Test-Path -LiteralPath $script:validatorPath | Should -Be $true
        $errors = $null
        $tokens = $null
        $ast = [System.Management.Automation.Language.Parser]::ParseFile($script:validatorPath, [ref]$tokens, [ref]$errors)
        $errors.Count | Should -Be 0
        $ast | Should -Not -BeNullOrEmpty
    }

    It "Executes successfully against repository root with exit code 0" {
        $tempOutput = [System.IO.Path]::GetTempFileName()
        try {
            $proc = Start-Process -FilePath $script:currentPsExe -ArgumentList "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "`"$script:validatorPath`"", "-WorkspaceRoot", "`"$script:repoRoot`"", "-OutputJson", "`"$tempOutput`"" -Wait -PassThru -NoNewWindow
            $proc.ExitCode | Should -Be 0
            Test-Path -LiteralPath $tempOutput | Should -Be $true
            $report = Get-Content -LiteralPath $tempOutput -Raw | ConvertFrom-Json
            $report.Summary.Status | Should -Be "PASS"
            $report.Summary.Failed | Should -Be 0
            $report.Summary.TotalChecks | Should -BeGreaterThan 30
        } finally {
            if (Test-Path -LiteralPath $tempOutput) { Remove-Item -LiteralPath $tempOutput -Force }
        }
    }

    It "Detects failures and returns exit code 1 when targeted at an invalid or empty directory" {
        $emptyTempDir = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath ([System.Guid]::NewGuid().ToString())
        New-Item -ItemType Directory -Path $emptyTempDir -Force | Out-Null
        $tempOutput = [System.IO.Path]::GetTempFileName()
        try {
            $proc = Start-Process -FilePath $script:currentPsExe -ArgumentList "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "`"$script:validatorPath`"", "-WorkspaceRoot", "`"$emptyTempDir`"", "-OutputJson", "`"$tempOutput`"" -Wait -PassThru -NoNewWindow
            $proc.ExitCode | Should -Be 1
            $report = Get-Content -LiteralPath $tempOutput -Raw | ConvertFrom-Json
            $report.Summary.Status | Should -Be "FAIL"
            $report.Summary.Failed | Should -BeGreaterThan 0
        } finally {
            if (Test-Path -LiteralPath $emptyTempDir) { Remove-Item -LiteralPath $emptyTempDir -Recurse -Force }
            if (Test-Path -LiteralPath $tempOutput) { Remove-Item -LiteralPath $tempOutput -Force }
        }
    }
}
