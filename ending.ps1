<#
  ending.ps1
  Run at the end of a work session:
    2. Verify today's work is reflected in git + TODO.md, and flag inconsistencies.
  This script only REPORTS. It never commits or pushes for you.
  Usage:  .\ending.ps1
#>

$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

function Write-Section($title) {
    Write-Host ""
    Write-Host "==== $title ====" -ForegroundColor Cyan
}

$today = Get-Date -Format 'yyyy-MM-dd'

# ---------------------------------------------------------------------------
# Git state
# ---------------------------------------------------------------------------
Write-Section "Git status"
git status --short
$statusLines = git status --short
$hasUncommitted = -not [string]::IsNullOrWhiteSpace($statusLines)

Write-Section "Commits made today"
$hasCommits = git rev-parse --verify HEAD 2>$null
$todayCommits = $null
if ($LASTEXITCODE -eq 0) {
    $todayCommits = git log --since="$today 00:00:00" --oneline
} else {
    Write-Host "(branch has no commits yet)" -ForegroundColor Yellow
}
if ($todayCommits) {
    $todayCommits | Write-Host
} else {
    Write-Host "(none)" -ForegroundColor Yellow
}

# ---------------------------------------------------------------------------
# TODO.md checkbox parsing
# ---------------------------------------------------------------------------
Write-Section "TODO.md status"

$todoPath = Join-Path $PSScriptRoot 'TODO.md'
$doneCount = 0
$pendingCount = 0
$pendingItems = @()

if (Test-Path $todoPath) {
    $lines = Get-Content $todoPath
    foreach ($line in $lines) {
        if ($line -match '^\s*-\s*\[x\]') { $doneCount++ }
        elseif ($line -match '^\s*-\s*\[ \]') {
            $pendingCount++
            $pendingItems += $line.Trim()
        }
    }
    Write-Host "Done: $doneCount   Pending: $pendingCount"
    if ($pendingItems.Count -gt 0) {
        Write-Host "Pending items:" -ForegroundColor Yellow
        $pendingItems | ForEach-Object { Write-Host "  $_" }
    }
} else {
    Write-Host "WARNING: TODO.md not found." -ForegroundColor Red
}

# ---------------------------------------------------------------------------
# LOG.md today's entry
# ---------------------------------------------------------------------------
Write-Section "LOG.md today's entry"

$logPath = Join-Path $PSScriptRoot 'LOG.md'
$hasTodayLog = $false
if (Test-Path $logPath) {
    $hasTodayLog = (Select-String -Path $logPath -Pattern "##\s*$today" -Quiet)
    if ($hasTodayLog) {
        Write-Host "Found a $today entry in LOG.md." -ForegroundColor Green
    } else {
        Write-Host "No '## $today' section in LOG.md yet." -ForegroundColor Yellow
    }
} else {
    Write-Host "WARNING: LOG.md not found." -ForegroundColor Red
}

# ---------------------------------------------------------------------------
# Consistency checks
# ---------------------------------------------------------------------------
Write-Section "Consistency check"

$warnings = @()

if ($hasUncommitted -and $doneCount -eq 0 -and -not $todayCommits) {
    $warnings += "There are uncommitted changes but no TODO.md items are checked off and no commits were made today - did you forget to update TODO.md, or commit?"
}

if ($todayCommits -and -not $hasTodayLog) {
    $warnings += "Commits were made today but LOG.md has no '## $today' section - add one before ending the session."
}

if ($todayCommits -and $doneCount -eq 0) {
    $warnings += "Commits were made today but no TODO.md items are checked off - confirm TODO.md reflects what actually got done."
}

if ($hasUncommitted) {
    $warnings += "You have uncommitted changes. Review 'git status' above before ending the session."
}

if ($warnings.Count -eq 0) {
    Write-Host "No inconsistencies detected." -ForegroundColor Green
} else {
    foreach ($w in $warnings) {
        Write-Host "- $w" -ForegroundColor Red
    }
}

Write-Section "Next step"
Write-Host "If everything above looks right, update HANDOVER.md, commit, and push manually:" -ForegroundColor Cyan
Write-Host "  git add -A" -ForegroundColor Cyan
Write-Host "  git commit -m `"...`"" -ForegroundColor Cyan
Write-Host "  git push" -ForegroundColor Cyan

$global:LASTEXITCODE = 0
exit 0
