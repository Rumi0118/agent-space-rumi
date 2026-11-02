# 三個本機 clone 的獨有 commit 只存在備份分支，尚未決定是否經 NAS 端重做發布

## 現象

2026-11-02 /close-check-rumi 步驟 3（10401-DT-010）：本機 clone 出現 NAS 沒有的 commit，依規則先建備份分支再 `checkout -B` 對齊 NAS：

- agent-space-rumi：`backup/pre-sync-20261102-close`，5 個 commit：`d746437`（Keep only personal habits in auto-project-run; mechanisms point to agent-framework）、`e85fe93`、`c2cbcd2`、`824b824`、`8e99db8`。
- agent-workspace：`backup/pre-sync-20261102-close`，含 `1f69daee`、`9fac36f2`、`500203c5`、r10 baseline-RED todo（`items/todo-r10-contract-user-prompt-self-test-red-20261102.md` 及其 STATE 列）與 project-run 該次 NON-CONVERGENCE end mark commit。
- agent-framework：`backup/pre-sync-20261102-143405`（`38e6d88`，內容已存在於 master）。

這批內容目前只在本機分支，NAS 與上游沒有。

```reverify
check: git -C C:/Users/User/.claude/agent-space-rumi log --oneline master..backup/pre-sync-20261102-close
still-true-if: nonempty
check: git -C C:/Users/User/.claude/agent-workspace log --oneline master..backup/pre-sync-20261102-close
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

本機 clone 是唯讀鏡像，不能直接 push；這些 commit 是否仍要、要以什麼方式經 NAS 端重做，需要使用者裁示。workspace 的 NAS 主樹又有他人 WIP（見 [[close-check-rumi-item-20261102-234500-e2b2-nas-aw-peer-wip-ahead24-behind94-not-synced]]），不能擅自夾帶。

## 建議下一步

逐分支 `git log master..<branch>` 檢視；要保留者經 NAS 端只帶自己路徑的 `git commit --only` 重做後 push，再本機 fetch 對齊；不要者 `archive-move` 後刪分支。
