# archive-move 遇到超過 260 字元的路徑會壓縮失敗：本輪 scratch 已改搬到 .trash\20261028

## 現象
- 2026-10-28 `/close-check-rumi` 步驟 1（Intent 4 收尾）把本 session 的暫存目錄 `r13x`、`r13pub2`、`apr-sc`、`r14`、`cc28` 收進 `%TEMP%\cc-scratch-20261028`（約 273M），再對它執行 `synology-agent-script -Action archive-move`。
- 壓縮階段失敗（exit 1），錯誤為 `Microsoft.PowerShell.Archive` 的 `CompressArchiveUnauthorizedAccessError`，出錯的檔案是 `...\done-project-run-rule-disagreement-separate-item-no-violation-coaching\evidence\ac-27-baseline\execute-division\b01-agent-cuts-plan-into-branches.txt`。
  - 這批檔案中有 2014 個的路徑超過 200 字元。
  - Windows PowerShell 5.1 的 `Compress-Archive` 不支援超過 MAX_PATH（260）的路徑。
- 失敗時沒有產生 zip，原始目錄也沒有被刪。
- 依收尾規則 4（刪除被擋改搬 trash），以下目錄已搬到 `C:\ClaudeCode\tmp\.trash\20261028\`：
  - `cc-scratch-20261028`
  - `AppData-Temp-r15`
  - `C-tmp-r15`
- 這些目錄都是本 session 的 auto-project-run 第 13 到 15 輪與本次 close-check 的工作副本。內容已經發布到 NAS，見 agent-space-rumi 8a85dcb、22870c6 與 agent-workspace f9aa024。

```reverify
check: ls /c/ClaudeCode/tmp/.trash/20261028
still-true-if: contains cc-scratch-20261028
```

## 為什麼 agent 不能直接處理
- 修 `archive-move` 的長路徑問題要改 `synology-agent-script.ps1`，例如改用 `System.IO.Compression.ZipFile` 搭配 `\\?\` 前綴，或改用 `tar.exe`。這屬於資產維護，要走 synology-agent-script-maintain 的流程與測試，不是收尾步驟的範圍。
- 是否要刪除 `.trash\20261028` 下的目錄，與既有的 `[[close-check-rumi-item-20261024-014728-15b7-local-trash-dirs-pending-cleanup]]` 屬同一類 trash 清理，一起處理。

## 建議下一步
1. 在 synology-agent-script-maintain 開 item，讓 `archive-move` 的壓縮支援超過 260 字元的路徑，並補一個含長路徑 fixture 的測試。
2. 修好後，對 `C:\ClaudeCode\tmp\.trash\20261028\cc-scratch-20261028` 重跑 `archive-move` 收到 NAS；或依 trash 清理項確認零價值後直接清掉。
