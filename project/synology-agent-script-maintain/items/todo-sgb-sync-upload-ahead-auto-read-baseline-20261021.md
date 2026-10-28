# synology-git-backend：sync-upload-ahead 遇 baseline guard 拒絕時，應提示「先 read 記錄 baseline」而不是只丟拒絕訊息

## 現象
2026-10-21 交付 project-run-local v0.4.0 時，`sync-upload-ahead` 對 8 個既有檔案被 baseline guard 拒絕（本機沒有該檔的 baseline）。唯一看得到的出路是強制旗標，而該旗標會被 permission-lifecycle hook 擋下、要使用者親打授權；正解（對每個既有檔先 `read` 記錄 baseline、還原自己的版本、再上傳）要自己推理出來，花了多輪。這是固定、不需 LLM 判斷的動作序列。

```reverify
manual: needs a live sync-upload-ahead call against a file with no baseline; no mechanical check
```

## 為什麼 agent 不能直接處理
backend 腳本屬治理資產（synology-git-backend），修改要走 asset-set + execute-division 並升版補測試；只記錄這個動作存在，不在本 session 動手。

## 建議下一步
- 拒絕訊息附一行建議：先對這些路徑跑 `-Action read` 再重試；或提供 `-Action record-baseline -Paths ...`（只記錄 baseline、不寫檔）。
- 補自測：模擬無 baseline 的既有檔，確認訊息含此提示，且不需強制旗標即可完成上傳。

## 追加（2026-10-21，/auto-project-run）

- 機制 item：同一缺口（無 baseline → 拒絕 → 只看得到強制旗標）已記於 [[todo-basehash-guard-no-baseline-helper-20260911]]（含 2026-10-16 三次復發）與 [[todo-write-baseline-third-recurrence-20260908]]；本項是該機制的又一個症狀。2026-10-21 同日另有兩次復發：sgb-spec-gate item 發布（見該 item Branch results）與本輪 /auto-project-run 發布 spec-gate item（`fc8d0fe`），皆以「確認遠端 = git HEAD → read 記錄 baseline → 還原自己的版本 → 重送」解決。
- 本項在 STATE.md 無索引列（`check-state-items-consistency.ps1` ORPHANED，封存前即存在）；依 /auto-project-run 規則本輪不補，記於 [[todo-item-created-without-state-row-20261021]]。

## 追加（2026-10-24，/close-check-rumi）

- 又一次復發：gate-maintain 第 11 輪要發布 agent-framework 5 個檔案。每次發布都要手動做三件事：逐檔 `read -Ref origin/master -LocalFile <base 檔>` 登記 baseline、把改好的版本覆蓋到 base 檔、手寫 map.json。迴圈裡還要加 `</dev/null`，避免 powershell 吃掉 stdin。這些都是不需要 LLM 介入的固定動作，仍建議讓 sync-upload-ahead 自己讀 baseline，或接受「已修改目錄＋路徑清單」。

## 2026-10-27 合併進來的 item

2026-10-27 `/auto-project-run` 第 13 輪把同一機制的下列 item 併入本項，已以 merged- 封存：

- [merged-basehash-guard-no-baseline-helper-20260911](../archive/merged-basehash-guard-no-baseline-helper-20260911.md)

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-sgb-sync-upload-ahead-auto-read-baseline | `delegate/ts-cls-sasm-sgb-sync-upload-ahead-auto-read-baseline/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-sgb-sync-upload-ahead-auto-read-baseline executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp3-sasm-sgb-sync-upload-ahead-auto-read-baseline | `delegate/sp3-sasm-sgb-sync-upload-ahead-auto-read-baseline/out/split.tsv` | 待回收 |

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 1、取消 0；下一步：回收

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md | simply-1 | no | evidence: items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md:11 | deviation: The rule that work must go through asset-set + execute-division and "不在本 session 動手" has no SPEC or user-ruling source.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## Session Log

- 2026-10-28 collect ts-cls-sasm-sgb-sync-upload-ahead-auto-read-baseline BLOCKED secs=217 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-sgb-sync-upload-ahead-auto-read-baseline

## 2026-10-28 /auto-project-run 合併

下列 item 與本項可一起處理，已併入本項（原 item 封存為 `merged-`）：
- [todo-backend-read-before-write-guard-and-rename-state-one-commit-20261016](../archive/merged-backend-read-before-write-guard-and-rename-state-one-commit-20261016.md)：第 1 點：無 baseline 時被拒（synology-git-backend.ps1:853）；第 2 點 sync-upload-ahead 已能一個 commit 完成
- [todo-publish-helper-filemap-message-baseline-20261019](../archive/merged-publish-helper-filemap-message-baseline-20261019.md)：2026-10-28 仍需手做 69 個 .basehash
- [close-check-rumi-item-20261027-095100-1312-sgb-upload-derived-file-needs-handmade-basehash](../archive/merged-close-check-rumi-item-20261027-095100-1312-sgb-upload-derived-file-needs-handmade-basehash.md)：衍生檔上傳要手動複製 .basehash（給了 -BaseCommit 仍因缺 sidecar 被拒，偏離 SPEC §4）
- [todo-write-commit-stale-basehash-sidecar-blocks-new-remote-path-20261025](../archive/merged-write-commit-stale-basehash-sidecar-blocks-new-remote-path-20261025.md)：殘留舊 .basehash sidecar 時寫入遠端新路徑被拒（synology-git-backend.ps1:840）

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md:11, :14; Synology-git-backend-SPEC.md:75 | deviation: The line 11 limit "asset-set + execute-division, 不在本 session 動手" has no source. The proposed `record-baseline` action is built on `.basehash`, which SPEC §4 replaced with `-BaseCommit`.
