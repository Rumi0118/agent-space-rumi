# synology-git-backend 收到反斜線路徑參數時只印 PowerShell banner、不報錯

- 建立：2026-11-02（/close-check-rumi Intent 2：不需要 LLM 介入的固定動作）
- 類型：固定動作待腳本化
- Priority：中

## 現象

2026-11-02 asset-maintenance 的 /auto-project-run 與 /close-check-rumi 中，從 git-bash 呼叫 `synology-git-backend.ps1` 時，只要 `-LocalFile`／`-SshKey`／`-File` 這類參數用 Windows 反斜線（例如 `C:\tmp\apr-am\...`），輸出就只有 PowerShell 的 banner，沒有任何 `OK`／錯誤訊息，exit code 也看不出失敗（`verify-published` 一次、`write` 產生的 `C:/tmp/apr-am/restore$n` 雜檔一次）。改用正斜線（`C:/tmp/...`）同一個指令就成功。每次都要先懷疑是 backend 掛掉、再重試，浪費來回。

## 建議下一步

做成固定處理：backend 入口（或呼叫它的 wrapper）把路徑參數的 `\` 一律正規化成 `/`；無法正規化時以明確錯誤碼與訊息結束，不要靜默。是否動手、改在 backend 或 wrapper，由使用者另行裁示（本項只記錄這個固定動作存在）。
