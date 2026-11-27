---
status: todo
original_date: 2026-10-22
source: project-run todo-state-table-header-count-not-maintained-20261022 publish incident
---

# 發布用的 publish.ps1 在 HEAD 不是上游 tip 的後代時仍照 diff 上傳，把 peer 的檔案整批刪掉

## 觀察到的現象

- 2026-10-22 以 `exec-20261022-sgb-upload-guard/publish.ps1`（base = 本機 clone 的 `origin/master`，內容 939a8b6）發布分支 cnt-header（建立於 4657615，落後 15 個 commit）：腳本算出 `git diff base HEAD`，把 base 有而分支沒有的 27 個檔案當成「要刪除」（close-check-rumi 的 5 個 item、整個 project/todo-report、`check_archive_prefixes.py` 等），同時用舊內容覆蓋 `skill/auto-project-run` 的檔案。`sync-upload-ahead -BaseCommit` 的 guard 只比對「上傳的檔案自 base 起上游有沒有改」，沒擋這批刪除與回退，commit 0ed7dab 就推上去了。
- 腳本裡的祖先檢查（`git merge-base --is-ancestor $base HEAD`，不是後代就 throw）這次沒有擋下，原因待查。
- 修復：先把 origin/master 併進分支（衝突在 `auto-project-run` 的 SKILL/README/USER-PROMPT/test，兩邊內容保留），再以上游真實 tip 0ed7dab 為 base 用同樣的腳本改成逐檔補傳／補刪，得到 1e349ad、eb1b3e3；修復後上游樹與分支樹只差行尾與檔案模式（見 `todo-sgb-publish-lf-normalizes-crlf-files-20261022`）。
- 本機 clone 的 `origin` 是 NAS 主樹，它會落後真正的上游（git.synology.inc），所以「本機 origin/master」不能當 base；`read -Ref origin/master` 印出的 `ref-commit` 才是上游 tip。

## 讓問題不再出現的方向（待 Plan 決定）

- `sync-upload-ahead` 在帶 `-BaseCommit` 時，額外拒絕「`DeletePaths` 裡的檔案在上游 tip 存在且與 `-BaseCommit` 相同，但本次 FileMap 沒有對應的改動意圖」之外的異常大量刪除，或要求呼叫端證明 HEAD 是上游 tip 的後代。
- 發布腳本的 base 一律取 `read -Ref` 回報的 `ref-commit`，不取本機 `origin/master`。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-publish-stale-head-deletes-peer-files-20261022.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-sgb-publish-stale-head-deletes-peer-file | `delegate/ts-cls-sasm-sgb-publish-stale-head-deletes-peer-file/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-sgb-publish-stale-head-deletes-peer-file executor=mac-mini reason=same failure: [C2][C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp3-sasm-sgb-publish-stale-head-deletes-peer-file | `delegate/sp3-sasm-sgb-publish-stale-head-deletes-peer-file/out/split.tsv` | BLOCKED（操作端重驗失敗：table call failed: values {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: GET https://sheetapi.synology.inc/spreadsheets/1AMaqSLfPRONg4ef2LGxvxiq22gFPl5l/styles/%E8%BC%B8%E5%85%A5!A%3AC (user=rumilu) returned HTTP 502 Bad Gateway: Bad Gateway."}}） |

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 2、取消 0；下一步：處理 BLOCKED ts-cls-sasm-sgb-publish-stale-head-deletes-peer-file,sp3-sasm-sgb-publish-stale-head-deletes-peer-file

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-sgb-publish-stale-head-deletes-peer-files-20261022.md | simply-1 | no | evidence: item:18 | deviation: The heuristic "reject abnormally large deletions" has no SPEC or user source and can be replaced by the sourced descendant-of-upstream check (§2.4) and taking the base from `read -Ref` (§4).
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## Session Log

- 2026-10-28 collect ts-cls-sasm-sgb-publish-stale-head-deletes-peer-file BLOCKED secs=226 model=ollama/qwen3.5-9b-16k J=0

- 2026-10-28 /auto-project-run 機制化：本項是機制缺口的症狀，機制 item 為 [todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025](todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025/item.md)。
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-sgb-publish-stale-head-deletes-peer-file
- 2026-11-27 collect sp3-sasm-sgb-publish-stale-head-deletes-peer-file BLOCKED 操作端重驗失敗

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: items/todo-sgb-publish-stale-head-deletes-peer-files-20261022.md:18-19; SPEC §2.4, §4 | deviation: The "reject abnormally large deletions" heuristic has no source. The sourced descendant-of-upstream check and taking the base from `read -Ref` can replace it.

## 2026-11-09 同型事件追加：token-saving 的 STATE.md 被舊 base 上傳倒退（efe84814）

來源 item：agent-workspace `asset-maintain/token-saving/items/todo-state-row-regressed-by-stale-base-publish-20261031.md`（/auto-project-run token-saving --run，依該項 2026-11-06 使用者裁示「只做第 2 點」）。

- 現象：agent-workspace 的 `efe84814`（2026-10-31 00:30，只改 token-saving `STATE.md`，+2/-1，訊息「index row for local-queue Handoff cancel item」）以 `0e8370c7`（2026-10-30 15:52，把 python-bytecode item 封存為 done）之前的 STATE.md 為底上傳：已完成表那一列被拿掉、待辦表的 python-bytecode 列被加回來，item 檔仍在 `archive/`，一致性檢查出現 `ORPHANED archive/done-python-bytecode-...` 與 `DANGLING items/todo-python-bytecode-...`。
- 同型：`6e07f0d3`（2026-10-30）「Restore concurrent edits regressed by stale-base publishes」。與本項（整批刪 peer 檔案）都是以過時的 base 上傳，只是這次倒退的是單一檔案的內容，不是刪檔。
- 已知與未知：已知 efe84814 以舊版 STATE.md 為底；**不知道**它走哪條上傳路徑（是否沒帶 `-BaseCommit`、`.basehash` 是否在舊 clone 讀的），遠端 `-Action log` 取不到該 commit 的上傳參數。
- 建議方向（待 Plan 決定，沿用上一節的來源，不新增限制）：單檔上傳（`sync-upload-ahead` 的單檔修改）在 `-BaseCommit` 或 `.basehash` 對不上上游 tip 的目前內容時要拒絕；呼叫端的 base 一律取 `read -Ref` 印出的 `ref-commit`。
- 本專案側：token-saving 在發布前後各跑一次 `check_state_items_consistency.py`（auto-project-run review-2 已規定），本次就是這樣發現。

## 機制連結（2026-11-27，/auto-project-run review-3）

- 症狀之一；機制 item：[todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025](todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025/item.md)（publish 基準取到落後的主工作樹）。兩者都留在待辦。

## 合併（2026-11-27，/auto-project-run review-7）

- merged：併入 [items/todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025/item.md](../items/todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025/item.md)；理由：同一個根因：把 NAS 主工作樹（origin）當成真正上游 git.synology.inc。
- 使用者 2026-11-27 AskUserQuestion 回答「合併成一項
並且可以參考 /git-fix 做修復方向」。
