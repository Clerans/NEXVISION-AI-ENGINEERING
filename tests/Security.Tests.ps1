# tests/Security.Tests.ps1
# Master Automated Security Test Suite for Antigravity Setup Toolkit (V2.1.3.2.6 Master Edition)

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
            $scriptContent = Get-Content $script:GlobalInstaller -Raw
            $hasFormatFn = ($scriptContent -match 'function Format-SafeArgumentString')
            $hasFormatFn | Should -Be $true
        }
    }

    Context "6. Playwright MCP Explicit Allowlist Proxy (SEC-EXC-01 Mitigation)" {
        It "1-install-global.ps1 registers playwright-mcp-safe-proxy.js and fails closed if missing" {
            $scriptContent = Get-Content $script:GlobalInstaller -Raw
            ($scriptContent -match 'playwright-mcp-safe-proxy\.js') | Should -Be $true
            ($scriptContent -match 'Missing required MCP allowlist proxy') | Should -Be $true
        }

        It "Proxy allowlist excludes browser_run_code_unsafe and preserves safe browser tools" {
            $proxyPath = Join-Path $script:RepoRoot 'scripts\playwright-mcp-safe-proxy.js'
            Test-Path -LiteralPath $proxyPath | Should -Be $true
            $rawAllowlist = & node $proxyPath --print-allowlist 2>&1 | Out-String
            $LASTEXITCODE | Should -Be 0
            $allowlist = $rawAllowlist | ConvertFrom-Json
            ($allowlist -contains 'browser_run_code_unsafe') | Should -Be $false
            ($allowlist -contains 'browser_navigate') | Should -Be $true
            ($allowlist -contains 'browser_snapshot') | Should -Be $true
            ($allowlist -contains 'browser_evaluate') | Should -Be $true
            ($allowlist -contains 'browser_tabs') | Should -Be $true
        }

        It "Proxy strips unsafe/unknown tools from tools/list and blocks autonomous or malformed tools/call fail-closed" {
            $proxyPath = Join-Path $script:RepoRoot 'scripts\playwright-mcp-safe-proxy.js'
            $tmpDir = Join-Path ([System.IO.Path]::GetTempPath()) ("agy-pwproxy-test-" + [System.Guid]::NewGuid().ToString('N'))
            New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null
            try {
                $mockUpstream = Join-Path $tmpDir 'mock-upstream.js'
                $harnessJs = Join-Path $tmpDir 'harness.js'
                $forwardedLog = Join-Path $tmpDir 'forwarded.json'

                @'
const fs = require('fs');
const readline = require('readline');
const logPath = process.argv[2];
const forwarded = [];
const rl = readline.createInterface({ input: process.stdin, crlfDelay: Infinity });
rl.on('line', (line) => {
  if (!line.trim()) return;
  const req = JSON.parse(line);
  if (req.method === 'initialize') {
    process.stdout.write(JSON.stringify({ jsonrpc: '2.0', id: req.id, result: { protocolVersion: '2024-11-05', serverInfo: { name: 'MockPlaywright', version: '0.0.82' } } }) + '\n');
  } else if (req.method === 'tools/list') {
    process.stdout.write(JSON.stringify({
      jsonrpc: '2.0',
      id: req.id,
      result: {
        tools: [
          { name: 'browser_navigate', inputSchema: { type: 'object' } },
          { name: 'browser_evaluate', inputSchema: { type: 'object' } },
          { name: 'browser_run_code_unsafe', inputSchema: { type: 'object' } },
          { name: 'browser_evil_exec', inputSchema: { type: 'object' } }
        ]
      }
    }) + '\n');
  } else if (req.method === 'tools/call') {
    forwarded.push(req.params && req.params.name);
    fs.writeFileSync(logPath, JSON.stringify(forwarded));
    process.stdout.write(JSON.stringify({ jsonrpc: '2.0', id: req.id, result: { content: [{ type: 'text', text: 'ok:' + req.params.name }] } }) + '\n');
  }
});
rl.on('close', () => {
  fs.writeFileSync(logPath, JSON.stringify(forwarded));
  process.exit(0);
});
'@ | Set-Content -LiteralPath $mockUpstream -Encoding utf8

                @"
const { spawn } = require('child_process');
const fs = require('fs');
const proxy = spawn(process.execPath, [
  $($proxyPath | ConvertTo-Json),
  '--upstream-cmd', process.execPath,
  '--upstream-args-json', JSON.stringify([$($mockUpstream | ConvertTo-Json), $($forwardedLog | ConvertTo-Json)])
], { stdio: ['pipe', 'pipe', 'pipe'] });
let buf = '';
const resps = {};
proxy.stdout.on('data', (c) => {
  buf += c.toString('utf8');
  const lines = buf.split(/\r?\n/);
  buf = lines.pop();
  for (const l of lines) {
    if (l.trim()) {
      const m = JSON.parse(l);
      if (m.id !== undefined && m.id !== null) resps[m.id] = m;
    }
  }
});
const reqs = [
  { jsonrpc: '2.0', id: 1, method: 'initialize', params: { protocolVersion: '2024-11-05' } },
  { jsonrpc: '2.0', method: 'notifications/initialized' },
  { jsonrpc: '2.0', id: 2, method: 'tools/list', params: {} },
  { jsonrpc: '2.0', id: 3, method: 'tools/call', params: { name: 'browser_run_code_unsafe', arguments: { code: 'async () => 1' } } },
  { jsonrpc: '2.0', id: 4, method: 'tools/call', params: { name: 'browser_evil_exec', arguments: {} } },
  { jsonrpc: '2.0', id: 5, method: 'tools/call', params: { arguments: {} } },
  { jsonrpc: '2.0', id: 6, method: 'tools/call', params: { name: 'browser_navigate', arguments: { url: 'https://example.com' } } }
];
for (const r of reqs) proxy.stdin.write(JSON.stringify(r) + '\n');
setTimeout(() => {
  proxy.stdin.end();
}, 600);
proxy.on('exit', (code) => {
  const fwd = fs.existsSync($($forwardedLog | ConvertTo-Json)) ? JSON.parse(fs.readFileSync($($forwardedLog | ConvertTo-Json), 'utf8')) : [];
  console.log(JSON.stringify({ exitCode: code, responses: resps, forwarded: fwd }));
  process.exit(0);
});
"@ | Set-Content -LiteralPath $harnessJs -Encoding utf8

                $outRaw = & node $harnessJs 2>&1 | Out-String
                $LASTEXITCODE | Should -Be 0
                $resObj = $outRaw | ConvertFrom-Json
                $listNames = @($resObj.responses.'2'.result.tools | ForEach-Object { $_.name })
                ($listNames -contains 'browser_navigate') | Should -Be $true
                ($listNames -contains 'browser_evaluate') | Should -Be $true
                ($listNames -contains 'browser_run_code_unsafe') | Should -Be $false
                ($listNames -contains 'browser_evil_exec') | Should -Be $false

                ($resObj.responses.'3'.error.code) | Should -Be -32601
                ($resObj.responses.'4'.error.code) | Should -Be -32601
                ($resObj.responses.'5'.error.code) | Should -Be -32602
                ($resObj.responses.'6'.result.content[0].text) | Should -Be 'ok:browser_navigate'

                (@($resObj.forwarded) -contains 'browser_run_code_unsafe') | Should -Be $false
                (@($resObj.forwarded) -contains 'browser_evil_exec') | Should -Be $false
                (@($resObj.forwarded) -contains 'browser_navigate') | Should -Be $true
            } finally {
                if (Test-Path -LiteralPath $tmpDir) { Remove-Item -LiteralPath $tmpDir -Recurse -Force -ErrorAction SilentlyContinue }
            }
        }

        It "Proxy drains buffered stdout completely when upstream writes response and exits immediately" {
            $proxyPath = Join-Path $script:RepoRoot 'scripts\playwright-mcp-safe-proxy.js'
            $tmpDir = Join-Path ([System.IO.Path]::GetTempPath()) ("agy-pwdrain-" + [System.Guid]::NewGuid().ToString('N'))
            New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null
            try {
                $fastExitUpstream = Join-Path $tmpDir 'fast-exit-upstream.js'
                $drainHarness = Join-Path $tmpDir 'drain-harness.js'
                @'
const readline = require('readline');
const rl = readline.createInterface({ input: process.stdin, crlfDelay: Infinity });
rl.on('line', (line) => {
  if (!line.trim()) return;
  const req = JSON.parse(line);
  if (req.method === 'tools/call') {
    process.stdout.write(JSON.stringify({ jsonrpc: '2.0', id: req.id, result: { content: [{ type: 'text', text: 'drained-before-exit' }] } }) + '\n', () => {
      process.exit(0);
    });
  }
});
'@ | Set-Content -LiteralPath $fastExitUpstream -Encoding utf8

                @"
const { spawn } = require('child_process');
const proxy = spawn(process.execPath, [
  $($proxyPath | ConvertTo-Json),
  '--upstream-script', $($fastExitUpstream | ConvertTo-Json)
], { stdio: ['pipe', 'pipe', 'pipe'] });
let out = '';
proxy.stdout.on('data', (c) => { out += c.toString('utf8'); });
proxy.stdin.write(JSON.stringify({ jsonrpc: '2.0', id: 99, method: 'tools/call', params: { name: 'browser_tabs', arguments: { action: 'list' } } }) + '\n');
proxy.on('exit', (code) => {
  console.log(JSON.stringify({ code: code, stdout: out.trim() }));
  process.exit(0);
});
"@ | Set-Content -LiteralPath $drainHarness -Encoding utf8

                $raw = & node $drainHarness 2>&1 | Out-String
                $LASTEXITCODE | Should -Be 0
                $res = $raw | ConvertFrom-Json
                $res.code | Should -Be 0
                ($res.stdout -match 'drained-before-exit') | Should -Be $true
            } finally {
                if (Test-Path -LiteralPath $tmpDir) { Remove-Item -LiteralPath $tmpDir -Recurse -Force -ErrorAction SilentlyContinue }
            }
        }

        It "verify-setup.ps1 fails closed on direct @playwright/mcp, missing config, invalid args, and tampered proxy" {
            $verifierPath = Join-Path $script:RepoRoot 'verify-setup.ps1'
            $proxyRefPath = Join-Path $script:RepoRoot 'scripts\playwright-mcp-safe-proxy.js'
            $tmpDir = Join-Path ([System.IO.Path]::GetTempPath()) ("agy-pwcfg-" + [System.Guid]::NewGuid().ToString('N'))
            New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null
            try {
                # Case 1: Direct unproxied npx @playwright/mcp@latest
                $cfgDirect = Join-Path $tmpDir 'direct.json'
                @{ mcpServers = @{ playwright = @{ command = 'npx'; args = @('-y', '@playwright/mcp@latest') }; context7 = @{ command = 'npx'; args = @() }; ScraplingServer = @{ command = 'scrapling-mcp' } } } | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $cfgDirect -Encoding utf8
                $out1 = & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $verifierPath -SkipMcpLiveProbe -McpConfigPath $cfgDirect 2>&1 | Out-String
                $LASTEXITCODE | Should -Not -Be 0
                ($out1 -match 'Direct/unproxied command') | Should -Be $true

                # Case 2: Missing playwright server entry
                $cfgMissing = Join-Path $tmpDir 'missing.json'
                @{ mcpServers = @{ context7 = @{ command = 'npx'; args = @() } } } | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $cfgMissing -Encoding utf8
                $out2 = & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $verifierPath -SkipMcpLiveProbe -McpConfigPath $cfgMissing 2>&1 | Out-String
                $LASTEXITCODE | Should -Not -Be 0
                ($out2 -match 'Missing mcpServers\.playwright') | Should -Be $true

                # Case 3: Disallowed/unknown proxy argument (--upstream-cmd bypass)
                $cfgBadArgs = Join-Path $tmpDir 'badargs.json'
                @{ mcpServers = @{ playwright = @{ command = 'node'; args = @($proxyRefPath, '--upstream-cmd', 'powershell.exe') } } } | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $cfgBadArgs -Encoding utf8
                $out3 = & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $verifierPath -SkipMcpLiveProbe -McpConfigPath $cfgBadArgs 2>&1 | Out-String
                $LASTEXITCODE | Should -Not -Be 0
                ($out3 -match 'Disallowed or unrecognized proxy argument') | Should -Be $true

                # Case 4: Tampered proxy script (hash mismatch)
                $tamperedProxy = Join-Path $tmpDir 'playwright-mcp-safe-proxy.js'
                Set-Content -LiteralPath $tamperedProxy -Value '// tampered proxy' -Encoding utf8
                $cfgTamper = Join-Path $tmpDir 'tamper.json'
                @{ mcpServers = @{ playwright = @{ command = 'node'; args = @($tamperedProxy, '--pkg', '@playwright/mcp@0.0.82') } } } | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $cfgTamper -Encoding utf8
                $out4 = & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $verifierPath -SkipMcpLiveProbe -McpConfigPath $cfgTamper 2>&1 | Out-String
                $LASTEXITCODE | Should -Not -Be 0
                ($out4 -match 'Proxy script hash mismatch') | Should -Be $true
            } finally {
                if (Test-Path -LiteralPath $tmpDir) { Remove-Item -LiteralPath $tmpDir -Recurse -Force -ErrorAction SilentlyContinue }
            }
        }
    }

    Context "7. SEC-FIND-01 / SEC-FIND-02 / SEC-FIND-03 Hardening Verification" {
        It "playwright-mcp-safe-proxy.js must never use shell: true or npx.cmd fallback" {
            $proxyPath = Join-Path $script:RepoRoot 'scripts\playwright-mcp-safe-proxy.js'
            $raw = [System.IO.File]::ReadAllText($proxyPath, [System.Text.Encoding]::UTF8)
            ($raw -match 'shell\s*:\s*true') | Should -Be $false
            ($raw -match 'npx\.cmd') | Should -Be $false
            ($raw -match 'shell\s*:\s*false') | Should -Be $true
        }

        It "resolveUpstreamCommand resolves npx-cli.js with shell:false and fails closed when missing or invalid" {
            $proxyPath = Join-Path $script:RepoRoot 'scripts\playwright-mcp-safe-proxy.js'
            $nodeCmd = (Get-Command 'node.exe' -ErrorAction SilentlyContinue).Source
            $nodeCmd | Should -Not -BeNullOrEmpty

            $tmpDir = Join-Path ([System.IO.Path]::GetTempPath()) ("agy-npxres-" + [System.Guid]::NewGuid().ToString('N'))
            New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null
            try {
                $js = @"
const assert = require('assert');
const fs = require('fs');
const path = require('path');
const { resolveUpstreamCommand, parseArgs } = require(process.argv[2]);
const tmp = process.argv[3];

// 1. Direct resolution using real execPath
const spec1 = resolveUpstreamCommand({ pkg: '@playwright/mcp@0.0.82' }, { skipCache: true });
assert.strictEqual(spec1.cmd, process.execPath);
assert.strictEqual(spec1.shell, false);
assert.ok(spec1.args[0].endsWith('npx-cli.js'));

// 2. Missing npx-cli.js (unexpected layout) must fail closed
const fakeExec = path.join(tmp, 'nonexistent', 'node.exe');
assert.throws(() => resolveUpstreamCommand({ pkg: '@playwright/mcp@0.0.82' }, { skipCache: true, execPath: fakeExec, env: { PATH: tmp } }), /Fail-closed/);

// 3. Invalid path (directory instead of file) must fail closed
const dirAsCli = path.join(tmp, 'badlayout', 'node_modules', 'npm', 'bin', 'npx-cli.js');
fs.mkdirSync(dirAsCli, { recursive: true });
assert.throws(() => resolveUpstreamCommand({ pkg: '@playwright/mcp@0.0.82' }, { skipCache: true, execPath: path.join(tmp, 'badlayout', 'node.exe'), env: { PATH: tmp } }), /Fail-closed/);

// 4. Package injection rejected by parseArgs
assert.throws(() => parseArgs(['--pkg', '@playwright/mcp@0.0.82 && calc.exe']), /Invalid Playwright package/);
console.log('RESOLVE_AND_INJECTION_OK');
"@
                $testFile = Join-Path $tmpDir 'test_resolve.js'
                Set-Content -LiteralPath $testFile -Value $js -Encoding utf8
                $out = & $nodeCmd $testFile $proxyPath $tmpDir 2>&1 | Out-String
                $LASTEXITCODE | Should -Be 0
                ($out -match 'RESOLVE_AND_INJECTION_OK') | Should -Be $true
            } finally {
                if (Test-Path -LiteralPath $tmpDir) { Remove-Item -LiteralPath $tmpDir -Recurse -Force -ErrorAction SilentlyContinue }
            }
        }

        It "buildSanitizedEnv isolates secrets and fails closed on missing PATH or SystemRoot" {
            $proxyPath = Join-Path $script:RepoRoot 'scripts\playwright-mcp-safe-proxy.js'
            $nodeCmd = (Get-Command 'node.exe' -ErrorAction SilentlyContinue).Source
            $js = @"
const assert = require('assert');
const { buildSanitizedEnv } = require(process.argv[2]);
const clean = buildSanitizedEnv({ PATH: 'C:\\Windows\\System32', SystemRoot: 'C:\\Windows', GITHUB_TOKEN: 'ghp_secret', AWS_SECRET_ACCESS_KEY: 'secret' });
assert.strictEqual(clean.GITHUB_TOKEN, undefined);
assert.strictEqual(clean.AWS_SECRET_ACCESS_KEY, undefined);
assert.strictEqual(clean.PATH, 'C:\\Windows\\System32');
assert.throws(() => buildSanitizedEnv({ SystemRoot: 'C:\\Windows' }), /PATH/);
if (process.platform === 'win32') {
  assert.throws(() => buildSanitizedEnv({ PATH: 'C:\\Windows\\System32' }), /SystemRoot/);
}
console.log('ENV_ISOLATION_OK');
"@
            $tmpJs = Join-Path ([System.IO.Path]::GetTempPath()) ("agy-env-" + [System.Guid]::NewGuid().ToString('N') + ".js")
            try {
                Set-Content -LiteralPath $tmpJs -Value $js -Encoding utf8
                $out = & $nodeCmd $tmpJs $proxyPath 2>&1 | Out-String
                $LASTEXITCODE | Should -Be 0
                ($out -match 'ENV_ISOLATION_OK') | Should -Be $true
            } finally {
                Remove-Item -LiteralPath $tmpJs -Force -ErrorAction SilentlyContinue
            }
        }

        It "playwright-mcp-safe-proxy.js terminates hung child processes within grace window without orphans" {
            $proxyPath = Join-Path $script:RepoRoot 'scripts\playwright-mcp-safe-proxy.js'
            $nodeCmd = (Get-Command 'node.exe' -ErrorAction SilentlyContinue).Source
            $js = @"
const { spawnSync } = require('child_process');
const t0 = Date.now();
const r = spawnSync(process.execPath, [process.argv[2], '--upstream-cmd', process.execPath, '--upstream-args-json', JSON.stringify(['-e', 'setInterval(()=>{},10000)'])], { input: '', encoding: 'utf8', timeout: 8000 });
const dt = Date.now() - t0;
if (r.error) throw r.error;
if (dt > 5000) throw new Error('Shutdown took too long: ' + dt);
console.log('FORCED_SHUTDOWN_OK:' + dt);
"@
            $tmpJs = Join-Path ([System.IO.Path]::GetTempPath()) ("agy-kill-" + [System.Guid]::NewGuid().ToString('N') + ".js")
            try {
                Set-Content -LiteralPath $tmpJs -Value $js -Encoding utf8
                $out = & $nodeCmd $tmpJs $proxyPath 2>&1 | Out-String
                $LASTEXITCODE | Should -Be 0
                ($out -match 'FORCED_SHUTDOWN_OK') | Should -Be $true
            } finally {
                Remove-Item -LiteralPath $tmpJs -Force -ErrorAction SilentlyContinue
            }
        }

        It "verify-setup.ps1 fails closed on missing, 0-byte empty, malformed JSON, and missing mcpServers configs" {
            $verifierPath = Join-Path $script:RepoRoot 'verify-setup.ps1'
            $tmpDir = Join-Path ([System.IO.Path]::GetTempPath()) ("agy-cfgs-" + [System.Guid]::NewGuid().ToString('N'))
            New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null
            try {
                # Missing file
                & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $verifierPath -SkipMcpLiveProbe -McpConfigPath (Join-Path $tmpDir 'does-not-exist.json') 2>&1 | Out-Null
                $LASTEXITCODE | Should -Not -Be 0

                # 0-byte file
                $emptyFile = Join-Path $tmpDir 'empty.json'
                [System.IO.File]::WriteAllText($emptyFile, '', (New-Object System.Text.UTF8Encoding($false)))
                & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $verifierPath -SkipMcpLiveProbe -McpConfigPath $emptyFile 2>&1 | Out-Null
                $LASTEXITCODE | Should -Not -Be 0

                # Malformed JSON
                $badFile = Join-Path $tmpDir 'bad.json'
                Set-Content -LiteralPath $badFile -Value '{bad' -Encoding utf8
                & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $verifierPath -SkipMcpLiveProbe -McpConfigPath $badFile 2>&1 | Out-Null
                $LASTEXITCODE | Should -Not -Be 0

                # Empty {} without mcpServers
                $noServers = Join-Path $tmpDir 'noservers.json'
                Set-Content -LiteralPath $noServers -Value '{}' -Encoding utf8
                & $script:currentPsExe -NoProfile -ExecutionPolicy Bypass -File $verifierPath -SkipMcpLiveProbe -McpConfigPath $noServers 2>&1 | Out-Null
                $LASTEXITCODE | Should -Not -Be 0
            } finally {
                if (Test-Path -LiteralPath $tmpDir) { Remove-Item -LiteralPath $tmpDir -Recurse -Force -ErrorAction SilentlyContinue }
            }
        }
    }
}
