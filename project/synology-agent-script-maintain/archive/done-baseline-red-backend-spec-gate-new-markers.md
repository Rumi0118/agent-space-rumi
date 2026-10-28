# backend 規格閘基準線：2 個 NEW、22 個 MISMATCH

來源：2026-10-21 project-run `todo-tools-compare-against-stale-tree-not-upstream` 基準線（`SUMMARY mismatches=22 new=2 stale=0`，全文 `baseline-spec-gate.txt`）。

現象：`tests/spec-gate/check-sgb-spec.ps1` 回報 `NEW C13-test-markers read-ref.tests.ps1`、`NEW C15-deployed-copy sgb-spec-gate.md`，另有 22 個 MISMATCH。

要做：逐項判斷是規格要補、baseline-subjects 要更新、還是程式要修，並讓閘門回到只剩有意義的差異。

範圍外：本次只要求不新增 MISMATCH／NEW／STALE。

## 2026-10-24 移出（/auto-project-run 步驟 1 負責範圍檢查）

- 原專案：`agent-workspace/asset-maintain/project-running-maintain`
- 判定不在範圍的依據：原專案 `project-running-maintain` 的 `STATE.md`「範疇」段：「本專案僅追蹤『`/project-run` 流程本身』的治理維護」；要修的是 synology-git-backend 規格閘的 NEW／MISMATCH，不是 /project-run 流程本身。
- 移往：`agent-space-rumi/project/synology-agent-script-maintain`（目標專案 `STATE.md` 待辦索引已追蹤 synology-git-backend 本體、SPEC 與規格閘（`items/todo-sgb-spec-gate-20261020/item.md`、`items/todo-sgb-publish-contract-spec-20261020.md`））。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-baseline-red-backend-spec-gate-new-markers.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-baseline-red-backend-spec-gate-new-marke | `delegate/ts-cls-sasm-baseline-red-backend-spec-gate-new-marke/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-baseline-red-backend-spec-gate-new-marke executor=mac-mini reason=same failure: [C3] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-baseline-red-backend-spec-gate-new-marke | `delegate/sp-sasm-baseline-red-backend-spec-gate-new-marke/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-baseline-red-backend-spec-gate-new-marke executor=mac-mini reason=same failure: [C2] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |

2026-10-27 第 14 輪：ts-cls-sasm-baseline-red-backend-spec-gate-new-marke BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 2、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-27 collect ts-cls-sasm-baseline-red-backend-spec-gate-new-marke BLOCKED secs=177 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-baseline-red-backend-spec-gate-new-marke BLOCKED secs=165 model=ollama/qwen3.5-9b-16k J=0

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-baseline-red-backend-spec-gate-new-markers.md | simply-1 | no | evidence: items/todo-baseline-red-backend-spec-gate-new-markers.md:9 | deviation: The scope limit "本次只要求不新增 MISMATCH／NEW／STALE" has no source, and it weakens the line 7 goal of clearing the baseline red.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 封存（2026-10-28，/auto-project-run 第 15 輪）

已完成：archive/done-sgb-publish-contract-spec-20261020 /gate-qa PASS（第 3 輪，product tip 01a9539）：qa-18 sgb-spec-gate mismatches=0 new=0 stale=0
