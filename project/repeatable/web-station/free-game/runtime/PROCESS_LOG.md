# PROCESS_LOG — 逐 session 紀錄

> append-only。每次 session 結束後在最下面新增一段。格式：`## YYYY-MM-DD · <摘要>`

---

## 2026-09-09 · 初版開發完成 + 骨架建立

**目標**：使用者要一個可以看到限時免費遊戲的 HTML 看板，有直接領取連結。

**完成事項**：
- 建立 `C:\ClaudeCode\work-script\free-games\Update-FreeGames.ps1`（四來源聚合）
- 建立 `開啟免費遊戲清單.bat`（快速啟動）
- 偵錯並修正五個已知坑（BOM、regex 邊界、HTML entity、4gamers 308、Connection header）
- 建立本 workflow-backup project 骨架（INDEX / requirements-raw / AGENT / PROJECT / RESUME / PROCESS_LOG）
- TAXONOMY.md + TAXONOMY.rules.json 新增 `entertainment` 領域

**已驗證**：腳本在本機實際執行，HTML 可正常生成與開啟。

**未處理**：排程自動執行（使用者未要求）。

## 2026-10-28
- 專案由 `entertainment` 搬入 `web-station`（六檔不變，frontmatter domain 改 web-station）。
- 現況不變：本機 PowerShell 產 HTML 看板，不在 NAS 上。是否要上 NAS 提供網頁，待使用者決定（若要上，可比照 todo-app 的 Node＋開機任務模式，但需先分配 port）。

## 2026-10-28（決定上 NAS）
- 使用者決定 free-game 要上 NAS。
- 唯讀探測【實測】：NAS 80、443 通；5000／5001／8000／8080／8002 不通。http://192.168.14.14/ 回 200，內容是跳轉到 :8001 的 Todo 首頁（即 web 共用夾根目錄的 index.html 由 80 埠提供 → 靜態頁有可能直接放 web\free-game\ 並由 80 埠服務，尚未實測子目錄）。
- 現況限制：腳本是 Windows PowerShell 5.1，NAS 上跑不了；HTML 內抓資料皆在產生當下完成。
- 未動 NAS、未改腳本，等使用者回答實作方式（ASK）。

- 使用者回答（ASK）：不要用到 PC；每天跑。→ 排除「PC 推送」。採用：把腳本移植成 Node，由 NAS 的 DSM 排程每天跑一次，輸出靜態 HTML 到 /volume1/web/free-game/index.html，由 80 埠服務（不開新 port、不常駐 process）。移植先在本機用 Node 開發驗證，驗證前不碰 NAS。

- 移植完成：`C:\ClaudeCode\work-script\free-games-nas\`（`generate.js` 零依賴 Node＋`template.html`，由 PS1 的 here-string 抽出）。【實測】本機 Node v24.19.0 執行：Epic 1、Steam 0、4gamers 4、巴哈 1，與 PS1 同日輸出筆數與標題一致（唯一差異：PS1 把「·」輸出成 `&#183;`，Node 版正確）。過程踩坑：4gamers 會 308 導到 http，`get()` 需同時支援 http／https。
- 已複製 `generate.js`、`template.html`、`index.html`（本機產生的初版）到新資料夾 `\\192.168.14.14\web\free-game\`（原本不存在）。【實測】`http://192.168.14.14/free-game/` 回 200，長度與檔案一致 → 80 埠服務子目錄成立。
- 未驗證：NAS 的 Node 版本、NAS 能否連外抓四個來源、DSM 每日排程（待使用者新增並回報）。
- 【實測】使用者在 DSM 按 `free-game` 排程「執行」後（23:12）：NAS 上 index.html 修改時間 23:12:32、大小 10366→9243 B，頁面 `Updated: 2026/10/28 23:12`，80 埠回 200。→ NAS 的 Node 能跑、能連外抓四個來源、能寫檔。
- 內容 0 款可領、4gamers 3 篇、巴哈 1 串；與同時間 PC 重跑 generate.js 完全一致（Epic 傍晚 1 款、23:13 變 0，屬來源資料變動，不是 NAS 問題）。
- 未驗證：每日排程是否照時間自動觸發（只驗證手動執行）；NAS 的 Node 版本號。