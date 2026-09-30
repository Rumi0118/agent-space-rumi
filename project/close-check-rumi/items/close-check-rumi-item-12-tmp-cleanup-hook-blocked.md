# item 12：wiki-save 完成後清理本機暫存目錄的刪除指令被 permission-lifecycle hook 擋下

## 現象

2026-09-30 第八次執行 `/close-check-rumi`（六步版，含重寫後的步驟2三層同步邏輯）過程中，步驟1的
`/wiki-save` 二層觸發寫完並 push 完 inbox 筆記（`00-SNQ-wiki/inbox/session-20260930-214309-close-check-rumi-step6-and-three-layer-sync.md`，commit `0224b81`）後，嘗試清理本機暫存目錄
`C:\Users\User\AppData\Local\Temp\wiki-inbox`（僅含一份已上傳完成、不再需要的暫存檔），遞迴強制刪除指令被
`permission-lifecycle` hook 以「該類刪除指令具破壞性，需列出路徑請使用者手動執行」為由擋下。

## 為什麼 agent 不能直接處理

`permission-lifecycle` hook 對這類遞迴強制刪除指令一律攔截，要求列出路徑請使用者手動執行，不分
本機暫存檔案的風險等級（此案例是純本機、單一小型 markdown 檔案的暫存目錄，內容已成功發布到遠端，
無資料遺失風險）。依既有規則（護欄擋下時要授權不是繞過；授權關鍵字須使用者親自輸入「允許」，見
memory `feedback_permission_lifecycle_force_keyword_yunxu`），不可換工具（如改用 Bash 的其他刪除
語法、Write 工具覆寫清空等）繞過同一效果。

## 建議下一步

使用者可自行清掉這個已無用的本機暫存目錄（路徑：
`C:\Users\User\AppData\Local\Temp\wiki-inbox`），或明確在下一輪對話輸入「允許」授權 agent 重試。
本項目影響範圍極小（單一暫存目錄、內容已備份），非阻塞性問題，僅依步驟6規則記錄。
