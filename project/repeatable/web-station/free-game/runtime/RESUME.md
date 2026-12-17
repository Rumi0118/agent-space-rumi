# RESUME — 最權威進度

> 每次 session 收尾時更新本頁。接手時先讀這裡，再讀 AGENT.md。

---

## 現況（2026-09-09）

**腳本狀態：已完成，可正常執行。**

`C:\ClaudeCode\work-script\free-games\Update-FreeGames.ps1` 四個來源全部實作完畢，HTML 看板可正常生成。

## 已完成事項

- [x] Epic Games API 抓取（locale=zh-Hant, country=TW）
- [x] Steam 免費遊戲：巴哈 snA=52381 串 HTML scrape + regex parse
- [x] 4gamers RSS 抓取 + 關鍵字過濾 + 14 天截止
- [x] 巴哈姆特版板爬蟲 + 關鍵字過濾 + 保底 snA=52381
- [x] 暗色主題 HTML 看板（三 section）
- [x] UTF-8 BOM 問題修正
- [x] Bahamut article regex 邊界修正
- [x] HTML entity 問題修正（全改直接 Unicode 字元）
- [x] 4gamers 分類 URL 308 問題繞過（改 RSS）
- [x] Connection header 報錯修正
- [x] workflow-backup project 骨架建立（本次 session）

## 下一步（未來有需求再做）

- [ ] 排程自動執行（例：每天早上 09:00，用 Windows 工作排程器）
- [ ] 加入更多來源（例：GOG、itch.io、Prime Gaming 直接 API）
- [ ] 巴哈匯整串目前只抓 Steam，考慮追蹤其他串或版板

## 執行方式

```
雙擊：C:\ClaudeCode\work-script\free-games\開啟免費遊戲清單.bat
```

## 2026-10-28 追加：上 NAS（進行中）
- 使用者決定上 NAS；80 埠實測可提供 web 根目錄靜態頁（見 PROCESS_LOG）。
- 待決：靜態頁＋PC 推送 vs Node 在 NAS 自己抓資料；更新頻率；網址。決定後再動手。

### 決定（ASK，2026-10-28）
- 不用 PC；每天更新。→ Node 移植版，NAS DSM 排程每天跑，輸出靜態 HTML 到 web\free-game\，80 埠服務。
- 未驗證前提：NAS 的 Node 版本（決定能否用內建 fetch，否則用 https 模組）、NAS 能否連外網抓四個來源、80 埠是否服務子目錄 /free-game/。
- 步驟：① 本機 Node 移植並與 PS1 輸出比對 ② 查 NAS Node 版本與外網 ③ 使用者同意後複製到 NAS ④ 使用者在 DSM 新增每日排程 ⑤ 實測 http://192.168.14.14/free-game/。

### 進度（2026-10-28）
- [x] 本機 Node 移植並與 PS1 比對一致
- [x] 複製到 `\\192.168.14.14\web\free-game\`，`http://192.168.14.14/free-game/` 實測 200
- [ ] 使用者在 DSM 新增每日排程（root，指令 `node /volume1/web/free-game/generate.js /volume1/web/free-game/index.html`）並手動執行一次
- [ ] 實測執行後 index.html 更新時間與「Updated:」時間、NAS 的 Node 版本與外網
- 目前頁面內容是 PC 產生的初版（2026-10-28），在 DSM 排程跑過前不會自動更新。
- 失敗保護：四個來源全失敗會保留舊檔；單一來源失敗該區塊為空，其他照常；輸出先寫 .tmp 再改名。
### 結果（2026-10-28 23:12）
- [x] DSM 排程 `free-game` 手動執行成功，NAS 自己更新了 index.html（實測）。
- [ ] 觀察隔天自動觸發是否更新「Updated:」時間（未驗證）。
- 網址：`http://192.168.14.14/free-game/`
### 第三分頁（2026-10-28）
- 已在 `http://192.168.14.14:8001/` 加「免費遊戲」分頁（iframe 指向 `/free-game/`），細節見 todo-page PROCESS_LOG。iframe 實際顯示尚未在真實瀏覽器驗證。
- 【使用者確認，2026-10-28】:8001 第三分頁「免費遊戲」看得到看板。目前剩：隔日確認 DSM 排程自動更新。
