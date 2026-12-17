# Creditcard Statement Sync — INDEX

> **可重複執行專案**：每月信用卡/存款帳戶帳單記帳，能力來自 `skills/creditcard-statement-sync`。
> 骨架建立 2026-09-01 ｜ 狀態 active

## 這個資料夾怎麼讀

| 檔案 | 放什麼 | 什麼時候讀 |
|---|---|---|
| `INDEX.md` | 本頁，導覽 | 第一次接觸本專案 |
| `requirements-raw.md` | 使用者原始需求（verbatim，不改寫） | 需求有歧義時回頭查原話 |
| `agent/AGENT.md` | **新 session 進入點**，含紅線 | 每個新 session 的第一份 |
| `agent/PROJECT.md` | 專案規格 / 基準資料（指標，不複製 SKILL 內容） | 要回答或動手前 |
| `runtime/RESUME.md` | **最權威的進度／下一步** | 想知道「現在做到哪、接下來做什麼」 |
| `runtime/PROCESS_LOG.md` | 逐 session 紀錄（append-only） | 追溯某個決定是哪次做的 |

## 讀取順序

```
新 session 開場   → agent/AGENT.md → runtime/RESUME.md
要動手改東西     → agent/PROJECT.md → skills/creditcard-statement-sync/SKILL.md
收尾             → 更新 runtime/RESUME.md + append runtime/PROCESS_LOG.md
```

## 真相優先序

```
使用者當下回報 / R:\CreditCard 實際檔案 / Google Sheet 實際內容   ← 最高
  > skills/creditcard-statement-sync/SKILL.md（流程權威）
  > agent/PROJECT.md
  > runtime/PROCESS_LOG.md 歷史紀錄
```
