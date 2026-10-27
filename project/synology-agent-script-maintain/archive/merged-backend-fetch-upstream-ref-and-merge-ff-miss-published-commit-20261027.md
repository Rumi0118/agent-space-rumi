# synology-git-backend：剛發布的 commit，fetch-upstream-ref 找不到、merge-ff 回報成功卻沒動本機分支

來源：2026-10-27 agent-framework 發布 `/simply-check`（upstream `7583d76f5a09fee6cc2508f39de12b3100c9fe14`）後重新部署時發現。

現象（同一 session、同一 commit，依序）：

- `sync-upload-ahead` 回報 `PUBLISHED sha: 7583d76…`，`verify-published -Commit 7583d76…` 回 `OK … is in origin/master`（NAS 主樹 HEAD 仍是 `9cac341`）。
- `fetch-upstream-ref -LocalRepo C:/Users/User/.claude/agent-framework -BranchName master`（不帶 -Commit）回 `OK … refs/sgb/upstream/origin/master -> 9cac341…`，不是剛發布的 `7583d76`。
- 帶 `-Commit 7583d76…` 則丟出 `fetch-upstream-ref: commit 7583d76… is not known after fetching origin master -- NOT PUSHED TO UPSTREAM.`，與 verify-published 結果矛盾；之後本機 `git cat-file -t 7583d76…` 失敗。
- `merge-ff -LocalRepo C:/Users/User/.claude/agent-framework -BranchName origin/master` 印出 `create mode … skills/simply-check/…` 與 `OK merge-ff: master is now at 7583d76…`，但本機 clone 的 `git log -1` 仍是 `33f9de5`、`git status -sb` 仍是 `ahead 1, behind 6`（假成功；本機 master 有一個不在上游的舊 commit，本來就不能快轉，應該失敗）。

影響：本機 clone 無法用 backend 取得剛發布的 commit，`/framework-install` 因 clone `DIRTY` 拒絕，部署副本停在舊版；`merge-ff` 的假成功會讓 agent 誤以為已同步。

要做：查清 fetch-upstream-ref 取的是哪個 origin（疑似讀 NAS 主樹落後的 `origin/master` 追蹤 ref，而 verify-published 直接問上游），讓兩者對同一 commit 結果一致；merge-ff 不能快轉或實際沒移動分支時要失敗，並以本機 `git rev-parse` 實測結果判定，不以輸出文字判定。可能與 [MSYS 路徑轉譯假成功] 同源，先以 git-bash 與 PowerShell 各跑一次比對。

## 併入（2026-10-27）

與 [todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025.md](../items/todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025.md) 是同一個機制缺口，併入該項處理；merge-ff 假成功的要求已追加到該項文末。
