# todo：`archive-move` 在 config.json 缺 `archiveShareRoot` 時以不明的 `LiteralPath is null` 失敗，且預設分享路徑對本機不可達

來源：2026-10-07 `/close-check-rumi` 步驟 1（Intent 4 殘留檔清理）。

## 現象

- 對 `C:/ClaudeCode/tmp/<dir>` 執行 `synology-agent-script.ps1 -Action archive-move -LocalPath ...`，回 `無法將引數繫結到 'LiteralPath' 參數，因為它是 Null`（沒有行號、沒有說明）。
- 原因：`%APPDATA%\synology-agent-script\config.json` 是舊版建立的，沒有 `archiveShareRoot` 欄位；`Get-Config` 只在檔案不存在時才寫預設值，所以 `$cfg.archiveShareRoot` 為 `$null`，`Test-Path -LiteralPath $destRoot`（script 約第 395 行）拋出綁定錯誤。
- 即使補上預設值 `\snoopy.synology.com\homes\rumilu\tmp\ClaudeTmp`，本機 `Test-Path` 回 `False`（這台機器連不到該分享）。所以本輪收尾無法使用 archive-move，5 個已落地的暫存資料夾改依規定移到 `C:\ClaudeCode\tmp\.trash\20261007\`。

## 為什麼 agent 不能直接處理

- 要改 `synology-agent-script.ps1`（SKILL v1.3.2，治理資產，須走 `/asset-set` + `/execute-division`）與使用者的 `config.json`；分享路徑是否正確、這台機器該不該連得到，是使用者環境的決定。

## 建議下一步

1. `Get-Config` 對舊 config 缺欄位時以預設值補齊（或 archive-move 對 `$destRoot` 為空時丟出明確訊息「config 缺 archiveShareRoot」）。
2. archive-move 對「分享不可達」要給出可行的替代（例如允許 `-DestShare` 指向 NAS 其他可達路徑，或改走 ssh/scp 到 NAS）。
3. 使用者確認這台機器的封存目的地後，補 config 並跑 `tests/self`。
4. 相關：[[todo-archive-move-cwd-lock-20261002]]。
