<#
  startup.ps1
  Run at the beginning of a work session:
    0. Verify the "grill-me" and "openspec" skills are present (they are bundled inside this
       template under .claude/skills/, not installed separately per-project).
    1. Pull the repo, then print README.md / LOG.md / TODO.md / HANDOVER.md.
  Usage:  .\startup.ps1
#>

$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

function Write-Section($title) {
    Write-Host ""
    Write-Host "==== $title ====" -ForegroundColor Cyan
}

# ---------------------------------------------------------------------------
# 0. Verify bundled skills (grill-me + openspec live inside .claude/skills/,
#    they ship WITH this template - nothing to install per-project).
# ---------------------------------------------------------------------------
Write-Section "0. Checking bundled skills"

$skillsDir = Join-Path $PSScriptRoot '.claude\skills'

# grill-me depends on the sibling "grilling" skill to actually run /grilling.
$grillMeOk = (Test-Path (Join-Path $skillsDir 'grill-me\SKILL.md')) -and (Test-Path (Join-Path $skillsDir 'grilling\SKILL.md'))
if ($grillMeOk) {
    Write-Host "grill-me: OK (bundled at .claude/skills/grill-me + grilling)" -ForegroundColor Green
} else {
    Write-Host "MISSING: grill-me/grilling skill files under .claude/skills/ - this template checkout is incomplete." -ForegroundColor Red
    Write-Host "  Restore from https://github.com/mattpocock/skills (skills/productivity/grill-me and grilling)." -ForegroundColor Red
}

# openspec skills + slash commands (scaffolded once via `openspec init --tools claude`)
$openspecSkills = Get-ChildItem -Path $skillsDir -Directory -Filter 'openspec-*' -ErrorAction SilentlyContinue
if ($openspecSkills) {
    Write-Host "openspec: OK ($($openspecSkills.Count) skills bundled at .claude/skills/openspec-*)" -ForegroundColor Green
} else {
    Write-Host "MISSING: openspec skills under .claude/skills/ - this template checkout is incomplete." -ForegroundColor Red
    Write-Host "  Regenerate with: openspec init --tools claude (requires the openspec CLI, see below)." -ForegroundColor Red
}

# The openspec CLI itself is optional - only needed for running `openspec` terminal
# commands (list/view/archive/...). The bundled skills above work without it.
$openspecCmd = Get-Command openspec -ErrorAction SilentlyContinue
if ($openspecCmd) {
    Write-Host "openspec CLI: OK ($($openspecCmd.Source))" -ForegroundColor Green
} else {
    Write-Host "openspec CLI not on PATH (optional - only needed for 'openspec' terminal commands)." -ForegroundColor Yellow
    Write-Host "  Install with: npm install -g @fission-ai/openspec@latest" -ForegroundColor Yellow
}

# ---------------------------------------------------------------------------
# 1. Pull the repo
# ---------------------------------------------------------------------------
Write-Section "1. Pulling repo"

$branch = git branch --show-current
$remoteHeads = git ls-remote --heads origin 2>&1

if ([string]::IsNullOrWhiteSpace($remoteHeads)) {
    Write-Host "Remote 'origin' has no commits yet on any branch - nothing to pull (first run)." -ForegroundColor Yellow
} else {
    try {
        git pull origin $branch
    } catch {
        Write-Host "WARNING: git pull failed: $_" -ForegroundColor Red
    }
}

# ---------------------------------------------------------------------------
# Scaffold tracking files if missing, then print them
# ---------------------------------------------------------------------------
Write-Section "Reading project files"

$today = Get-Date -Format 'yyyy-MM-dd'

$files = @{
    'README.md'   = "<!--`n用途:專案總覽與說明文件,靜態內容,由人工維護。`n時機:任何時候查閱皆可;內容變動時手動更新,startup.ps1 只負責讀取顯示,ending.ps1 不會檢查此檔案。`n-->`n`n# Project`n`nTODO: describe this project.`n"
    'LOG.md'      = "<!--`n用途:依日期記錄每次工作階段實際完成的內容(工作日誌)。`n時機:`n  - startup.ps1:於開始工作時讀取並顯示,讓你了解先前進度。`n  - session 進行中/結束前:手動新增當天的 `"## YYYY-MM-DD`" 段落與條列內容。`n  - ending.ps1:檢查今天是否已有對應日期的段落,若無則提醒補上再 commit。`n-->`n`n# Log`n`n## $today`n- Repo initialized.`n"
    'TODO.md'     = "<!--`n用途:待辦事項清單,以 `"- [ ]`"(未完成)/ `"- [x]`"(已完成) 標記進度。`n時機:`n  - startup.ps1:開始工作時讀取,用來協助產生「今天要做什麼」的計畫。`n  - 工作過程中:隨時勾選已完成項目、新增新項目。`n  - ending.ps1:結束時解析勾選狀態,比對是否與今天的 git 變更/LOG.md 一致,不一致會提出警告。`n-->`n`n# TODO`n`n- [ ] Define first task`n"
    'HANDOVER.md' = "<!--`n用途:交接說明,記錄目前進度、尚未完成的事項、下次接手(或下次 session)需要注意的地方。`n時機:`n  - startup.ps1:開始工作時讀取,作為銜接上次進度的依據。`n  - ending.ps1:結束時提醒你在 commit/push 前更新此檔案,內容不會被腳本自動檢查或修改。`n-->`n`n# Handover`n`nNothing to hand over yet.`n"
}

foreach ($name in $files.Keys) {
    $path = Join-Path $PSScriptRoot $name
    if (-not (Test-Path $path)) {
        Write-Host "$name not found - creating template." -ForegroundColor Yellow
        Set-Content -Path $path -Value $files[$name] -NoNewline:$false
    }
    Write-Section $name
    Get-Content $path | Write-Host
}

Write-Section "Next step"
Write-Host "Paste the sections above to Claude (or just ask in this session) and say:" -ForegroundColor Cyan
Write-Host "  'Based on TODO.md, LOG.md and HANDOVER.md, what should today's ($today) todo list be?'" -ForegroundColor Cyan
