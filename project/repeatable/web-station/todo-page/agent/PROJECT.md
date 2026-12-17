---
title: Todo Page
domain: web-station
topic: todo-page
status: active
created: 2026-10-28
url: http://192.168.14.14:8001
code_live: \\192.168.14.14\web\todo-app\
code_legacy: \\192.168.14.14\web\ipad-todo-app\
---

# PROJECT — 現況記錄（2026-10-28）

證據等級：**【實測】** 親自讀檔或對線上發 GET 看到；**【讀碼】** 從原始碼讀到，沒實際執行；**【推測】** 沒有直接證據。

## 1. 結論摘要

- 現役的是 `todo-app`（純 Node），不是 `ipad-todo-app`。依據：線上頁面標題 `Dashboard` 只出現在 `todo-app\index.html`（`ipad-todo-app` 的是 `Todo List`）。【實測】
- **天氣 API 2026-10-28 已修復**：原本 `/api/weather` 回 404（跑著的是舊版 process，開機後沒重啟過），殺舊啟新後回 400／200。【實測，見 4a】
- 待辦資料是空的：`data\tasks.json` 內容為 `{"tasks": [], "next_id": 1}`，線上 `/api/tasks` 回 200 且 0 筆。【實測】

## 2. 現役：`web\todo-app\`

| 檔案 | 大小 | 最後修改 | 說明 |
|---|---|---|---|
| `server.js` | 13,047 B | 2026-08-23 23:39 | 純 Node（`http`／`fs`／`https`），零 npm 依賴 |
| `index.html` | 12,694 B | 2026-08-23 23:40 | 前端，標題 Dashboard，兩個分頁：待辦、天氣 |
| `style.css` | 7,095 B | 2026-08-23 23:44 | 線上 `/style.css` 長度同為 7,095【實測】 |
| `config.json` | 829 B | 2026-08-23 23:38 | **含明文 CWA API key（不抄）**，另有天氣資料集代碼、通勤路線、通勤時段 |
| `data\tasks.json` | 33 B | 2026-08-22 00:36 | 空資料 |

### API【讀碼】

| 方法 路徑 | 行為 |
|---|---|
| `GET /` ／ `/index.html` ／ `/style.css` | 靜態檔 |
| `GET /api/categories` | 所有分類（去重排序）；線上回 `[]`【實測】 |
| `GET /api/tasks?category=&is_completed=` | 任務清單，未完成在前、id 新到舊 |
| `POST /api/tasks` | 新增，必填 `title`；分類預設「預設」 |
| `PATCH /api/tasks/:id` | 更新欄位；`is_completed:1` 且為重複任務時自動建下一筆（`new_task_id`） |
| `DELETE /api/tasks/:id` | 刪除 |
| `GET /api/weather?date=YYYY-MM-DD` | 通勤降雨機率（中央氣象署開放資料）；今天起 0～6 天，≤3 天用 3 小時資料、其餘用 12 小時資料；金鑰未設回 503 |

- 任務欄位：`id`、`title`、`category`、`is_completed`、`is_recurring`、`recurrence_type`（`daily`／`weekly`／`custom_days`）、`recurrence_interval`、`due_date`、`created_at`。
- 重複任務的下次到期日 = 今天 + 間隔（`weekly` 乘 7）。
- 儲存：整份 JSON 讀寫 `data\tasks.json`，無鎖、無備份。
- 監聽：`0.0.0.0:8001`，CORS 全開（`*`），無任何認證。

### 前端【讀碼】

- 寫成 ES5＋XHR（為了舊 iPad 相容）。
- 待辦分頁：新增列（標題、分類含「新分類…」、重複方式）、未完成／已完成兩區、勾選完成、✕ 刪除。
- 天氣分頁：日期選擇（今天～+6 天）、上班 07:30–08:40、下班 17:30–18:40 兩段，顯示各時段最高降雨機率與最高的路段；依機率分四種顏色。
- 通勤路線（取自 config 的路段名）：北投 → 百齡橋/士林 → 重陽橋/蘆洲 → 三重 → 新北大橋/板橋。

### 線上探測結果【實測，皆為唯讀 GET，2026-10-28】

| 請求 | 結果 |
|---|---|
| `/api/tasks` | 200，0 筆 |
| `/api/categories` | 200，內容長度 2（`[]`） |
| `/style.css` | 200，長度 7095 |
| `/api/weather?date=bad` | **404**（磁碟上的 server.js 應回 400） |
| `/api/weather?date=2026-10-28` | **404**（磁碟上的 server.js 應回 200 或 502） |
| `/docs` | 404（FastAPI 版會有 Swagger，故線上不是 `ipad-todo-app`） |

### 讀碼時看到的疑點【讀碼，未實測】

- `index.html` 的 `renderTasks` 對每筆任務呼叫兩次 `buildTaskRow`，第一次結果被丟棄（多餘，不影響畫面）。
- `PATCH` 只要 body 帶 `is_completed:1` 且任務是重複任務就建新任務，不檢查原本是否已完成；重複送出會產生重複的下一筆。
- 無認證、CORS 全開、LAN 內任何裝置可讀寫。

## 3. 舊版：`web\ipad-todo-app\`

| 項目 | 內容 |
|---|---|
| 技術 | Python 3.10＋FastAPI（`app\main.py`、`database.py`）＋SQLite；`Dockerfile`、`docker-compose.yml`（`8001:8001`，掛 `./data`）【讀檔】 |
| 另有 | 根目錄 `api.php`、`index.html`（標題 Todo List）、`db\`（空）；用途關係未確認【推測：PHP 版嘗試】 |
| 資料 | `data\` 只有 `.gitkeep`，沒有 `tasks.db` → 從未在此累積過資料或已搬走【實測目錄，原因推測】 |
| 修改時間 | 全部在 2026-08-20 |
| README | 寫部署路徑 `\\192.168.14.14\docker\ipad-todo-app\`；實測 NAS 沒有 `docker` 共用資料夾，與現況不符 |
| 本機副本 | `C:\ClaudeCode\work-script\ipad-todo-app\` 存在，未盤點 |

與 `todo-app` 同樣寫死 8001，不能同時跑。

## 4. 未驗證

- 跑著的 process 啟動時間與版本（是否真的是舊版；只有 404 探測作旁證）。

## 4c. 明文金鑰處理決策【使用者決定，2026-10-28】

- 決定：**維持現狀，不改、不換** `todo-app\config.json` 的 CWA 金鑰（免費開放資料金鑰，風險低）。
- 【實測】`GET http://192.168.14.14:8001/config.json` 回 404 → 網頁抓不到該檔（先前只是讀碼推論）。
- 外洩風險點是文件／對話／git：web-station 文件內查無金鑰（0 筆）。若金鑰曾被貼進對話或截圖，再重新產生並同步 NAS 與 `CommuteWeatherApp\config.json` 兩份。

## 4a. 重啟紀錄【實測，2026-10-28】

- 按「執行」原 `todo-app` 任務（舊 process 還在）：`/api/weather` 仍 404，沒有重啟成功。
- 一次性任務 `pkill -f "node /volume1/web/todo-app/server.js"; sleep 2; cd ... && nohup node server.js > /tmp/todo-app.log 2>&1 &`：舊 process 被殺，但**新的沒有起來**，8001 連不上（任務結束時背景行程疑似被 DSM 收掉；原因推測）。
- 再按原 `todo-app` 任務（此時 8001 沒人佔）：成功啟動。`/api/tasks` 200、`/api/weather?date=bad` 400、`/api/weather?date=2026-10-28` 200（回傳含下班時段 18:00-21:00 降雨 10%、多雲）。**天氣分頁後端已修復。**
- **可行的重啟流程**：先用 pkill 任務殺舊的 → 再按原 `todo-app` 任務啟動。前端畫面（分頁顯示）尚未用瀏覽器確認。
- 使用者決定（2026-10-28）：DSM 一次性任務只留 pkill 那一行，指令為 `pkill -f "node /volume1/web/todo-app/server.js"`（建議改名 `todo-app-stop`；使用者是否已改尚未確認）。
- **日後重啟 todo-app 的標準流程**：① 按 `todo-app-stop`（殺舊）→ ② 等 2 秒 → ③ 按 `todo-app`（啟動）。不要單按 stop，否則 8001 會斷。

## 4b. 啟動方式【使用者提供的 DSM 截圖，2026-10-28】

DSM「控制台 → 任務排程表」有任務 `todo-app`：擁有者 root、已啟動、類型「使用者定義指令碼」、觸發「開機」，指令為
`node /volume1/web/todo-app/server.js &`。

- **只在 NAS 開機時啟動一次**；之後改 `server.js` 不會生效，這就是天氣路由 404 的原因【推論，與 404 實測及 wiki 筆記一致】。
- 這個任務沒有「先停舊的」步驟：手動按「執行」會再開第二個 node，新的會因 8001 被佔用而失敗，舊的繼續跑，**等於沒重啟**【推論，未實測】。
- 同時證明 NAS 上 `node` 可用（指令列直接呼叫）。
- `web\index.html`（根首頁）有沒有連到 todo 頁。
- `C:\ClaudeCode\work-script\todo-google-tasks-sync` 與本頁是否有關（名稱含 todo，未讀）。
- `_archived_20260820` 內容。
