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
    Write-Host "[1/7] Downloading nextlevelbuilder/ui-ux-pro-max-skill..." -ForegroundColor Yellow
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
    Write-Host "[2/7] Downloading Panniantong/Agent-Reach..." -ForegroundColor Yellow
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

    # 3. Refresh stitch-skills
    $sZip = Join-Path $TmpRoot 'stitch-skills.zip'
    $sExt = Join-Path $TmpRoot 'stitch-skills'
    Write-Host "[3/7] Downloading google-labs-code/stitch-skills..." -ForegroundColor Yellow
    Invoke-WebRequest -Uri 'https://github.com/google-labs-code/stitch-skills/archive/refs/heads/main.zip' -OutFile $sZip -UseBasicParsing
    Expand-Archive -Path $sZip -DestinationPath $sExt -Force
    $sRepo = (Get-ChildItem -Directory $sExt | Select-Object -First 1).FullName
    $sDst = Join-Path $RepoRoot 'plugins\stitch-skills\skills'
    if (Test-Path $sDst) { Remove-Item $sDst -Recurse -Force }
    New-Item -ItemType Directory -Force -Path $sDst | Out-Null
    Get-ChildItem -Path (Join-Path $sRepo 'plugins') -Directory | ForEach-Object {
        $sub = Join-Path $_.FullName 'skills'
        if (Test-Path $sub) {
            Get-ChildItem -Path $sub -Directory | ForEach-Object {
                Copy-Item -Path $_.FullName -Destination (Join-Path $sDst $_.Name) -Recurse -Force
            }
        }
    }
    if (Test-Path (Join-Path $sRepo 'LICENSE')) {
        Copy-Item (Join-Path $sRepo 'LICENSE') (Join-Path $RepoRoot 'plugins\stitch-skills\LICENSE') -Force
    }
    Write-Host "  [OK] Updated plugins/stitch-skills" -ForegroundColor Green

    # 4. Refresh figma-skills
    $fZip = Join-Path $TmpRoot 'figma-skills.zip'
    $fExt = Join-Path $TmpRoot 'figma-skills'
    Write-Host "[4/7] Downloading figma/mcp-server-guide..." -ForegroundColor Yellow
    Invoke-WebRequest -Uri 'https://github.com/figma/mcp-server-guide/archive/refs/heads/main.zip' -OutFile $fZip -UseBasicParsing
    Expand-Archive -Path $fZip -DestinationPath $fExt -Force
    $fRepo = (Get-ChildItem -Directory $fExt | Select-Object -First 1).FullName
    $fDst = Join-Path $RepoRoot 'plugins\figma-skills\skills'
    if (Test-Path $fDst) { Remove-Item $fDst -Recurse -Force }
    New-Item -ItemType Directory -Force -Path $fDst | Out-Null
    Get-ChildItem -Path (Join-Path $fRepo 'skills') -Directory | ForEach-Object {
        Copy-Item -Path $_.FullName -Destination (Join-Path $fDst $_.Name) -Recurse -Force
    }
    if (Test-Path (Join-Path $fRepo 'LICENSE')) {
        Copy-Item (Join-Path $fRepo 'LICENSE') (Join-Path $RepoRoot 'plugins\figma-skills\LICENSE') -Force
    }
    $fUpManifest = Join-Path $fRepo 'plugin.json'
    $fLocalManifest = Join-Path $RepoRoot 'plugins\figma-skills\plugin.json'
    if ((Test-Path $fUpManifest) -and (Test-Path $fLocalManifest)) {
        $fUp = Get-Content -Raw -Path $fUpManifest -Encoding UTF8 | ConvertFrom-Json
        if ($fUp.version) {
            $fJson = Get-Content -Raw -Path $fLocalManifest -Encoding UTF8 | ConvertFrom-Json
            $fJson.version = $fUp.version
            [System.IO.File]::WriteAllText($fLocalManifest, (($fJson | ConvertTo-Json -Depth 6) + "`n"), (New-Object System.Text.UTF8Encoding($false)))
        }
    }
    Write-Host "  [OK] Updated plugins/figma-skills" -ForegroundColor Green

    # 5. Refresh craft-skills (FigCraft + Storytold Craft suite)
    $cZip = Join-Path $TmpRoot 'craft-skills.zip'
    $cExt = Join-Path $TmpRoot 'craft-skills'
    Write-Host "[5/7] Downloading hermes-pro/storytold-skills..." -ForegroundColor Yellow
    Invoke-WebRequest -Uri 'https://github.com/hermes-pro/storytold-skills/archive/refs/heads/main.zip' -OutFile $cZip -UseBasicParsing
    Expand-Archive -Path $cZip -DestinationPath $cExt -Force
    $cRepo = (Get-ChildItem -Directory $cExt | Select-Object -First 1).FullName
    $cDst = Join-Path $RepoRoot 'plugins\craft-skills\skills'
    if (Test-Path $cDst) { Remove-Item $cDst -Recurse -Force }
    New-Item -ItemType Directory -Force -Path $cDst | Out-Null
    Get-ChildItem -Path $cRepo -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'SKILL.md') } | ForEach-Object {
        Copy-Item -Path $_.FullName -Destination (Join-Path $cDst $_.Name) -Recurse -Force
    }
    if (Test-Path (Join-Path $cRepo 'LICENSE')) {
        Copy-Item (Join-Path $cRepo 'LICENSE') (Join-Path $RepoRoot 'plugins\craft-skills\LICENSE') -Force
    }
    Write-Host "  [OK] Updated plugins/craft-skills" -ForegroundColor Green

    Add-Type -AssemblyName System.IO.Compression.FileSystem

    # 6. Refresh ui-skills (ibelick/skills)
    $uiZip = Join-Path $TmpRoot 'ui-skills.zip'
    $uiExt = Join-Path $TmpRoot 'ui-skills'
    Write-Host "[6/7] Downloading ibelick/skills..." -ForegroundColor Yellow
    Invoke-WebRequest -Uri 'https://github.com/ibelick/skills/archive/refs/heads/main.zip' -OutFile $uiZip -UseBasicParsing
    [System.IO.Compression.ZipFile]::ExtractToDirectory($uiZip, $uiExt)
    $uiRepo = (Get-ChildItem -Directory $uiExt | Select-Object -First 1).FullName
    $uiStageSkills = Join-Path $TmpRoot 'ui-skills-stage-skills'
    Copy-Item -Path (Join-Path $uiRepo 'skills') -Destination $uiStageSkills -Recurse -Force
    $uiDst = Join-Path $RepoRoot 'plugins\ui-skills\skills'
    if (Test-Path $uiDst) { Remove-Item $uiDst -Recurse -Force }
    Move-Item -Path $uiStageSkills -Destination $uiDst
    if (Test-Path (Join-Path $uiRepo 'LICENSE')) {
        Copy-Item (Join-Path $uiRepo 'LICENSE') (Join-Path $RepoRoot 'plugins\ui-skills\LICENSE') -Force
    }
    $uiUpManifest = Join-Path $uiRepo '.claude-plugin\plugin.json'
    $uiLocalManifest = Join-Path $RepoRoot 'plugins\ui-skills\plugin.json'
    if ((Test-Path $uiUpManifest) -and (Test-Path $uiLocalManifest)) {
        $uiUp = Get-Content -Raw -Path $uiUpManifest -Encoding UTF8 | ConvertFrom-Json
        if ($uiUp.version) {
            $uiJson = Get-Content -Raw -Path $uiLocalManifest -Encoding UTF8 | ConvertFrom-Json
            $uiJson.version = $uiUp.version
            [System.IO.File]::WriteAllText($uiLocalManifest, (($uiJson | ConvertTo-Json -Depth 6) + "`n"), (New-Object System.Text.UTF8Encoding($false)))
        }
    }
    Write-Host "  [OK] Updated plugins/ui-skills" -ForegroundColor Green

    # 7. Refresh taste-skill (Leonxlnx/taste-skill)
    $tsZip = Join-Path $TmpRoot 'taste-skill.zip'
    $tsExt = Join-Path $TmpRoot 'taste-skill'
    Write-Host "[7/7] Downloading Leonxlnx/taste-skill..." -ForegroundColor Yellow
    Invoke-WebRequest -Uri 'https://github.com/Leonxlnx/taste-skill/archive/refs/heads/main.zip' -OutFile $tsZip -UseBasicParsing
    [System.IO.Compression.ZipFile]::ExtractToDirectory($tsZip, $tsExt)
    $tsRepo = (Get-ChildItem -Directory $tsExt | Select-Object -First 1).FullName
    $tsStageSkills = Join-Path $TmpRoot 'taste-skill-stage-skills'
    Copy-Item -Path (Join-Path $tsRepo 'skills') -Destination $tsStageSkills -Recurse -Force
    $tsDst = Join-Path $RepoRoot 'plugins\taste-skill\skills'
    if (Test-Path $tsDst) { Remove-Item $tsDst -Recurse -Force }
    Move-Item -Path $tsStageSkills -Destination $tsDst
    if (Test-Path (Join-Path $tsRepo 'LICENSE')) {
        Copy-Item (Join-Path $tsRepo 'LICENSE') (Join-Path $RepoRoot 'plugins\taste-skill\LICENSE') -Force
    }
    $tsUpManifest = Join-Path $tsRepo '.claude-plugin\plugin.json'
    $tsLocalManifest = Join-Path $RepoRoot 'plugins\taste-skill\plugin.json'
    if ((Test-Path $tsUpManifest) -and (Test-Path $tsLocalManifest)) {
        $tsUp = Get-Content -Raw -Path $tsUpManifest -Encoding UTF8 | ConvertFrom-Json
        if ($tsUp.version) {
            $tsJson = Get-Content -Raw -Path $tsLocalManifest -Encoding UTF8 | ConvertFrom-Json
            $tsJson.version = $tsUp.version
            [System.IO.File]::WriteAllText($tsLocalManifest, (($tsJson | ConvertTo-Json -Depth 6) + "`n"), (New-Object System.Text.UTF8Encoding($false)))
        }
    }
    Write-Host "  [OK] Updated plugins/taste-skill" -ForegroundColor Green

    Write-Host "`nDone! Run '.\scripts\sync.ps1 -Message `"chore: update upstream skills`"' to commit and push." -ForegroundColor Cyan
    & git -C $RepoRoot status --short
} finally {
    if (Test-Path $TmpRoot) { Remove-Item $TmpRoot -Recurse -Force -ErrorAction SilentlyContinue }
}
