# 新增待辦（2026-10-02）

## 現象

每次從 Bash（git-bash／MSYS 風格路徑）呼叫 `synology-git-backend.ps1` 的 `read`/`write` 等帶 `-LocalFile` 參數的 action 時，若路徑是 git-bash 風格（例如 `/c/Users/...` 或相對路徑），PowerShell 原生處理路徑的方式與 MSYS 轉譯規則不一致，過去已有多次因此造成的已知陷阱（見既有 memory：baseline 綁定本機路徑而非遠端路徑、MSYS path-mangling 造成假成功等），每次都需要人工先用 `cygpath -w`/`cygpath -u` 手動轉換成 Windows 原生路徑格式再傳入，才能確保與後續雜湊比對/baseline 記錄使用的是同一個路徑字串。

## 為什麼不能直接處理

這是一個腳本層級的功能補強（為 wrapper 增加路徑正規化邏輯），不是單次呼叫可以繞過的問題，也不是本次 `/close-check-rumi` session 的任務範圍——擅自修改 `synology-git-backend.ps1` 本體邏輯需要先確認所有既有呼叫方（分散在多個不同 session／工具）不會因路徑正規化行為改變而受影響，應該走正式的腳本維護流程而非在收尾 session 中臨時加補丁。

## 建議下一步

在 `synology-git-backend.ps1` 的 `-LocalFile` 參數處理邏輯最前面，統一加入路徑正規化步驟：偵測輸入路徑若為 MSYS/git-bash 風格（例如以 `/c/`、`/d/` 等單一磁碟機代號開頭的 POSIX 路徑），自動轉換為 Windows 原生路徑（等同 `cygpath -w` 的行為）後再進行後續雜湊計算與 baseline 比對，讓呼叫端不需要每次手動轉換。實作前應盤點現有所有呼叫端是否有依賴目前「原樣傳遞路徑字串」行為的用法，避免正規化後 baseline 比對出現非預期變化。本項僅記錄需求，不在本次 session 內實作。
