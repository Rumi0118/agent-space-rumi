# F13 — `FrontlineBaseGetHeartPeopleAsk()` 卡死修復

**狀態**：已完成（修復已 commit＋push；殘留問題分開記錄，見 [[todo-f13-popup-hang-rootcause]]／[[done-f13-concurrent-file-edit-mystery]]）
**記錄日期**：2026-09-05（發現）／2026-09-07（修復並 commit）

## 內容（原 `RESUME.md` F13 逐字保留）

`Nikke.py` `FrontlineBaseGetHeartPeopleAsk()`（:441-459）：**9/5 卡死約 5.7 小時**：內層 `while`（:448）宣告了 `tmp=0` 但完全沒用到，沒有任何逾時/次數安全機制。畫面卡在心意值好友詢問彈窗（`1741590913591.png` 判斷式持續為真）時會永久卡住。實測：06:23:51 起完全無進度，semaphore 鎖著不放，`GF2` 從 05:01:50 排隊等鎖到至少 12:04（6+ 小時，今天完全沒跑）。外層 `FrontlineBaseGetHeart()`（:488-503）雖有 `runtime > 12` 次數型安全機制，但只在 `FrontlineBaseGetHeartStep()` 回傳後才遞增，對單次呼叫卡死沒有保護力。約 12:03 該次卡死自行解開（原因不明，無截圖佐證），外層 `WhileForceBreak` 隨即觸發，semaphore 才釋放。

**已修復**：拿掉死變數 `tmp`，改用跟同檔案 `MissionSpeEnter()`（:915-925）一致的 `time.time()` 寫法，5 分鐘沒解開就 `savelog(...,'WhileForceBreak')` + `break`。

**尚未查證**：畫面為何卡住（bare `exists()` 沒有截圖機制，無法回溯畫面）；改動時發現這個函式在兩次讀取之間被別的東西動過（`1734406939128.png` 判斷式多了 `.similar(0.80)`），懷疑有人／另一個 session 同時在處理，尚未確認是誰。

**2026-10-01 首次在真實排程看到 timeout 分支被觸發（`/game-log-review nikke` 例行檢查發現）**：`Nikke_2026-10-01_Log.txt` 出現 `12:31:50_FrontlineBaseGetHeartPeopleAsk_WhileForceBreak`，前一筆相關 log 是 `12:26:38_FrontlineBase_PeopleCheck`（進入 `PeopleAsk()` 的起點），間隔 5 分 12 秒，與 `Nikke.py:449-461` 的 `timeout = 5 * 60` 時間制設計相符（迴圈每輪結束才檢查，所以略多於 5 分鐘）。之後 log 繼續往下走（12:32:03 `GetHeartEnter`），該輪 run 於 14:17:03 乾淨結束。**驗證層級**：這是「腳本機制本身」的證據（timeout 路徑確實執行、流程確實脫離卡住狀態，log 就是直接證據），**不是**遊戲端證據——當下畫面為什麼卡在彈窗仍然沒有查（bare `exists()` 沒有截圖，這次也沒有去撈畫面），所以不能升級成「根因已解決」；根因問題仍歸 [[todo-f13-popup-hang-rootcause]]。補充：外層 `FrontlineBaseGetHeart()` 另有一個獨立問題（每次呼叫必跑滿 13 輪、`finish` 計數永遠不增加），與本項目無已知因果關係，分開記錄於 [[todo-frontlinebasegetheart-finish-never-increments-loop-exhausts-cap]]。

**disposition**：fix（**已 commit `74c6273` 並 push origin+nas**（2026-09-07）；殘留問題——彈窗為何卡住、修復當下疑似有人同時改動同一段程式碼——分開記錄成兩個獨立項目，兩者之間沒有已知關聯：見 [[todo-f13-popup-hang-rootcause]]／[[done-f13-concurrent-file-edit-mystery]]）
