# 本機 C:\ClaudeCode 與 .trash 殘留：他人 session 的雜檔、本輪搬入 .trash 的暫存與 space-rumi 快轉前備份

## 現象
1. `C:\ClaudeCode` 根目錄有他人 session 產生的錯誤路徑殘檔（例如 `C:ClaudeCodetmphash-*.txt`、`_rv$f`、`ak-readmes$d.md`，皆為 Git Bash 路徑被吃掉反斜線／變數未展開的產物）。本輪未碰（歸屬不明，視為可能還在用）。
2. 本輪（2026-10-20）因 hook 擋下遞迴強制刪除指令，改以 mv 放入 `C:\ClaudeCode\tmp\.trash\20261020\`：`prl-tw\`（試跑 task 目錄與暫存，成品已發布於 agent-workspace commit 44a92f58）與 `space-rumi-pre-ff\`（agent-space-rumi 本機快轉前兩個已修改檔與兩個舊 skill 目錄的備份，內容已核對與 origin/master 位元組相同）。
3. 重驗方式：`ls C:/ClaudeCode/tmp/.trash/20261020`（目錄仍在即現象成立）；`ls C:/ClaudeCode`（雜檔仍在即第 1 點成立）。

## 為什麼 agent 不能直接處理
規則 4 要求刪除被擋時只移入 .trash、之後再清；.trash 的實際刪除與根目錄雜檔的歸屬確認，需在確認無其他 session 使用下進行，本輪不具備此條件。

## 建議下一步
- 7 天後（2026-10-27 起）確認 `.trash\20261020` 內容無人需要，再清除。
- 根目錄雜檔：確認對應 session 已結束後移入 .trash；並評估針對 Git Bash 傳 Windows 路徑參數的坑做成 wrapper。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
check: ls C:/ClaudeCode/tmp/.trash/20261020
still-true-if: exit0
check: ls C:/ClaudeCode
still-true-if: nonempty
```

## 本地佇列

（2026-10-25 /auto-project-run 加入）

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/close-check-rumi/items/close-check-rumi-item-20261021-001500-9d41-local-trash-and-claudecode-leftovers.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ccr-cls-9d41 | delegate/ccr-cls-9d41/out/classify.tsv | 待回收 |

## State Tracker

- 2026-10-25：分類 task `ccr-cls-9d41` 已上本地佇列，回收前不要自行製作。
