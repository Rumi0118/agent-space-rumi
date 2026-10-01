# item 24：UserPromptSubmit hook 輸出的「work-mode routing」提示文字編碼損壞，agent 無法據以行動

## 現象

2026-09-30，session 過程中一次 `UserPromptSubmit` hook 觸發，回傳一段標示為「[work-mode routing]」
的繁體中文導引文字，內容看起來是在說明 qa-execution-mode / permission-lifecycle / asset-set /
todo-management 之間的路由邏輯，但實際收到的文字絕大部分是亂碼（編碼損壞，疑似非 UTF-8 編碼寫出
後又以 UTF-8 解讀，或反向），只有少數字詞與標點倖存、無法拼湊出完整語意。

## 為什麼 agent 不能直接處理

- Hook 輸出本身已經損壞，agent 端收到的是不可讀內容，沒有「猜測原意」的可靠依據——勉強用殘存的
  片段臆測完整規則內容再據以行動，風險是依照錯誤理解的路由規則做出不該做的決定。
- 根源可能在 hook 腳本自身產生/輸出文字時的編碼設定（例如 PowerShell 預設輸出編碼與終端機/管線
  讀取編碼不一致），這類腳本本身的編碼設定修正不屬於 agent 當下可自行調整的範圍（會動到治理用的
  hook 腳本邏輯，依既有規則須使用者裁示），且 agent 也無法單靠這次損壞的輸出反推出正確的原始編碼
  設定該怎麼修。

## 建議下一步

使用者檢查觸發「[work-mode routing]」訊息的 `UserPromptSubmit` hook 腳本原始碼與其輸出管線的編碼
設定（PowerShell 輸出編碼 vs. 終端機/Claude Code 讀取輸出時預期的編碼），確認是否為 UTF-8 BOM
或 ANSI/Big5 與 UTF-8 混用造成的二次轉碼損壞；修正後建議找一次正常觸發時機實際檢視輸出是否已能
正確顯示完整繁體中文，再視內容決定是否需要更新既有「work-mode routing」相關文件。在此之前，任何
看到這個 hook 輸出的 session 都應視為不可讀、不依據其內容做路由決策。
