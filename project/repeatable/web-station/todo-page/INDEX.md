# Todo Page — INDEX

> **持續專案**：NAS `\\192.168.14.14\web` 上的待辦頁（網址 `http://192.168.14.14:8001`）。
> 建立 2026-10-28｜狀態 active｜目前階段：**只記錄現況，不修改**
> 上層總綱：[`../overview/`](../overview/INDEX.md)

| 檔案 | 放什麼 | 什麼時候讀 |
|---|---|---|
| `requirements-raw.md` | 使用者原話 | 需求有歧義時 |
| `agent/AGENT.md` | 新 session 進入點＋紅線 | 每個新 session 第一份 |
| `agent/PROJECT.md` | **現況記錄**（實測／推測分開） | 要回答或動手前 |
| `runtime/RESUME.md` | 進度、待確認事項 | 想知道做到哪 |
| `runtime/PROCESS_LOG.md` | 逐 session 紀錄 | 追溯決定 |

## 程式與資料位置

- 線上程式：`\\192.168.14.14\web\todo-app\`（現役）、`\\192.168.14.14\web\ipad-todo-app\`（舊版）。
- 本機：`C:\ClaudeCode\work-script\ipad-todo-app\` 存在（未盤點）；`todo-app` 沒有同名的本機資料夾。

## 舊 plans 與 TODO.md 轉入（2026-12-19）

舊備份 repo 的 `plans/` 與 `TODO.md` 依內容性質分到本專案。plan 的完成狀態只認 plan 內的 `status` 記錄：全 GREEN 或帶 `(done)` 才放 `archive/`；有 RED 或沒有 status 記錄的放 `items/`，備註欄寫明。證據檔放 `runtime/plan-evidence/<名稱>/`，圖片與超過 1 MB 的檔案沒有帶入。

| item | 內容 | 備註 |
|---|---|---|
| [items/todo-ipad2-todo-app-spec.md](items/todo-ipad2-todo-app-spec.md) | 舊 plan：ipad2-todo-app-spec | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-oldtodo-755.md](items/todo-oldtodo-755.md) | 舊 TODO.md： iPad 2 相容型極簡 Todo List 系統（FastAPI+SQLite+Docker，Syn | 待辦 |
