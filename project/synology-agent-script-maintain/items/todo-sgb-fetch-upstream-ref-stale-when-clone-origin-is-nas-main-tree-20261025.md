# fetch-upstream-ref 在本機 clone 的 origin 指向 NAS 主工作樹時，拿到落後的版本卻標成 upstream

## 現象（2026-10-25）

- `/auto-project-run /home/jenkins/agent-workspace/asset-maintain/project-running-maintain` 第二輪開始時，對 `C:/Users/User/.claude/agent-workspace` 跑 `fetch-upstream-ref -BranchName master`，回 `OK fetch-upstream-ref: refs/sgb/upstream/origin/master -> 708186005ef5...`。
- 同一時間 `verify-published` 回 `upstream (origin) tip: a118e436282b...`，`read -Ref origin/master` 的 `ref-commit` 也是 `a118e436`；`70818600` 是 NAS 主工作樹的 HEAD（上一輪 `sync-upload-ahead -TempWorktree` 發布後主工作樹沒跟上）。
- 再帶 `-Commit a118e436...` 呼叫，回 `commit ... is not known after fetching origin master -- NOT PUSHED TO UPSTREAM`，但 `verify-published` 判定它已在上游，兩個 action 結論互相矛盾。
- 原因：本機 clone 的 `origin` 是 `ssh://root@rumi725p.synology.me:23231/home/jenkins/agent-workspace`（NAS 主工作樹），不是真正的上游；`fetch-upstream-ref` 從它 fetch，拿到的是主工作樹的 master。
- 本輪用現成的 `merge-ff -BranchName origin/master` 把兩個 NAS 主工作樹快轉到上游後，`fetch-upstream-ref` 才拿到 `a118e436`／`1dc6ec71`。

影響：讀「上游」的流程（/auto-project-run 盤點、`-BaseCommit` 取值）會默默拿到舊內容，且沒有警告；拿舊 sha 當 `-BaseCommit` 還可能讓上傳判斷失準。

## 推測的機制缺口

`fetch-upstream-ref` 假設 `-LocalRepo` 的 origin 就是上游，但這台機器的 clone 依慣例指向 NAS 主工作樹（見 agent-space-rumi 推送拓撲）。它沒有和 `verify-published` 用同一個來源判定 upstream tip，也沒有在主工作樹落後時警告。

## 方向

1. `fetch-upstream-ref` 先在 NAS 端取得真正上游的 tip（與 `verify-published` 相同），本機 fetch 到的 sha 與它不同時，失敗並印固定字串（例如 `MAIN TREE LAGS UPSTREAM`），或改由 NAS 端的上游 ref 抓取。
2. 在 SKILL 寫明：主工作樹落後時先 `merge-ff -BranchName origin/master`。
3. 補 tests/self：clone 的 origin 是落後的中介 repo 時，`fetch-upstream-ref` 不得回報 OK 舊 sha。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-sgb-fetch-upstream-ref-stale-when-clone | `delegate/ts-cls-sasm-sgb-fetch-upstream-ref-stale-when-clone/out/classify.tsv` | 待回收 |
