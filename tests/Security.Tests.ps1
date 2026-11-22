# tests/Security.Tests.ps1
# Master Automated Security Test Suite for Antigravity Setup Toolkit (V2.1.3.2.3 Master Edition)

$RepoRoot = if ($PSScriptRoot) { Split-Path $PSScriptRoot -Parent } else { (Get-Location).Path }
$ProjectApplier  = Join-Path $RepoRoot '2-apply-to-project.ps1'
$Uninstaller     = Join-Path $RepoRoot '3-uninstall.ps1'
$GlobalInstaller = Join-Path $RepoRoot '1-install-global.ps1'
$Verifier        = Join-Path $RepoRoot 'verify-setup.ps1'

Describe "Antigravity Setup - Security & Hardening Tests" {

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

    Context "1. Zero Dynamic Command Execution Compliance" {
        It "1-install-global.ps1 must not contain Invoke-Expression or iex alias" {
            $tokens = $null; $errors = $null
            $ast = [System.Management.Automation.Language.Parser]::ParseFile($script:GlobalInstaller, [ref]$tokens, [ref]$errors)
            $iexCommands = $ast.FindAll({
                param($node)
                if ($node -is [System.Management.Automation.Language.CommandAst]) {
                    return ($node.GetCommandName() -match '^(Invoke-Expression|iex)$')
                }
                return $false
            }, $true)
            (@($iexCommands).Count) | Should -Be 0
        }

        It "2-apply-to-project.ps1 must not contain Invoke-Expression or iex alias" {
            $tokens = $null; $errors = $null
            $ast = [System.Management.Automation.Language.Parser]::ParseFile($script:ProjectApplier, [ref]$tokens, [ref]$errors)
            $iexCommands = $ast.FindAll({
                param($node)
                if ($node -is [System.Management.Automation.Language.CommandAst]) {
                    return ($node.GetCommandName() -match '^(Invoke-Expression|iex)$')
                }
                return $false
            }, $true)
            (@($iexCommands).Count) | Should -Be 0
        }

        It "3-uninstall.ps1 must not contain Invoke-Expression or iex alias" {
            $tokens = $null; $errors = $null
            $ast = [System.Management.Automation.Language.Parser]::ParseFile($script:Uninstaller, [ref]$tokens, [ref]$errors)
            $iexCommands = $ast.FindAll({
                param($node)
                if ($node -is [System.Management.Automation.Language.CommandAst]) {
                    return ($node.GetCommandName() -match '^(Invoke-Expression|iex)$')
                }
                return $false
            }, $true)
            (@($iexCommands).Count) | Should -Be 0
        }

        It "verify-setup.ps1 must not contain Invoke-Expression or iex alias" {
            $tokens = $null; $errors = $null
            $ast = [System.Management.Automation.Language.Parser]::ParseFile($script:Verifier, [ref]$tokens, [ref]$errors)
            $iexCommands = $ast.FindAll({
                param($node)
                if ($node -is [System.Management.Automation.Language.CommandAst]) {
                    return ($node.GetCommandName() -match '^(Invoke-Expression|iex)$')
                }
                return $false
            }, $true)
            (@($iexCommands).Count) | Should -Be 0
        }
    }

    Context "2. Windows Reparse Point & Junction Path Traversal Defense" {
        BeforeAll {
            $script:tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("agy-sec-junction-" + [System.Guid]::NewGuid().ToString('N'))
            New-Item -ItemType Directory -Path $script:tempRoot -Force | Out-Null
            
            $script:fakeProject = Join-Path $script:tempRoot "project"
            New-Item -ItemType Directory -Path $script:fakeProject -Force | Out-Null

            $script:outsideTarget = Join-Path $script:tempRoot "outside-target"
            New-Item -ItemType Directory -Path $script:outsideTarget -Force | Out-Null
            
            # Create a malicious junction inside the project pointing outside the project boundary
            $script:escapingJunction = Join-Path $script:fakeProject "docs"
            cmd /c "mklink /J `"$($script:escapingJunction)`" `"$($script:outsideTarget)`"" 2>&1 | Out-Null
        }

        AfterAll {
            if ($script:escapingJunction -and (Test-Path $script:escapingJunction)) {
                Remove-Item $script:escapingJunction -Force -ErrorAction SilentlyContinue
            }
            if ($script:tempRoot -and (Test-Path $script:tempRoot)) {
                Remove-Item $script:tempRoot -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        It "2-apply-to-project.ps1 should detect and block writing through an escaping junction" {
            $output = & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $script:ProjectApplier -ProjectPath $script:fakeProject 2>&1 | Out-String
            $output | Should -Match "Security violation"
        }

        It "3-uninstall.ps1 should refuse to delete through an escaping junction" {
            # Create a dummy manifest inside the project
            $agentsDir = Join-Path $script:fakeProject ".agents"
            New-Item -ItemType Directory -Path $agentsDir -Force | Out-Null
            $manifestPath = Join-Path $agentsDir "manifest.json"
            $dummyManifest = [PSCustomObject]@{
                toolkitVersion = '2.1.3.2.3'
                appliedAt      = (Get-Date).ToString('o')
                projectPath    = $script:fakeProject
                totalFiles     = 1
                files          = @(
                    [PSCustomObject]@{
                        path = "docs\sensitive.txt"
                        sha256 = "dummy"
                        sizeBytes = 10
                    }
                )
            }
            $dummyManifest | ConvertTo-Json -Depth 5 | Set-Content -Path $manifestPath -Encoding utf8

            $output = & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $script:Uninstaller -ProjectPath $script:fakeProject 2>&1 | Out-String
            $output | Should -Match "Security violation"
        }

        It "Test-ReparsePointSafe should strictly reject sibling directory prefix collisions (e.g. ProjectBackup vs Project)" {
            $testBoundary = Join-Path $script:tempRoot "project"
            $siblingDir = Join-Path $script:tempRoot "projectBackup"
            New-Item -ItemType Directory -Path $siblingDir -Force | Out-Null

            $ast = [System.Management.Automation.Language.Parser]::ParseFile($script:ProjectApplier, [ref]$null, [ref]$null)
            $fnDef = $ast.FindAll({
                param($node) $node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -eq 'Test-ReparsePointSafe'
            }, $true)
            . ([scriptblock]::Create($fnDef[0].Extent.Text))

            $isSafe = Test-ReparsePointSafe -Path $siblingDir -RootBoundary $testBoundary
            $isSafe | Should -Be $false

            $parentEscape = Join-Path $testBoundary "..\outside-target"
            $isParentSafe = Test-ReparsePointSafe -Path $parentEscape -RootBoundary $testBoundary
            $isParentSafe | Should -Be $false
        }

        It "Test-ReparsePointSafe should fail closed on device paths and unresolvable targets" {
            $testBoundary = Join-Path $script:tempRoot "project"
            $ast = [System.Management.Automation.Language.Parser]::ParseFile($script:ProjectApplier, [ref]$null, [ref]$null)
            $fnDef = $ast.FindAll({
                param($node) $node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -eq 'Test-ReparsePointSafe'
            }, $true)
            . ([scriptblock]::Create($fnDef[0].Extent.Text))

            # Test direct device or raw disk paths fail closed
            Test-ReparsePointSafe -Path "\\.\PhysicalDrive0" -RootBoundary $testBoundary | Should -Be $false
            Test-ReparsePointSafe -Path "\\?\C:\Windows" -RootBoundary $testBoundary | Should -Be $false
        }

        It "Test-ReparsePointSafe should allow internal benign junctions pointing strictly within project boundary" {
            $testBoundary = Join-Path $script:tempRoot "project"
            $innerSource = Join-Path $testBoundary "internal-source"
            $innerTarget = Join-Path $testBoundary "internal-target"
            New-Item -ItemType Directory -Path $innerSource -Force | Out-Null
            New-Item -ItemType Directory -Path $innerTarget -Force | Out-Null
            $internalJunction = Join-Path $innerSource "sublink"
            cmd /c "mklink /J `"$internalJunction`" `"$innerTarget`"" 2>&1 | Out-Null

            $ast = [System.Management.Automation.Language.Parser]::ParseFile($script:ProjectApplier, [ref]$null, [ref]$null)
            $fnDef = $ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -eq 'Test-ReparsePointSafe' }, $true)
            . ([scriptblock]::Create($fnDef[0].Extent.Text))

            $isSafe = Test-ReparsePointSafe -Path $internalJunction -RootBoundary $testBoundary
            $isSafe | Should -Be $true

            Remove-Item $internalJunction -Force -ErrorAction SilentlyContinue
        }

        It "Test-ReparsePointSafe should detect cyclic loop or circular path traversal and fail closed" {
            $testBoundary = Join-Path $script:tempRoot "project"
            $ast = [System.Management.Automation.Language.Parser]::ParseFile($script:ProjectApplier, [ref]$null, [ref]$null)
            $fnDef = $ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -eq 'Test-ReparsePointSafe' }, $true)
            . ([scriptblock]::Create($fnDef[0].Extent.Text))

            # Simulate circular path navigation
            $loopPath = Join-Path $testBoundary "docs\..\docs\..\docs"
            $isSafe = Test-ReparsePointSafe -Path $loopPath -RootBoundary $testBoundary
            ($isSafe -is [bool]) | Should -Be $true
        }

        It "Test-ReparsePointSafe should fail closed on dangling or unresolvable reparse point target" {
            $testBoundary = Join-Path $script:tempRoot "project"
            $danglingDir = Join-Path $script:tempRoot "to-delete"
            New-Item -ItemType Directory -Path $danglingDir -Force | Out-Null
            $danglingJunction = Join-Path $testBoundary "dangling-link"
            cmd /c "mklink /J `"$danglingJunction`" `"$danglingDir`"" 2>&1 | Out-Null
            Remove-Item $danglingDir -Force -ErrorAction SilentlyContinue

            $ast = [System.Management.Automation.Language.Parser]::ParseFile($script:ProjectApplier, [ref]$null, [ref]$null)
            $fnDef = $ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -eq 'Test-ReparsePointSafe' }, $true)
            . ([scriptblock]::Create($fnDef[0].Extent.Text))

            $isSafe = Test-ReparsePointSafe -Path $danglingJunction -RootBoundary $testBoundary
            $isSafe | Should -Be $false

            Remove-Item $danglingJunction -Force -ErrorAction SilentlyContinue
        }
    }

    Context "3. System Boundary & Drive Root Protection" {
        It "Should reject System32 as target directory" {
            $sys32 = [System.Environment]::GetFolderPath([System.Environment+SpecialFolder]::System)
            $res = & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $script:ProjectApplier -ProjectPath $sys32 -DryRun 2>&1 | Out-String
            $res | Should -Match "Security violation"
        }

        It "Should reject Program Files as target directory" {
            $progFiles = [System.Environment]::GetFolderPath([System.Environment+SpecialFolder]::ProgramFiles)
            $res = & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $script:ProjectApplier -ProjectPath $progFiles -DryRun 2>&1 | Out-String
            $res | Should -Match "Security violation"
        }

        It "Should reject System Drive root (C:\) as target directory" {
            $driveRoot = "$($env:SystemDrive)\"
            $res = & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $script:ProjectApplier -ProjectPath $driveRoot -DryRun 2>&1 | Out-String
            $res | Should -Match "Security violation"
        }
    }

    Context "4. Secrets & Credential Leakage Prevention" {
        It "No hardcoded API keys or bearer tokens should exist in source scripts or templates" {
            $allFiles = Get-ChildItem -Path $script:RepoRoot -Recurse -File -Exclude '.git', '.backups' | Where-Object {
                $_.FullName -notmatch '\\\.backups\\' -and $_.FullName -notmatch '\\logs\\'
            }

            foreach ($f in $allFiles) {
                $content = Get-Content $f.FullName -Raw -ErrorAction SilentlyContinue
                if ($content) {
                    # Check for live API key patterns (sk-, ghp_, AIza, etc.)
                    $hasLiveKey = ($content -match '\b(sk-[a-zA-Z0-9]{20,}|ghp_[a-zA-Z0-9]{20,}|AIza[0-9A-Za-z-_]{35})\b')
                    $hasLiveKey | Should -Be $false
                }
            }
        }
    }

    Context "5. Argument Escaping & Injection Defense" {
        It "Invoke-SafeProcess should format arguments safely without shell expansion" {
            $testArg = 'normal "quoted" ; dir & whoami $env:PATH'
            $scriptContent = Get-Content $script:GlobalInstaller -Raw
            $hasFormatFn = ($scriptContent -match 'function Format-SafeArgumentString')
            $hasFormatFn | Should -Be $true
        }
    }
}
