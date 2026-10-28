# sgb sync-upload-ahead 的 -DryRun 被忽略，實際照樣 commit 並 push

## 現象
2026-10-21 發布 agent-framework project-run-local v0.2.0 時，對 `synology-git-backend`（v2.17.1）的 `-Action sync-upload-ahead` 帶 `-DryRun` 預期只預演；實際它忽略該參數，直接 commit 並 push（agent-framework commit `428307c`，內容正確，無損害）。另外沒有 `.basehash` sidecar 時 baseline guard 拒絕，需先確認遠端內容等於編輯前內容、再用編輯前 sha256 建暫時 sidecar。

```reverify
manual: backend 是否已讓 sync-upload-ahead 支援真正的 dry-run 需讀 synology-git-backend SKILL／測試判斷，無單一機械指令
```

## 為什麼 agent 不能直接處理
修正是 synology-git-backend 這個治理資產的行為變更（SPEC sgb-4：每個宣稱 dry-run 的 action 都要有前後狀態比對測試），必須走 asset-set／execute-division，並由使用者排優先序；agent 不能直接 Edit 該資產。

## 建議下一步
併入 synology-agent-script-maintain 既有的 sgb spec-gate 項目（`todo-sgb-spec-gate-20261020`、`todo-sgb-publish-contract-spec-20261020`）：讓 sync-upload-ahead 的 `-DryRun` 要嘛真的零副作用，要嘛在收到該參數時明確拒絕；補前後狀態比對測試。在那之前，文件與操作都不要拿它當預演。相關：[[synology-agent-script-maintain]]。

補充：本項寫成時 NAS 上 `project/close-check-rumi/STATE.md` 為他人未提交修改（見 c2e8 項），因此未補索引列，待該 STATE.md 可寫時以 `check-state-items-consistency.ps1 -FixOrphan` 補列。

## 2026-10-25 /auto-project-run 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：`~/.claude/commands/close-check-rumi.md`（本專案核心文件）：本專案負責收尾流程、三層同步、本機 clone 與暫存環境；本項要修改的是別的專案所維護的資產；對照 `project/synology-agent-script-maintain/STATE.md`「範疇」：該專案維護 synology-agent-script 與 synology-git-backend 的邊界、本機安裝與設定；本項要改的是 synology-git-backend／其 action 或該專案自己的 STATE
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/close-check-rumi-item-20261021-193000-e5b7-sgb-sync-upload-ahead-dryrun-not-dry.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-close-check-rumi-item-20261021-193000-e5 | `delegate/ts-cls-sasm-close-check-rumi-item-20261021-193000-e5/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-close-check-rumi-item-20261021-193000-e5 executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-close-check-rumi-item-20261021-193000-e5 | `delegate/sp-sasm-close-check-rumi-item-20261021-193000-e5/out/split.tsv` | 已回收 |

2026-10-27 第 14 輪：ts-cls-sasm-close-check-rumi-item-20261021-193000-e5 BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## State Tracker

- 本地佇列：已回收 1、待回收 0、BLOCKED 1、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-27 collect ts-cls-sasm-close-check-rumi-item-20261021-193000-e5 BLOCKED secs=171 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-close-check-rumi-item-20261021-193000-e5 已回收 secs=126 model=ollama/qwen3.5-9b-16k J=515

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/close-check-rumi-item-20261021-193000-e5b7-sgb-sync-upload-ahead-dryrun-not-dry.md | simply-1 | no | evidence: item:11 | deviation: The DryRun fix itself is sourced (SPEC §5), but the clause "the fix must wait for the user to set priority" has no source in the SPEC or any user quote.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 封存（2026-10-28，/auto-project-run 第 15 輪）

已完成：archive/done-sgb-publish-contract-spec-20261020 /gate-qa PASS（第 3 輪，product tip 01a9539）：AC1 sync-upload-ahead -DryRun 前後狀態比對測試 dryrun-contract.tests.ps1 已綠
