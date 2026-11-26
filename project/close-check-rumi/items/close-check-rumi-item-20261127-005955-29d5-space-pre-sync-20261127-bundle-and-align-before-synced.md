# agent-space-rumi 的 backup/pre-sync-20261127-003802 以 bundle 封存（吸收 46%），且本機 clone 在備份分支 SYNCED 前已對齊

## 現象

2026-11-27 `/close-check-rumi` 步驟 3 處理 agent-space-rumi 時：
- 他人未發布內容備份成 `backup/pre-sync-20261127-003802`，含 4 個 commit：`da7df67`、`a1fc74a`、`2f582cc`、`a6366e3`。
- 發布該分支時 NAS 回 `SECRET_SCANNER_REJECTED`，改用 `git-delete-branches -Bundle` 封存為 `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261127-003802-a6366e3387e0.bundle`。
- 吸收率 46%（13 行中 6 行已在 master），另 7 行只存在 bundle 中。
- 程序偏差：本機 clone 在備份分支 SYNCED 之前就已 align 到 NAS。內容沒有遺失（NAS 與 bundle 都有），但順序與 git-fix 規定不同。

```reverify
check: nas ls /home/jenkins/git-bundles/agent-space-rumi
still-true-if: contains backup__pre-sync-20261127-003802-a6366e3387e0.bundle
```

## 為什麼 agent 不能直接處理

bundle 中未吸收的 7 行是否要合併回 master，屬於原 session 或使用者的判斷；且被 secret scanner 擋下的內容可能含機密，不能由 agent 自行解開重發。

## 建議下一步

1. 原 session 或使用者用 `git bundle unbundle` 檢視那 7 行，判斷是否含機密、是否需要合併。
2. 需要合併的部分，去除機密後經 NAS 重新 commit；不需要則保留 bundle 作紀錄，關閉本 item。
3. 參考 [[close-check-rumi-item-20261125-093511-8d6b-framework-8-branches-closed-with-bundle]] 的 bundle 關閉作法。
