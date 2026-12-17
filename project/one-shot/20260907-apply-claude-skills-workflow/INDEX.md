# Apply claude-skills Workflow — INDEX

> **一次性專案（進行中）**：把 `R:\claude-skills`（Synology SNQ 團隊共用倉庫）的運作模式套用到 `workflow-backup`（個人倉庫），聚焦四個具體差異點，優先移植 `02-project` + `project-run.md` 的 Contract-QA 執行方法論，再用該方法論逐項完成其餘差異。
> 骨架建立 2026-09-07 ｜ 狀態：資訊蒐集完成，待辦已拆分，尚未開始執行

## 這個資料夾怎麼讀

| 檔案 | 放什麼 | 什麼時候讀 |
|---|---|---|
| `INDEX.md` | 本頁，導覽 | 第一次接觸本專案 |
| `requirements-raw.md` | 使用者原始需求（verbatim，不改寫） | 需求有歧義時回頭查原話 |
| `agent/AGENT.md` | **新 session 進入點**，含紅線 | 每個新 session 的第一份 |
| `agent/PROJECT.md` | 專案規格 / 基準資料（兩邊倉庫的結構比對） | 要回答或動手前 |
| `runtime/RESUME.md` | **最權威的進度／下一步**（含 4 個獨立待辦項拆分） | 想知道「現在做到哪、接下來做什麼」 |
| `runtime/PROCESS_LOG.md` | 逐 session 紀錄（append-only） | 追溯某個決定是哪次做的 |

## 讀取順序

```
新 session 開場   → agent/AGENT.md → runtime/RESUME.md
要動手改東西     → agent/PROJECT.md（兩邊結構對照表）
挑一個待辦執行   → runtime/RESUME.md 的待辦清單，依 CONTRACT.md 開 plans/<name>/
收尾             → 更新 runtime/RESUME.md + append runtime/PROCESS_LOG.md
```

## 真相優先序

```
R:\claude-skills 的即時檔案內容（live）     ← 最高，本專案任何比對結論若與現況不符，以現場重讀為準
  > agent/PROJECT.md（2026-09-07 盤點時的快照）
  > runtime/PROCESS_LOG.md 的歷史判斷
```
