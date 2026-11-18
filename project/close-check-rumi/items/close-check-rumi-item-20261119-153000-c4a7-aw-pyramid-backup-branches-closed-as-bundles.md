# 2026-11-19 步驟 3：agent-workspace 的 pre-sync-clone 與 pyr-wt-backup 分支以 bundle 關閉（供日後還原）

## 現象

`/close-check-rumi` 步驟 3 對 agent-workspace 做 git-fix Part A：本機 clone 落後上游（其他 session 已把 item 執行並封存），本機獨有 commit 已被上游取代，依規則先備份再對齊，之後 step 9 以 `branch-absorb.py` 量測並關閉殘留分支。100% 已併入者直接刪除；低於 100% 者（下表兩條）用 `git-delete-branches -Bundle` 關閉（bundle 驗證可還原後才在三層刪除）。三層最終只剩 master。

| 分支 | 已併入 master 比例(%) | 未併入內容 | bundle |
|---|---|---|---|
| `backup/pre-sync-20261118-145633-clone` | 93 | commits 0b90c7d1、a7cb1ca6、c6bb89ef、cd5c7191（75/81 行已併入）、15039668（slides slash-command 摘要表／restyle），共約 10/147 行未併入 | `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261118-145633-clone-ab80968e0bdf.bundle` |
| `pyr-wt-backup2` | 95 | commit da982b53（45/47 行已併入，2 行未併入） | `/home/jenkins/git-bundles/agent-workspace/pyr-wt-backup2-8393e6b288e1.bundle` |

另：`pyr-wt-backup`（100% 已併入）因測試先以 bundle 存過 `/home/jenkins/git-bundles/agent-workspace/pyr-wt-backup-61edba937d94.bundle`（105 MB，可刪）；併發 session 的 `backup/pre-sync-20261118-083518`（100%）已直接刪除。

```reverify
manual: 用 `synology-git-backend -Action list -RemoteRoot /home/jenkins/git-bundles/agent-workspace` 確認上表 bundle 仍在；全部在且無人需要還原其中內容時，現象不成立（此為保存紀錄，不可機械判定「無人需要」）。
```

## 為什麼 agent 不能直接處理

未併入的行是與 master 後續編輯同行衝突的舊版內容（金字塔原理投影片 restyle 的中間稿）；是否仍有價值要由原作者 session／使用者判斷，agent 手動合併可能回退 master 較新的內容。

## 建議下一步

1. 需要某條內容時：`git fetch <bundle> <分支名>:restore/<名稱>`，再 `git merge-tree --write-tree master restore/<名稱>` 評估，cherry-pick 需要的 commit 到 master（優先看 slides slash-command 摘要表那一筆 15039668）。
2. 確認都不需要後，由使用者另案 `archive-move` 封存 `/home/jenkins/git-bundles/agent-workspace/`，並可刪 105 MB 的 `pyr-wt-backup-61edba937d94.bundle`。
3. 證據：`git-delete-branches` 輸出 deleted 全成功；`git-sync-branches -PruneStale` 回報 branch_count=1、missing_count=0、mismatch_count=0。
