# NAS agent-workspace 留有 stale rebase 修復後的具名 stash 與 /tmp 備份目錄，另有一筆來源不明的舊 autostash，需確認後清理

## 現象

```reverify
check: nas git -C /home/jenkins/agent-workspace rev-parse --verify -q refs/stash
still-true-if: exit0
manual: /tmp/rebase-merge-stale-20261021-1445 不在 NAS home 下，需人工 ls 確認是否仍存在
```

2026-10-21 本 session 修復 NAS agent-workspace 的 stale `.git/rebase-merge`（只剩 autostash，14:45 留下）。這次修復經使用者授權，詳細過程見 agent-workspace `asset-maintain/token-saving/items/todo-local-autonomous-run.md`「2026-10-21 缺口 5 結論」。修復後留下：

- `stash@{0}: recovered autostash from stale rebase 2026-10-21 14:45`（sha `f33bcd25ef858936b4508ad2b2d86c74bb43ec9e`）。內容已用 `git stash apply` 還原到工作區，也就是 synocam watchdog log 與 2 個 item 的修改；stash 本身是保險副本。
- `stash@{1}: autostash`：來源不明，不是本 session 產生的。
- `/tmp/rebase-merge-stale-20261021-1445/autostash`：搬出的 stale rebase 目錄，只有一個 41 bytes 的檔案。

修復後 push `6f5bb1c0..8651f63e` 成功；2026-10-21 15:40 確認上述三者仍存在。

## 為什麼 agent 不能直接處理

stash 內容是他人 WIP 的備份。確認工作區那份 WIP 已由負責 session 提交或捨棄之前，drop 掉就失去唯一的還原點。`stash@{1}` 歸屬不明。這屬於「他人併發內容一律不碰」的範圍。

## 建議下一步

1. 確認 synocam 那 4 個檔案的 WIP 已提交或已不需要後，`git stash drop` 掉 `stash@{0}`，並刪除 `/tmp/rebase-merge-stale-20261021-1445`。
2. 用 `git stash show -p stash@{1}` 判斷歸屬後，再決定是否 drop。

機制面的修法另見 agent-space-rumi `project/synology-agent-script-maintain/items/todo-sgb-stale-rebase-merge-autostash-recover-20261021.md`（backend 增加偵測與 recover action）。

## 本地佇列

（2026-10-25 /auto-project-run 加入）

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/close-check-rumi/items/close-check-rumi-item-20261021-154041-9c4f-aw-nas-recovered-autostash-and-stale-rebase-dir-leftover.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ccr-cls-9c4f | delegate/ccr-cls-9c4f/out/classify.tsv | 待回收 |

## State Tracker

- 2026-10-25：分類 task `ccr-cls-9c4f` 已上本地佇列，回收前不要自行製作。
