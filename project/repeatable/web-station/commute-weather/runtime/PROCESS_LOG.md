# PROCESS LOG — 逐 session 紀錄

> append-only。新紀錄加在**最下面**，照時間順序讀。

---

## 2026-08-29 · session `claudecode-7b` · 由單一 md 轉為資料夾骨架

**使用者要求**：`project/` 三個 bucket 一律改為目錄形式，既有單一 md 專案全部轉換（含已結案的 onetime）。

**做了什麼**

1. `project/onetime/20260718-commute-weather-app.md` → `agent/PROJECT.md`，**內容未改動，僅搬移**。
2. 補上 INDEX / requirements-raw / AGENT / RESUME / PROCESS_LOG 五檔。
3. 同步更新 root `TAXONOMY.md` 與 `TAXONOMY.rules.json`（新增 R7：project 項目必須是目錄且具六檔骨架）。

**沒有做的事**

- `agent/PROJECT.md` 的內容**未對現實校對**，只是搬移。
- 轉換前的逐 session 歷史不存在（原本就沒記），本檔自本次起累積。
- `requirements-raw.md` 無原話可回填，標記為無原始記錄。

---

## 2026-10-28 · 由 one-shot 搬入 web-station

**使用者要求**：通勤天氣也要整合進 web-station，且找不到專案在哪。

**做了什麼**

1. 找到專案在 `project/one-shot/20260718-commute-weather-app/`（文件寫已結案但資料夾無 (done) 前綴）。
2. 經 ASK 使用者選「搬成獨立 topic」：六檔整個搬到 `project/repeatable/web-station/commute-weather/`，搬前後檔數一致（6），原位置已移除。
3. INDEX 改為持續專案並補上兩個載體；AGENT 補紅線（金鑰、兩邊 config 一致、NAS 服務先問）；RESUME 改寫為現況（含 NAS 天氣分頁線上 404 的證據）。
4. `agent/PROJECT.md` 內容未動（仍是 2026-08-29 原封搬移，未校對）。

**沒有做的事**

- 沒改 NAS 上任何檔案、沒改 `work-script\CommuteWeatherApp\`。
- `plans/` 內兩份證據檔仍引用舊 one-shot 路徑（歷史證據，不改寫）。
## 2026-10-28（續：NAS 天氣分頁修復）
- DSM 截圖證實只有開機任務、沒有 restart 任務。
- 使用者殺舊 node 並重新啟動 `todo-app` 後，`/api/weather` 由 404 變 400（錯誤日期）／200（今天；下班 18:00-21:00 降雨 10%、多雲、最高在北投；上班時段已過故為空）。
- 未驗證：分頁畫面。WPF 桌面工具未動。
