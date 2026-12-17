# PROCESS_LOG（append-only）

## 2026-10-28
- 建立專案；唯讀盤點 `web\todo-app`、`web\ipad-todo-app`（檔案清單、server.js、index.html、config.json 結構、README、compose、Dockerfile）。
- 對線上 8001 發唯讀 GET：發現 `/api/weather` 對有效日期也回 404，與磁碟 server.js 不一致。
- `config.json` 含明文 API key，文件未抄錄。
- 未修改任何線上檔案、未發送任何寫入類請求。

## 2026-10-28（續：重啟 todo-app）
- 使用者提供 DSM 截圖，確認啟動方式（開機任務 `todo-app`），寫入 PROJECT 4b。
- 實測：按原任務「執行」＝無效（舊 process 佔 8001，天氣仍 404）。
- 使用者新增一次性任務 pkill＋nohup 啟動：舊 process 被殺，新的沒起來（8001 連不上）。
- 再按原 `todo-app` 任務：成功。`/api/tasks` 200、`/api/weather?date=bad` 400、今天日期 200（有降雨資料）。
- 使用者決定：一次性任務只留 pkill 一行。標準重啟＝stop 任務 → 等 2 秒 → 按 `todo-app`。
- 我只發唯讀 GET；DSM 任務全由使用者操作。天氣分頁前端畫面尚未確認。

## 2026-10-28（加第三個分頁「免費遊戲」）
- 使用者要求把 free-game 做成 `:8001` 的第三個分頁。已修改 NAS `web\todo-app\index.html`（備份：同資料夾 `index.html.bak-20261028`）：tab 列加「免費遊戲」按鈕；新增 `#view-freegame`，內含 iframe，切到該分頁時才設 src 為 `http://<目前主機>/free-game/`（80 埠）；`switchTab` 的 views 加入 `freegame`。未動 server.js、style.css、config.json；index.html 每次請求由 server 讀檔，不需重啟。
- 【實測】頁面載入後 tab 列有 3 個按鈕，點「免費遊戲」iframe 的 src 正確；`/free-game/` 單獨開啟畫面正常。
- 【未驗證】iframe 內容是否實際顯示：Claude 內建瀏覽器窗格連同網域的 iframe 也不渲染（contentDocument 為空，srcdoc 卻可），Chrome 的背景分頁截圖逾時；沒有拿到「iframe 內看得到看板」的證據。iPad 實機未測。
- 【使用者確認，2026-10-28】:8001 的「免費遊戲」分頁（iframe）使用者端看得到看板 → 上一則「iframe 顯示未驗證」已解除；內建瀏覽器窗格不渲染 iframe 屬窗格限制，不影響實際使用。
