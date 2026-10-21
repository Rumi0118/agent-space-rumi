---
status: todo
original_date: 2026-10-21
source: /project-run todo-sgb-spec-gate-regression-guard-20261021 (the new gate baseline guard's first real catch, on origin v2.20.0)
---

# v2.20.0 新增的 tests/read-ref.tests.ps1 沒有 `# Mode:` 與 `# SPEC-8.<n>` 標記，spec-gate 基準守門回報 NEW

## 觀察到的現象

2026-10-21 把 `check-sgb-spec.ps1 -BaselineFile tests/spec-gate/baseline-subjects.txt` 對 origin/master 的 v2.20.0（`read -Ref` 加入後）實跑：`NEW C13-test-markers read-ref.tests.ps1`，exit 3，`SUMMARY mismatches=21 new=1 stale=0`；其餘 21 個既有違規與基準完全一致（只有行號位移，subject 鍵不受影響）。`run-self-tests.ps1` 因此回報 `synology-git-backend-spec-gate-no-new` RED。原因：v2.20.0 新增的 `tests/read-ref.tests.ps1` 不含 SPEC AC15 要求的 `# Mode: Offline|Live` 與 `# SPEC-8.<n>` 標記，是 v2.20.0 帶進來的新違規（不是基準內的 20 個既有檔）。

## 機制缺口

無。這正是 `todo-sgb-spec-gate-regression-guard-20261021` 要補的機制：新增違規不再被併進既有計數，發布前就會被看見。本項只是把這個發現交給 v2.20.0 的作者去處理，不由守門項順手改別人的測試。

## 方向

在 `tests/read-ref.tests.ps1` 加 `# Mode: Live` 與適當的 `# SPEC-8.<n>`（它驗的是 baseline 與 NAS 主樹落後情境，最接近第 6 類），並依「基準檔只減不增」把該類別在 `baseline-subjects.txt` 變成已有標記測試而不再違規的行（`C13-categories 6`）刪掉；然後 gate 帶基準檔回 exit 1、`synology-git-backend-spec-gate-no-new` 回 GREEN。標記選哪一類由測試作者判斷。
