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

## 舊 plans 與 TODO.md 轉入（2026-12-19）

舊備份 repo 的 `plans/` 與 `TODO.md` 依內容性質分到本專案。plan 的完成狀態只認 plan 內的 `status` 記錄：全 GREEN 或帶 `(done)` 才放 `archive/`；有 RED 或沒有 status 記錄的放 `items/`，備註欄寫明。證據檔放 `runtime/plan-evidence/<名稱>/`，圖片與超過 1 MB 的檔案沒有帶入。

| item | 內容 | 備註 |
|---|---|---|
| [items/todo-spotify-dedupe-a.md](items/todo-spotify-dedupe-a.md) | 舊 plan：spotify-dedupe-a | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-spotify-distribute-wenqing-oldstyle-acoustic.md](items/todo-spotify-distribute-wenqing-oldstyle-acoustic.md) | 舊 plan：spotify-distribute-wenqing-oldstyle-acoustic | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-spotify-merge-anime-jpn.md](items/todo-spotify-merge-anime-jpn.md) | 舊 plan：spotify-merge-anime-jpn | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-spotify-merge-mandarin.md](items/todo-spotify-merge-mandarin.md) | 舊 plan：spotify-merge-mandarin | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-spotify-merge-metal-eng.md](items/todo-spotify-merge-metal-eng.md) | 舊 plan：spotify-merge-metal-eng | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-spotify-move-flesh-juicer.md](items/todo-spotify-move-flesh-juicer.md) | 舊 plan：spotify-move-flesh-juicer | plan 內沒有 status 記錄，完成與否待判定 |
| [archive/done-oldtodo-801.md](archive/done-oldtodo-801.md) | 舊 TODO.md： Spotify 歌單分類接續（限流中斷）（2026-09-26） | 已完成 |
