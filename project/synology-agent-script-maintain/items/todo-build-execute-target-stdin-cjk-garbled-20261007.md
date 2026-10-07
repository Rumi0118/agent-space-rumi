# todo：execute-division build-execute-target.ps1 讀 STDIN JSON 遇 CJK 在 PowerShell 5.1 亂碼

來源：2026-10-07 `/close-check-rumi` 步驟 1（Intent 2，固定動作）。

## 現象
`build-execute-target.ps1` 從 STDIN 讀 JSON，Windows PowerShell 5.1 預設編碼會把 CJK 轉成亂碼，報「STDIN is not valid JSON」；使用者 prompt 含中文時必須手動改成純 ASCII payload 才能成功。

## 為什麼不是 LLM 工作
純編碼問題，修法固定：腳本讀 STDIN 時以 UTF-8 解碼（`[Console]::InputEncoding`／讀 raw bytes 再 `UTF8.GetString`），或提供 `-PayloadFile` 參數；不需判斷。

## 建議下一步
修腳本並加含 CJK payload 的回歸測試（先 RED 再 GREEN）。腳本屬 agent-framework 的 execute-division，修改走 `/asset-set` 流程。
