# game-scheduler-docs-update-20260816（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/game-scheduler-docs-update-20260816`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 個資已換成佔位符。

---

# Plan — game-scheduler asset 文件更新（2026-08-16）

## 背景

2026-08-15 session 對 game-scheduler 做了以下改動，尚未反映到 CHANGELOG.md 與 README.md：

1. `Invoke-Tick` 加 try/catch：timer exception 不再靜默殺死 tray app，改寫 log `ERROR in Tick: ...`
2. 晚間重觸發邏輯改版：廢除 600 分鐘 log age 判斷，改用 `$script:EveningResetDate` flag，每日 21:00 第一個 Tick 同時刪除本機與 NAS 的 Nikke/GF2 finish semaphore，讓下一個 Tick 正常觸發

## Branch 1 — update-changelog

CHANGELOG.md 新增 v1.3.3 entry，記錄上述兩項改動及使用者原文錨點。

### 檔案
- `<DROPBOX-ROOT>\Game\game-scheduler\CHANGELOG.md`

## Branch 2 — update-readme

README.md「晚間第二輪」小節改寫，描述新行為（EveningResetDate + 刪本機+NAS semaphore），移除舊的 600 分鐘說明。

### 檔案
- `<DROPBOX-ROOT>\Game\game-scheduler\README.md`
