# synology-git-backend 的 tests/self 有 15 支在 runner 下本來就紅

來源：2026-10-21 project-run（read -Ref，v2.20.0）baseline。`run-self-tests.ps1 -AssetPath <sgb>` 動手前 run=20 green=5 red=15，動手後 run=21 green=6 red=15；15 支紅全是動手前就紅，本次未新增。

原因（baseline 輸出）：多數是 execute-item 規則「tests/self 含網路／ssh／backend 字串即紅」，另有一支 timeout。輸出見本次 item 的 Session Log。

要做：逐支判斷改成靜態檢查，或把 live 的搬到 `tests/*.tests.ps1`；不放寬 runner 規則。

範圍外：本次 Contract 只要求「無本次新增的紅」。

## 2026-10-24 機制連結（/auto-project-run 步驟 3）

本項是症狀，根因機制見 todo-self-test-runner-reads-outside-repo-false-green（`/home/jenkins/agent-workspace/asset-maintain/project-running-maintain/archive/done-todo-self-test-runner-reads-outside-repo-false-green/item.md`）（sgb tests/self 既有 15 項紅；本項原寫「不放寬 runner 規則」，處理機制時要一併決定是否維持此立場）。本項保留待辦，機制完成後再確認是否已不重現。

## 2026-10-27 移出（/auto-project-run 範疇檢查）

- 原專案：`/home/jenkins/agent-workspace/asset-maintain/project-running-maintain`。
- 判定依據：要改的是 synology-git-backend 的 tests/self，屬 agent-space-rumi `project/synology-agent-script-maintain`；本專案 STATE.md「範疇」段：「本專案僅追蹤『/project-run 流程本身』的治理維護」。
- 移往：`/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain`。
