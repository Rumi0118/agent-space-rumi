## 2026-10-01 新增待辦：PowerShell 呼叫兩種常見 quoting 陷阱，建議固化成 wrapper 或文件化慣例

來源：`/close-check-rumi` 本輪執行中 Intent 2 掃描發現（已在同一輪的
`/wiki-save` 全對話回顧中記為踩雷項目，此處依 close-check-rumi 的 Session 收尾要求規則 1
另存一筆不需要 LLM 介入的固定動作待辦）。

### 現象

本輪執行中反覆遇到兩種可機械避免的 PowerShell 呼叫 quoting 錯誤：

1. PowerShell `-Command` 內嵌陣列字面值 `@('a','b','c')`，若整段 `-Command` payload 被外層
   bash 用雙引號包住，bash 會把陣列字面值的括號誤判為 shell 語法（subshell）而出錯。
2. `$env:USERPROFILE` 這類環境變數字串放進 PowerShell `-File` 參數（而非 `-Command`）不會被
   PowerShell 展開——`-File` 吃字面路徑字串，不像 `-Command` 會先跑一次運算式。若外層又是 bash
   雙引號，bash 自己會先把 `$env`（bash 認不得的語法）當空變數展開，兩層各自出錯、疊加後的
   錯誤訊息還會以 CP950 編碼呈現亂碼，不易第一時間判斷根因（exit code 127）。

### 為什麼是「LLM-free 固定動作」

這兩種錯誤都有機械、確定性的迴避方式，不需要每次臨時判斷：

1. 整段 `-Command` payload 一律改用 bash 單引號包住，陣列元素內部才用 PowerShell 雙引號：
   `powershell -Command '& "script.ps1" -Arr @("a","b")'`。
2. 一律改填完整已展開的字面路徑（例如直接寫 `C:\Users\Synology\...`），不依賴 `-File` 或外層
   bash 對任何一層做變數展開。

兩者都可以收斂成一支固定的呼叫 wrapper（例如一個會自動把常見變數展開、並統一用單引號包裹
`-Command` payload 的小工具／文件化範本），避免同一類錯誤重複發生。本項僅記錄「這個可固化動作
存在」本身，動手設計並落地該 wrapper 或文件化慣例，仍需使用者另外裁示優先順序與形式（例如：
獨立 script、或補進 `synology-git-backend` README 的「呼叫慣例與已知陷阱」章節）。

### 建議下一步

- 人工確認優先序：這類 PowerShell 呼叫在目前 session 中出現頻率已不低，值得排入下一次維護週期。
- 若裁示採「文件化慣例」路線，可比照本專案既有同類先例（見已完成索引表 2026-09-11
  「`publish -Paths` 陣列型別誤用、Bash 呼叫 `powershell.exe -Command` 需單引號包住 `$env:`
  變數」一項的處理方式——該項已透過 README.md「呼叫慣例與已知陷阱」章節收斂，可視為本項的
  直接先例與可複用範本）。
- 若裁示採「wrapper script」路線，則需另開一個正式待辦項目進行設計與驗證（非本項範圍）。
