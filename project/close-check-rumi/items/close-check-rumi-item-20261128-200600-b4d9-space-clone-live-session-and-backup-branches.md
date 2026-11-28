# agent-space-rumi：本機 clone 被進行中的 v2130 session 佔用（ahead 6、dirty 1），兩條備份分支保留

## 現象

2026-11-28 /close-check-rumi 步驟 3／5 收尾時：

- NAS＝上游＝`230c2d14`。本機 clone `~/.claude/agent-space-rumi` master 為 `0c2e68ee`，ahead 6、dirty 1：另一個 live session 正在做 v2130 other-deployment-copies item（commit `87f2580..0c2e68e` 於 19:34，item.md 19:36:57 仍在修改），因此未對齊、`/space-verify` 的 sync 為 DIRTY。
- 保留中的備份分支（三層皆已同步）：
  - `backup/pre-sync-20261128-111728-clone`（`18c080e2`，clone dirty 檔快照；副本 `C:\ClaudeCode\tmp\.trash\20261128\agent-space-rumi-20261128-111728`）。
  - `backup/pre-sync-20261128-191751`（`076da6a`，本地 24 個 commit）：內含 nas-exec Contract 系列（80cda0c..9195ac3，「awaiting re-review after BLOCKED」）與 NAS-unreachable 記錄及其 revert；對 master 的 merge-tree 無衝突，但內容屬進行中。
- `tmp-local-5d64` 已用 -Bundle 關閉：`/home/jenkins/git-bundles/agent-space-rumi/tmp-local-5d64-5d64398c0fc7.bundle`（內容已被 archive 中的 d4a1／b1ca 取代）。

```reverify
check: nas git -C /home/jenkins/agent-space-rumi branch --list backup/pre-sync-20261128-191751
still-true-if: nonempty
check: git -C C:/Users/User/.claude/agent-space-rumi status --porcelain
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

clone 正被另一個 session 寫入，對齊（checkout -B）會打斷它並可能覆蓋其未 commit 的 item.md；nas-exec Contract 系列在等重新審查，是否發布到 master 屬於該專案的裁示。

## 建議下一步

1. v2130 session 結束後，由它或下一輪 /close-check-rumi 用 wrapper `git-sync-upload-ahead` 發布其 commit，再重跑 `/space-verify` 確認 sync=OK。
2. nas-exec Contract 重新審查通過後，把 `backup/pre-sync-20261128-191751` 中的 80cda0c..9195ac3 cherry-pick 到 master，用 `branch-absorb.py` 確認 100% 後以 `git-delete-branches` 關閉兩條備份分支；111728-clone 的檔案若已被 master 涵蓋，同樣關閉。
