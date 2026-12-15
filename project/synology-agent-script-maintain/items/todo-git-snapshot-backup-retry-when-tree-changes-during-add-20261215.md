# git-snapshot-backup -Align 遇到別的 session 正在 rename 的檔案會整個失敗

來源：/close-check-rumi 收尾（2026-12-15，機器 User 帳號）。歸屬：`synology-agent-script` 的 `git-snapshot-backup`，本專案。

## 現象

收尾步驟 2 對 agent-space-rumi 本機 clone 跑 `git-snapshot-backup -Align` 時，另一個 session 正在把 `todo-sgb-async-publish-outbox-single-drainer-20261215` 改名成 `done-...` 並搬進 `archive/`。快照在 `git add` 時回 `ok:false`：`error: open(".../_audit.log"): No such file or directory | unable to index file | fatal: updating files failed`。沒有建立備份分支，也沒有對齊。約 1 分鐘後樹穩定，同一指令重跑成功（備份分支 `backup/pre-sync-20261215-144337-clone`）。

目前手動重試可以過，但腳本本身沒有重試，收尾流程要靠人（或 agent）看到失敗再重跑。

## 為什麼 agent 不能直接處理

修改 `synology-agent-script.ps1` 的 `git-snapshot-backup` 是這個專案的工作；收尾流程裡 agent 只能重跑指令，不能在收尾時改工具。

## 建議下一步

本專案維護者判斷這個失敗要不要處理、怎麼處理。處理時用同一種情境重現：快照進行中改名一個資料夾。
