[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$TmpRoot = Join-Path $env:TEMP ("obi-vault-update-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Force -Path $TmpRoot | Out-Null

try {
    Write-Host "=== Updating Vendored Upstream Skills ===" -ForegroundColor Cyan

    # 1. Refresh ui-ux-pro-max
    $uZip = Join-Path $TmpRoot 'ui-ux-pro-max.zip'
    $uExt = Join-Path $TmpRoot 'ui-ux-pro-max'
    Write-Host "[1/2] Downloading nextlevelbuilder/ui-ux-pro-max-skill..." -ForegroundColor Yellow
    Invoke-WebRequest -Uri 'https://github.com/nextlevelbuilder/ui-ux-pro-max-skill/archive/refs/heads/main.zip' -OutFile $uZip -UseBasicParsing
    Expand-Archive -Path $uZip -DestinationPath $uExt -Force
    $uRepo = (Get-ChildItem -Directory $uExt | Select-Object -First 1).FullName
    $uSrc = Join-Path $uRepo '.claude\skills\ui-ux-pro-max'
    $uDst = Join-Path $RepoRoot 'plugins\ui-ux-pro-max\skills\ui-ux-pro-max'
    if (Test-Path $uDst) { Remove-Item $uDst -Recurse -Force }
    New-Item -ItemType Directory -Force -Path $uDst | Out-Null
    Copy-Item -Path (Join-Path $uSrc '*') -Destination $uDst -Recurse -Force
    if (Test-Path (Join-Path $uRepo 'LICENSE')) {
        Copy-Item (Join-Path $uRepo 'LICENSE') (Join-Path $RepoRoot 'plugins\ui-ux-pro-max\LICENSE') -Force
    }
    Write-Host "  [OK] Updated plugins/ui-ux-pro-max" -ForegroundColor Green

    # 2. Refresh Agent-Reach
    $aZip = Join-Path $TmpRoot 'agent-reach.zip'
    $aExt = Join-Path $TmpRoot 'agent-reach'
    Write-Host "[2/2] Downloading Panniantong/Agent-Reach..." -ForegroundColor Yellow
    Invoke-WebRequest -Uri 'https://github.com/Panniantong/Agent-Reach/archive/refs/heads/main.zip' -OutFile $aZip -UseBasicParsing
    Expand-Archive -Path $aZip -DestinationPath $aExt -Force
    $aRepo = (Get-ChildItem -Directory $aExt | Select-Object -First 1).FullName
    $aVersion = '1.6.1'
    $pyproj = Join-Path $aRepo 'pyproject.toml'
    if (Test-Path $pyproj) {
        $m = Select-String -Path $pyproj -Pattern '^version\s*=\s*"([^"]+)"' | Select-Object -First 1
        if ($m) { $aVersion = $m.Matches[0].Groups[1].Value }
    }
    $aSrc = Join-Path $aRepo 'agent_reach\skill'
    $aDst = Join-Path $RepoRoot 'plugins\agent-reach\skills\agent-reach'
    if (Test-Path $aDst) { Remove-Item $aDst -Recurse -Force }
    New-Item -ItemType Directory -Force -Path $aDst | Out-Null
    $skillText = (Get-Content -Raw -Path (Join-Path $aSrc 'SKILL_en.md') -Encoding UTF8).Replace('{{VERSION}}', $aVersion)
    [System.IO.File]::WriteAllText((Join-Path $aDst 'SKILL.md'), $skillText, (New-Object System.Text.UTF8Encoding($false)))
    if (Test-Path (Join-Path $aSrc 'references')) {
        Copy-Item -Path (Join-Path $aSrc 'references') -Destination (Join-Path $aDst 'references') -Recurse -Force
    }
    if (Test-Path (Join-Path $aRepo 'LICENSE')) {
        Copy-Item (Join-Path $aRepo 'LICENSE') (Join-Path $RepoRoot 'plugins\agent-reach\LICENSE') -Force
    }

    # Update plugin.json version for agent-reach
    $arManifestPath = Join-Path $RepoRoot 'plugins\agent-reach\plugin.json'
    if (Test-Path $arManifestPath) {
        $arJson = Get-Content -Raw -Path $arManifestPath -Encoding UTF8 | ConvertFrom-Json
        $arJson.version = $aVersion
        [System.IO.File]::WriteAllText($arManifestPath, (($arJson | ConvertTo-Json -Depth 6) + "`n"), (New-Object System.Text.UTF8Encoding($false)))
    }
    Write-Host "  [OK] Updated plugins/agent-reach (v$aVersion)" -ForegroundColor Green

    Write-Host "`nDone! Run '.\scripts\sync.ps1 -Message `"chore: update upstream skills`"' to commit and push." -ForegroundColor Cyan
    & git -C $RepoRoot status --short
} finally {
    if (Test-Path $TmpRoot) { Remove-Item $TmpRoot -Recurse -Force -ErrorAction SilentlyContinue }
}
