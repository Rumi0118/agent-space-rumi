# agent-framework clone 他人未 commit 改動已備份到 backup/pre-sync-20261117-023132-clone

- 建立：2026-11-17（/close-check-rumi 步驟 3，10401-DT-010）

## 現象

- agent-framework 本機 clone 有他人未 commit 的 `skills/local-queue/USER-PROMPT.md`、`skills/project-run/USER-PROMPT.md`（「/auto-project-run」改寫為「個人 run 指令」，6 行）。
- 已用 `git-snapshot-backup -Align` 備份到 `backup/pre-sync-20261117-023132-clone`（`aa549ae1`），NAS 與上游都驗證過，clone 已對齊 master `12b1656`。
- 擁有者專案的待辦：agent-workspace `asset-maintain/project-running-maintain/items/todo-backup-pre-sync-20261117-023132-clone-user-prompt-personal-command-20261117.md`（commit `37e78886`），並在 [[todo-baseline-red-project-run-user-prompt-names-personal-command-20261112]] 加了 `## 待裁決`。

```reverify
check: git -C C:/Users/User/.claude/agent-framework branch --list backup/pre-sync-20261117-023132-clone
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

- 這是另一個 session 尚未完成的工作，收尾 session 不能代為決定是否合併；而且改動中有一行落在使用者原話的 `>` 引用區塊內，是否保留需要判斷。

## 建議下一步

- 由 project-running-maintain 執行 baseline-red item 時處理：cherry-pick `aa549ae1` 到 agent-framework master，還原引用區塊內那一行，自測轉綠後發布，再用 `git-delete-branches` 刪除備份分支；刪除後本 item 的 reverify 會變成 RESOLVED，可自行封存。
