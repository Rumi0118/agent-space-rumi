# 2026-10-22 17:00 收尾：本機 agent-space-rumi clone 分岔（ahead 2／behind 41）且有舊髒檔，已備份後對齊上游

## 現象
本輪 `/close-check-rumi` 開始時，本機 agent-space-rumi clone（`~/.claude/agent-space-rumi`）為 ahead 2、behind 41，`sync-status.ps1` 回 `DIRTY`。獨有的 2 個 commit 是本 session 在本機做的 `6f68dce`（Add /memory-consolidate command）與 `965f0cb`（Add memory-consolidate project）；同樣內容已另以 temp-worktree 路徑發布到上游（先 `a4fa176`，後續 `0c58ef4` 併入 personal-memory），本機這兩個 commit 是重複。未提交內容：`project/close-check-rumi/STATE.md`（M，多一列 d3f7 pending 索引）、未追蹤 `items/...d3f7...md`、未追蹤 `skill/close-check-rumi-scan/script/__pycache__/`。d3f7 item 與上游 `archive/` 內同名檔逐位元相同，且上游 STATE 已有該 item 的「已解決」列，故這批髒檔皆為已被上游取代的殘留。
處置：先建備份分支 `backup/pre-sync-20261022-close-check`（指向 `965f0cb`，保留上述 2 個 commit）；髒檔移到 `C:\ClaudeCode\tmp\.trash\20261022\`（遞迴強制刪除指令被 permission-lifecycle hook 擋下，改走 .trash）；STATE.md 以 `git checkout --` 還原；再 `git checkout -B master origin/master` 對齊。之後 `/space-install` 回 `RESULT: OK`，memory-consolidate 已部署。

```reverify
check: git -C C:/Users/rumilu/.claude/agent-space-rumi log origin/master..backup/pre-sync-20261022-close-check --oneline
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理
本機獨有 commit 的去留（是否仍需經 NAS 端重做）規則上由使用者裁示；本輪因內容已確認重複而僅做備份並對齊，不刪備份分支。`__pycache__` 與 d3f7 殘留的移除被刪除類 hook 擋下，已改移至 .trash，不自行永久刪除。

## 建議下一步
- 確認備份分支的 2 個 commit 確實無獨有價值後，刪除 `backup/pre-sync-20261022-close-check`，並清空 `C:\ClaudeCode\tmp\.trash\20261022\`。
- 本機 clone 為唯讀鏡像：往後在本機 clone 直接 commit 一律改走 temp-worktree／NAS 端流程，避免再次分岔。
- 相關：[[close-check-rumi-item-20261022-143800-9a2d-local-space-clone-dirty-29-behind-and-aw-nas-peer-wip]]。

## 2026-10-25 /auto-project-run 判定：merged（併入別的 item）

併入 [close-check-rumi-item-20261023-150500-b7d4-local-space-clone-diverged-1-ahead-publish-then-realign-backup-branch.md](../items/close-check-rumi-item-20261023-150500-b7d4-local-space-clone-diverged-1-ahead-publish-then-realign-backup-branch.md)。本機 space clone 分歧且 dirty、對齊後留 backup 分支。
