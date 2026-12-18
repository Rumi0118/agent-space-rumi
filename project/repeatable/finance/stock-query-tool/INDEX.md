# Stock Query Tool — INDEX

> **長期專案**：可重複使用的台股查詢工具鏈（subagent + /stock command + fetch script）。
> 骨架建立 2026-08-29（由單一 md `project/repeatable/finance/stock-query-tool.md` 轉為資料夾）｜ 狀態 active

## 這個資料夾怎麼讀

| 檔案 | 放什麼 | 什麼時候讀 |
|---|---|---|
| `INDEX.md` | 本頁，導覽 | 第一次接觸本專案 |
| `requirements-raw.md` | 使用者原始需求（verbatim，不改寫） | 需求有歧義時回頭查原話 |
| `agent/AGENT.md` | **新 session 進入點**，含紅線 | 每個新 session 的第一份 |
| `agent/PROJECT.md` | 專案規格 / 基準資料 | 要回答或動手前 |
| `runtime/RESUME.md` | **最權威的進度／下一步** | 想知道「現在做到哪、接下來做什麼」 |
| `runtime/PROCESS_LOG.md` | 逐 session 紀錄（append-only） | 追溯某個決定是哪次做的 |

## 讀取順序

```
新 session 開場   → agent/AGENT.md → runtime/RESUME.md
要動手改東西     → agent/PROJECT.md
收尾             → 更新 runtime/RESUME.md + append runtime/PROCESS_LOG.md
```

## 注意

`agent/PROJECT.md` 的內容是 2026-08-29 轉檔時**原封搬移**，未逐項對現實校對。
引用具體數字、路徑、版本前先確認。

## 相關專案與分工（三專案不重疊，2026-12-01 定案）

| 專案 | 負責（唯一權威） | 不負責 |
|---|---|---|
| `tw-stock-holdings` | 有哪些持股、幾張、成本與買賣日、投資論點 | 股價、Sheet 版面、取價程式 |
| `stock-query-tool` | 取價與分析工具（`/stock`、`fetch-stock-data.ps1`、兩個 subagent） | 持股明細、Sheet 寫入 |
| `creditcard-statement-sync` | 把數字落到 Google Sheet（雜務股票區塊 A2:E7、月分頁股票欄 M） | 持股明細、取價程式 |

資料流：持股事實(tw-stock-holdings) → 取當日收盤價(stock-query-tool) → 填 Sheet(creditcard-statement-sync `agent/AGENT.md`「雜務股票區塊」)。
一件事只在一處寫；別處用連結指過去，不複製內容。
## 舊 plans 與 TODO.md 轉入（2026-12-19）

舊備份 repo 的 `plans/` 與 `TODO.md` 依內容性質分到本專案。plan 的完成狀態只認 plan 內的 `status` 記錄：全 GREEN 或帶 `(done)` 才放 `archive/`；有 RED 或沒有 status 記錄的放 `items/`，備註欄寫明。證據檔放 `runtime/plan-evidence/<名稱>/`，圖片與超過 1 MB 的檔案沒有帶入。

| item | 內容 | 備註 |
|---|---|---|
| [items/todo-oldtodo-530.md](items/todo-oldtodo-530.md) | 舊 TODO.md： 7786 展望待補 ChatGPT 側  | 待辦 |
