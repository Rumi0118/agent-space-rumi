# 週報覆蓋前備份的收尾流程（Drive 備份匯出 → 打包 → archive-move → drive delete → 確認）每週手動重跑，可固化成一個 action

## 現象

- todo-report 每週寫線上週報前，都會先在 My Drive 建一份 `Rumi_2026_Weekly_Report_backup_<YYYYMMDD>.odoc` 備份。
- 收尾時固定手動做五步：
  1. `synoagentcli office export --link-id <備份 link> --format ms --ms-extension docx -o <暫存資料夾>/<檔名>.docx`
  2. 把暫存資料夾改名成 `todo-report-backups-<YYYYMMDD>`
  3. `synology-agent-script archive-move -LocalPath <資料夾>`（SHA256 核對）
  4. `synoagentcli drive delete <file_id>`
  5. `synoagentcli drive ls --parent <My Drive id>`，確認已無 `Weekly_Report_backup`
- 2026-11-26（WK46）這一輪踩到的問題：
  - `drive ls` 要用 `--parent`，用位置參數會報 too many arguments。
  - `office export` 匯出 docx 要寫 `--format ms --ms-extension docx`。
  - 暫存資料夾被 shell cwd 占用、無法改名，改成複製。
  - 刪除原資料夾被 hook 擋下，只好移到 `C:\ClaudeCode\tmp\.trash\<YYYYMMDD>\`。
- 這些每週都要重新摸索，浪費 token。

```reverify
manual: 判斷依據是 synology-agent-script 是否已有對應 action，需讀 script 的 action 清單與 SKILL 才能確認
```

## 為什麼 agent 不能直接處理

新增 script action 屬 synology-agent-script 的版本變更，要走本專案的 SPEC／測試流程（/project-run），不是收尾時可以順手做的事。收尾規則也明定「加入待辦」和「動手解決」是兩件事，後者要使用者另外裁示。

## 建議下一步

- 在 `synology-agent-script` 新增一個 action，例如 `drive-backup-archive -LinkId <id> -FileId <id> -LocalPath <暫存> -ArchiveName <名稱>`。
  - 依序做上面五步，任一步失敗就停下，不刪任何東西。
  - SHA256 核對通過、drive delete 也成功後，才用 `drive ls` 驗證，最後輸出單行結果。
- todo-report README「寫回線上文件」的收尾段改成呼叫這個 action。

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-weekly-report-backup-close-routine-script-20261127.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-weekly-report-backup-close-routine-script-20261127-split-2 | `delegate/todo-weekly-report-backup-close-routine-script-20261127-split-2/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-7）

# 第 1 段：週報覆蓋前備份的收尾流程固化成一個 action

- 目標：週報覆蓋前備份的收尾流程固化成一個 action。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：在 synology-agent-script 新增 action，依序做 Drive 備份匯出、打包、archive-move、drive delete、確認；任一步失敗就停下並回報，不往下刪；補測試並更新 SKILL。
- 本輪授權：使用者 2026-11-27 AskUserQuestion 回答「全部授權本輪改並發布（建議）」。
- 已裁決：
  - 使用者 2026-11-27 AskUserQuestion 回答「全部做，放進 synology-agent-script（建議）」。

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-weekly-report-backup-close-routine-script-20261127-split-2
- 回收前不要自行製作
