# Gmail Filter Rules — INDEX

> **長期專案**：整理 Gmail 郵件，主要做法是整理 Gmail 的「篩選器（Filter）規則」。
> 骨架建立 2026-11-18 ｜ 狀態 active（已唯讀盤點並備份，尚未改動 Gmail，見 `runtime/RESUME.md`）

## 這個資料夾怎麼讀

| 檔案 | 放什麼 | 什麼時候讀 |
|---|---|---|
| `INDEX.md` | 本頁，導覽 | 第一次接觸本專案 |
| `requirements-raw.md` | 使用者原始需求（verbatim，不改寫） | 需求有歧義時回頭查原話 |
| `agent/AGENT.md` | **新 session 進入點**，含紅線 | 每個新 session 的第一份 |
| `agent/PROJECT.md` | 專案規格 / 基準資料 | 要回答或動手前 |
| `runtime/RESUME.md` | **最權威的進度／下一步** | 想知道「現在做到哪、接下來做什麼」 |
| `runtime/PROCESS_LOG.md` | 逐 session 紀錄（append-only） | 追溯某個決定是哪次做的 |
| `runtime/AUDIT_20261201.md` | 篩選器唯讀盤點 F1–F12 + 收件匣/00.unread 現況 | 要決定改哪些規則時 |
| `items/todo-*.md` | 待辦，一件一檔，完成改名 `done-`（共 6 件） | 要知道接下來做什麼時 |
| `runtime/backups/` | 改動前匯出的篩選器 XML | 要還原或比對時 |

## 讀取順序

```
新 session 開場   → agent/AGENT.md → runtime/RESUME.md
要動手改東西     → agent/PROJECT.md
收尾             → 更新 runtime/RESUME.md + append runtime/PROCESS_LOG.md
```
