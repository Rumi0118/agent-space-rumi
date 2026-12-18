# Home Assistant Maintain — INDEX

> **持續專案**：維運與客製化家中 Home Assistant (HAOS) 實例本身——VM 現況、dashboard 版面調整、裝置整合評估與執行。
> 骨架建立 2026-09-08｜狀態 active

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

## 跟 home-devices 的分工

同一個 `home-assistant` 領域下還有 [`home-devices`](../home-devices/INDEX.md)。分工：

- **本專案（home-assistant-maintain）**：HA 這個系統本身的運作與客製化——VM 狀態、dashboard 版面、裝置整合評估/執行。
- **home-devices**：家用實體裝置規格的單一真相來源（遊戲自動化與 HA 共用）。

本專案提到具體裝置規格時連結過去，不重複記錄。

## 舊 plans 與 TODO.md 轉入（2026-12-19）

舊備份 repo 的 `plans/` 與 `TODO.md` 依內容性質分到本專案。plan 的完成狀態只認 plan 內的 `status` 記錄：全 GREEN 或帶 `(done)` 才放 `archive/`；有 RED 或沒有 status 記錄的放 `items/`，備註欄寫明。證據檔放 `runtime/plan-evidence/<名稱>/`，圖片與超過 1 MB 的檔案沒有帶入。

| item | 內容 | 備註 |
|---|---|---|
| [items/todo-oldtodo-480.md](items/todo-oldtodo-480.md) | 舊 TODO.md： 評估伊萊克斯洗衣機整合進 Home Assistant（家用機）： | 待辦 |
| [items/todo-oldtodo-482.md](items/todo-oldtodo-482.md) | 舊 TODO.md： Home Assistant 主控面板不滿意，需要協助調整（家用機 | 待辦 |
| [items/todo-oldtodo-748.md](items/todo-oldtodo-748.md) | 舊 TODO.md： 通勤天氣 App 延伸到手機/平板（Android APK 或 Home Assist | 待辦 |
