# 14 筆既有待辦的 reverify block 執行即 ERROR，無法自動重驗

來源：/close-check-rumi 收尾（機器 10202-DT-005，2026-12-11）。歸屬：`reverify.py` 與待辦 block 屬本專案（close-check-rumi-scan）。

## 現象

2026-12-11 `reverify.py` 對本專案 `items/`：STILL-TRUE 28、MANUAL 50、NO-BLOCK 5、ERROR 14、RESOLVED 0。ERROR 14 筆為 `check failed exit 128`（10 筆，檢查指令跑在非 git 目錄或該目錄已不存在）與 `exit 2`（4 筆，ls／grep 的路徑已不存在），例如 `...20261023-150500-b7d4-local-space-clone-diverged-...`、`...20261028-101331-77c4-trash-20261028-cleanup`、`...20261209-153000-4d7a-local-c-tmp-dp-leftovers-and-stale-state-row`。ERROR 一律保留不封存，因此這些 item 永遠不會被自動結案。

```reverify
manual: 需要重跑 reverify.py 並逐筆比對 ERROR 的 detail，無單一機械檢查可代表
```

## 為什麼 agent 不能直接處理

每筆 block 的「現象是否還成立」要讀原文判斷後改寫檢查指令；收尾流程規定只讀結果表、不逐筆讀 item 原文，且判斷現象已消失屬事實類封存，需要逐筆核對。

## 建議下一步

下個 session 用 `python reverify.py <items>` 取 ERROR 清單，逐筆讀原文：現象已消失者 `rename-then-archive`；仍成立者把 block 的指令改成可跑的（用 `nas git -C` 或存在的絕對路徑），再跑 `check_block.py` 與 `check-state-items-consistency.ps1 -FixOrphan`。
