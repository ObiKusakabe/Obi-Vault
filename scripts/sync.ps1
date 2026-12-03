[CmdletBinding()]
param(
    [string]$Message = "",
    [switch]$PullOnly,
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
Push-Location $RepoRoot

try {
    $insideGit = & git rev-parse --is-inside-work-tree 2>$null
    if ($insideGit -ne 'true') {
        throw "Not a git repository: $RepoRoot"
    }

    $branch = (& git branch --show-current).Trim()
    if ([string]::IsNullOrWhiteSpace($branch)) { $branch = 'main' }
    $remotes = @(& git remote)
    $hasOrigin = $remotes -contains 'origin'

    Write-Host "=== Obi-Vault Sync ($branch) ===" -ForegroundColor Cyan
    if ($DryRun) {
        Write-Host "[DRY-RUN] Repo   : $RepoRoot"
        Write-Host "[DRY-RUN] Origin : $(if ($hasOrigin) { (& git remote get-url origin).Trim() } else { '<not configured>' })"
        Write-Host "[DRY-RUN] Status :"
        & git status --short
        return
    }

    # 1. Pull latest from origin if remote & branch exist
    if ($hasOrigin) {
        $remoteBranch = & git ls-remote --heads origin $branch 2>$null
        if ($remoteBranch) {
            Write-Host "Pulling latest changes from origin/$branch (rebase + autostash)..." -ForegroundColor Yellow
            & git pull --rebase --autostash origin $branch
            if ($LASTEXITCODE -ne 0) {
                throw "git pull --rebase failed. Resolve any conflicts manually, then run 'git rebase --continue'."
            }
        } else {
            Write-Host "Remote branch origin/$branch does not exist yet (first push pending)." -ForegroundColor DarkYellow
        }
    } else {
        Write-Warning "No 'origin' remote configured yet. Changes will only be committed locally."
    }

    if ($PullOnly) {
        Write-Host "Pull complete." -ForegroundColor Green
        return
    }

    # 2. Stage & safety-check against accidental secrets/private notes (public repo!)
    $changes = & git status --porcelain
    if ($changes) {
        & git add -A
        $staged = @(& git diff --cached --name-only)
        $forbiddenPattern = '(^|/)\.env(\.|$)|\.pem$|\.key$|(^|/)memory/private/|cookies.*\.json$'
        $violations = @($staged | Where-Object { $_ -match $forbiddenPattern })
        if ($violations.Count -gt 0) {
            & git reset HEAD -- | Out-Null
            throw "ABORTED: Blocked sensitive/private file(s) from public commit: $($violations -join ', ')"
        }

        if ([string]::IsNullOrWhiteSpace($Message)) {
            $ts = Get-Date -Format 'yyyy-MM-dd HH:mm'
            $Message = "sync($env:COMPUTERNAME): update vault ($ts)"
        }

        Write-Host "Committing: $Message" -ForegroundColor Yellow
        & git commit -m $Message
        if ($LASTEXITCODE -ne 0) { throw "git commit failed." }
    } else {
        Write-Host "Working tree clean (no new local changes to commit)." -ForegroundColor Green
    }

    # 3. Push to origin
    if ($hasOrigin) {
        Write-Host "Pushing to origin/$branch..." -ForegroundColor Yellow
        & git push -u origin $branch
        if ($LASTEXITCODE -ne 0) { throw "git push failed." }
        Write-Host "Sync complete!" -ForegroundColor Green
    }
} finally {
    Pop-Location
}
