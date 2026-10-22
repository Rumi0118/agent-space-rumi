# project-run 結案（§9）未指向 auto-project-run 的 archive_item.py，手動結案多花十幾次呼叫

## 現象
- 2026-10-22 /project-run 處理 token-saving 專案的 `todo-state-items-consistency-folder-prefix-whitelist` 結案時，agent 手動做了：建快照、改 STATE.md、backend `move` 兩次（todo- 改 done-、再進 archive/）、`write -BaseCommit`、`publish -Paths`，多次試錯（publish 的 -Paths 列到已不存在的中間路徑、write 缺 -BaseCommit）。
- 同一時間 `auto-project-run` skill 已有 `archive_item.py`，一次呼叫完成 STATE.md 列、搬進 archive/、連結改寫；`project-run` SKILL §9 沒有指到它，結案時沒被想到。

```reverify
manual: no mechanical recheck method
```

## 為什麼 agent 不能直接處理
- 要讓 project-run §9 指向該腳本，需改 governed asset（agent-framework 的 project-run SKILL.md），須走 /asset-set + /execute-division；且該腳本的適用範圍（只限 Index+items 專案、是否支援資料夾形式 item 與 history.md）需使用者裁示。

## 建議下一步
- 確認 `archive_item.py` 是否支援資料夾形式 item（含 `history.md`、`execution/`）；若支援，經 /asset-set + /execute-division 在 project-run §9 第 2 點加上「優先用 archive_item.py」；若不支援，先補腳本再改 §9。
