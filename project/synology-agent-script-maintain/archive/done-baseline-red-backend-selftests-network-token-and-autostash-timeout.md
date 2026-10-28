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

## 簡化檢查（2026-10-28，/auto-project-run 第 15 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-baseline-red-backend-selftests-network-token-and-autostash-timeout.md | simply-1 | no | evidence: items/todo-baseline-red-backend-selftests-network-token-and-autostash-timeout.md:3-7; items/todo-sgb-self-tests-15-red-pre-existing.md:3-7; items/todo-sgb-selftest-baseline-red-20261021.md (機制缺口, 方向) | deviation: Three open items track the same backend tests/self baseline reds (network-token false red plus the 120s autostash timeout). This one also allows "調整判定讓…合理放行", which conflicts with the "不放寬 runner 規則" rule in the other two. Merging into one item would replace it.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 封存（2026-10-28，/auto-project-run 第 15 輪）

已完成：archive/done-sgb-publish-contract-spec-20261020 /gate-qa PASS（第 3 輪，product tip 01a9539）：qa-15.15 tests/self 24/24 綠，network-token 誤紅與 autostash 逾時已消
