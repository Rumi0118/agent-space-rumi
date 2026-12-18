# movelog-integration-plan（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/movelog-integration-plan`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 個資已換成佔位符。

---

# Plan: 整合 MoveLog + 清除 SikuliX Dropbox 代碼 + 建立/更新 SKILL 文件

## Context

Dropbox 容量快滿，根因是 `MoveLog.bat` 沒有定期自動跑，只在遊戲 session 結束時由 SikuliX `Ending()` 觸發，且 `Ending()` 夾帶不再需要的 Dropbox kill/start 邏輯。

已存在 Task Scheduler 任務 `GameLogBridge_Push`（每 2 分鐘）跑 `push-log.ps1`，把 0AutoLog mirror 到 DropboxRealSync 供遠端瀏覽。NAS 搬移整合進去更自然，不再依賴 SikuliX 觸發。

同時整理 SKILL 命名（limited-event → Nikke 專用正名）並建立兩個新 SKILL，讓後續對話有全貌可查。

---

## 步驟一：重命名現有 SKILL

`game-sikulix-limited-event-recapture` → **`game-sikulix-nikke-limited-event-recapture`**

作業：
- 移動資料夾：`~/.claude/skills/game-sikulix-limited-event-recapture/` → `~/.claude/skills/game-sikulix-nikke-limited-event-recapture/`
- 更新 SKILL.md 內 `name:` 欄位為 `game-sikulix-nikke-limited-event-recapture`
- 在 CHANGELOG.md 加一條記錄：改名原因（Nikke 專用，與 GF2 等其他遊戲脫鉤）
- MEMORY.md 無引用，不需改

---

## 步驟二：建立 SKILL — `game-sikulix-index`

路徑：`~/.claude/skills/game-sikulix-index/SKILL.md` + `CHANGELOG.md`

**觸發時機**：開始任何遊戲自動化任務前，作為入口索引查閱現有資源。

**內容結構**：
- 系統架構（Sikulix 在家用機本地操控遠端畫面、Ankulua/Nox 本地）
- 現役腳本一覽（Nikke.py、GF2.py、PokeCard.py、GF.py、RebootV4.py）
- 關鍵路徑（腳本根目錄、0AutoLog、git-dir `<GIT-DATA-ROOT>\game-automation.git`、SKL 目錄）
- 重要規則快覽（git add 只加指定檔案、開工前先掃各 game script 的本地函式定義）
- 工具清單（SKILL 名稱 + 一行描述）：
  - `game-sikulix-skl-deploy` — 改腳本後打包 SKL + git push
  - `game-sikulix-screen-capture` — 遠端截圖取得畫面狀態
  - `game-sikulix-template-recapture` — 重抓比對用樣板圖（通用）
  - `game-sikulix-nikke-limited-event-recapture` — Nikke 限時活動重抓圖（Nikke 專用）
  - `game-log-bridge` — log 路徑設計、NAS 封存、DropboxRealSync 機制
- 可查資源：memory `home/project_sikulix_game_automation.md`、`game-log-query.ps1`（`<WORK-SCRIPT>\game-log-query\`）

---

## 步驟三：建立 SKILL — `game-log-bridge`

路徑：`~/.claude/skills/game-log-bridge/SKILL.md` + `CHANGELOG.md`

**觸發時機**：Dropbox 容量快滿、log 沒被封存到 NAS、DropboxRealSync 顯示異常、修改 push-log.ps1 / pull-scripts.ps1、Task Scheduler 任務出問題。

**內容結構**：
- 三層 log 存放架構與目的：
  1. **Dropbox** `D:\Dropbox\...\0AutoLog{/Detail}` — 即時寫入，當日 log 留此供遠端瀏覽
  2. **DropboxRealSync** `D:\DropboxRealSync\...\0AutoLog` — /MIR 鏡像，免開 Dropbox client 可瀏覽
  3. **NAS** `<NAS-SMB>\OldData\00 Old Game Log\Record{/Detail}` — ≥1 天的歸檔
- push-log.ps1 執行順序：先 /MIR（鏡像）→ 再 /MOV（封存舊檔到 NAS），Detail 先於主目錄
- pull-scripts.ps1 設計：script 單向進（排除 0AutoLog 資料夾）
- Task Scheduler：`GameLogBridge_Push`（每 2 分鐘）、`GameLogBridge_Pull`（每 10 分鐘）
- 故障排查：NAS 不通 → `Test-Path` 跳過封存、DropboxRealSync 舊檔堆積 → 確認 /MIR 是否正常
- **禁止**：不能移除 /MINAGE:1（今日 log 必須留在 Dropbox 供遠端看）

---

## 步驟四：修改 `push-log.ps1` + 新增 CHANGELOG 記錄

路徑：`<WORK-SCRIPT>\dropbox-game-bridge\push-log.ps1`

在現有 robocopy /MIR 行後新增：
```powershell
# Archive ≥1 day old logs to NAS
$nasRecord = "<NAS-SMB>\OldData\00 Old Game Log\Record"
$nasDetail = "<NAS-SMB>\OldData\00 Old Game Log\Record\Detail"
$srcDetail = "<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail"

if (Test-Path $nasRecord) {
    robocopy $srcDetail $nasDetail /MOV /MINAGE:1 /R:1 /W:3 /NFL /NJH /NJS "/LOG+:$logFile"
    robocopy $src       $nasRecord /MOV /MINAGE:1 /R:1 /W:3 /NFL /NJH /NJS "/LOG+:$logFile"
}
```

同時在 `CHANGELOG.md` 新增 **v1.2.0 — 2026-07-30** 記錄，說明：把 NAS 封存整合進來（原本在 MoveLog.bat + SikuliX Ending() 負責），MoveLog.bat 退役，Ending() 從 SikuliX 移除。

---

## 步驟五：清除 SikuliX 代碼

**common.py**：刪除 `DropboxEnd()`、`DropboxRun()`、`Ending()` 三個函式（~line 538-559）

**GF2.py**：刪本地 `Ending()` 定義（line 56-70）+ 刪呼叫（line 775）

**Nikke.py**：刪本地 `Ending()` 定義（line 80-94）+ 刪呼叫（line 1323）

**RebootV4.py**：刪 `restartNox()` 內的 inline 10 行（explorer 開資料夾 + bat + sleep30 + taskkill，line 135-148）

（GF2.py:760 / Nikke.py:1301 的 Dropbox.exe 啟動 → 屬於 Dropbox TODO，本次不動）

---

## 步驟六：退役 MoveLog.bat

`mv` 到 `<WORK-SCRIPT>\_retired\MoveLog-2026-07-30\MoveLog.bat`（不直接刪除）

---

## 步驟七：部署 SKL + git push

依 `game-sikulix-skl-deploy` SKILL：
- `RebootV4.skl`（RebootV4.sikuli + libs/common.py 改動）
- `GF2.skl`（GF2.sikuli）
- `Nikke.skl`（Nikke.sikuli）
- git add 只加真正改到的檔案，不用 `-A`

---

## 步驟八：備份

- `dropbox-game-bridge/` 修改 → git commit + push（workflow-backup）
- 新 SKILL 資料夾 → `claude-backup` SKILL commit + push
- `game-sikulix-nikke-limited-event-recapture/` 改名 → 同上

---

## 驗證

1. **SKILL 可呼叫**：`Skill game-sikulix-index`、`Skill game-log-bridge`、`Skill game-sikulix-nikke-limited-event-recapture` 確認系統都認得到
2. **push-log.ps1 封存**：手動跑一次，NAS `Record` 有新增 ≥1 天的舊檔、Dropbox 端對應舊檔被刪、今日 log 不動
3. **SikuliX 不報錯**：下一輪排程 log 無 `NameError: Ending` 或 `FileNotFoundError: MoveLog.bat`
