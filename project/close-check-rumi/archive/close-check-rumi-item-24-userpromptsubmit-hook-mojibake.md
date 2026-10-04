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

## 補充（2026-10-04，唯讀核對：疑似肇事腳本現況）

純讀取核對 `~/.claude/settings.json` 目前實際註冊的 `UserPromptSubmit` hook，是
`hooks/permission-lifecycle/hook-userpromptsubmit-analysis-check.ps1`，不是本項現象描述中輸出
「[work-mode routing]」訊息的那支腳本。搜尋全機找到唯一輸出該訊息字樣的腳本是
`skills/_retired/work-mode-src-20260810/script/hook-userpromptsubmit-work-mode.ps1`——已被移至
`_retired/` 目錄，不在目前任何 settings.json 的 hook 註冊清單中。

這個發現**不足以直接結案**：(1) 該檔案的檔案系統時間戳（2026-08-10）早於本項記載的現象發生日期
（2026-09-30），究竟是「拆分/退役當下的時間戳被保留、實際退役時間晚於 09-30」還是「該腳本其實
早就退役、09-30 當時另有其他路徑在跑這份邏輯」無法單靠時間戳判斷；(2) 現行 `permission-lifecycle`
的 hook 腳本是否也有相同或類似的編碼設定缺陷，本次僅確認其輸出函式用 `Write-Output`，未深入核對
其編碼設定是否安全，不能排除同類問題換個腳本重演的可能。維持本項「待使用者裁示」狀態，僅補充這個
唯讀調查結果供使用者判斷時參考。

## 2026-10-04 已解決（使用者裁示：work-mode 確認已退役）

使用者確認 `work-mode`（即本項現象描述中輸出「[work-mode routing]」亂碼訊息的
`skills/_retired/work-mode-src-20260810/script/hook-userpromptsubmit-work-mode.ps1`）
確實已退役，解除了 2026-10-04 唯讀核對段落留下的時間戳疑慮（(1) 點）：不論確切退役時間點，
這支會產生亂碼的腳本現在已不在任何 `settings.json` 的 hook 註冊清單中，不會再被觸發，本項
現象本身不會重演。

現行 `permission-lifecycle` 的 `hook-userpromptsubmit-analysis-check.ps1` 是否也有類似編碼
設定缺陷（唯讀核對段落 (2) 點）未再深入排查，但這是一個獨立的、面向未來的前瞻性檢查項目，
不是本項「09-30 那次亂碼事件」要解決的範圍，不在此結案範圍內另外處理。結案移至 `archive/`。
