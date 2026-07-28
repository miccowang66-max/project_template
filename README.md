<!--
用途:專案總覽與說明文件,靜態內容,由人工維護。
時機:任何時候查閱皆可;內容變動時手動更新,startup.ps1 只負責讀取顯示,ending.ps1 不會檢查此檔案。
-->

# Project Template

這是一個 **AI Agent 專案範本(Template)**,目的不是描述單一產品,而是定義「任何套用此範本的專案」都必須遵守的 agent 工作流程與 skill 需求。當這個 repo 被複製 / fork 到新專案時,以下規則對接手的 AI agent 皆為**必要事項**,而不是建議。

## 專案啟動時必須調用的 Skill

`grill-me` 與 `openspec` **已直接內建在這個 template 裡**(`.claude/skills/`),不是套用時才去外部安裝的東西 —— clone / fork 這個 repo,這兩個 skill 就跟著到位,任何專案套用此 template 都自動具備。

| Skill | 內建位置 | 用途 |
|---|---|---|
| **grill-me**(依賴 `grilling`) | `.claude/skills/grill-me/`、`.claude/skills/grilling/`(取自 [mattpocock/skills](https://github.com/mattpocock/skills)) | 對計畫/設計進行高強度提問與檢驗,確保方向正確再動工 |
| **openspec**(6 個 skill + `/opsx:*` 指令) | `.claude/skills/openspec-*/`、`.claude/commands/opsx/`、`openspec/`(取自 [Fission-AI/OpenSpec](https://github.com/Fission-AI/OpenSpec),由 `openspec init --tools claude` 產生) | Spec-driven development:先寫規格、對齊需求,再進行實作 |

agent 在開始實際工作**之前**,必須先確認這兩組 skill 檔案存在(而不是去外部安裝);這項檢查由 [startup.ps1](startup.ps1) 的「0. Checking bundled skills」自動執行。若檔案遺失,代表這份 template checkout 不完整,需要從上述來源還原。`openspec` CLI(終端機指令,如 `openspec view`)是選用項目,只有在需要跑終端機指令時才需要 `npm install -g @fission-ai/openspec@latest`,不影響 agent 在對話中使用已內建的 skill。

## Agent 必要執行事項(Startup → Ending → Handover)

套用此 template 的專案,agent 在**每一次工作 session** 都必須完整跑過以下三個階段,不可省略:

### 1. Startup(啟動)— 執行 [startup.ps1](startup.ps1)
- 確認內建的 grill-me、openspec skill 檔案完整
- `git pull` 取得最新 repo 內容
- 讀取 [README.md](README.md)、[LOG.md](LOG.md)、[TODO.md](TODO.md)、[HANDOVER.md](HANDOVER.md)
- 根據以上內容,產出「今天要做什麼」的待辦清單

### 2. Ending(收尾)— 執行 [ending.ps1](ending.ps1)
- 檢查 `git status` 與今日 commit 紀錄
- 解析 [TODO.md](TODO.md) 的勾選狀態(`- [ ]` / `- [x]`)
- 檢查 [LOG.md](LOG.md) 是否已有當天的 `## YYYY-MM-DD` 段落
- 回報不一致之處(例如:有程式變更卻沒有勾選任何 TODO、有 commit 卻沒寫 LOG 等),但**不會**自動 commit / push

### 3. Handover(交接)
- 在結束 session、實際 `git commit` / `git push` 之前,手動更新 [HANDOVER.md](HANDOVER.md),寫清楚目前進度、未完成事項、下一次(或下一位協作者)需要注意的地方
- 這一步沒有腳本強制檢查,是 agent 的責任

## 檔案總覽

| 檔案 | 角色 |
|---|---|
| `README.md` | 專案總覽(本檔案),說明此 template 的規則 |
| `TODO.md` | 待辦清單,startup 讀取、ending 檢查一致性 |
| `LOG.md` | 工作日誌,依日期記錄實際完成內容 |
| `HANDOVER.md` | 交接文件,銜接上一次與下一次工作 |
| `startup.ps1` | 啟動腳本:裝 skill、pull repo、讀取上述文件 |
| `ending.ps1` | 收尾腳本:檢查 git 與 TODO/LOG 是否一致 |
