---
name: project-repeatable-creditcard-statement-sync
description: "信用卡/存款帳戶記帳可重複執行專案：每月處理 R:\CreditCard 帳單、寫入 Google Sheet「Rumi財務.xlsx」，能力全部來自 skills/creditcard-statement-sync"
metadata:
  type: project
---

## 適用範圍/觸發條件

使用者要求「處理信用卡帳單」「幫我記帳」「新增下個月分頁」「核對繳款」時，這是**執行記錄**與**當月狀態**的存放處；實際能怎麼做、流程細節，一律以 `skills/creditcard-statement-sync/SKILL.md` 為準。

## 基準資料（指標，不是複本）

本專案**不複製** SKILL.md 的完整流程說明，避免兩處維護、內容漂移。以下只記「去哪裡查」：

| 要查什麼 | 去哪裡 |
|---|---|
| 完整流程 9 步驟、分類判斷準則、蝦皮特例 | `skills/creditcard-statement-sync/SKILL.md` §「完整流程（信用卡帳單匯入）」 |
| 網銀讀取流程（玉山） | 同上 §「網銀讀取流程」 |
| 繳款核對流程 + 對角儲存格對照表 | 同上 §「信用卡繳款核對流程」 |
| 已知地雷（Poppler 版本、PowerShell 陣列陷阱等） | 同上 §「已知地雷」 |
| 依賴清單（Sheet URL、腳本路徑、密碼檔） | 同上 §「依賴」 |

**帳單資料夾**：`R:\CreditCard\`（本機掛載，非 UNC；2026-09-01 已查證確認，見 `requirements-raw.md`）。實際存放內容混雜信用卡帳單與非信用卡 PDF（保單、送金單等），每次處理前需先核對哪些檔案屬於信用卡帳單。

**Google Sheet**：`Rumi財務.xlsx` — https://docs.google.com/spreadsheets/d/1eYFb4H6FRMNcNSRGZteOsHb_w4AIIAejMdPnvBVA0To/

**腳本**：`C:\ClaudeCode\work-script\creditcard-statement-sync\creditcard-sync.ps1`

## 本專案記什麼（跟 SKILL 的分工）

- SKILL = 能力定義（怎麼做、有哪些坑）
- 本專案 = 執行狀態（哪個月做到哪、有哪些待複查/待決定項目、每次跑完的摘要）
- 逐次執行紀錄見 `runtime/PROCESS_LOG.md`；當下最新狀態見 `runtime/RESUME.md`

## 邊界與禁止事項

- 不重複維護 SKILL.md 已有的流程細節，只放指標；SKILL.md 更新後本檔不需要跟著動。
- 不假設某個月份已完成處理，除非 `runtime/RESUME.md` 或 Sheet 實際內容證實。
