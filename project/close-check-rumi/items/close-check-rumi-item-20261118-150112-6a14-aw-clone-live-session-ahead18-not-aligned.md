# agent-workspace 本機 clone 有執行中 session 的 18 個未發布 commit 與編輯中檔案，步驟 3 只建備份分支未對齊

- 建立：2026-11-18（/close-check-rumi 步驟 3，10401-DT-010）

## 現象

- 步驟 3 時 agent-workspace 本機 clone `master...origin/master [ahead 18, behind 5]`，最新本地 commit `ab80968e`（2026-11-18 14:54:49，record check-references for slash command table item）；14:58 再查時工作樹正在改 `asset-maintain/agent-workspace-maintain/slides/ai-collab-project-operation/build.js`（14:56 時則是 `STATE.md` 與 `items/todo-slides-slash-command-summary-table-20261116/item.md`），表示另一個 session 正在這份 clone 做投影片重做／指令總表工作（12:25 起陸續 commit）。
- 已依 git-fix Part A 建 `backup/pre-sync-20261118-145633-clone`（`ab80968e0bdf9d366cfc0879a53e1554b35234d4`），本機／NAS／上游三層 SYNCED。
- 沒有做 `git-snapshot-backup -Align` 與 `checkout -B master origin/master`：對方正在寫檔，對齊會把它編輯中的檔案與分支基底換掉。
- 結果：`git-sync-branches` 對 agent-workspace 回報 `mismatch_count 1`（master `diverged-clone-nas`）；NAS 與上游一致且乾淨（`051e8f5`）。其他三個 repo 三層一致。

```reverify
check: git -C C:/Users/User/.claude/agent-workspace branch --list backup/pre-sync-20261118-145633-clone
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

- 18 個 commit 與編輯中的檔案屬另一個仍在執行的 session，它是否通過 gate、何時發布只有原 session 知道；收尾 session 代為發布等於替它宣告完成，強行對齊會打斷它。
- git-fix SKILL 沒有「對齊時 clone 仍被執行中 session 寫入」的處理規則（同一缺口先前記於 archive 的 [[close-check-rumi-item-20261118-011837-f378-af-live-session-commit-644dd40-backup-and-local-ahead]]，該 item 的分支已收掉而封存，但規則缺口仍在）。

## 建議下一步

1. 原 session 完成後自行以 `git-sync-upload-ahead` 發布；之後跑 `branch-absorb.py` 確認 `backup/pre-sync-20261118-145633-clone` 已全數併入 master，再 `git-delete-branches -Branches backup/pre-sync-20261118-145633-clone` 刪除，本 item 的 reverify 就會判 RESOLVED。
2. 若原 session 中止未發布：從該備份分支取回內容，依 agent-workspace-maintain 的 item（`todo-slides-pyramid-principle-restyle-20261117`、`todo-slides-slash-command-summary-table-20261116`）繼續。
3. 在 agent-space-rumi `skill/git-fix/SKILL.md` Part A 補規則：對齊前查 `list_sessions` 是否有執行中 session 使用同一 clone，有就只建備份分支、記待辦，完成標準允許此種 mismatch。改 SKILL 前依 project-run 流程取得授權。
