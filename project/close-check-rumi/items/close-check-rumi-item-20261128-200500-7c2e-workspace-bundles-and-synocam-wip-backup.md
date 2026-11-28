# agent-workspace：4 條備份分支以 bundle 關閉、NAS 端 synocam WIP 存於 backup/pre-sync-20261128-113748

## 現象

2026-11-28 /close-check-rumi 步驟 3（/git-fix Part A）處理 agent-workspace 時（另一台機器 10401-DT-010 的併發收尾在 [[close-check-rumi-item-20261128-193555-79e6-concurrent-session-nas-dirty-and-backup-branches-not-aligned]] 記下這些分支「本輪未對齊」，本項是之後的處理結果；`105710`、`apr-pub-20261128` 等見 [[close-check-rumi-item-20261128-193555-75fa-closed-branches-bundles-20261128]]）：

1. 下列 4 條分支經 `branch-absorb.py` 量測未達 100% 吸收，`git merge-tree` 與 master 後續對同檔（STATE.md 等）的編輯衝突，已用 wrapper `git-delete-branches -Bundle` 關閉（bundle 已驗證可還原後才在三層刪除）：

   | 分支 | 吸收率 | bundle |
   |---|---|---|
   | `backup/pre-sync-20261127-075014` | 99%（fa20bd58 53/54） | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261127-075014-c9fe6a20774c.bundle` |
   | `backup/pre-sync-20261127-080020` | 99% | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261127-080020-3c5d200dbc1c.bundle` |
   | `backup/pre-sync-20261128-111900-clone` | 96%（657/681） | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261128-111900-clone-4d3b21e21a46.bundle` |
   | `backup/pre-sync-20261128-192049` | 96% | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261128-192049-c4bc131cdb1e.bundle` |

   111900-clone／192049 缺漏的 commit（未在 master 逐字出現的行數）：ea4a4f3b 4/24、0b57e60a 0/1、99058171 0/1、2447ccff 11/12、fa20bd58 53/54。111900-clone 內含他人 dirty 檔 `asset-maintain/project-running-maintain/items/todo-auto-project-run-run-mode-stops-after-run1-asks-scope-20261127/item.md`（mtime 00:39）的快照。

2. NAS working tree 有他人 synocam 未 commit 異動共 432 檔（`synocam-web-ui-autotest` 的 archive 335 個新增、items 81 個新增，及 STATE／agent／runtime 等修改；另 `asset-maintain/agent-workspace-maintain/STATE.md` 修改），已用 backend `snapshot-backup -Align` 存為 `backup/pre-sync-20261128-113748`（`0f46406c`，三層同步），tar 副本 `/tmp/git-fix-20261128/agent-workspace-20261128-113748.tar`，NAS tree 已對齊 master。此分支保留為進行中。

```reverify
check: nas git -C /home/jenkins/agent-workspace branch --list backup/pre-sync-20261128-113748
still-true-if: nonempty
check: nas ls /home/jenkins/git-bundles/agent-workspace
still-true-if: contains backup__pre-sync-20261128-192049-c4bc131cdb1e.bundle
```

## 為什麼 agent 不能直接處理

bundle 裡的缺漏行與 master 後續編輯同一段落衝突，手動合併可能把較新的內容蓋回舊版，需要原作者判斷哪些行仍要保留；synocam 432 檔是另一個 session 進行中的工作，歸屬 synocam 專案，收尾流程無法判斷其完成度。

## 建議下一步

1. synocam：由 synocam-web-ui-autotest 專案的 session 在 agent-workspace 上 `git checkout backup/pre-sync-20261128-113748 -- <需要的路徑>` 或 cherry-pick `0f46406c` 到 master，完成後用 `git-delete-branches` 關閉該分支。
2. bundle：需要時 `git fetch <bundle 路徑> <分支>:restore/<名>`，對照上表的缺漏 commit（優先看 fa20bd58、2447ccff、ea4a4f3b），只把仍需要的行手動補到 master；確認不需要就保留 bundle 不動。
