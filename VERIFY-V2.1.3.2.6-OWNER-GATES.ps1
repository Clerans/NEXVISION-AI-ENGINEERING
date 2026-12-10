[CmdletBinding()]
param(
    [string]$RepositoryPath = (Get-Location).Path,
    [string]$ExpectedCommit = 'db35f67932946603dea19c64e06faf67936c4916',
    [string]$Repository = 'Clerans/NEXVISION-AI-ENGINEERING'
)

# Read-only owner-side verification helper. It does not install modules,
# change Git state, edit MCP configuration, push commits, or deploy anything.
$ErrorActionPreference = 'Continue'
$results = New-Object System.Collections.Generic.List[object]
function Add-Result([string]$Name, [string]$Status, [string]$Detail) {
    $results.Add([pscustomobject]@{ check = $Name; status = $Status; detail = $Detail })
}
function Invoke-Capture([string]$File, [string[]]$Args) {
    $out = & $File @Args 2>&1
    $code = $LASTEXITCODE
    return [pscustomobject]@{ exitCode = $code; output = (($out | ForEach-Object { [string]$_ }) -join "`n") }
}

$root = (Resolve-Path -LiteralPath $RepositoryPath -ErrorAction SilentlyContinue)
if (-not $root) {
    Add-Result 'Repository path' 'BLOCKED' "Path not found: $RepositoryPath"
    $results | ConvertTo-Json -Depth 5
    exit 2
}
$rootPath = $root.Path
Set-Location -LiteralPath $rootPath

# PowerShell engine identity
$edition = if ($PSVersionTable.PSEdition) { $PSVersionTable.PSEdition } else { 'Desktop' }
Add-Result 'PowerShell runtime' 'INFO' ("{0} {1}" -f $edition, $PSVersionTable.PSVersion)

# Run the frozen setup verifier in static/non-live mode; the dedicated live MCP
# probe is intentionally not launched by this helper.
$verifier = Join-Path $rootPath 'verify-setup.ps1'
if (Test-Path -LiteralPath $verifier) {
    $v = Invoke-Capture -File (Join-Path $PSHOME 'powershell.exe') -Args @('-NoProfile','-ExecutionPolicy','Bypass','-File',$verifier,'-SkipMcpLiveProbe')
    if (-not (Test-Path -LiteralPath (Join-Path $PSHOME 'powershell.exe'))) {
        $v = Invoke-Capture -File 'pwsh' -Args @('-NoProfile','-File',$verifier,'-SkipMcpLiveProbe')
    }
    Add-Result 'verify-setup.ps1 static diagnostics' $(if ($v.exitCode -eq 0) {'PASS'} else {'FAIL'}) ("exit={0}; {1}" -f $v.exitCode, $v.output)
} else {
    Add-Result 'verify-setup.ps1 static diagnostics' 'BLOCKED' 'verify-setup.ps1 not found at repository root'
}

# PSScriptAnalyzer: use only an already-installed module; never install it here.
$analyzer = Get-Module -ListAvailable -Name PSScriptAnalyzer | Select-Object -First 1
if ($analyzer) {
    try {
        Import-Module PSScriptAnalyzer -ErrorAction Stop
        $issues = @(Invoke-ScriptAnalyzer -Path $verifier -Severity Error,Warning)
        $errors = @($issues | Where-Object { $_.Severity -eq 'Error' }).Count
        $warnings = @($issues | Where-Object { $_.Severity -eq 'Warning' }).Count
        Add-Result 'PSScriptAnalyzer' $(if ($errors -eq 0) {'PASS'} else {'FAIL'}) ("errors={0}; warnings={1}; module={2}" -f $errors,$warnings,$analyzer.Version)
    } catch { Add-Result 'PSScriptAnalyzer' 'FAIL' $_.Exception.Message }
} else { Add-Result 'PSScriptAnalyzer' 'BLOCKED' 'Module is not installed; no installation was attempted.' }

# Git provenance and cleanliness.
$git = Get-Command git -ErrorAction SilentlyContinue
if ($git) {
    $inside = Invoke-Capture 'git' @('-C',$rootPath,'rev-parse','--is-inside-work-tree')
    if ($inside.exitCode -eq 0 -and $inside.output.Trim() -eq 'true') {
        $branch = Invoke-Capture 'git' @('-C',$rootPath,'branch','--show-current')
        $head = Invoke-Capture 'git' @('-C',$rootPath,'rev-parse','HEAD')
        $status = Invoke-Capture 'git' @('-C',$rootPath,'status','--porcelain')
        Add-Result 'Git working tree' $(if ([string]::IsNullOrWhiteSpace($status.output)) {'PASS'} else {'REVIEW'}) ("branch={0}; head={1}; status={2}" -f $branch.output.Trim(),$head.output.Trim(),$(if ([string]::IsNullOrWhiteSpace($status.output)) {'clean'} else {$status.output.Trim()}))
        Add-Result 'Expected audited HEAD' $(if ($head.output.Trim() -eq $ExpectedCommit) {'PASS'} else {'REVIEW'}) ("expected={0}; actual={1}" -f $ExpectedCommit,$head.output.Trim())
    } else { Add-Result 'Git provenance' 'BLOCKED' 'This directory is not a Git working tree (.git metadata unavailable).' }
} else { Add-Result 'Git provenance' 'BLOCKED' 'git executable not found.' }

# GitHub CLI authentication status. Never print tokens or credential material.
$gh = Get-Command gh -ErrorAction SilentlyContinue
if ($gh) {
    $auth = Invoke-Capture 'gh' @('auth','status','--hostname','github.com')
    Add-Result 'GitHub CLI authentication' $(if ($auth.exitCode -eq 0) {'PASS'} else {'BLOCKED'}) $(if ($auth.exitCode -eq 0) {'Authenticated; credential details intentionally omitted.'} else {'Not authenticated or status unavailable; authenticate locally with gh auth login.'})
    if ($auth.exitCode -eq 0) {
        $runs = Invoke-Capture 'gh' @('run','list','--repo',$Repository,'--limit','20','--json','databaseId,headSha,status,conclusion,workflowName,url')
        Add-Result 'GitHub Actions run discovery' $(if ($runs.exitCode -eq 0) {'INFO'} else {'BLOCKED'}) $(if ($runs.exitCode -eq 0) {$runs.output} else {'Could not retrieve workflow runs for repository.'})
    }
} else { Add-Result 'GitHub CLI authentication' 'BLOCKED' 'gh CLI not found; no installation was attempted.' }

$results | ConvertTo-Json -Depth 6
if (@($results | Where-Object { $_.status -eq 'FAIL' }).Count -gt 0) { exit 1 }
exit 0
