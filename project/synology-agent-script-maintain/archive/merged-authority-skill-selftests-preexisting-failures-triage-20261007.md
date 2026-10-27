---
source: items/todo-synology-agent-script-stale-self-checks-and-authority-suite-failures-20261007.md 第 2 點（2026-10-07 拆出）
source_heading: "權威 skill 的 tests/self 既有失敗"
original_date: 2026-10-07
status: todo
---

## 權威 skill 的 tests/self 既有失敗分診

這些 skill 由其他 asset／project 擁有，本項只做分診，不在 synology-agent-script-maintain 內修。

project-run 15/130、execute-division 8/29、asset-set 10/77、execute-item 0/32 失敗。基準線與 hash 清單存於
`~/.claude/executions/cov-artifacts/exec-20261007-git-sync-upload-ahead-force/baseline.json`。
建議：逐 skill 分診是環境因素（stdin 提示、路徑、他機使用者名稱）還是真失敗；真失敗歸回各 skill 的 owner project。
注意：project-run 自測會在 stdin 提示卡住，一律以 `< /dev/null` 執行。
已知一例：asset-set 的 `bullet-34.ps1` 硬編 `C:\Users\User\...`；`bullet-33.ps1` 比對過期 sha256。

## 2026-10-27 依擁有者拆分

2026-10-27 `/auto-project-run` 第 13 輪負責範圍檢查，使用者裁示「依擁有者拆成 3 項」，本項內容拆到下列 agent-workspace item，後續在那裡追蹤（連結以 NAS 上 /home/jenkins 的 repo 排列為準）：

- project-run：[todo-project-run-selftests-preexisting-failures-triage-20261027](../../../../agent-workspace/asset-maintain/project-running-maintain/items/todo-project-run-selftests-preexisting-failures-triage-20261027.md)（NAS `/home/jenkins/agent-workspace/asset-maintain/project-running-maintain/items/todo-project-run-selftests-preexisting-failures-triage-20261027.md`）
- execute-item／execute-division：[todo-execute-item-division-selftests-preexisting-failures-triage-20261027](../../../../agent-workspace/asset-maintain/execute-item-tdd-maintain/items/todo-execute-item-division-selftests-preexisting-failures-triage-20261027.md)（NAS `/home/jenkins/agent-workspace/asset-maintain/execute-item-tdd-maintain/items/todo-execute-item-division-selftests-preexisting-failures-triage-20261027.md`）
- asset-set：[todo-asset-set-selftests-preexisting-failures-triage-20261027](../../../../agent-workspace/asset-maintain/asset-maintenance/items/todo-asset-set-selftests-preexisting-failures-triage-20261027.md)（NAS `/home/jenkins/agent-workspace/asset-maintain/asset-maintenance/items/todo-asset-set-selftests-preexisting-failures-triage-20261027.md`）
