---
kind: functional
---

# auto-project-run

- 提供 `script/archive_item.py`：把 Index+items 專案裡一個已完成的 item 封存，並同步 STATE.md 的索引與連結。
- 一次呼叫完成五件事：STATE.md 待辦列移除、已完成索引加一列、表頭「（N 項）」計數同步、item 搬到 `archive/`（`todo-` 改 `done-`）、全專案內指向舊路徑的連結改寫。
- 搬列後同步改寫 STATE.md 裡表頭「（N 項）」的 N，使它等於該表的資料列數；沒有這種計數的表頭不動（由 `sync_heading_counts` 處理）。
- 檔案形式（`items/todo-<slug>.md`）和資料夾形式（`items/todo-<slug>/item.md`）都能封存。
- 找不到 item、封存目標已存在、STATE.md 沒有指向該 item 的列，三種情況都以非 0 結束，且 STATE.md 與 items 不被改動。
- 只用 Python 3 標準函式庫，檔案純 ASCII，不依賴 git 或網路，在 Python 3.11 與 3.12 都能執行。
- 7 個函式（locate_item、move_item、remove_pending_row、append_done_row、rewrite_links、rewrite_links_in_tree、sync_heading_counts）由本地或免費模型產出（當時走的 `/project-run-local` 已退役，現行入口是 `/local-item`），呼叫端只寫參數檢查與組裝的 main。
- 自測 `tests/archive_item_test.py` 覆蓋檔案形式、資料夾形式、重跑已封存 slug、三種失敗情境與表頭計數同步（正確與原本就錯兩種），且全部通過。
- 封存前綴 `done-`／`dropped-`／`merged-` 依 asset-set §1（v0.27.0「Archive-only prefixes」），用 `--prefix` 指定，預設 `done`，未知前綴以 exit 2 拒絕。
- 專案的 `items/`、`archive/` 在子資料夾（如 `runtime/`）時，用 `--base <資料夾>` 指定，省略則由 STATE.md 連結推斷；`--rename` 把誤名的 `archive/done-todo-<slug>` 改成 `archive/done-<slug>` 並改寫連結。封存前後的一致性檢查可用 project-run 的 Python 版 `check_state_items_consistency.py`（同樣支援 `--base`）。
- `script/check_archive_prefixes.py` 是下游偵測漂移的機制：比對 asset-set §1 的前綴集合與 `archive_item.py` 的 `ARCHIVE_PREFIXES`，不一致 exit 1、無法解析 exit 3；`/auto-project-run` 步驟 2 封存前會跑它。
- `script/list_runnable.py` 是 run 模式 run-1 的列表：依 item 內的交接段判定每個待辦 item 是 `RUNNABLE` 或 `SKIP no-instruction|open-ruling`，最後印 `RUNNABLE-COUNT <N>`；只有 0 才能進 run-8，讓「還有可跑的 item 卻收尾」被腳本輸出擋住。自測 `tests/list_runnable_test.py` 全部通過。
- `script/run_loop.py` 是 run 模式的外層迴圈：每個 item 開一個新的 claude process 跑 `/auto-project-run <專案> --run --one`，讀最後的 `AUTO-RUN-ONE` 結果行決定下一輪，上一項的內容不留在 context；沒有結果行、process 失敗或同一項重複時停下。自測 `tests/run_loop_test.py` 全部通過。
- 盤點腳本（列出 items 與斷鏈）尚未提供，`commands/auto-project-run.md` 步驟 1 尚未改成呼叫腳本；這兩件另案處理。
