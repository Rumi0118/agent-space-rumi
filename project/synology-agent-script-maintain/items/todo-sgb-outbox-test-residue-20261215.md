# synology-git-backend outbox 收尾發現：測試殘留與孤兒 bundle

來源：`todo-sgb-async-publish-outbox-single-drainer-20261215` 最終檢查第 2 輪的 note，內容需要實際處理。

1. 失敗訊息仍寫 `2.39.0`：`tests/delete-bundle.tests.ps1:86`、`tests/identity-config-init.tests.ps1:38`；`tests/self/delete-bundle-docs.ps1` 第 2 行註解。
2. `tests/outbox-drain.tests.ps1`：R8 有運算子優先順序問題；R4 沒有確認每列的 done sha 對應各自的 commit。
3. `outbox-submit` 寫表格失敗時，已 scp 到 NAS `/tmp` 的 bundle 會殘留（表格寫入逾時另見 `todo-sgb-queue-sheet-write-hangs-no-timeout-20261215`）。
4. STATE.md 該列摘要寫「outbox ref＋排隊表」，實作是 bundle 放 NAS /tmp 加表格列。

## State Tracker

- 目前步驟：待辦，尚未開始。
