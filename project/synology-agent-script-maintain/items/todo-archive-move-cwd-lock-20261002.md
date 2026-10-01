## 2026-10-02 新增待辦：bash shell cwd 位於目標目錄樹內時，`Remove-Item`/`Compress-Archive` 會失敗且訊息不指路

來源：`/close-check-rumi` 本輪執行中，清理 `C:\ClaudeCode\tmp` 時實測踩到（與同一輪
`close-check-rumi` 專案 item 40 MSYS 私用區檔名問題是同一次清理操作中先後遇到的兩個獨立根因，
本項是第一個遇到的，解法也不同，故另立新檔，不併入 item 40 或 `todo-powershell-quoting-pitfalls-wrapper-20261001.md`）。

### 現象

對 `C:\ClaudeCode\tmp\.trash\20261002` 呼叫 `synology-agent-script.ps1 -Action archive-move
-LocalPath "C:\ClaudeCode\tmp"` 第一次失敗，錯誤訊息是「無法移除...項目正在使用中」，訊息本身
沒有指出是哪個檔案或哪個行程占用。根因：呼叫當下 bash shell 的 cwd 正是
`C:\ClaudeCode\tmp\.trash\20261002`，而這正是 `C:\ClaudeCode\tmp` 的子目錄——Windows 上任何
行程（含目前這個 bash shell 本身）只要其 cwd 落在目標目錄樹內，就會對該目錄保留一個隱性控制代碼，
導致 `Remove-Item -Recurse -Force`（`archive-move` 在核對雜湊後清空本機原始目錄這一步內部呼叫）
失敗。把呼叫用的 bash shell 的 cwd 切到目標目錄樹之外（例如先 `cd` 回上一層或根目錄）後，同一個
`archive-move` 呼叫原封不動重跑即完全成功。

### 為什麼是「LLM-free 固定動作」

這是機械、確定性規則：任何對某目錄執行刪除／搬移／壓縮這類操作之前，先確認目前呼叫端 shell
的 cwd 是否落在該目錄樹內（含目錄本身），若是，先 `cd` 到目錄樹外再呼叫，不需要每次失敗後才
臨時回頭判斷根因——`synology-agent-script.ps1` 的 `archive-move`（或其共用的清空本機步驟）
可以在真正執行 `Remove-Item` 前，用呼叫端傳入的 `-LocalPath` 跟自己行程的 `[Environment]::CurrentDirectory`/
`Get-Location` 比對，偵測到 cwd 落在目標樹內時直接在錯誤訊息裡提示「請先切換工作目錄」，而不是
讓 .NET 層丟出籠統的「項目正在使用中」。

### 建議下一步

- 與 close-check-rumi 專案 item 40（MSYS 私用區檔名讓 `Compress-Archive` 失敗）同屬本次 session
  清理 `C:\ClaudeCode\tmp` 時連續遇到的「`archive-move` 對特定前置條件沒有保護」問題，建議
  `synology-agent-script.ps1` 評估時一併檢視，但這兩項根因完全不同（一個是 Windows 檔案控制代碼
  鎖定，一個是 MSYS 檔名字元編碼），修法也不同，不應合併成同一個修復項目。
- 可考慮比照「cwd 落在目標樹內」這個偵測邏輯，同步補進任何其他會對本機目錄做刪除/搬移操作的
  動作（例如 `remove`/`move` action），不限於 `archive-move` 一處。

## 關聯

- `close-check-rumi` 專案 item 40（同一次清理操作中的另一個獨立根因）
