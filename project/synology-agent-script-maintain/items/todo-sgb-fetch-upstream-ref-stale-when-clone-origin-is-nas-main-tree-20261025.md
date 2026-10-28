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
| ts-cls-sasm-sgb-fetch-upstream-ref-stale-when-clone | `delegate/ts-cls-sasm-sgb-fetch-upstream-ref-stale-when-clone/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-sgb-fetch-upstream-ref-stale-when-clone executor=mac-mini reason=retry cap: 3 rounds ran but gave a wrong or failed result; this task has done-criteria=5 expected-output-lines=16; hint: one behavior per task; add the failure reason to task.md, rewrite or split the task a） |

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 1、取消 0；下一步：處理 BLOCKED

## 合併（2026-10-27，/auto-project-run 第 14 輪步驟 3）

併入 [merged-backend-fetch-upstream-ref-and-merge-ff-miss-published-commit-20261027.md](../archive/merged-backend-fetch-upstream-ref-and-merge-ff-miss-published-commit-20261027.md)：同一個機制缺口（fetch-upstream-ref 從落後的 NAS 主工作樹取 upstream，與 verify-published 結論矛盾）在 agent-framework 再次出現。併入項多出一條要處理的內容：

- `merge-ff` 不能快轉、或實際沒移動本機分支時要失敗；以本機 `git rev-parse` 實測判定，不以輸出文字判定（該次輸出 `OK merge-ff: master is now at 7583d76…`，本機仍停在 `33f9de5`、ahead 1 behind 6）。

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025.md | simply-1 | no | evidence: item:17-21; items/todo-backend-fetch-upstream-ref-and-merge-ff-miss-published-commit-20261027.md:14 | deviation: This is the same fetch-upstream-ref vs verify-published mismatch, from the same lagging-origin cause, that the 2026-10-27 item already tracks, so merging the two replaces this one.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

本輪步驟 3 已把該重疊 item 併入本項（見上方「合併」段），重疊部分已處理。

## 再現（2026-10-27，/project-run 處理 todo-sgb-publish-contract-spec-20261020）

- 現場：`fetch-upstream-ref` 回報上游是 `20f141e`，`read -Ref origin/master` 讀到的上游實為 `3ba0760`（使用者在派工時指出）。
- 同一輪對 agent-space-rumi 實測：`read -Ref origin/master` 的 `ref-commit` 是 `750dbd68`，NAS 主工作樹 HEAD 卻停在 `3ba0760`；直接 `write-commit` 被 baseline 守衛拒絕（baseline 是上游的 b5bdd2a1…、NAS 樹檔案是 63478b82…）。用現成的 `merge-ff -BranchName origin/master`（`Updating 3ba0760..750dbd6`）快轉主工作樹後，不帶強制旗標即發布成功（`750dbd6..0bbcf63`）。
- 結論：同一機制缺口，三種「上游」說法（clone 的 origin＝落後的 NAS 主工作樹、`read -Ref`／`verify-published` 問的真上游、NAS 主工作樹本身）會各給不同 sha；發布時 `-BaseCommit` 一律取 `read -Ref` 印出的 `ref-commit`，且主工作樹落後時先 `merge-ff`。機制修法仍是上面「方向」1～3，不另開 item。

## Session Log

- 2026-10-28 collect ts-cls-sasm-sgb-fetch-upstream-ref-stale-when-clone BLOCKED secs=183 model=ollama/qwen3.5-9b-16k J=0

## 簡化檢查（2026-10-28，/auto-project-run 第 15 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025.md | simply-1 | no | evidence: items/todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025.md:8,15,17-21; items/todo-sgb-wrapper-base-from-lagging-origin-20261022.md (body: "評估由 backend 提供「取得真上游 tip」的動作") | deviation: Directions 1-3 (get the real upstream tip, the `MAIN TREE LAGS UPSTREAM` failure string, a tests/self case) come from the same root cause as the open wrapper-base-from-lagging-origin item, a local clone whose origin is the lagging NAS main tree. That item asks for the same real-upstream-tip action, so the two could be merged.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 合併（2026-10-28，/auto-project-run 第 15 輪）

以下 item 與本項為同一機制缺口，修好本項就一起解決，併入本項處理：

- [merged-sgb-wrapper-base-from-lagging-origin-20261022](../archive/merged-sgb-wrapper-base-from-lagging-origin-20261022.md)：wrapper 從落後的 origin 取 base：由 backend 提供「取得真上游 tip」動作（read -Ref 的 ref-commit），同一根因
