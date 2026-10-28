---
status: todo
original_date: 2026-10-21
source: /project-run todo-sgb-spec-gate-20261020 baseline (run-self-tests.ps1 on skill/synology-git-backend)
---

# synology-git-backend 的 tests/self 有 15 支在 run-self-tests.ps1 下恆為 RED

## 觀察到的現象

2026-10-21 在 commit cd20f30 對 `skill/synology-git-backend` 跑 `skills/execute-item/script/run-self-tests.ps1 -AssetPath ...`：`SELF-TESTS: run=19 green=4 red=15`（backend 未改動前的基準）。

- 13 支 RED 原因為「network/remote command in source ('synology-git-backend')」：測試原始碼含字串 `synology-git-backend`（資產自己的名稱）即被 runner 判為網路指令，不執行。
- `synology-git-backend-pull-autostash-v2170.ps1`：source 含 `git pull`；`synology-git-backend-rebase-continue-v2180.ps1`：source 含 `ssh`（皆為靜態文字檢查，非實際連線）。
- `run-regression-pull-autostash.ps1`：120s timeout。

## 機制缺口

`run-self-tests.ps1` 以原始碼關鍵字判斷「會連網」，對「讀自己 asset 名稱或讀 backend 原始碼做靜態比對」的 self-test 一律誤判，使此 asset 的 Coverage 地板形同虛設（15/19 永遠紅，真退化會被淹沒）。

## 方向

在 execute-item／此 asset 之間擇一處理機制（例如 self-test 搬離會被誤判的字串、或 runner 區分「引用名稱」與「執行連線」）；先查 execute-item 現行判定規則的意圖再動，不以放寬判定當解法。範圍外於 [[todo-sgb-spec-gate-20261020]]（本項只記錄基準）。

## 追加（2026-10-22，fetch-upstream-ref 項 /gate-qa note）

- 本檔的 run=19 已過時：v2.22.1 修復後同一資產是 run=28 green=13 red=15（其中 T `fetch-upstream-ref-no-identity-config.ps1` GREEN），15 支 RED 沒有增減。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-selftest-baseline-red-20261021.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-sgb-selftest-baseline-red | `delegate/ts-cls-sasm-sgb-selftest-baseline-red/out/classify.tsv` | 已回收 |

## State Tracker

- 本地佇列：已回收 1、待回收 0、BLOCKED 0、取消 0；下一步：無

## Session Log

- 2026-10-28 collect ts-cls-sasm-sgb-selftest-baseline-red 已回收 secs=159 model=ollama/qwen3.5-9b-16k J=1242

## 連結（2026-10-28，/auto-project-run 第 15 輪）

同症狀的 [done-baseline-red-backend-selftests-network-token-and-autostash-timeout](../archive/done-baseline-red-backend-selftests-network-token-and-autostash-timeout.md) 與 [done-sgb-self-tests-15-red-pre-existing](../archive/done-sgb-self-tests-15-red-pre-existing.md) 已依 done-sgb-publish-contract-spec-20261020 qa-15.15（tests/self 24/24）封存；本項保留處理「基線紅燈不再無人追蹤」的機制。

## 2026-10-28 /auto-project-run：結案

驗收代替：本項要求的結果（tests/self 基線紅燈清零）已由 [done-sgb-publish-contract-spec-20261020](../archive/done-sgb-publish-contract-spec-20261020/item.md) 交付，該 item /gate-qa qa-15.15 答 yes，紀錄 `SELF-TESTS: run=24 green=24 red=0`（item.md:1890）。新增紅燈的防護由 spec-gate no-new 測試負責。
