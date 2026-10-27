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
| ts-cls-sasm-sas-tests-self-red-under-outside-repo-ru | `delegate/ts-cls-sasm-sas-tests-self-red-under-outside-repo-ru/out/classify.tsv` | 待回收 |
