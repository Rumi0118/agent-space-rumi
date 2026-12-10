# 本機 .trash/20261208 存放 agent-workspace 他人未發布內容的 tar 副本，等待清除

來源：/close-check-rumi 收尾（機器 10401-DT-010，2026-12-08）。歸屬：本機暫存待清理屬本專案。

## 現象

步驟 3 對齊 agent-workspace 本機 clone 前，另一個 session 的 12 個未發布檔案（`asset-maintenance/STATE.md` 與數個 item／archive 異動）先存成備份分支 `backup/pre-sync-20261208-014124-clone`，並留一份 tar 在 `C:\ClaudeCode\tmp\.trash\20261208\agent-workspace-20261208-014124`。該備份分支 branch-absorb 判 100% 已吸收，已刪除；tar 副本是這份內容在 NAS 以外唯一留存。

```reverify
check: ls C:/ClaudeCode/tmp/.trash/20261208
still-true-if: contains agent-workspace-20261208-014124
```

## 為什麼 agent 不能直接處理

收尾規則 3 要求刪除前能確認零價值；原 session 是否仍可能需要這份副本無法確認，不能直接刪。

## 建議下一步

確認 agent-workspace 上述 12 個檔案的內容都已在 master（branch-absorb 已判 100%）且原 session 不需要副本後，用 `archive-move` 處理 `C:\ClaudeCode\tmp\.trash\20261208\agent-workspace-20261208-014124` 或直接清除，再封存本 item。
