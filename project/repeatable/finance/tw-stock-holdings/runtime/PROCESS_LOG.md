# PROCESS LOG — 逐 session 紀錄

> append-only。新紀錄加在**最下面**，照時間順序讀。

---

## 2026-08-29 · session `claudecode-7b` · 由單一 md 轉為資料夾骨架

**使用者要求**：`project/` 三個 bucket 一律改為目錄形式，既有單一 md 專案全部轉換（含已結案的 onetime）。

**做了什麼**

1. `project/longterm/tw-stock-holdings.md` → `agent/PROJECT.md`，**內容未改動，僅搬移**。
2. 補上 INDEX / requirements-raw / AGENT / RESUME / PROCESS_LOG 五檔。
3. 同步更新 root `TAXONOMY.md` 與 `TAXONOMY.rules.json`（新增 R7：project 項目必須是目錄且具六檔骨架）。

**沒有做的事**

- `agent/PROJECT.md` 的內容**未對現實校對**，只是搬移。
- 轉換前的逐 session 歷史不存在（原本就沒記），本檔自本次起累積。
- `requirements-raw.md` 無原話可回填，標記為無原始記錄。

## 2026-12-01
- 使用者確認庫存並提供成本：東方風能 7786 ×2（153）、百達-KY 2236 ×2（120＋100.5）；已寫入 PROJECT.md，成本對照月分頁買股列（2511/2602 各 153,218；2609 120,171；2610 100,643）。
- 三專案職責切分定案，見 INDEX.md「相關專案與分工」；Sheet 落帳規則歸 creditcard-statement-sync。
