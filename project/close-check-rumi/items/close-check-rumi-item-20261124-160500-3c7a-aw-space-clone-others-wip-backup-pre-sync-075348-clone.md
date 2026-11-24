# 2026-11-24 /close-check-rumi：agent-space-rumi 本機 clone 的他人未提交 WIP 已備份到 backup/pre-sync-20261124-075348-clone，內容是 synology-agent-script 的未完成修改，需原 session 決定是否併入

## 現象

2026-11-24 /close-check-rumi 步驟 3（/git-fix Part A step 4）對齊 agent-space-rumi 本機 clone 時，clone 落後上游 12 個 commit，且有 7 個未提交檔案，不是本 session 改的：

- `project/close-check-rumi/memory/PLAN.md`
- `project/synology-agent-script-maintain/items/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120/item.md`（約 789 行新增）
- `skill/synology-agent-script/USER-PROMPT.md`
- `skill/synology-agent-script/script/synology-agent-script.ps1`
- `skill/synology-agent-script/tests/fixtures/stub-backend-chain.ps1`
- `skill/synology-agent-script/tests/git-sync-upload-ahead.tests.ps1`
- `skill/synology-git-backend/USER-PROMPT.md`

已用 `git-snapshot-backup -Align` 備份到分支 `backup/pre-sync-20261124-075348-clone`（tip b1a8dece，三層皆有，SYNCED），再 `git-sync-ff` 對齊到 5775390；三層現為 master 5775390、工作樹乾淨。PLAN.md 的差異是本 session 寫的快照計畫，上游已有較新版本，不需併入。其餘 6 個檔案與上游 master 相比仍有差異（`git diff master backup/pre-sync-20261124-075348-clone`）。

```reverify
check: git -C C:/Users/Synology/.claude/agent-space-rumi branch --list backup/pre-sync-20261124-075348-clone
still-true-if: contains backup/pre-sync-20261124-075348-clone
```

## 為什麼 agent 不能直接處理

這些是 synology-agent-script（治理資產）與其 item 的修改，作者是另一個 session，內容完整度與是否已被上游較新版本取代，agent 無法判斷；git-fix 規定不憑自己判斷刪除他人內容，也不能繞過 /asset-set + /execute-division 直接把它併進 SKILL 資產。

## 建議下一步

1. 原 session（或負責 synology-agent-script-maintain 的人）執行 `git diff master backup/pre-sync-20261124-075348-clone -- skill/synology-agent-script skill/synology-git-backend project/synology-agent-script-maintain`，判斷是否仍需要。
2. 需要的部分走 /asset-set + /execute-division 併入 master，再用 `git-delete-branches -Bundle` 關閉備份分支。
3. 不需要則直接用 `git-delete-branches -Bundle -Branches backup/pre-sync-20261124-075348-clone` 關閉，bundle 留證。
