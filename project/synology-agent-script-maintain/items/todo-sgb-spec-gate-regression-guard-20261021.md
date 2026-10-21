---
status: todo
original_date: 2026-10-21
source: /auto-project-run 2026-10-21（對 backend v2.19.0 實跑 /sgb-spec-gate）
spec: ../Synology-git-backend-SPEC.md
---

# backend 修改沒有強制跑 /sgb-spec-gate，且 gate 看不出「新增的違規」

## 觀察到的現象

- `/sgb-spec-gate` 建好後（`3d948d0`），另一 session 發布 backend v2.19.0（`ba39c05`，新增 mutating action `merge-ff`），commit 訊息與 item 都沒有 gate 實跑紀錄。
- 2026-10-21 本輪離線實跑（BaseRef `cd20f30`，執行前後 `git status --porcelain` 相同）：`SUMMARY mismatches=21`，與 v2.18.1 基準**同數**。新 action 的違規被併進既有行：`C03-dryrun` 清單多了 `merge-ff`、`C13-test-markers` 多了 `merge-ff.tests.ps1`、`C09-action-count` 變 25；新增違規不會讓計數增加。
- 同類先例：`rebase-continue`（v2.18.0）也是在沒有 gate 的情況下加入（見 [[todo-sgb-spec-gate-20261020]]「觀察到的現象」）。

## 機制缺口

1. backend 的修改流程（README／SKILL／版本規則）沒有要求每次升版跑 gate。
2. gate 以檢查類別彙總，只回 exit 0／1；在主 item 修完之前恆為 1，「比基準更糟」與「維持基準」分不出來。

## 讓問題不再出現的方向（待 Plan 決定，不在本項先定案）

- gate 加基準比對（例如 `-BaselineFile`，逐 action／逐檔比對），新出現的違規回不同 exit code 或單獨列 `NEW`；基準檔隨主 item 修正逐步縮小（紅燈只減不增）。
- backend 升版規則（`check-version-and-publish-scope` 或 SKILL 的版本規則）要求附 gate 實跑且無 `NEW`。
- 與 [[todo-sgb-publish-contract-spec-20261020]] 的關係：主 item 修完後 gate 會轉 exit 0，那時本項第 2 點自然消失，第 1 點仍需要；若主 item Plan 已涵蓋則在此追記後封存。
