---
status: todo
original_date: 2026-10-21
source: /auto-project-run 2026-10-21（封存前 check-state-items-consistency.ps1 exit 1）
---

# 其他 session 新增 item 時沒有同時加 STATE.md 索引列

## 觀察到的現象

- 2026-10-21 封存前 `check-state-items-consistency.ps1 -ProjectPath synology-agent-script-maintain` 輸出：
  - `ORPHANED: items/todo-publish-paths-dirty-tree-fallback-20261021.md`（`72b6c6e`，close-check-rumi session）
  - `ORPHANED: items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md`（`e77d106`）
- 同類先例：STATE.md 待辦表 2026-10-06、2026-10-07 兩列都是「由 ORPHANED 掃描發現、事後補登索引」。
- 依 /auto-project-run 規則，封存前就存在的發現不在該輪修，兩列尚未補登。

## 機制缺口

新增 item 與加 STATE.md 列是兩個分開的手動步驟；寫 item 的流程（`/close-check-rumi` Intent 2、一般 session 的「記成 item」）發布前不跑 consistency 檢查，漏列要等下一次 `/auto-project-run` 或 `/project-run` 盤點才被發現。

## 讓問題不再出現的方向

- 新增 item 的固定流程（close-check-rumi Intent 2 等）在發布前跑 `check-state-items-consistency.ps1`，exit 1 即補列再發布；或提供「建 item＋加 STATE 列」一次完成的 helper，與 `auto-project-run` 的 `archive_item.py` 成對。
- 完成時順帶補登上面兩列。

## 追加（2026-10-21，/auto-project-run 第 5 輪）

- 復發：封存前 `check-state-items-consistency.ps1` 的 ORPHANED 從 2 筆增為 6 筆，新增 4 筆皆是本項立項後同日他 session 新增 item 未加 STATE 列：
  - `items/todo-local-queue-no-output-fetch-20261021.md`、`items/todo-sgb-stale-rebase-merge-autostash-recover-20261021.md`（`10f11b9`）
  - `items/todo-prl-lint-reject-nonascii-task-when-ascii-product-20261021.md`（`3377eca`，close-check-rumi）
  - `items/todo-sgb-read-ref-test-spec-markers-20261021.md`（`cb0a2ca`；[[todo-sgb-spec-gate-regression-guard-20261021]] 刻意留到該項收尾才補列）
- 依規則本輪不補；本項完成時一併補登共 6 列（read-ref 那列若 regression-guard 已收尾補上則略過）。
