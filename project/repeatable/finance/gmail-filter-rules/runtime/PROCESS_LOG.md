# PROCESS LOG — 逐 session 紀錄

> append-only。新紀錄加在**最下面**，照時間順序讀。

---

## 2026-11-18 · session「Gmail 篩選器規則整理」· 建立專案骨架

**使用者要求**：在 `project/repeatable/finance` 新增專案，整理 Gmail 郵件，主要做法是整理 Gmail 篩選器規則。

**做了什麼**

1. 依 TAXONOMY.md 建立 `project/repeatable/finance/gmail-filter-rules/` 六檔骨架。
2. `requirements-raw.md` 逐字記錄使用者原話。

**沒有做的事**

- 未存取 Gmail，未盤點任何篩選器。
- 範圍、存取方式皆待使用者確認（見 `agent/PROJECT.md`）。
- 未更新 llm-wiki（尚無可記載的事實）。

---

## 2026-12-01 · session「Gmail 篩選器規則整理」· 唯讀盤點

**使用者決定**：用 Chrome 讀設定頁（不用匯出 XML）。

**做了什麼**

1. Chrome 開 `#settings/filters`，已登入 rumi0118@gmail.com，讀到 62 條篩選器、0 封鎖地址。
2. 產出 `runtime/AUDIT_20261201.md`（F1–F12 candidate findings）。

**沒有做的事**

- 未改動任何篩選器、未下載匯出檔。
- 未統計各篩選器命中數（F11 僅為推測）。

---

## 2026-12-01 · session「Gmail 篩選器規則整理」· 三項關注 + 收件匣/00.unread 唯讀檢視

**使用者要求**：收件匣乾淨且良好分類；保留從 00.unread 讀未讀信的流程並擋掉廣告；重整雜亂/重疊/已達上限的篩選器。已逐字記入 requirements-raw.md，規則寫入 AGENT.md §1.5。

**做了什麼**：唯讀檢視 `#inbox`（108 封）與 `label:00.unread`（8 封全未讀），結果補進 AUDIT_20261201.md「收件匣與 00.unread 現況」。

**後續**：使用者同意匯出 XML（每次更改前都要）並裁示廣告處理＝標籤+略過收件匣+已讀；已匯出備份到 runtime/backups/（62 entries）。

**使用者補充**：00.unread 標籤由使用者手動全選移除；「上限」是單一篩選器條件字數上限。XML 實測 5 條 from 超過 ~1000 字。已提出擬議重整方案（未確認）。

**整理記錄**：2026-12-01 使用者要求把已知狀況記回專案；已重寫 `agent/PROJECT.md`（已確認事實／使用者裁示／擬議方案／待確認）、更新 INDEX.md、RESUME.md。

**沒有做的事**：未改動 Gmail；00.unread 標籤的移除機制與「上限」含意尚未查明。

---

## 2026-12-02 · session「Gmail 篩選器規則整理」· SPEC 整理 + simply-check

整理 PROJECT.md 為 SPEC。fresh 子代理 simply-1 = no（800 字門檻、A/B 雙匯入檔、P3 試點、P0–P5、「餘裕」、紅線無出處、U1–U8 非原話）。已修：刪除上述無出處限制；U1–U8 原話逐字補進 requirements-raw.md；items 同步。待複審 simply-1 與使用者裁決。
2026-12-02 補記：simply-1 連續 4 次 no（第 2 次因 Python 寫檔沒生效，改用 Write 重寫）。最後一輪剩下的是需使用者拍板的項目，已用 ASK 取得 U9–U12（先列清單點頭才動、介面逐條改、底線保留、疑點分組口語問），逐字記入 requirements-raw.md。Gmail 仍未改動。
2026-12-02 補記：simply-1 第 7 次 = yes（SIMPLY PASS）。SPEC＝agent/PROJECT.md。Gmail 仍未改動。下一步：F1–F12 分組口語 ASK；蒐集廣告寄件地址。

- 2026-12-02: Chrome 重試後連上；唯讀蒐集完成 todo-collect-ad-sender-addresses、todo-mixed-senders-distinguish（結果在 items）。下一步：F1–F12 分組口語 ASK（含廣告標籤歸屬）。

- 2026-12-02: simply-1 第1輪 no（5 處無出處已刪/改回原話）→ 第2輪 yes。
- 2026-12-02: photobucket/flickr 內容已讀並裁決；LINE Pay/全支付查無來信；收件匣最後 8 列已讀。下一步：廣告標籤歸屬 ASK → 變更清單（U9）。

- 2026-12-02: 變更清單 todo-change-plan-before-after 建立；simply-1 第2輪 no（flickrteam 混合地址，已移出 A1）、第3輪 no（B12 #23 關卡、Anthropic 無出處，已改）、第4輪 yes。等使用者點頭（U9）。Gmail 仍未改動。

## 2026-12-02 夜 · session「Gmail 篩選器規則整理」· 執行受阻（連不上 Gmail）
- 使用者「現在可以處理了」→ 嘗試連線：Chrome 擴充功能清單空、Chrome 未執行；內建瀏覽器停在未登入。Gmail 未改動。
- 錯誤（使用者指出）：①太早把「Chrome 沒連線」丟回使用者（「你這個錯早上才犯過」）；②把「遊戲有沒有在跑」丟回使用者，實際可自己查（排程器 paused、無鎖檔、本機無 java）；③第二次 /initiative 實際只用了上下文裡的舊文字，沒有讀檔（系統回「already loaded」）；檔案在 `C:\Users\Rumi_v4\.claude\commands\initiative.md`，之後已真的讀過。
- 使用者裁示：不在內建瀏覽器登入 Google（危險）。已關閉。
- 建議（待使用者點頭才改）：在 `~/.claude/CLAUDE.md` 加「打 /initiative 時一律 Read commands/initiative.md」。
- 修正：MEMORY.md 的 Chrome 橫條指標行改為與記憶檔一致。
- 2026-12-02 23:47: 與 GF2 session 討論橫條干擾；更正我誤讀 scheduler log（newest-first，誤判為 paused）；建議操作時段 00:00～03:55（已核 game-scheduler.ps1:375）。

## 2026-12-03 · session「Gmail 篩選器規則整理」· 變更清單套用
- 無 java 程序、無鎖檔時在使用者的 Chrome 執行；結果與未做項見 RESUME「進度（2026-12-03）」。做完已關閉本 session 開的 Gmail 分頁。
- 踩點：編輯 `is:unread` 條件時按「繼續」會先跳「確認建立篩選器」警告框（自動化腳本在此找不到勾選框而丟 TypeError）。
- 踩點：ELTA.TV 只看收件匣第 1 頁被判為推銷，建規則前查全部來信才發現是混合寄件者。

## 2026-12-08 · session「Gmail 篩選器規則整理」· 判讀與第二批清單
- 讀主旨（#35/#38/#55 與既有已讀新聞寄件者），未改 Gmail；00:08～00:16 使用 Chrome，結束已關閉全部 Chrome 程序。
- 踩點：Gmail 搜尋載入慢時 javascript_tool 45 秒逾時、renderer 暫時無回應；等 30 秒後同分頁變數仍在。
- 查寄件者的做法：`from:(a OR b …)` 一次搜、記下有結果的寄件者、剔除後再搜；40 個合併查無時分段（10～12 個）再確認一次。「查無」文字可能是前一次搜尋殘留，需截圖核對。
- Chrome 使用時段另有 2026-12-07 23:46～2026-12-08 00:02（讀 #35 #38 #55），與排程執行未重疊。
- Chrome 只關視窗時背景程序殘留、擴充功能連不回；結束全部 chrome 程序後重開即可。
- 2026-12-08 12:00～12:04 用 Chrome 查 momo 信寄件者（兩次排程之間），12:04:11 前關閉，距下一輪 12:04:25 僅十幾秒：擴充功能連線花約 1.5 分鐘，單一空檔只夠做一件小事。
- 踩點：Gmail 分頁偶發 `Cannot access a chrome-extension:// URL of different extension`，重新 navigate 後可讀。Stop-Process 關 Chrome 有殘留時用 `taskkill /F /T /IM chrome.exe`。
- 2026-12-08 12:05 NIKKE session 通知：約 12:15 起到傍晚在本機做螢幕點擊實跑，期間不附加 Chrome。已停掉原定的 cmoney 查詢。
- 2026-12-08 14:28 NIKKE 已回報單跑結束；但 RemoteRun_lock.txt 自 13:57 由 LockHolder 持有、Ankulua 在等鎖，未開 Chrome。已請 Ankulua-gf session 放鎖後回訊。晚班排程約 19:30 起。

## 2026-12-08 · session「Gmail 篩選器規則整理」· 第二批套用
- C1～C4 套用完成，改前／改後 XML 比對相符（見 RESUME「進度（2026-12-08）」）。
- 踩點：長條件用 JavaScript 設值，Gmail 顯示「已更新篩選器」但條件沒變；`form_input` 填入再按 End、空白、Backspace 才存得進去。提示訊息不能當驗證，要重新載入清單看。
- 踩點：Ankulua 結束後約 20 秒排程可能接著啟動 PokeCard（16:50 Chrome 開在啟動前一刻，開到約 16:52；未附加擴充功能）。改為結束後等 40 秒再確認無鎖、無 java、距下一輪 180 秒以上才開。

## 2026-12-09 · session「Gmail 篩選器規則整理」· MOMO 信仍在 00.unread
- 使用者貼的 MOMO 信：寄件者 edm@momo.com.tw，收到時間 12-08 下午 1:17，早於 C4 存檔（12-08 22:08），所以當時的 `is:unread` 條件還沒有排除它，貼 00.unread 符合當時狀態。尚無 C4 之後的 MOMO 新信可驗證。
- 14:55 開的 Chrome 與 14:56:40 啟動的 java 重疊約 40 秒（14:57:17 關閉）；啟動時間不在排程整點。
