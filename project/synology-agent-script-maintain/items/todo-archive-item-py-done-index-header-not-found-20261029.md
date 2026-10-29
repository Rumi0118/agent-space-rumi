# archive_item.py 在 synology-agent-script-maintain 找不到已完成表標頭

## 現象
2026-10-29 對 `todo-sgb-sync-upload-ahead-auto-read-baseline-20261021` 跑 `archive_item.py . <slug> <basis>` 回 `done index: header not found`：本專案 STATE.md 的已完成表標頭是 `## 已完成索引表（N 項）` 加 `| 日期 | 摘要 | 檔案 |`，腳本寫死的 header 不符。這次改成手動搬資料夾與插列。

```reverify
manual: 需要重現該情境，無機械檢查
```

## 為什麼 agent 不能直接處理
腳本以固定字串找標頭，不讀專案實際版面。

## 建議下一步
讓 archive_item.py 依 STATE.md 現有已完成表（與 check-state-items-consistency 同法）找插入位置；補測試。屬 auto-project-run skill，走 /asset-set + /execute-division。

## State Tracker

- 2026-10-29：建立（/close-check-rumi 步驟 1 Intent 2），未開始。
