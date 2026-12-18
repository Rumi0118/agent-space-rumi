# ipad2-todo-app-spec（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/ipad2-todo-app-spec`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 個資已換成佔位符。

---

# 📋 專案總覽：iPad 2 相容型極簡 Todo List 系統規格書

> 來源：使用者於 2026-08-12 提供的完整 Prompt/計畫規格書，供未來實作時直接參照或丟給 Coding Agent 執行。

## 🎯 專案目標與核心約束 (Core Constraints)

- 目標：打造一個私有部署、類似 Google Tasks 操作體驗的 Web 網頁版 Todo List。
- 主要終端：iPad 2 (iOS 9.3.5 / Mobile Safari)。
  - ⚡ 極度重要（前端約束）：不允許使用任何現代 JavaScript 語法（例如：`const`, `let`, `() => {}`, `async/await`, `fetch()`, ES6 Template Literals）。必須全部使用 ES5 原生 JavaScript (Var + XMLHttpRequest)。
  - CSS 約束：不使用 CSS Grid，儘量避免複雜的 Flexbox（iOS 9 Safari 支援度有 bug），採用傳統 Block/Inline-block 或基本 Flex 佈局，避免任何 Build 工具（無 Node.js/Vue/React）。
- 資料與 API 獨立：提供完整的 REST API，讓外部 AI Agent 或腳本可以直接對 SQLite 資料庫進行 CRUD 操作，無需經由 UI。
- 部署環境：Synology NAS (Docker / Container Manager)。

## 🛠 階段一：後端 API 與資料庫設計 (Backend & Database)

### 1.1 技術選型

- 語言與框架：Python 3.10+ / FastAPI (或 Flask)
- 資料庫：SQLite (原生支援，檔案存於 `/data/tasks.db`)
- 資料庫 ORM / 驅動：`sqlite3` (Python 原生庫，保持輕量)

### 1.2 資料庫 Schema 設計

建立 `tasks.db`，包含 `tasks` 資料表：

```sql
CREATE TABLE IF NOT EXISTS tasks (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title TEXT NOT NULL,
    category TEXT DEFAULT '預設',
    is_completed INTEGER DEFAULT 0, -- 0: 未完成, 1: 已完成

    -- 重複邏輯
    is_recurring INTEGER DEFAULT 0, -- 0: 單次任務, 1: 重複任務
    recurrence_type TEXT DEFAULT NULL, -- 'daily', 'weekly', 'custom_days'
    recurrence_interval INTEGER DEFAULT 1, -- 例如 interval=3, type='custom_days' 表示每 3 天一次

    due_date TEXT DEFAULT NULL, -- YYYY-MM-DD
    created_at TEXT DEFAULT CURRENT_TIMESTAMP
);
```

### 1.3 REST API 規格需求

Agent 需實作以下端點，傳輸格式皆為 `application/json`：

#### 1. `GET /api/tasks`

- 功能：取得所有任務列表（可傳參 `?category=健身` 或 `?is_completed=0` 做過濾）。
- 回應格式：

```json
[
  {
    "id": 1,
    "title": "深蹲 5 組",
    "category": "健身",
    "is_completed": 0,
    "is_recurring": 1,
    "recurrence_type": "custom_days",
    "recurrence_interval": 3,
    "due_date": "2026-08-03",
    "created_at": "2026-08-02 20:00:00"
  }
]
```

#### 2. `POST /api/tasks`

- 功能：新增任務。
- 請求 Payload：

```json
{
  "title": "買牛奶",
  "category": "日常",
  "is_recurring": 0,
  "recurrence_type": null,
  "recurrence_interval": 1,
  "due_date": null
}
```

#### 3. `PATCH /api/tasks/{task_id}`

- 功能：更新任務（主要是勾選完成/取消勾選，或修改內容）。
- 核心自動化邏輯（關鍵！）：
  - 當將一個 `is_completed: 1` 的任務傳入，且該任務 `is_recurring == 1` 時：
    1. 將目前任務標記為完成 (`is_completed = 1`)。
    2. 自動計算並建立下一次的新任務：
       - 若 `recurrence_type == 'daily'`：下一次 `due_date` = 今天 + `recurrence_interval` 天。
       - 若 `recurrence_type == 'weekly'`：下一次 `due_date` = 今天 + (`recurrence_interval` * 7) 天。
       - 若 `recurrence_type == 'custom_days'`：下一次 `due_date` = 今天 + `recurrence_interval` 天。
    3. 新建立的新任務 `is_completed` 預設為 `0`。

#### 4. `DELETE /api/tasks/{task_id}`

- 功能：刪除特定任務。

#### 5. `GET /api/categories`

- 功能：回傳目前資料庫中現有的所有不重複 `category` 列表（方便前端下拉選單呈現）。

## 🎨 階段二：iPad 2 (iOS 9) 相容前端開發 (Frontend)

### 2.1 技術約束（Agent 必須嚴格遵循）

1. 單一 HTML 檔或 Jinja2 模板，搭配原生 CSS 與 ES5 Vanilla JS。
2. 網路請求禁止使用 `fetch()`，必須封裝原生 `XMLHttpRequest`。
3. 變數宣告禁止使用 `let` 與 `const`，全部使用 `var`。
4. 函式寫法禁止使用箭頭函式 `() => {}`，必須使用 `function()`。

### 2.2 UI/UX 佈局規格 (Google Tasks 風格)

1. 頂部固定新增列 (Quick Add Bar)：
   - 文字輸入框 (`<input type="text" id="task-input" placeholder="新增任務...">`)
   - 分類選擇（下拉選單 `<select id="category-select">`，可手動輸入或選擇現有分類）
   - 重複類型選擇（下拉選單：不重複 / 每天 / 每週 / 每 N 天）
   - 客製化天數輸入框（當選擇「每 N 天」時顯示）
   - 「新增」按鈕
2. 任務清單區域 (Task List Area)：
   - 列表依據「未完成」與「已完成」分區展示。
   - 每個 Task Row 結構：
     - 大尺寸 Checkbox (方便 iPad 觸控，建議 `width: 24px; height: 24px;`)
     - 任務名稱 (文字大小至少 `18px`)
     - Tag 標籤 (顯示分類與重複頻率，例如：`[健身 | 每 3 天]`)
     - 刪除按鈕 (小型的 X 按鈕)
3. 異步互動 (AJAX)：
   - 點擊 Checkbox 時，透過 `XMLHttpRequest` 發送 `PATCH` 請求。
   - 成功回應後，若為重複任務，自動刷新列表顯示新生的任務。

### 2.3 ES5 範例程式碼參考（供 Agent 參考風格）

```javascript
function toggleTask(taskId, isChecked) {
    var xhr = new XMLHttpRequest();
    xhr.open("PATCH", "/api/tasks/" + taskId, true);
    xhr.setRequestHeader("Content-Type", "application/json;charset=UTF-8");
    xhr.onreadystatechange = function() {
        if (xhr.readyState === 4 && xhr.status === 200) {
            loadTasks(); // 重新載入列表
        }
    };
    var data = JSON.stringify({ is_completed: isChecked ? 1 : 0 });
    xhr.send(data);
}
```

## 🐳 階段三：Docker 化與 Synology NAS 部署 (Deployment)

### 3.1 檔案結構需求

```
/my-todo-app
├── app/
│   ├── main.py           # FastAPI 主程式與 API 端點
│   ├── database.py       # SQLite 初始化與連線
│   ├── templates/
│   │   └── index.html    # iPad 2 專用 HTML/JS 頁面
│   └── static/
│       └── style.css     # 極簡 CSS 樣式表
├── data/                 # 掛載出來放 tasks.db 的目錄
├── Dockerfile
├── docker-compose.yml
└── requirements.txt
```

### 3.2 Dockerfile 規格

- 基底映像檔：`python:3.10-slim`
- 設定工作目錄 `/app`
- 安裝 `requirements.txt` (包含 `fastapi`, `uvicorn`, `jinja2`)
- 暴露 Port `8000`

### 3.3 docker-compose.yml 規格

```yaml
version: '3.8'

services:
  todo-app:
    build: .
    container_name: ipad-todo-app
    restart: always
    ports:
      - "8000:8000"
    volumes:
      - ./data:/app/data
    environment:
      - TZ=Asia/Taipei
```

## 🤖 階段四：外部 AI Agent 存取說明 (AI Integration)

為了讓後續其他 AI Agent 能直接操作資料庫，在 `README.md` 中需附上 AI API 指南：

1. 直接新增任務：向 `POST http://<NAS-IP>:8000/api/tasks` 發送 JSON。
2. 查詢當前任務：向 `GET http://<NAS-IP>:8000/api/tasks?is_completed=0` 發送請求。
3. 直接讀寫 SQLite：若 AI 有 Local 檔案權限，可直接開啟 `./data/tasks.db` 讀寫 `tasks` 資料表。
