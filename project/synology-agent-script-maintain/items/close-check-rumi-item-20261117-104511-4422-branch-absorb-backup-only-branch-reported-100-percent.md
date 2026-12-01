# 2026-11-17 步驟 3：git-fix 的 branch-absorb.py 對只含 `backup:` commit 的備份分支報「100% lines=0/0」，會把未吸收的他人快照判成已吸收

## 現象

對 agent-framework clone 跑 `python3 -I skills/git-fix/script/branch-absorb.py <clone>`，`backup/pre-sync-20261117-023132-clone`（唯一 commit `aa549ae1`，主旨「backup: snapshot of uncommitted clone tree」）被報成 `100% ... lines=0/0 gone-files=0`。實際 `git cherry -v master <branch>` 為 `+`（不在 master），`git diff --stat master <branch>` 顯示 `skills/local-queue/USER-PROMPT.md`、`skills/project-run/USER-PROMPT.md` 共 6 insertions(+)、6 deletions(-) 不在 master。原因：腳本註解與迴圈刻意略過主旨以 `backup:`／`sync:` 開頭的 commit（`if s.startswith(('backup:', 'sync:')): continue`），略過後分子分母都是 0，再被當成 100% 輸出。git-fix Part A 第 9 步以「100% → 已吸收、可直接刪分支」判斷，照字面執行就會刪掉這種只含 `backup:` 快照的分支，而 `backup/pre-sync-*` 正是 git-fix 自己建立、用來保存他人未發布內容的分支。本次沒有刪（該分支已有待辦 [[close-check-rumi-item-20261117-103644-9cc9-af-backup-pre-sync-20261117-023132-clone-user-prompt]] 與 project-running-maintain 的 `todo-backup-pre-sync-20261117-023132-clone-user-prompt-personal-command-20261117` 追蹤，保留）。

```reverify
check: grep -F backup: C:/Users/rumilu/.claude/skills/git-fix/script/branch-absorb.py
still-true-if: exit0
```

## 為什麼 agent 不能直接處理

branch-absorb.py 屬 agent-framework 的 git-fix 共用 skill；略過 `backup:` commit 是刻意設計（避免把自動快照算進作者工作），改成什麼行為（另列 `backup-only` 狀態、或改成照常計算）是 SKILL 規則取捨，需走 agent-framework 的維護流程，不在收尾中自行改。

## 建議下一步

改 branch-absorb.py：一條分支在 `git cherry` 有 `+` commit、但全部被略過（分母 0）時，不印 `100%`，改印明確狀態（例如 `BACKUP-ONLY <branch> commits=<n>`），並在 git-fix SKILL 第 9 步規定此狀態一律走「合併試套用或 `git-delete-branches -Bundle`」而非直接刪；補一筆測試（只含 `backup:` commit 且內容不在 main 的分支不得報 100%）。

## 2026-12-01 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：git-fix 的 branch-absorb.py 對只含 backup: commit 的分支報 100%，屬 git-fix skill 程式缺陷
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）
