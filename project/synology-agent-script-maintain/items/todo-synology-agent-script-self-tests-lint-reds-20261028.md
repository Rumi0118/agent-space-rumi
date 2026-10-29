# synology-agent-script 的 tests/self 有 6 項原本就紅（runner lint 擋讀 repo 外路徑／原始碼含 ssh、git fetch 字樣）

## 現象（2026-10-28，/project-run 處理 todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025 的基準線）

`run-self-tests.ps1 -AssetPath skill/synology-agent-script` -> `SELF-TESTS: run=14 green=8 red=6`、`SELF-TESTS-EXIT: 1`。紅的測試：nas-leg-msys-warning、ps1-ascii-and-portability、readme-shared-config-backend-transport、skill-md-seven-classifications、synology-git-backend-invariants-reverified 等；原因是 runner 的 lint 擋「讀 repo 外路徑」與「原始碼含 SSH、git fetch 字樣」，不是 wrapper 行為壞掉。

## 方向

把這些測試改成不讀 repo 外路徑、原始碼不含網路字樣（或改成 tests/*.tests.ps1 離線測試），讓 `run-self-tests.ps1` 對 wrapper 資產 exit 0。本項在處理 fetch-upstream-ref 時發現，不在該 Contract 範圍，故另開。

## 2026-10-28 /auto-project-run 合併

下列 item 與本項可一起處理，已併入本項（原 item 封存為 `merged-`）：
- [todo-sas-tests-self-red-under-outside-repo-rule-20261025](../archive/merged-sas-tests-self-red-under-outside-repo-rule-20261025.md)：讀 repo 外路徑規則讓 3 支測試變紅（為本項 6 支中的 3 支）

## 本地佇列

2026-10-28 `/auto-project-run` 步驟 4 上佇列（Split）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-synology-agent-script-self-tests-lint-reds-20261028.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| sp3-sasm-synology-agent-script-self-tests-lint-re | `delegate/sp3-sasm-synology-agent-script-self-tests-lint-re/out/split.tsv` | 待回收 |

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收
- 回收前不要自行製作

## Session Log
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-synology-agent-script-self-tests-lint-re
