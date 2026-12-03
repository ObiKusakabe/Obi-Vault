[CmdletBinding()]
param(
    [switch]$SkipCliInstall,
    [switch]$CheckOnly
)

$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$PluginsDirAbs = Join-Path $RepoRoot 'plugins'
$GeminiConfigDir = Join-Path $env:USERPROFILE '.gemini\config'
$PluginsJsonPath = Join-Path $GeminiConfigDir 'plugins.json'

# Compute absolute forward-slash path (required by Antigravity plugins.json on Windows;
# resolved dynamically per PC so no username is ever hardcoded in the repo)
$PluginEntryPath = $PluginsDirAbs -replace '\\', '/'

Write-Host "=== Obi-Vault Windows Setup ===" -ForegroundColor Cyan
Write-Host "Repo root   : $RepoRoot"
Write-Host "Plugins dir : $PluginEntryPath"

# 1. Tool checks
Write-Host "`n[1/5] Checking required & optional tools..." -ForegroundColor Yellow
$tools = @('git', 'python', 'node', 'yt-dlp')
$missingRequired = @()
foreach ($t in $tools) {
    $cmd = Get-Command $t -ErrorAction SilentlyContinue
    if ($cmd) {
        Write-Host "  [OK] $t -> $($cmd.Source)" -ForegroundColor Green
    } else {
        Write-Host "  [MISSING] $t" -ForegroundColor DarkYellow
        if ($t -in @('git', 'python')) { $missingRequired += $t }
    }
}
if ($missingRequired.Count -gt 0) {
    Write-Warning "Missing required tool(s): $($missingRequired -join ', '). Install them and re-run setup.ps1."
}

# 2. Register plugins directory in ~/.gemini/config/plugins.json (never touches config.json)
Write-Host "`n[2/5] Registering plugins in $PluginsJsonPath..." -ForegroundColor Yellow
if (-not $CheckOnly) {
    if (-not (Test-Path $GeminiConfigDir)) {
        New-Item -ItemType Directory -Force -Path $GeminiConfigDir | Out-Null
    }

    $entries = @()
    $inherits = $null
    if (Test-Path $PluginsJsonPath) {
        $existing = Get-Content -Raw -Path $PluginsJsonPath -Encoding UTF8 | ConvertFrom-Json
        if ($existing.entries) {
            $entries = @($existing.entries)
        }
        if ($existing.inherits) {
            $inherits = @($existing.inherits)
        }
    }

    $alreadyRegistered = $false
    foreach ($e in $entries) {
        if ($e.path -eq $PluginEntryPath -or $e.path -eq ($PluginsDirAbs -replace '\\', '/') -or $e.path -eq $PluginsDirAbs) {
            $alreadyRegistered = $true
            break
        }
    }

    if (-not $alreadyRegistered) {
        $entries += [PSCustomObject]@{ path = $PluginEntryPath }
        $outObj = [ordered]@{}
        if ($inherits) { $outObj['inherits'] = $inherits }
        $outObj['entries'] = $entries
        $json = ($outObj | ConvertTo-Json -Depth 6) + "`n"
        [System.IO.File]::WriteAllText($PluginsJsonPath, $json, (New-Object System.Text.UTF8Encoding($false)))
        Write-Host "  [ADDED] Registered '$PluginEntryPath' in plugins.json" -ForegroundColor Green
    } else {
        Write-Host "  [OK] Already registered in plugins.json" -ForegroundColor Green
    }
} else {
    Write-Host "  [CHECK-ONLY] Skipping plugins.json write"
}

# 3. Install / verify agent-reach Python CLI
Write-Host "`n[3/5] Checking Agent Reach CLI..." -ForegroundColor Yellow
$arCmd = Get-Command 'agent-reach' -ErrorAction SilentlyContinue
if ($arCmd) {
    Write-Host "  [OK] agent-reach found -> $($arCmd.Source)" -ForegroundColor Green
} elseif (-not $CheckOnly -and -not $SkipCliInstall) {
    $pyCmd = Get-Command 'python' -ErrorAction SilentlyContinue
    if ($pyCmd) {
        Write-Host "  Installing agent-reach via pip..." -ForegroundColor Cyan
        & python -m pip install --upgrade "git+https://github.com/Panniantong/Agent-Reach.git"
        if ($LASTEXITCODE -eq 0) {
            Write-Host "  [OK] agent-reach installed successfully" -ForegroundColor Green
        } else {
            Write-Warning "pip install agent-reach exited with code $LASTEXITCODE. You can retry manually."
        }
    } else {
        Write-Warning "Python not found; skipped agent-reach CLI install."
    }
} else {
    Write-Host "  [SKIP] agent-reach not installed (skipped by flag)" -ForegroundColor DarkYellow
}

# 4. Smoke test ui-ux-pro-max local Python engine
Write-Host "`n[4/5] Verifying ui-ux-pro-max local search engine..." -ForegroundColor Yellow
$searchPy = Join-Path $RepoRoot 'plugins\ui-ux-pro-max\skills\ui-ux-pro-max\scripts\search.py'
if ((Test-Path $searchPy) -and (Get-Command 'python' -ErrorAction SilentlyContinue)) {
    $testOut = & python $searchPy "saas dashboard" --domain style 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  [OK] ui-ux-pro-max search.py responded cleanly" -ForegroundColor Green
    } else {
        Write-Warning "ui-ux-pro-max search.py returned exit code $LASTEXITCODE"
    }
} else {
    Write-Warning "ui-ux-pro-max search.py or python missing."
}

# 5. Companion plugin check & Obsidian instructions
Write-Host "`n[5/5] Companion plugins & Obsidian checklist..." -ForegroundColor Yellow
$acmPath = Join-Path $GeminiConfigDir 'plugins\antigravity-context-monitor\plugin.json'
if (Test-Path $acmPath) {
    Write-Host "  [OK] Antigravity Context Monitor is already installed" -ForegroundColor Green
} else {
    Write-Host "  [OPTIONAL] Antigravity Context Monitor is not installed on this PC." -ForegroundColor DarkYellow
    Write-Host "             Install via AGENTS.md / README.md one-liner if desired."
}

Write-Host "`n=== Next Steps (Obsidian & Antigravity) ===" -ForegroundColor Cyan
Write-Host "1. In Obsidian: Open folder as vault -> $RepoRoot"
Write-Host "2. Open Home.md and enable Community Plugin: Git (obsidian-git)"
Write-Host "   Recommended settings: Auto pull on startup = ON, Merge strategy = Rebase, Auto sync = 10 min"
Write-Host "3. In Antigravity: verify plugins appear in Customizations -> Installed:"
Write-Host "   - obi-vault-core  (customization://obi-vault-core)"
Write-Host "   - harness2        (customization://harness2)"
Write-Host "   - ui-ux-pro-max   (customization://ui-ux-pro-max)"
Write-Host "   - agent-reach     (customization://agent-reach)"
