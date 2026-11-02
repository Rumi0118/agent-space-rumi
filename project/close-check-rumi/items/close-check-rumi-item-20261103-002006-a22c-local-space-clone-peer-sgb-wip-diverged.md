# 本機 agent-space-rumi clone 有他人進行中的 synology-git-backend 改動與 3 個本地獨有 commit，space-verify DIRTY、space-install 拒絕

## 現象

2026-11-03 00:20 /close-check-rumi 步驟 3、5 觀察（本機 10202-DT-005，`C:/Users/rumilu/.claude/agent-space-rumi`，branch master）：

- 與 origin/master（NAS 21c1c0d）相比 ahead 3 / behind 7（DIVERGED）。本地獨有 commit：e3cebe6「contract: sgb reclaim-uploads for push-files leftovers」、4e5218f「item: convert sgb reclaim-uploads item to folder」、271b0d3「contract: make criterion 8 judgeable from stored logs」。
- 工作區有未提交改動（另一個 session 正在執行 `todo-sgb-push-files-leftovers-block-tempworktree-realign-20261102` 的 /project-run）：
  - M `project/synology-agent-script-maintain/items/todo-sgb-push-files-leftovers-block-tempworktree-realign-20261102/item.md`（mtime 2026-11-03 00:17）
  - M `skill/synology-git-backend/{README.md,SKILL.md,synology-git-backend.ps1,upstream-baseline.ps1}`、`tests/dryrun-contract.tests.ps1`、`tests/self/synology-git-backend-realign-main-tree-v2270.ps1`
  - ?? 該 item 的 `evidence/`（baseline-offline.log 00:16、baseline-self-tests.log 11-02 23:55、baseline.done）、`tests/self/reclaim-uploads-behavior.ps1`、`tests/self/synology-git-backend-reclaim-uploads-v2280.ps1`
- `/space-verify` 同步層 DIRTY；`/space-install` 的 `restore-published.ps1` 回 `KEPT: unpublished=4`、exit 1，未動任何東西。部署層 12/12 OK、hook 3/3 REGISTERED。

```reverify
check: git -C C:/Users/rumilu/.claude/agent-space-rumi status --porcelain
still-true-if: contains tempworktree-realign
```

## 為什麼 agent 不能直接處理

- 改動與 evidence 的 mtime 都在本輪收尾前幾分鐘內，屬他人併發未提交內容；/close-check-rumi 步驟 3 規定一律不碰（不 commit、不 stash／checkout／reset）。
- 本地 clone 是唯讀鏡像，DIVERGED 的處理（備份分支＋`checkout -B`）要求工作區乾淨，目前不成立；本地獨有的 3 個 commit 是否需在 NAS 端重做，也取決於那個 session 的 /project-run 結果。

## 建議下一步

1. 等 `todo-sgb-push-files-leftovers-block-tempworktree-realign-20261102` 的 session 結束，看它是否已把 reclaim-uploads 的改動由 NAS 端發布（`git -C /home/jenkins/agent-space-rumi log --oneline origin/master` 有對應 commit）。
2. 已發布：跑 `/space-install`（restore-published 會還原已發布的檔案），再依步驟 3 對獨有 commit 建 `backup/pre-sync-<時間>` 分支後 `checkout -B master origin/master`。
3. 未發布且那個 session 已結束：依 synology-agent-script-maintain 該 item 的狀態決定由 NAS 端重做，不從本地 clone 推送。
