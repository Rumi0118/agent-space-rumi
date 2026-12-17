# AGENT — 新 session 進入點

> 接手本專案的第一份文件。**照順序做完再動手。**

---

## 0. 開場檢查（每個新 session）

1. 讀本頁。
2. 讀 `../runtime/RESUME.md` —— 現在做到哪、下一步是什麼。
3. 讀 `PROJECT.md` —— 專案的基準資料 / 規格。
4. 非瑣碎工作 → 依 root `CONTRACT.md` 開 `plans/<name>/`，先寫 Contract 再動 targets。

## 1. 真相優先序

```
使用者當下的口頭回報／現實量測          ← 最高
  > agent/PROJECT.md
  > runtime/PROCESS_LOG.md 的歷史判斷
```

## 2. 紅線

- **不要在使用者沒明說狀態變更時，假設專案現況已改變。**
- **git 不准 `add -A` / `add .`** —— 本 repo 永遠有其他 session 的進行中修改混在 working tree，一律只 `git add` 當次真正改到的檔案。
- **`agent/PROJECT.md` 尚未對現實校對**（2026-08-29 原封搬移）。引用具體數字、路徑、版本號前先實地確認，不要直接採信。

## 3. 職責邊界（2026-12-01 定案，詳見 INDEX.md「相關專案與分工」）
- **本專案負責**：取價與分析工具（`/stock`、`fetch-stock-data.ps1`、stock-query-runner／script-maintainer）。
- **不負責**：持股明細與投資論點 → `tw-stock-holdings`；改 Google Sheet → `creditcard-statement-sync`。
- 只回報價格與分析，不記持股、不寫 Sheet。取當日收盤以 `recentDailyData` 最後一列為準（`latestClose` 可能晚一天）。
