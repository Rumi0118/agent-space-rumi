# 2026-11-06 步驟 3：agent-workspace 本機 clone 有別的 session 正在寫入的未提交變更，未做 backup+align

## 現象

2026-11-06 00:02 步驟 3 最終檢查時，agent-workspace 本機 clone（HEAD cb6ebff2，與 NAS、上游相同）出現約 32 行未提交變更，集中在 `asset-maintain/project-running-maintain/`（STATE.md、多個 todo item 修改／刪除／改名、新增 `todo-archive-item-base-dot-path-mismatch-20261106.md`、`archive/merged-gate-maintain-6-...`）與 `asset-maintain/agent-workspace-maintain/`。間隔 30 秒再查，STATE.md 與新 item 仍在被寫入，代表有另一個 session 正在作業。NAS 端與上游乾淨、分支只剩 master（`git-sync-branches` 的 `missing=0`、`mismatch=0`）。

```reverify
check: git -C C:/Users/User/.claude/agent-workspace status --porcelain
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

git-fix 要求對這種內容做 backup+align，但這些檔案正被另一個 session 即時寫入：此刻 align 會在對方作業中把檔案抽走，對方之後的寫入又會讓 clone 回到不乾淨，備份分支也只是一個時間切片。判不準那個 session 何時完成，視為仍在寫。

## 建議下一步

1. 等該 session 結束並自行發布（或使用者確認它已結束）後，在 agent-workspace 跑 `synology-agent-script` 的 `git-sync-upload-ahead`（內容屬其作者）；若作者已不在，改用 `git-snapshot-backup -Align` 備份後對齊。
2. 對齊後重跑 `git-sync-branches` 確認 `missing=0`、`mismatch=0`。

## 補記 2026-11-06
- wiki-save 筆記已以 sync-upload-ahead -TempWorktree 發布為 f3bb89e5（上游）。
- NAS 主 tree 與 agent-workspace clone 仍各留一個本地 commit 63462ce4（同內容、未發布），與上游分岔；待 live session 結束後以 realign-main-tree 對齊（內容已在上游，可安全丟棄 63462ce4）。
