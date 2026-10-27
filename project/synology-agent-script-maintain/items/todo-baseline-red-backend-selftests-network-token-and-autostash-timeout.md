# backend tests/self 基準線 16 項紅（14 項被判網路指令、1 項 timeout、1 項規格閘 NEW）

來源：2026-10-21 project-run `todo-tools-compare-against-stale-tree-not-upstream` 基準線（`SELF-TESTS: run=22 green=6 red=16`，全文 `items/todo-tools-compare-against-stale-tree-not-upstream/baseline-synology-git-backend.txt`）。

現象：`run-self-tests.ps1` 在測試原始碼含 `synology-git-backend`、`git pull`、`ssh` 字樣時不執行就判紅（網路指令禁令）；`run-regression-pull-autostash.ps1` timeout 120s；`synology-git-backend-spec-gate-no-new.ps1` 因 NEW 標記失敗。

要做：把這些測試改成只讀本機檔案或用本機暫存 git，或調整判定讓靜態讀原始碼的測試合理放行；timeout 項改為可在 120s 內完成。

範圍外：本次 project-run 只要求新增測試為綠、不新增紅項（基準線紅項不擋 DONE，SKILL §13 第 5 點）。

## 2026-10-24 機制連結（/auto-project-run 步驟 3）

本項是症狀，根因機制見 todo-self-test-runner-reads-outside-repo-false-green（`/home/jenkins/agent-workspace/asset-maintain/project-running-maintain/archive/done-todo-self-test-runner-reads-outside-repo-false-green/item.md`）（backend 自測的網路 token 與 autostash 逾時紅燈）。本項保留待辦，機制完成後再確認是否已不重現。

- 使用者 2026-10-24 回答（/auto-project-run 步驟 1 AskUserQuestion）：「留在這裡，連到 runner 機制 item（建議）」

## 2026-10-27 移出（/auto-project-run 範疇檢查）

- 原專案：`/home/jenkins/agent-workspace/asset-maintain/project-running-maintain`。
- 判定依據：要改的是 synology-git-backend 的 tests/self，屬 agent-space-rumi `project/synology-agent-script-maintain`；本專案 STATE.md「範疇」段：「本專案僅追蹤『/project-run 流程本身』的治理維護」。
- 移往：`/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain`。
