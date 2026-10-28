# 新 runner 的「讀 repo 外路徑」規則造成 synology-agent-script 3 支測試變紅

來源：project-running-maintain 的 `todo-tests-self-new-red-under-outside-repo-rule-project-run-and-sas-20261024`（2026-10-24 `todo-self-test-runner-reads-outside-repo-false-green` 收尾，證據在該 runner 項的 `evidence/new-red-items.md`、`compare-baseline.txt`）。

現象：新規則只掃測試原始碼，以下 3 支都因 `reads outside the repo` 判紅（fail-closed，預期結果）：

- `nas-leg-msys-warning.ps1`
- `ps1-ascii-and-portability.ps1`
- `skill-md-seven-classifications.ps1`

要做：這 3 支改成只讀 repo 內已提交內容（`$PSScriptRoot` 相對路徑），或把 fixture 路徑字面值改成拼接，不在原始碼寫字面的 repo 外路徑。規則不放寬。

## 2026-10-25 自 project-running-maintain 移入（/auto-project-run 範疇檢查）

原 item 同時列了 project-run 4 支與 synology-agent-script 3 支；本專案 `STATE.md`「範疇」段寫明維護 `synology-agent-script`，所以把後者拆成本項移入，project-run 的 4 支留在 project-running-maintain。使用者 2026-10-25 回答原文：「拆開，3 支移過去（建議）」

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sas-tests-self-red-under-outside-repo-rule-20261025.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-sas-tests-self-red-under-outside-repo-ru | `delegate/ts-cls-sasm-sas-tests-self-red-under-outside-repo-ru/out/classify.tsv` | 已回收 |

## State Tracker

- 本地佇列：已回收 1、待回收 0、BLOCKED 0、取消 0；下一步：無

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-sas-tests-self-red-under-outside-repo-rule-20261025.md | simply-1 | no | evidence: item:11 | deviation: The option to split the literal outside-repo path into concatenated pieces only hides the path from the runner's scan and still reads outside the repo, which weakens the check; it has no source and can be deleted, leaving the "read committed in-repo content only" fix.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## Session Log

- 2026-10-28 collect ts-cls-sasm-sas-tests-self-red-under-outside-repo-ru 已回收 secs=203 model=ollama/qwen3.5-9b-16k J=931

## 2026-10-28 /auto-project-run：併入

本項內容已併入 [todo-synology-agent-script-self-tests-lint-reds-20261028](../items/todo-synology-agent-script-self-tests-lint-reds-20261028.md)：讀 repo 外路徑規則讓 3 支測試變紅（為本項 6 支中的 3 支）。
