# upload-guard-behavior.ps1 在 run-self-tests 下曾崩潰一次（exit -1073741819），單獨跑 3 次皆通過

## 現象

（2026-10-28，/project-run 處理 todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025 的 /gate-qa 第 1 輪 note，不影響該 item 的判定，依 project-run 第 6 節另開）：gate 審查者在副本跑 backend 的 `run-self-tests.ps1` 得 27/28，唯一紅是 `upload-guard-behavior.ps1` 以 exit code -1073741819 結束（程序崩潰）；同一測試單獨跑三次都 PASS、EXIT=0（qa-15.10 的 note）。未調查原因。

## 方向

以 runner 重跑多次重現；若是平行 PowerShell／暫存目錄競爭，讓測試的暫存路徑唯一化；若無法重現，記錄為偶發並留觀察。

- 2026-10-28 /auto-project-run 機制化：本項是機制缺口的症狀，機制 item 為 [todo-synology-agent-script-self-tests-lint-reds-20261028](todo-synology-agent-script-self-tests-lint-reds-20261028.md)。

## 本地佇列

2026-10-28 `/auto-project-run` 步驟 4 上佇列（Split）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-upload-guard-behavior-crashed-once-under-runner-20261028.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| sp3-sasm-sgb-upload-guard-behavior-crashed-once-u | `delegate/sp3-sasm-sgb-upload-guard-behavior-crashed-once-u/out/split.tsv` | 待回收 |

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收
- 回收前不要自行製作

## Session Log
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-sgb-upload-guard-behavior-crashed-once-u

## 合併（2026-11-27，/auto-project-run review-3）

- merged：併入 [todo-synology-agent-script-self-tests-lint-reds-20261028](../items/todo-synology-agent-script-self-tests-lint-reds-20261028.md)；理由：同屬 self-tests 在 runner 下的紅燈。
