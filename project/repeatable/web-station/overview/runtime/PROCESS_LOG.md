# PROCESS_LOG（append-only）

## 2026-10-28
- 使用者要求建立 web-station 總綱，含漫畫整理、新增 todo-page、記錄 todo 現況；後追加 free-game 也整合。
- 讀 TAXONOMY：domain 層不建骨架 → 經 ASK 使用者選「新增領域 web-station」，總綱為 topic `overview`。
- 改 TAXONOMY.md、TAXONOMY.rules.json（R9 說明）。
- 搬 `entertainment\comic`、`entertainment\free-game` → `web-station\`；外部舊路徑引用僅 3 處且皆為歷史紀錄（game-scheduler 日誌、舊計畫證據、free-game 原話），不改寫。
- 盤點 NAS todo 現況 → 寫入 `todo-page`。

## 2026-10-28（續）
- 使用者提供 DSM 截圖：任務排程表 `todo-app`（root、開機觸發、`node /volume1/web/todo-app/server.js &`）。確認 NAS 有 Node、服務靠開機任務啟動、不會先停舊 process；已寫入 `agent/PROJECT.md`「NAS 上服務的啟動慣例」。
- 在 DSM 由使用者重啟 8001 後，天氣 API 由 404 → 400／200（實測）；細節記在 `todo-page`、`commute-weather`。
- 使用者決定：DSM 一次性任務只留 pkill 一行。標準重啟流程：先 stop 任務、等 2 秒、再按 `todo-app`。
- 子專案現況：todo-page 與 commute-weather 後端已修復；comic 的「NAS 有無 Node」前提已解（有），實體路徑仍待查；free-game 是否上 NAS 待使用者決定。

- free-game 決定上 NAS（不用 PC、每日更新）：Node 移植版已部署到 web\free-game\，80 埠實測可讀；DSM 每日排程待使用者建立。

- free-game：DSM 排程手動執行後 NAS 自行更新頁面成功（實測，23:12）；自動觸發待隔日確認。

- 待辦頁 :8001 新增第三分頁「免費遊戲」（iframe → 80 埠 /free-game/），使用者確認可看到。

## 2026-10-29
- 8002 分配給漫畫閱讀器；`todo-app\index.html` 第四分頁「漫畫」（備份 `index.html.bak-20261029-comic`）。NAS 服務待使用者建 DSM 開機任務。