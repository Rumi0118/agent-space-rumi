# agent-workspace NAS 主 tree 與上游分歧（ahead 4 / behind 7），3 個 NAS 獨有 commit 已備份但 realign 被守門擋下

## 現象

2026-11-27 /close-check-rumi 步驟 3 對 agent-workspace：

- NAS 主 tree（`/home/jenkins/agent-workspace`，master）HEAD `0b418e54`，上游 `7f3c5254`，ahead 4 / behind 7，tree 本身乾淨（髒檔已用 `snapshot-backup -Align` 備份）。
- 本機沒有 agent-workspace clone。
- NAS 獨有的 commit：`5f6423fc`、`fa20bd58`、`3b352004`（`0b418e54` 已以 `f9871462` 存在於上游）。內容已保存在 `backup/pre-sync-20261127-075014`（`c9fe6a20`，NAS 與上游兩層皆 SYNCED）。
- backend `realign-main-tree -BranchName master` 回 `BLOCKED: LOCAL_COMMITS_NOT_SUPERSEDED`：守門只在每個本地獨有 commit 的 blob 與上游 tip 完全相同時才放行，沒有覆寫選項。`merge-ff` 因分歧也不能用。

```reverify
check: nas git -C /home/jenkins/agent-workspace status -sb
still-true-if: contains ahead 4
```

## 為什麼 agent 不能直接處理

三層對齊的唯一合法做法（備份後 realign）被守門擋下，且 `git-fix` 禁止 `pull --rebase`、stash、原生 ssh 改動；沒有「內容已備份到上游分支就允許 realign」的 action，繞過守門等於自己授權例外。這 3 個 commit 是否要併入上游 master 也屬他人內容的價值裁示。

## 建議下一步

1. 在 synology-agent-script-maintain 新增 action（例如 `realign-main-tree -AcceptBackedUp`），只在每個本地獨有 commit 都是某個已推上游的備份分支之祖先時放行；見 [[close-check-rumi-item-20261127-231600-d4a2-sgb-realign-accept-backed-up-action-request]]。
2. 該 action 完成後對 agent-workspace 跑 `realign-main-tree`，再 `nas-rev-sync` 確認 ahead 0 / behind 0。
3. 以 `git cherry-pick 5f6423fc fa20bd58 3b352004`（或 `git merge-tree --write-tree origin/master backup/pre-sync-20261127-075014` 試跑）判斷是否併入上游 master；不要併入的備份分支用 `git-delete-branches -Bundle` 收尾。

## 2026-11-27 /close-check-rumi 重跑後狀態

- 本輪發布 agent-workspace 3ed7eeb0 後，NAS 主 tree 仍停在 `0b418e54`，對上游 ahead 4 / behind 8，工作區乾淨；仍缺丟棄本地 commit 的 backend action，未改用原生 ssh。
- 4 個 NAS 獨有 commit 都是已推上游的 `backup/pre-sync-20261127-080020`（3c5d200）祖先，內容無遺失。
- 交叉參照：agent-space-rumi `project/synology-agent-script-maintain/items/todo-realign-main-tree-no-discard-for-unpublishable-local-commits-20261126.md`（「2026-11-27 再發生」段，b810839b）、agent-workspace `asset-maintain/agent-workspace-maintain/items/todo-nas-master-diverged-unpublished-review-commits-20261127.md`（3ed7eeb0）、[[close-check-rumi-item-20261127-231600-d4a2-sgb-realign-accept-backed-up-action-request]]。
- synocam 兩支備份分支（075014、080020）含未併入內容，視為進行中保留，由 agent-workspace `synocam/synocam-web-ui-autotest/runtime/items/close-check-rumi-item-20261127-161720-050d-synocam-uncommitted-items-on-backup-branches.md` 追蹤。
