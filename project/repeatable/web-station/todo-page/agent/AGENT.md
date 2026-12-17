# AGENT — 新 session 進入點（Todo Page）

1. 讀本頁 → `../runtime/RESUME.md` → `PROJECT.md`。
2. 共通規則見 `../../overview/agent/AGENT.md`。

## 紅線

- **現階段只記錄，不改線上檔案**：`\\192.168.14.14\web\todo-app\` 是使用中的服務，改動前先問使用者、先備份。
- **`todo-app\config.json` 含明文 CWA API key**：任何文件、回覆、log 都不得抄出內容；只說「有金鑰」。
- **不要同時啟動 `ipad-todo-app` 與 `todo-app`**：兩者都寫死 port 8001。
- 探測線上服務只用唯讀 GET；不要對線上發 POST／PATCH／DELETE 做測試（會污染使用者資料）。
- 現況文件嚴格區分「實測」與「推測／未驗證」。
