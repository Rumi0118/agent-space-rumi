---
title: Web Station 總綱
domain: web-station
topic: overview
status: active
created: 2026-10-28
nas_share: \\192.168.14.14\web
---

# PROJECT — NAS web 地圖與共通設計

## NAS `\\192.168.14.14\web` 內容（2026-10-28 實測，只列目錄結構）

| 項目 | 性質 | 備註 |
|---|---|---|
| `todo-app\` | 現役待辦頁（純 Node） | 見 `../todo-page/` |
| `ipad-todo-app\` | 舊版待辦頁（Python FastAPI＋Docker，另有 `api.php`） | 2026-08-20 之後沒再改；見 `../todo-page/` |
| `_archived_20260820\` | 封存（內有 PHP） | 內容未盤點 |
| `db\`（空）、`index.html`、`style.css` | 根目錄首頁與樣式 | 2026-08-20～22 修改；內容未讀 |
| `index.files\`、`web_images\`、`synoreport\`、`RumiHome_1.hbk`、`新增資料夾`、`新增資料夾 (2)` | 2014～2020 的舊物 | 未盤點，勿動 |
| `Clean.sh`、`downloadicue.sh`、`*.apk`、`SRM_MR2200ac_8227.pat`、`WV.html` | 2015～2022 的舊檔 | 未盤點，勿動 |

## Port 分配

| port | 用途 | 依據 |
|---|---|---|
| 8001 | 待辦頁 | 實測：回 200，頁面標題 Dashboard，`/api/tasks` 回 200（0 筆） |
| 80 | 靜態頁（Web Station，服務 web 根目錄）：根 index.html 跳轉到 :8001；/free-game/ 為免費遊戲看板 | 實測：2026-10-28 回 200 |
| 8002 | 漫畫閱讀器（`comic-reader\server.js`，PWA） | 已分配 2026-10-29；本機以 18002 測試通過。NAS 上是否真的空閒、服務是否已啟動：**待使用者建 DSM 任務後實測** |

## 未驗證（沒有任何證據）

- Container Manager 有沒有裝（Node 已確認，見下節）。
- 預設 22／5000／5001 不通，但不代表 SSH／DSM 未啟用（可能改過埠）。
- SMB 共用清單（實測）：download、home、homes、music、OldData、photo、Private、surveillance、video、web；**沒有 `docker`**，但 `ipad-todo-app` 的 README 部署路徑寫 `\\...\docker\`，與現況不符。

## NAS 上服務的啟動慣例【使用者提供 DSM 截圖，2026-10-28】

- NAS 上 `node` 可用。
- 服務靠 DSM「控制台 → 任務排程表」的**開機觸發、使用者定義指令碼**啟動，指令形如 `node /volume1/web/<app>/server.js &`，擁有者 root。（目前已知只有 `todo-app` 一個。）
- 該任務**只在開機時跑一次，且不會先停舊 process**。改程式後要生效，必須先結束舊的 node 再啟動新的。
- web 共用在 NAS 上的實體路徑是 `/volume1/web/`（取自上述指令）。新服務（如漫畫閱讀器）可比照這個模式。

## 共通設計約束

- 純靜態或純 Node、零 npm 依賴，可整個資料夾 SMB 複製到 NAS。
- 本機開發在 `C:\ClaudeCode\work-script\<name>\`，驗證後複製到 `\\192.168.14.14\web\<name>\`。
- 資料（進度、任務）存各服務自己的 `data\`，不寫進 repo 文件。
