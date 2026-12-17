# RESUME — 總綱進度

## 現況（2026-10-28）

- 領域 `web-station` 已新增（TAXONOMY.md／TAXONOMY.rules.json 已同步）。
- 子專案：`commute-weather` 已從 `one-shot/20260718-commute-weather-app` 搬入（六檔，搬前後一致）；`comic`、`free-game` 已從 `entertainment` 搬入（各 6 檔，搬前後檔數一致）；`todo-page` 新建並記錄現況。
- 未動任何漫畫資料；NAS 檔案未改。
- 2026-10-28：經使用者在 DSM 操作，重啟 8001 的 todo-app，天氣 API 由 404 修復為 200（實測）。流程見 `todo-page` PROJECT 4a。

- 2026-10-29：漫畫閱讀器（PWA）已寫好並複製到 \\\\\192.168.14.14\\web\\comic-reader\\\，\	odo-app\\index.html\ 加了第四分頁「漫畫」（iframe → \:8002\，備份 \index.html.bak-20261029-comic\）。**NAS 上尚未啟動**，見 comic RESUME。

## 待辦

- [ ] 使用者確認 `todo-page` 現況記錄（尤其「天氣頁在線上壞了」的發現）。
- [ ] `free-game`：是否要放上 NAS 提供網頁？（目前純本機 PS1 產 HTML，使用者只說「整合進去」，未說要上 NAS）
- [x] `comic`：NAS 有 Node（2026-10-28 DSM 截圖證實）。仍待查 Comic 的 NAS 實體路徑、分配 port（建議 8002）。
- [ ] `todo-page`：在瀏覽器確認天氣分頁畫面；使用者確認 DSM 的 pkill 任務已改好。
- [x] `todo-app\config.json` 明文金鑰：使用者決定維持現狀（`/config.json` 實測 404，見 todo-page PROJECT 4c）。
- [x] `free-game` 要上 NAS（使用者 2026-10-28 決定）。實作方式（靜態頁 vs Node、更新機制、網址）待 ASK。
- [ ] 盤點 NAS web 根目錄的 `index.html`、`_archived_20260820` 內容。
