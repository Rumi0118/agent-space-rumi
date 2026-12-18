# 舊 TODO.md 第 737 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 737–747 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[家用][Claude] 評估通勤天氣 App 的開發流程是否值得比照固化 script 模式改善（家用機）**：參考現有 SKILL/memory/git 這幾支固化 script（`todo-manager.ps1`／`memory-manager.ps1`／`workflow-backup-git.ps1`／`work-sync.ps1`／`skill-manager.ps1`，方法論見 `meta-crystallize-workflow`）的運作模式，回頭檢視通勤天氣 App（`<WORK-SCRIPT>\CommuteWeatherApp\app.ps1`）的開發流程，發現兩個可以比照改善的地方：

  **1. 開發/除錯的測試循環是固化候選**：這次開發過程中，同一套動作序列重複跑了非常多次——語法檢查 app.ps1 → 關掉舊的執行中視窗 → 清空 error.log → 透過桌面捷徑重新啟動 → 等幾秒 → 查行程清單確認視窗有沒有開起來 → 看 error.log 確認執行到哪一步。用 `meta-crystallize-workflow` 的四個判斷問句檢視：「每次動作完全一樣」「跟情境無關」都成立，是固化候選（判斷層留給 Claude 的是「這次改了什麼、要驗證什麼」，不是這個測試序列本身）。可以做一支 `commute-weather-dev.ps1`，比照其他固化 script 的 Action 設計，例如：
     - `check-syntax`：parser 語法檢查 app.ps1，錯誤直接印出來（比照陷阱 3 halt 原則）
     - `restart`：關舊視窗 + 清 log + 用捷徑重啟 + 等待 + 回報視窗有沒有開起來 + 印 error.log 內容
     - `fetch-test-data -Date <日期>`：抓指定日期的北投/士林/蘆洲/三重/板橋 CWA 資料存到固定暫存位置，取代每次重寫 curl/WebClient 樣板碼

  **2. 權限摩擦可能也適用「bare Bash/PowerShell 專案層級 allow」前例**：這次開發過程中陸續加了好幾條窄範圍 wildcard 規則（`Bash(*CommuteWeatherApp*)`、`PowerShell(*parse_cwa.ps1*)`、`Bash(*work-script*)` 等），跟 `stock-query` 那邊踩過的「窄 pattern 一直加、一直漏」是同一種摩擦模式，`stock-query` 後來改用專案層級 bare `"Bash"`/`"PowerShell"` allow 解決。可以評估要不要對 `<CLAUDECODE-ROOT>` 專案也採用同樣的前例，減少之後迭代這支 app 時的權限彈窗。

  尚未實作，也還沒跟使用者確認要不要做、做到什麼程度——下一步：跟使用者提方案討論是否要建這支 script、範圍多大。
