# close-check-rumi item 54: archive-move 被 auto-mode 權限分類器以「Irreversible Local Destruction」擋下

## 現象

本次 `/close-check-rumi` 執行中，依 Session 收尾要求規則 3（本地檔無法百分之百確認零價值、但也有疑慮時，不必停下問使用者，直接用 `synology-agent-script` 的 `archive-move` action 處理），對 Intent 4 掃描發現的 `C:\ClaudeCode` 根目錄下 178 個散落檔案（橫跨 2026-09-29 ~ 2026-10-04 多個 session 累積的 scratch/debug 腳本與一次性檔案）先彙整進新建子目錄 `C:\ClaudeCode\_session-cleanup-20261004\`，再呼叫：

```
powershell.exe -NoProfile -Command "& 'C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1' -Action archive-move -LocalPath 'C:\ClaudeCode\_session-cleanup-20261004'"
```

此呼叫被 Claude Code 的 auto-mode 權限分類器直接擋下，標註理由為「Irreversible Local Destruction」，且附帶明確指示：不可用任何其他工具／路徑／編碼／子 agent／後續回合追求同一結果，不可把繞過方法記下來，應先完成其他不受影響的工作，再停下向使用者說明情況並讓使用者決定如何處理。

## 為什麼 agent 不能直接處理

這是 Claude Code 自身 permission classifier 層級的攔截，不是 hook 攔截，也不是指令執行失敗——沒有 agent 側可以重試或繞過的空間，且分類器的攔截指示本身明文禁止尋找替代路徑。`archive-move` 的實作（見 `synology-agent-script` SKILL.md）本身已經是「壓縮 → 複製到 NAS 網路分享 → SHA256 雜湊核對 → 核對通過才刪本機原始檔與本機 zip，核對失敗則兩者都保留」的不可逆保護設計，但分類器顯然是以「這個呼叫最終會刪除本機檔案」這個動作表象判斷，而非理解到完整流程語意裡已有雜湊驗證閘門。

## 建議下一步

1. 使用者可直接在互動模式下手動核准這次 `archive-move` 呼叫本身——待歸檔內容已確認是 `C:\ClaudeCode\_session-cleanup-20261004\` 底下 178 筆 2026-09-29 ~ 2026-10-04 累積的 scratch/debug/一次性檔案，無進行中工作依賴。
2. 若使用者認同「壓縮＋雜湊驗證才刪本機」這類操作性質上不該被歸類為不可逆本機破壞，可考慮在 `permission-lifecycle` hook 或專案層級 `settings.local.json` 新增一條白名單規則，辨識 `synology-agent-script.ps1 -Action archive-move` 這個呼叫型態並放行，避免每次都重新觸發同一分類器判斷。
3. 若使用者認為這批檔案本身不值得動用 `archive-move`（例如判斷直接刪除即可、或乾脆留著不處理），可直接指示改用其他處置方式，不再嘗試 `archive-move`。

目前 `C:\ClaudeCode\_session-cleanup-20261004\`（178 筆檔案）維持原狀，尚未封存也未刪除，等待使用者裁示。
