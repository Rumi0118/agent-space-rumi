---
狀態: 待辦
日期: 2026-11-28
---

# NAS `/tmp/sgb-wt-*` temp worktree 殘留累積，backend 沒有清理

## 現象

2026-11-28 在 NAS 的 agent-workspace 看到 11 個 `/tmp/sgb-wt-*` 目錄殘留，其中 4 個仍登記在 `git worktree list`；另有一個手動建的 `/tmp/aw-pub-swua-r28`。這些是 `synology-git-backend.ps1` 的 `-TempWorktree` 路徑（失敗或中斷時）留下的，沒有任何動作會回收，`git worktree list` 也因此越來越長，且無法判斷哪個還在被其他 session 使用。

## 要的結果

- `-TempWorktree` 不論成功、失敗或中斷都在結束時 `git worktree remove --force` 自己建的 worktree（try/finally）。
- 提供一個只清除超過一定時間（例如 24 小時）、且沒有被鎖住的 `sgb-wt-*` 的動作（或在每次 `-TempWorktree` 開始時順便 `git worktree prune` 並清除過期目錄），不碰非 `sgb-wt-` 前綴的目錄。
- 規則以 `Synology-git-backend-SPEC.md` 為準，補 self test。

## 驗收

- 讓 `-TempWorktree` 的發布中途失敗一次，結束後 `git worktree list` 沒有新增項目、`/tmp` 沒有新增 `sgb-wt-*`。
- 清理動作只移除過期的 `sgb-wt-*`，其他目錄不受影響。
