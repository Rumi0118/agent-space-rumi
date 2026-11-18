# agent-workspace 未併入的備份分支 backup/pre-sync-20261117-165331-clone 已封成 bundle（check-references 刪除路徑 item 轉資料夾）

- 建立：2026-11-18（/close-check-rumi 步驟 3，10401-DT-010）

## 現象

- 步驟 3 用 `branch-absorb.py` 量 agent-workspace 的 `backup/pre-sync-20261117-165331-clone`：0% 併入 master，唯一 commit `050beba2`「check-references deleted-path item: convert to folder」，改到 `asset-maintain/project-running-maintain/STATE.md` 與該 item，`merge-tree` 與現行 master 衝突，缺 1 行。
- 已用 `git-delete-branches -Bundle` 收掉分支（三層刪除），bundle：`/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261117-165331-clone-62a6e8a5fbed.bundle`。
- 擁有者專案 project-running-maintain 已有對應還原待辦 `asset-maintain/project-running-maintain/items/todo-restore-check-references-run-from-backup-branch-20261118.md`（commit `b744c2eb`），其中仍以分支名稱指向此內容，分支已不存在，要改看 bundle。

```reverify
manual: 檢查 agent-workspace 的 project-running-maintain 中，check-references 刪除路徑 item 是否已是資料夾形式（`items/<slug>/item.md`）且 STATE.md 連結指向它，或 todo-restore-check-references-run-from-backup-branch-20261118 已封存；兩者之一成立則現象不成立。
```

## 為什麼 agent 不能直接處理

- 該 commit 與 master 衝突，要判斷保留哪邊的 STATE.md 列與 item 形式，屬 project-running-maintain 擁有者的取捨；收尾 session 不是該專案的執行者。

## 建議下一步

1. 由 project-running-maintain 的 `/auto-project-run` 或使用者處理 `todo-restore-check-references-run-from-backup-branch-20261118`：在 NAS 上 `git fetch <bundle 路徑> backup/pre-sync-20261117-165331-clone`，看 `050beba2` 的 diff，手動套用到現行 master 的對應 item。
2. 同時把該 todo 內提到的分支名稱改成上方 bundle 路徑。
3. 套用或判定不需要後，本 item 可封存。
