# log -Ref 覆寫沒有單獨斷言

來源：2026-10-21 project-run `todo-tools-compare-against-stale-tree-not-upstream` 最終檢查第 3 輪 qa-15.3 組的 note（不改變裁定）。

現象：`synology-git-backend` v2.21.0 的 `tests/self/upstream-baseline-behavior.ps1` 只斷言 `log` 未指定 ref 時取上游 tip，沒有單獨斷言 `log -Ref <sha>` 會改用指定的 ref。`log` 與 `rev-parse` 共用同一個 `Resolve-UpstreamBaselineRef`，`rev-parse -Ref` 有斷言，所以風險小。

要做：在行為測試加一個 `log -Ref <c1>` 的情境，斷言輸出只含 c1 起算的紀錄。

範圍外：本次 Contract 標準 3 已由 `rev-parse`／`diff-paths` 的 `-Ref` 斷言與預設值斷言覆蓋。

## 2026-10-24 移出（/auto-project-run 步驟 1 負責範圍檢查）

- 原專案：`agent-workspace/asset-maintain/project-running-maintain`
- 判定不在範圍的依據：原專案 `project-running-maintain` 的 `STATE.md`「範疇」段：「本專案僅追蹤『`/project-run` 流程本身』的治理維護」；要補的是 synology-git-backend 的 log -Ref 測試，不是 /project-run 流程本身。
- 移往：`agent-space-rumi/project/synology-agent-script-maintain`（目標專案 `STATE.md` 待辦索引已追蹤 synology-git-backend 本體、SPEC 與規格閘（`items/todo-sgb-spec-gate-20261020/item.md`、`items/todo-sgb-publish-contract-spec-20261020.md`））。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-log-ref-override-no-direct-test.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-sgb-log-ref-override-no-direct-test | `delegate/ts-cls-sasm-sgb-log-ref-override-no-direct-test/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-sgb-log-ref-override-no-direct-test executor=mac-mini reason=same failure: [C2][C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 1、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-28 collect ts-cls-sasm-sgb-log-ref-override-no-direct-test BLOCKED secs=210 model=ollama/qwen3.5-9b-16k J=0

## 2026-10-28 /auto-project-run：併入

本項內容已併入 [todo-sgb-untested-probes-20261028](../items/todo-sgb-untested-probes-20261028.md)：`log -Ref` 覆寫沒有單獨斷言。
