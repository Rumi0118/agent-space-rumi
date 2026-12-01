# agent-space-rumi 兩條 backup 分支已 bundle 封存，內容尚未有人比對是否要回收

## 現象

2026-12-01 /close-check-rumi 步驟 3（`/git-fix` Part A step 9），agent-space-rumi 兩條 backup 分支 `branch-absorb.py` 吸收率都只有 23%（55/236 行、12 個檔案在 master 已不存在），且 `git merge-tree --write-tree master <branch>` 與 master 衝突（`project/close-check-rumi/memory/machines/10401-DT-010/_snapshot.txt`、`project/synology-agent-script-maintain/STATE.md`、`project/synology-agent-script-maintain/items/todo-backend-lacks-nas-command-exec-action.md`、`skill/synology-git-backend/synology-git-backend.ps1` 等）。依規則以 `git-delete-branches -Bundle` 存成 bundle 後三層刪除（wrapper 回 `RETIRED`）：

- `backup/pre-sync-20261128-111728-clone`（18c080e2538b）→ `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261128-111728-clone-18c080e2538b.bundle`
- `backup/pre-sync-20261128-191751`（076da6a83acf）→ `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261128-191751-076da6a83acf.bundle`

同批 agent-workspace 的 bundle 已由 [[close-check-rumi-item-20261201-113000-e3a1-aw-closed-backup-bundles-unreviewed]] 記錄，本 item 不重複。

```reverify
check: nas ls /home/jenkins/git-bundles/agent-space-rumi
still-true-if: contains 076da6a83acf
```

## 為什麼 agent 不能直接處理

- 兩條分支的主要差異是 2026-11-28 的 MEMORY 快照與 synology-git-backend／synology-agent-script-maintain 的舊版修改，master 之後已再編輯同一批檔案；自動合併會蓋掉較新內容，哪些舊修改還有價值只有原作者或使用者能判斷。
- bundle 已保存全部 commit，不再需要保留分支本身；要不要回收是價值裁示。

## 建議下一步

1. 要回收時：在 scratch repo `git fetch <bundle> <branch>:<tmp>`，`git diff master...<tmp>` 比對後只 cherry-pick 需要的部分。
2. 確認不需要後，用 `synology-agent-script` 的 `archive-move` 封存 bundle 並清掉 NAS 上的 `.bundle`，再封存本 item。
