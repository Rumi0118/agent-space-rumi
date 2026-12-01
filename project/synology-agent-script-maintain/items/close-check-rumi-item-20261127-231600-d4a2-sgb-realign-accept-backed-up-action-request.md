# 新增 action 需求：realign-main-tree 接受「已備份到上游分支」的本地獨有 commit

## 現象

`realign-main-tree` 目前只在每個本地獨有 commit 的 blob 與上游 tip 完全相同時放行。當 NAS 主 tree 的獨有 commit 已被 `snapshot-backup` / `git-sync-branches` 備份到上游的 `backup/pre-sync-*` 分支時（內容零遺失），仍被擋為 `LOCAL_COMMITS_NOT_SUPERSEDED`，三層永遠無法對齊（實例：[[close-check-rumi-item-20261127-231500-d4a1-aw-nas-tree-diverged-backup-branch-realign-refused]]）。

```reverify
check: grep AcceptBackedUp C:/Users/Synology/.claude/skills/synology-git-backend/SKILL.md
still-true-if: empty
```

## 為什麼 agent 不能直接處理

守門邏輯屬 synology-git-backend 的契約層；agent 不能自己放寬或繞過，只能依 `git-fix` 規定「缺 action 就記 item 到 synology-agent-script-maintain 並補 action」，而補 action 需要維護者設計與測試。

## 建議下一步

在 synology-agent-script-maintain（或 synology-git-backend）新增 `realign-main-tree -AcceptBackedUp`：僅當每個本地獨有 commit 都是某個已推上游分支的祖先（用 `git branch -r --contains` 驗證）時放行，並先輸出該分支名；補測試與 SKILL.md 說明後，在 `git-fix` Part A 步驟 3 加一句使用時機。

## 2026-12-01 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：新增 realign-main-tree 接受已備份 commit 的 action 需求，SKILL.md 尚無 AcceptBackedUp
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）
