# synocam-web-ui-autotest phase 1：試算表 0045 列未搬移、0035 列（第 108 列）未搬移

## 現象
- 0045 因 run45 FC600 失敗被排除（commit f631038），試算表中對應的第 122 列為保留列，且 P5／P6 未做，故 0045 的搬移與歷史頁第 633 列未寫。
- 第 108 列（0035）未搬移：O～R 欄已有既有內容，搬移會覆蓋，未動。
- 詳見 agent-workspace 的 synocam/synocam-web-ui-autotest/runtime/STATE.md 與 runtime/RESUME.md 的 run46 段落；runtime/items/todo-p3-0045-fc600-403.md 尚未轉為 excluded。

## 為什麼 agent 不能直接處理
第 122 列是使用者指定保留列，不可動；第 108 列需判斷 O～R 既有內容能否被覆蓋，屬使用者裁示。且 phase 1 已因 run46 停止。

## 建議下一步
- 使用者決定 run46 後續（見 e1a7 項）；P6 時一併處理 0045 item 轉 excluded。
- 第 108 列：使用者確認 O～R 既有內容是否可覆蓋或另擇欄位。

```reverify
manual: sheet state lives in an online spreadsheet, not readable via read-only shell checks
```

## 2026-10-25 /auto-project-run 判定：dropped（前提已不成立）

依 [[close-check-rumi-item-20261022-002311-5481-synocam-p1-done-supersedes-e1a7-f2b8-and-lib-uncommitted]]：synocam 第 1 階段已完成並取代本項（該 item 本輪移往 synocam-web-ui-autotest/runtime/items/）。
