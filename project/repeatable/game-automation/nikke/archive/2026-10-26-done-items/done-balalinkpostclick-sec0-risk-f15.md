# F15 — `pic_click(sec=0)` 全檔核對，`BalalinkPostClick` 為唯一確認高風險點

**狀態**：fix（已修復並 commit＋push，2026-09-28；**2026-09-29 已被真實排程觸發，但結果不符預期**，見文末）
**發現日期**：2026-09-09

## 2026-09-29 驗證結果（`plans/nikke-log-review-round2-efficiency` Contract O1）

已被真實排程觸發（不是「未觸發，無法驗證」）：09-28/09-29 兩輪部署後跑過的 run，`1778040700414.png` 這張確認圖合計觸發 19 次 `method="wait"` 重試，**19 次全部 Failed（100%）**，兩天都是全表 Top-Failed 第一名。等待/重試機制本身確實有真的執行（每次間隔約 28~38 秒，符合 `sec=10` 的等待成本），不是修復沒生效；但確認圖始終沒匹配到，代表問題不在等待時間，可能是樣板圖過期/精準度問題或點擊偏移沒點中預期元素。已另開 [[todo-balalinkpostclick-f15-fix-triggered-still-failing-f17]]（F17，disposition=defer）記錄後續，這裡只更新驗證狀態，不重複內容。**同日 QA 覆核追加**：F17 後來實際比對了自動失敗截圖（不需連線遠端），發現 5 個樣本都成功轉場到不同真實貼文、但都停在頁面頂端，研判是確認圖示（讚icon）位置在畫面下方未捲動到，不是樣板圖過期或點擊偏移，細節見 F17 檔案更新。

## 2026-09-28 修復

`Nikke.py:1183`（`BalalinkPostClick()`）原本 `click(target); wait(5); common.pic_click("1778040700414.png", sec=0, method="exist", delay=3)` 這種「固定死等5秒後單次檢查」寫法，改成 `click(target); common.pic_click("1778040700414.png", sec=10, method="wait")`——用同一張既有樣板圖，換成真的等待/重試最多10秒，不再是「剛好5秒那一瞬間沒抓到就放棄」。`delay=3` 參數原本對 `method="exist"` 就是無效值（`delay` 只在 `while`/`click_all` 模式生效，讀 `common.py` docstring 確認），一併拿掉。

commit `88845a0`（`game-automation` repo，已 push origin+nas）。Nikke 未在跑時確認過（`Win32_Process` 查證），符合 `agent/AGENT.md` P1。folder mode 部署，下次排程啟動即吃到新版，不需重打包。

**尚未驗證**：照 `commands/game-shared-change-guard.md` §C，還沒有真實排程跑過這段程式碼，不能宣稱「已修復生效」，只能說「已實作並部署，等下次 Balalink 流程真的跑到這裡時查 log 確認」。

## 內容（原 `RESUME.md` F15 逐字保留）

## 內容（原 `RESUME.md` F15 逐字保留）

`Nikke.py` 全檔 `pic_click(sec=0)`（`method="exist"` 預設）呼叫，共 41 處顯式 + 至少 1 處隱性（:220，`method`/`sec` 都用預設值）——**PokeCard 2026-09-09 傳來的坑，查證屬實後比對 Nikke.py**：`common.py:357-370` 確認 `method="exist"` 分支直接呼叫 SikuliX 原生 `reg.exists(target, sec)`，`sec=0`（預設值）是**單次即時檢查，完全沒有等待**，不是「timeout 設短」。這種呼叫緊接在「剛觸發畫面轉場」之後最危險。

**逐一核對 Nikke.py 的 41+1 處後分類**：絕大多數（`LoginCheck`:81/83/85、`EnterGame` 內層 while:120-123/140、`BackTitle` 全域battery:160-192、`FrontlineBaseGetHeartPeopleAsk`:454/456、`FinishBattle`:715-723——已逐一核對，都在有 `tmp>N`/`while` 保底的重試迴圈裡）是**安全的**：`sec=0` 只是單次檢查，真正的「等待」由外層迴圈重複呼叫提供，不是危險模式。

**確認至少 1 處真正高風險**：`BalalinkPostClick()`（:1183）`click(target)`（觸發轉場）→ `wait(5)`（固定死等）→ `common.pic_click(...,sec=0,method="exist",...)`（單次即時檢查，沒有 if 判斷失敗要不要重試）——如果實際載入時間超過固定 5 秒（CRD 環境本來就不穩定），這裡會靜默漏判，**剛好落在整份追蹤裡失敗率最高的 Balalink/go_back 區域**，很可能是那邊 wait-click fail 居高不下的部分原因。`OpenBoxItem2`（:1014/1019）用 `for range(N): pic_click(sec=0,method='wait'); wait(1)` 的有限重試模式，風險中等，未深入判斷。`EnterGame` launcher 升級分支（:109/112）是罕見路徑，未深入核對。

**disposition**：open

## 下一步（已定案，尚未動手）

`BalalinkPostClick`:1183 這處最值得先修——把固定 `wait(5)` 後的單次檢查改成有意義的等待/重試，**不是簡單改大 `sec` 就結案**，要搭配 Balalink 那邊既有的高失敗率一起看。其餘標記安全的不用動。

`OpenBoxItem2`（:1014/1019）跟 `EnterGame` launcher 升級分支（:109/112）還沒深入核對。設計重試邏輯時注意不能違反 F12/F13 那套「不准用改大數字規避偵測」的精神——正確修法是「該等待的地方真的等待+重試」，不是「隨便塞一個數字」。

## 方法備註（查證這項時學到的教訓）

- **不能只看 grep 命中就分類危險程度，要看呼叫點是不是在重試迴圈裡**：這次如果只憑「有 `sec=0` 就是危險」，會把 41 處全部標成待修，但實際上絕大多數是安全的既有設計（迴圈提供重試）。PokeCard 自己的訊息裡也講清楚沒有幫忙分類、留給各腳本自己的 context 判斷——這次驗證了「有迴圈保底」跟「單次檢查無重試」是分辨危險程度的關鍵，不是看 `sec` 數字本身
- **對方的 grep 範圍不代表全部風險面**：多找到一個隱性案例（:220），提醒之後查這類問題不能只信賴同一套 grep pattern，要想清楚「這個 bug 的本質特徵是什麼」（這裡是「method=exist 且 sec=0，不管是顯式寫還是吃到預設值」）再去搜，不要照抄對方的搜尋字串就以為涵蓋完整
