# 2026-11-18 /git-fix：agent-framework 17 條、agent-space-rumi 3 條殘留分支已以 bundle 關閉（供日後需要時還原）

## 現象

2026-11-18 /git-fix Part A step 9：`branch-absorb.py` 量測後，以下分支未被 master 完全吸收，且 `git merge-tree --write-tree master <branch>` 全部衝突（master 之後改過同幾行），依規則用 `git-delete-branches -Bundle` 存成 bundle、驗證可還原後在三層刪除。另有 agent-space-rumi 6 條（100% 吸收）直接刪除、agent-workspace 3 條見 agent-workspace-maintain 的 `todo-git-fix-bundled-slides-backup-branches-20261118.md`。

bundle 目錄：`/home/jenkins/git-bundles/<repo>/`，檔名 `<branch，/ 換成 __>-<sha12>.bundle`。

**agent-framework**（吸收比例＝已在 master 的新增行／總新增行）

| 分支 | tip | 吸收 |
|---|---|---|
| `_sync-asset-archive-9dd15a5` | 9dd15a5b2d85 | 119/183 |
| `backup/pre-sync-20261102-110252` | af4b1bea2a32 | 1/37 |
| `backup/pre-sync-20261102-140700` | 4f455e16cd95 | 1306/1478 |
| `backup/pre-sync-20261103-015241` | f20bcab2400c | 124/149 |
| `backup/pre-sync-20261103-063331` | 06c0e37c9341 | 149/174 |
| `backup/pre-sync-20261105-164024` | 5187b873d3d3 | 34/37 |
| `backup/pre-sync-20261109-111500` | 89cdd805bfe4 | 11/15 |
| `wip/local-queue-max-minutes-20261102` | 600b49e280fb | 1329/1612 |
| `keep/dangling-172189d` | 172189df6870 | 82/190 |
| `keep/dangling-2b94075` | 2b9407563e2c | 82/198 |
| `keep/dangling-53d6d89` | 53d6d8926f62 | 79/167 |
| `keep/dangling-5b7b834` | 5b7b83493ae6 | 22/25 |
| `keep/dangling-7d914ae` | 7d914ae39787 | 82/189 |
| `keep/dangling-82b862f` | 82b862fb0af4 | 79/165 |
| `keep/dangling-a6c865c` | a6c865cecfd2 | 6/13 |
| `keep/dangling-ce8a096` | ce8a0965e92e | 82/198 |
| `keep/dangling-dfca7d1` | dfca7d1b3f21 | 82/195 |

**agent-space-rumi**

| 分支 | tip | 吸收 |
|---|---|---|
| `backup/pre-item51-option3-reset-20261004-121135` | 310bc50e82f7 | 2117/2370 |
| `backup/pre-sync-20261029-142546` | ef1621ddc730 | 6/7 |
| `backup/pre-sync-20261103-002519` | 83aadf63b5a5 | 15/20 |

**保留未關**：agent-framework `pr-range-evidence`——NAS／上游有，但本機 clone 的同名分支 checkout 在另一個 worktree `C:/ClaudeCode/work-af`（2026-10-21 建立，774 個已 staged 檔案、尚無 commit），clone 無法 fetch 進來（`refusing to fetch into branch ... checked out`），因此 `git-sync-branches` 回報 missing 1。

```reverify
manual: 用 `synology-git-backend -Action list -RemoteRoot /home/jenkins/git-bundles/agent-framework`（及 agent-space-rumi）確認本 item 列出的 bundle 仍在；全部在且無人需要還原其中內容時，現象不成立（保存紀錄，不可機械判定「無人需要」）。
```

## 為何 agent 不能直接處理

衝突處都是 master 之後又改過的同一行，手動併回可能蓋掉較新的內容；這些分支多為 10 月底至 11 月初其他 session 的備份，無法判斷剩下差異是刻意被取代還是遺漏。`work-af` worktree 是別人的未提交工作，動它會遺失內容。

## 建議下一步

1. 需要某條分支時：`git fetch /home/jenkins/git-bundles/<repo>/<file>.bundle <branch>:tmp/<name>`，`git diff master tmp/<name>` 找出仍缺的行，需要的部分 cherry-pick 到 master 並手動解衝突。
2. `C:/ClaudeCode/work-af`：確認建立它的工作是否還要；不要了就把 staged 內容備份後 `git worktree remove`，之後再跑一次 `git-sync-branches -PruneStale` 讓 `pr-range-evidence` 進 clone，再依 git-fix step 9 量測收尾。

## 來源

2026-11-18 /git-fix（使用者指示「繼續把 git-fix 跑完」）；`branch-absorb.py`、`git merge-tree` 與 `git-delete-branches -Bundle` 輸出如上。
