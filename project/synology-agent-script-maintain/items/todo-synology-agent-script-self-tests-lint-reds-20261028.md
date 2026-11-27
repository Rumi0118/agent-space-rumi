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
| sp3-sasm-synology-agent-script-self-tests-lint-re | `delegate/sp3-sasm-synology-agent-script-self-tests-lint-re/out/split.tsv` | 已回收 |
| todo-synology-agent-script-self-tests-lint-reds-20261028-split | `delegate/todo-synology-agent-script-self-tests-lint-reds-20261028-split/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：synology-agent-script self-tests 與 lint 全綠（含已併入項）

- 目標：synology-agent-script self-tests 與 lint 全綠（含已併入項）。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 已裁決：（無）

## State Tracker

- 本地佇列：已回收 1、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-synology-agent-script-self-tests-lint-reds-20261028-split
- 回收前不要自行製作

## Session Log
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-synology-agent-script-self-tests-lint-re
- 2026-11-27 collect sp3-sasm-synology-agent-script-self-tests-lint-re 已回收 secs=145 model=ollama/qwen3.5-9b-16k J=313

## 合併（2026-11-27，/auto-project-run review-3）

理由：同屬 self-tests 在 runner 下的紅燈。以下 item 併入本項，各自要處理的內容：

- [todo-sgb-upload-guard-behavior-crashed-once-under-runner-20261028](../archive/merged-sgb-upload-guard-behavior-crashed-once-under-runner-20261028.md)：upload-guard-behavior.ps1 在 run-self-tests 下曾崩潰一次（exit -1073741819），單獨跑 3 次皆通過
