# PROCESS LOG — 逐 session 紀錄

> append-only。新紀錄加在**最下面**，照時間順序讀。

---

## 2026-08-29 · session `claudecode-7b` · 由單一 md 轉為資料夾骨架

**使用者要求**：`project/` 三個 bucket 一律改為目錄形式，既有單一 md 專案全部轉換（含已結案的 onetime）。

**做了什麼**

1. `project/longterm/stock-query-tool.md` → `agent/PROJECT.md`，**內容未改動，僅搬移**。
2. 補上 INDEX / requirements-raw / AGENT / RESUME / PROCESS_LOG 五檔。
3. 同步更新 root `TAXONOMY.md` 與 `TAXONOMY.rules.json`（新增 R7：project 項目必須是目錄且具六檔骨架）。

**沒有做的事**

- `agent/PROJECT.md` 的內容**未對現實校對**，只是搬移。
- 轉換前的逐 session 歷史不存在（原本就沒記），本檔自本次起累積。
- `requirements-raw.md` 無原話可回填，標記為無原始記錄。

## 2026-12-01
- 修 fetch-stock-data.ps1 單列月份 bug（4 處 @() 包裝），7786／2236／-AsOfDate 20261127 測試通過，細節見 RESUME.md「已修 bug」。
- 職責邊界定案：本專案只管取價分析，不記持股、不改 Sheet。
