# Spotify 歌單整理 — INDEX

> **持續專案**：協助整理使用者 Spotify 帳號裡的歌單。
> 骨架建立 2026-09-09｜狀態 active（骨架剛建立，尚無實際整理內容）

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

## 跟 free-game 的關係

同一個新設 `entertainment` 領域下還有 [`free-game`](../free-game/)（免費遊戲領取提醒，另一個 session 建立中）。兩者是**互不相關的獨立專案**，只是同屬「娛樂」領域分組，沒有共用資料或分工邊界需要記錄。
