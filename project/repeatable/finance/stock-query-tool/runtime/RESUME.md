# RESUME — 最權威進度／下一步

> **這份是進度的唯一權威**。與其他檔案衝突時以本頁為準。
> 每個 session 結束前必須更新。

**最後更新**：2026-08-29 ｜ session `claudecode-7b` 建立（轉資料夾骨架時初始化）

> ⚠️ 本檔內容是從 `agent/PROJECT.md` 萃取，**未向使用者確認現況**。
> PROJECT.md 最後更新於 2026-08-12。

---

## 現在的狀態

**建置階段完成。** PROJECT.md 明載「規劃清單(方案 1~7)已全部完成」。
本專案已從「建置」轉入「維護」模式。

工具鏈組成（2026-07-18/19 建立）：
- `stock-query-runner` subagent — 查單一標的的完整工作流程
- `stock-query-script-maintainer` subagent — 維護工具本身
- `/stock` slash command
- `C:\ClaudeCode\work-script\stock-query\fetch-stock-data.ps1` — 資料蒐集腳本

## 下一步

**沒有排定的建置工作。** 後續動作都是需求驅動：

| 情境 | 走哪條 |
|---|---|
| 查某支股票 | `/stock <代號或名稱>`，或直接派 `stock-query-runner` |
| 要新增資料維度／修 bug／擴充端點 | 派 `stock-query-script-maintainer` |
| 查證數字正確性 | `finance-verify-twse-data` SKILL（證交所 OpenAPI） |

## 已修 bug（2026-12-01 發現並修復）

`fetch-stock-data.ps1`：當月只有 1 個交易日（月初第一天）時 `STOCK_DAY` 只有一列，`$x.data | Select-Object -Last N` 的結果被 PowerShell 攤平成內層陣列，導致 `[int]"+"` 轉型失敗中止（及 `.Count` 誤算）。已在 4 處（`$recentTradeDates`、`$closeWindow`、`$volumeWindow`、`$recentDays`）用 `@()` 包住。驗證：7786／2236 於 2026-12-01（單列月）exit 0 且 `recentDailyData` 有 12/01 列；`-AsOfDate 20261127`（多列月）週漲跌 −2.44%、10 列，正常；檔頭 BOM 保留。
- 已知殘留（非阻斷）：單列月時 `weeklyChangePercent`/`volumeRatio` 為 null（資料不足 2 日，屬預期）；`latestClose` 來自 OpenAPI，可能比 `recentDailyData` 晚一天（12/01 時 latestClose=11/30 收盤），**取當日收盤以 `recentDailyData` 最後一列為準**。

## 職責邊界
本專案＝取價／分析工具，**不記持股、不改 Sheet**。持股見 `tw-stock-holdings`；Sheet 落帳見 `creditcard-statement-sync`。詳見 `INDEX.md`。

## 待確認（轉檔時發現，非既定待辦）

PROJECT.md 記錄的「已具備能力」清單標註為**已測試驗證**，但驗證日期是 2026-07/08。
證交所端點與回傳格式會變，**下次使用前建議先跑一次確認腳本仍可用**，不要假設仍然有效。

## 相關

持股與投資論點見 `project/repeatable/finance/tw-stock-holdings/`。

## 未提交的變更

無。本資料夾已於 2026-08-30 commit 並 push 至 GitHub + NAS（基準 commit `ef5e6c6`）。
