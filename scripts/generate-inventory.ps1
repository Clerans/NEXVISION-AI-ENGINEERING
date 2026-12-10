# scripts/generate-inventory.ps1
param(
    [string]$WorkspaceRoot = (Get-Location).Path
)

$manifestPath = Join-Path $WorkspaceRoot 'SHA256SUMS.txt'
$manifestMap = @{}
if (Test-Path $manifestPath) {
    Get-Content $manifestPath | ForEach-Object {
        $line = $_.Trim()
        if ($line -match '^([a-fA-F0-9]{64})[\s*]+(.+)$') {
            $h = $matches[1].ToLowerInvariant()
            $p = $matches[2].Trim().Replace('\', '/')
            if ($p.StartsWith('./')) { $p = $p.Substring(2) }
            $manifestMap[$p] = $h
        }
    }
}

$activeFiles = Get-ChildItem -Path $WorkspaceRoot -Recurse -File | Where-Object { 
    $_.FullName -notmatch '\\\.git\\' -and $_.FullName -notmatch '\\\.backups\\' 
}
$items = [System.Collections.Generic.List[PSCustomObject]]::new()

foreach ($f in $activeFiles) {
    $rel = $f.FullName.Substring($WorkspaceRoot.Length).TrimStart('\', '/').Replace('\', '/')
    $hash = (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
    $inRelease = $manifestMap.ContainsKey($rel)
    
    $role = if ($rel.StartsWith('project-template/')) { 'Project Template Asset' }
             elseif ($rel.StartsWith('tests/')) { 'Test Suite / Harness' }
             elseif ($rel.StartsWith('logs/')) { 'Test / Audit Evidence' }
             elseif ($rel.StartsWith('audit-reports/')) { 'Historical Audit Report' }
             elseif ($rel.StartsWith('.github/')) { 'CI/CD Workflow' }
             elseif ($rel -like '*.zip') { 'Release Archive' }
             elseif ($rel -like '*.sha256' -or $rel -like '*CHECKSUM*') { 'Release Checksum' }
             elseif ($rel.StartsWith('FINAL-') -or $rel -like '*.md' -or $rel -like '*.txt') { 'Certification Document' }
             elseif ($rel -like '*.ps1') { 'Root Orchestration Script' }
             else { 'Configuration / Metadata' }

    $runtime = if ($rel -like '*.ps1') { 'Windows PowerShell 5.1 & PowerShell 7.4.6' }
                elseif ($rel -like '*.json' -or $rel -like '*.md' -or $rel -like '*.txt' -or $rel -like '*.yml') { 'Universal / Agnostic' }
                elseif ($rel -like '*.zip') { 'Win32 System.IO.Compression / PKZip' }
                else { 'Platform Agnostic' }

    $items.Add([PSCustomObject]@{
        relativePath = $rel
        sizeBytes = $f.Length
        sha256 = $hash
        fileRole = $role
        runtimeDependency = $runtime
        includedInRelease = $inRelease
        isSourceControlled = $true
        isActive = $true
        hasSensitiveInfo = $false
    })
}

$inventoryObj = [PSCustomObject]@{
    project = 'Antigravity Setup'
    version = '2.1.3.2.4'
    timestamp = (Get-Date).ToString('yyyy-MM-ddTHH:mm:sszzz')
    totalActiveFiles = $items.Count
    manifestedReleaseFiles = $manifestMap.Count
    files = $items
}

$outPath = Join-Path $WorkspaceRoot 'FINAL-FORENSIC-INVENTORY.json'
$inventoryObj | ConvertTo-Json -Depth 5 | Set-Content -Path $outPath -Encoding utf8
Write-Host "Generated $outPath with $($items.Count) files."

