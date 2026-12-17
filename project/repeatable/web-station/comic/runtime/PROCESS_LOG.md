# PROCESS_LOG（append-only）

## 2026-10-27
- 建立專案骨架（六檔）；唯讀掃描 NAS 現況寫入 PROJECT.md。未改動任何漫畫檔。
- 使用者決定：閱讀 APP 做成 Web，放 NAS `\\192.168.14.14\web`。
- 寫 `scan_library.js`；初版併發死結（見 PROJECT 已知坑）已修；全庫實跑成功，結果見 RESUME。全程只讀 Comic，未寫入。
- 列出五個分類夾內容；用 scan 資料做 11 組疑似重複比對，寫入 PROJECT.md。使用者決定：0_已完結 依國別分進日／港／台漫；WOW漫畫 加前綴＋分類（語意待確認）。
- 踩坑：scratchpad 的 .ps1 無 BOM，PS 5.1 讀成 Big5 → 中文全亂 parse 失敗，補 BOM 後正常。
- 使用者決定：WOW漫畫 → 新增分類 `美漫`，作品夾加 `WOW_` 前綴。
- 探測 NAS：22／5000／5001 不通、8001 通、無 docker 共用夾 → 使用者改選 Node 直跑（取代 Docker），已更新 PROJECT／RESUME。
- 使用者指示：有問題用 ASK（AskUserQuestion）問；已記入 AGENT.md 與 memory。

## 2026-10-28
- 專案由 `entertainment` 搬入 `web-station`（六檔不變，frontmatter domain 改 web-station）。
- 新證據：DSM 任務 `node /volume1/web/todo-app/server.js &` → NAS 上有 Node；`web` 的 NAS 實體路徑為 `/volume1/web/`。閱讀器可比照開機任務模式。Comic 實體路徑與 port（建議 8002）仍待確認。
- 重啟經驗：改程式後要先 pkill 舊 node，再按啟動任務，單按啟動任務無效。
- 未動任何漫畫檔、未開始寫 Web 閱讀器。

## 2026-10-29
- 使用者要求：comic Web 閱讀器做成 `:8001` 分頁、另做 iOS／Android APP（簡單、開網頁即可）、網頁要有記憶閱讀進度。ASK 定案：APP = PWA 加到主畫面；進度存 NAS（`data\progress.json`，全裝置共用）；v1 直接讀現有 Comic 不等整理。
- 寫 `work-script\comic\web\` 全套（見 RESUME「閱讀器進度」）；本機實測通過（項目見 RESUME）。
- 發現：此瀏覽器窗格對「程式捲動」不觸發 scroll 事件，且舊 iOS 慣性捲動 scroll 事件會延遲 → 閱讀器加 500ms 輪詢補強（`onScroll`），重測進度存檔正常。
- 複製到 NAS `web\comic-reader\`；`todo-app\index.html` 備份後加第四分頁。**未動 NAS 服務**（等使用者建開機任務）。
## 2026-10-30
- 使用者在真機確認閱讀器可用（2026-10-29）。要求改成「分頁＋左右滑換頁」。ASK 定案：固定由左往右（往左滑＝下一頁）、保留上下捲動且可切換。
- 實作：預設翻頁模式；左右滑（>50px 且橫向）、點左 30%／右 30%、鍵盤左右鍵；最後一頁之後顯示上一話／目錄／下一話；縮放中不觸發滑動；右上角按鈕切換「上下捲動／左右翻頁」，選擇存 localStorage。進度共用同一個頁碼，切換模式不丟進度。
- 本機實測（合成 Touch 事件）：左滑／右滑／點擊／斜向忽略／章節尾端／模式切換／進度存檔皆通過。踩坑：el.ontouchend= 在無觸控支援的環境不會當事件監聽，改用 addEventListener。已複製到 NAS（只改 public\index.html，不需重啟）。真機手感（滑動靈敏度、縮放衝突）待使用者回報。
- 使用者確認左右翻頁真機可用（2026-10-30）。

- 2026-10-30 電子書功能完成本機測試並部署檔案到 NAS，待使用者重啟服務驗證。

- 2026-11-03 重複項目整併執行完成，詳見 RESUME.md 同日段落。


## 2026-11-05
- JComicDownloader 新增 manhuaren.com 支援（ParseManhuaren）並補齊火影(72卷確認)/風雲549-675/海賊王單話368-1197。細節、踩雷、建置與執行方式見 runtime/JComicDownloader_manhuaren_fix.md。
