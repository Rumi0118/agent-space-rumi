---
status: todo
original_date: 2026-12-04
source: /project-run todo-office-sheet-tid16-fail-collect-and-prevent-20261128 的基準線（baseline-red，project-run 第 13 節第 5 點）
---

# synology-git-backend 改動前就紅的 12 項 offline 測試與 3 項 self-tests

## 現象

處理 tid16 item 時，改動前（BaseRef 5bcf4a87）對 backend 跑基準線，結果是：

- `run-offline`：`red=12`，紅的測試是 audit-isolation、completed-after-verification、git-queue-sheet、offline-fixture、paths-noise-sidecar、push-files-archive-plan、result-contract、retry-idempotent、retry-paths-state-first、ssh-failclosed、two-hop-failure、verify-nasrev（都是 `tests/*.tests.ps1`）。
- `run-self-tests`：`red=3`，紅的測試是 git-queue-fail-detail-v2330、git-queue-sheet-v2320、run-regression-pull-autostash（都是 `tests/self/*.ps1`）。

完整輸出逐行記在 tid16 item 的 `## Baseline`（`RED <test>: exit code 1: …` 各行），改動後紅燈名單與改動前相同（`criterion6-comm13` 輸出為空）。

## 方向

逐項找出為什麼紅（多數 publish 類測試的第一個失敗是 `publish … exit=1`，原因在 `=== git status (pre-commit) ===` 之後的輸出），修到 `run-offline` 與 `run-self-tests` 對 backend 資產都 exit 0。不要用新增封堵或刪測試的方式處理。

## 執行指示

（2026-12-04，/project-run review）

# 第 1 段：synology-git-backend 基準紅燈 15 項全綠

1. 用 tid16 item 的 `## Baseline` 當起點，對每一項紅燈重跑，找出失敗原因並記在本 item。
2. 修原因（測試環境、fixture 或產品訊息），不刪題、不併題、不標「不檢查」。
3. 驗收：`run-offline` 與 `run-self-tests` 對 backend 資產都 exit 0。

- 2026-12-16 重測（project-run sgb-queue-sheet-write-hangs 基準）：self-tests run=38 green=35 red=3，仍為 git-queue-fail-detail-v2330、git-queue-sheet-v2320（A1 publish with the queue on exit=1）、run-regression-pull-autostash。
