# O1 枚舉產物 — 2026-08-30

## 來源指令

    ls -1 <USER-HOME>/.claude/hooks        → 3 個目錄
    ConvertFrom-Json settings.json → .hooks     → 6 筆註冊

## 枚舉結果（3 個 hook 目錄 / 6 筆註冊）

| # | hook | 觸發時機（settings.json 註冊） | 失敗時可觀測性 | repo 備份 |
|---|---|---|---|---|
| 1 | `permission-lifecycle` | SessionStart(15s)＋UserPromptSubmit(15s)＋PreToolUse(15s) | **有**。deny-log.jsonl / execution-log.jsonl / whitelist-log.jsonl 三個 log，SessionStart 會注入 additionalContext | 有：`skills/permission-lifecycle/` |
| 2 | `auto-load-qa-mode` | SessionStart(10s)＋UserPromptSubmit(5s) | **部分**。正常時注入 additionalContext（使用者可見）；script 本身出錯無 log | **無** |
| 3 | `llm-wiki-pull` | SessionStart(5s) | **無**。`Start-Job` 背景 ＋ `2>&1 \| Out-Null` ＋ `exit 0`，成功與失敗完全無法區分 | **無** |

## Findings

| id | location | issue | disposition |
|---|---|---|---|
| F1 | `llm-wiki-pull/hook-session-start.ps1` | `2>&1 \| Out-Null` ＋ `exit 0`：完全靜默，失敗無人知曉 | fix (O2) |
| F2 | 同上 | 用 `--ff-only`，本地與遠端分岔時直接失敗——而分岔正是最需要拉取的情境 | fix (O2) |
| F3 | 同上 | `Start-Job` 背景執行、script 立即 exit，不保證在 Claude 讀檔前完成（設計上即為 race） | fix (O2) |
| F4 | settings.json 全體 | 6 筆註冊中**無任何一筆**覆蓋 session 中途的工作樹漂移；長 session 只有第 0 小時受保護 | fix (O3) |
| F5 | `llm-wiki-pull/` | 無 repo 備份（從未進過 repo，刪除即永久消失） | fix (O4) |
| F6 | `auto-load-qa-mode/` | 無 repo 備份 | fix (O4) |
| F7 | `permission-lifecycle/` | 累積 38 個 `analysis-reminded-YYYY-MM-DD.flag`（2026-07-24 起每日一個），無清理機制 | **out-of-scope** — 不屬於本 Contract 的「新鮮度保障」或「備份狀態」兩個檢查面向。依 CONTRACT.md doctrine 8 不新增 outcome，另記 TODO 處理 |
