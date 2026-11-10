# synocam test_0011 的「已知 bug」標記裁示、其他列 FAIL 與本輪收尾遺留（agent-workspace 無本機 clone、MEMORY PLAN 未套用）

## 現象

2026-11-10 /close-check-rumi 收尾時留下四件需日後人工判斷的事：

1. **test_0011（checklist 第 43 列，BC800Z outdoor 子項）**：已建 bug CAM-1989，測項維持 FAIL，只在該 bug 轉為 Will not fix／No longer relevant 時才改 skip。是否要讓測試的 FAIL 訊息帶上 CAM-1989、是否要加「已知 bug」標記（不是 skip），尚未裁示。測試程式在公司來源 repo，AI 禁止 commit，須由使用者自行提交。紀錄在 agent-workspace `synocam/synocam-web-ui-autotest/runtime/items/todo-p3-test_0011.md`。
2. **其他列的 FAIL**：記錄在同專案 `runtime/items/todo-result-check-20261109-nonroot-fails.md`（已發布 c10d642），本 item 範圍外，尚未排修正。
3. **agent-workspace 沒有本機 clone**：本輪 git-fix 只能確認 NAS 與上游同為 2c023e2、乾淨；該 repo 的三層分支比對（`git-sync-branches`）需要 clone 路徑，沒有跑，所以分支數與 missing／mismatch 未驗。
4. **MEMORY 計畫表**：本機快照已上傳（commit 45754df，92 檔），PLAN.md 只補註「內容不變」，待確認列未執行 `--apply`。另外 agent-framework 現有 19 個分支、agent-space-rumi 9 個分支，皆已三層 SYNCED（missing=0、mismatch=0），其中備份分支的去留沿用既有 item（`close-check-rumi-item-20261109-170000-9b2e`、`...-20261106-011500-c4d2`）。

```reverify
manual: unclear condition
```

## 為什麼 agent 不能直接處理

1. 加標記要改來源 repo 的測試程式，公司規定 AI 不得 commit，且「FAIL 訊息帶 bug 號」與「已知 bug 標記」是測試策略取捨。
2. 其他列的 FAIL 需先歸因（產品、測試、環境），屬測項負責人的判斷。
3. 沒有 clone 就無法用現有 action 比對三層分支；在別台機器沒有 clone 的前提下 agent 不應自行建立。
4. `--apply` 會寫入歸宿並刪 MEMORY 條目，需要使用者確認計畫。

## 建議下一步

1. 使用者決定 test_0011 是否加 CAM-1989 與「已知 bug」標記，自行提交來源 repo；CAM-1989 轉 Will not fix 時改 skip。
2. 依 `todo-result-check-20261109-nonroot-fails.md` 逐列歸因並排修正。
3. 在有 agent-workspace clone 的機器跑 `git-sync-branches -RepoName agent-workspace -ClonePath <clone> -RemoteRoot /home/jenkins/agent-workspace -PruneStale`，確認 missing／mismatch 為 0。
4. 執行 `/memory-consolidate --apply`；可併看 `close-check-rumi-item-20261103-033200-af41-memory-plan-awaiting-apply-and-amaint-queue-blocked`。
