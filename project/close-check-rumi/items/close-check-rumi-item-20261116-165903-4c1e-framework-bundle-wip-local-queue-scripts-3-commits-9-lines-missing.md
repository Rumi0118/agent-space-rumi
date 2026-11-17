# 2026-11-16 步驟 3：agent-framework 分支 wip/local-queue-scripts-20261111 以 bundle 收掉，仍有 9 行未進 master 待裁示

## 現象

`/git-fix` Part A 步驟 9 對 agent-framework 的分支 `wip/local-queue-scripts-20261111`（tip d0e397d701af94f8060ab87126bf26638535df86）做 `branch-absorb.py`：吸收率 97%，382 行新增中有 9 行不在 master：a773b5a1 為 250/253、367b5231 為 13/17、d0e397d7 為 3/5。與 master 衝突的檔案：`commands/local-item.md`、`commands/token-saving-check.md`、`skills/local-queue/SKILL.md`、`skills/local-queue/script/queue.py`、`skills/local-queue/tests/run-all.sh`。與後來 master 的修改改到同一批行，手動合併可能還原較新內容，所以用 `git-delete-branches -Bundle` 收掉（三層分支已刪、僅剩 master）。bundle 已驗證可還原：`/home/jenkins/git-bundles/agent-framework/wip__local-queue-scripts-20261111-d0e397d701af.bundle`。

```reverify
check: nas ls /home/jenkins/git-bundles/agent-framework/wip__local-queue-scripts-20261111-d0e397d701af.bundle
still-true-if: exit0
```

## 為什麼 agent 不能直接處理

缺的 9 行是否為尚未完成、仍需要的工作，要由 local-queue 的維護者逐行判斷；它們落在與 master 後續修改衝突的區段，由 agent 自動挑行合併可能還原較新的內容。

## 建議下一步

1. 從 bundle 取回：`git fetch <bundle> wip/local-queue-scripts-20261111:refs/heads/tmp-recover`（放在暫存 repo，不動主 clone）。
2. 對 a773b5a1、367b5231、d0e397d7 三個 commit，逐一 `git diff master tmp-recover -- <衝突檔>`，只挑真正缺少的 9 行，用 `/local-item` 或 `/project-run` 的 Contract 流程併入 `skills/local-queue/` 與兩個 commands。
3. 確認不需要 → 在本 item 記錄並封存（bundle 保留於 NAS）。

## 併入（2026-11-16，/auto-project-run review-1，來自 asset-maintenance）

併入 [merged-git-fix-bundled-branches-20261113](../../../../agent-workspace/asset-maintain/asset-maintenance/archive/merged-git-fix-bundled-branches-20261113.md) 中 agent-framework `wip/local-queue-scripts-20261111`（bundle `wip__local-queue-scripts-20261111-d0e397d701af.bundle`，9 行未吸收）一條；其餘 agent-space-rumi 分支併入 c4e9 item。

## 2026-11-17 再次出現

/close-check-rumi 步驟 3：同一分支（tip d0e397d）又出現在 agent-framework 三層。branch-absorb 吸收率仍 97%，merge-tree 與 master 衝突，再以 `git-delete-branches -Bundle` 收掉，bundle 路徑同上；收完 `git-sync-branches` branch_count 1、missing 0、mismatch 0。分支被復活的機制見 [[close-check-rumi-item-20261111-150434-ea9b-bundle-closed-branches-resurrected-by-prunestale]]。
