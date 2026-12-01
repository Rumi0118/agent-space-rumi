# agent-space-rumi 本機 clone 有執行中 session 的未發布 WIP，收尾時未對齊

## 現象

2026-12-01 約 10:30 /close-check-rumi 步驟 3／5 檢查 agent-space-rumi（機器 10401-DT-010）：

- 本機 clone 比 origin/master 領先多個 `gitfix item:` commit（如 `82514bee gitfix item: Contract for git-fix-final-check action`、`b0a2955e gitfix item: record wrapper self-test baseline`），並有 merge commit，`git-sync-branches` 回 `mismatch_count:1`（master `NOT_SYNCED`）。
- working tree 有未 commit 異動：`project/synology-agent-script-maintain/items/todo-gitfix-final-check-four-repo-summary-action-20261110/item.md`（M）、`delegate/todo-gitfix-final-check-four-repo-summary-action-20261110-split*`（??）、`skill/synology-agent-script/tests/git-fix-final-check.tests.ps1`（??）。
- `/space-verify` 同步層因此為 `DIRTY`；部署層 14/14 OK，hook 4 個都 `REGISTERED`，孤兒掃描列出 `DEPLOYED-ONLY: skills/grilling、initiative、qa-checklist-generator、synoagentcli、tdd`（已由 [[close-check-rumi-item-20261127-230000-a1f3-deployed-only-skills-not-in-manifest]] 追蹤）。
- 同時間 Claude 桌面版有另一個執行中的 session「asset-maintenance」（10:35 仍有活動），延伸目錄 delegate 最後修改時間 10:16，屬正在進行中的 synology-agent-script-maintain 的 gitfix-final-check item 工作。

```reverify
check: git -C C:/Users/User/.claude/agent-space-rumi status --porcelain
still-true-if: contains todo-gitfix-final-check-four-repo-summary-action-20261110
```

## 為什麼 agent 不能直接處理

- 那是另一個仍在執行中的 session 的工作現場；依 `/git-fix` 規則存 `backup/pre-sync-*` 再對齊，會在它進行中把 clone 重設，打斷它的 local-queue split 與後續 commit。這條 memory 規則（別碰其他 session 正在進行的 commit）優先。
- 是否完成、何時發布由該 session 決定。

## 建議下一步

1. 等「asset-maintenance」session 完成並以 `git-sync-upload-ahead` 發布後，下一次 /close-check-rumi 或 `/git-fix` 重跑 `git-sync-branches` 與 `/space-verify`，確認 master 三層一致、同步層 `OK`。
2. 若該 session 已結束但 WIP 仍在，再依 `/git-fix` 規則存 `backup/pre-sync-*-clone` 後對齊，並封存本 item。
