# Backup Maintain — INDEX

> **持續專案**：追蹤 workflow-backup repo 自身雙遠端備份機制（GitHub origin + NAS）的**現況與未決問題**——誰落後、為什麼、什麼時候該修。
> 骨架建立 2026-09-09｜狀態 active

## 這個資料夾怎麼讀

| 檔案 | 放什麼 | 什麼時候讀 |
|---|---|---|
| `INDEX.md` | 本頁，導覽 | 第一次接觸本專案 |
| `requirements-raw.md` | 使用者原始需求（verbatim，不改寫） | 需求有歧義時回頭查原話 |
| `agent/AGENT.md` | **新 session 進入點**，含紅線 | 每個新 session 的第一份 |
| `agent/PROJECT.md` | 專案規格 / 基準資料（備份機制本身） | 要回答或動手前 |
| `runtime/RESUME.md` | **最權威的進度／下一步** | 想知道「NAS 現在落後多少、要不要修」 |
| `runtime/PROCESS_LOG.md` | 逐 session 紀錄（append-only） | 追溯某次落後/修復是怎麼發生的 |

## 讀取順序

```
新 session 開場   → agent/AGENT.md → runtime/RESUME.md
要動手改東西     → agent/PROJECT.md（機制本身）＋ claude-backup SKILL（怎麼做）
收尾             → 更新 runtime/RESUME.md + append runtime/PROCESS_LOG.md
```

## 跟 `claude-backup` SKILL 的分工

- **`claude-backup` SKILL**：怎麼做——push/pull 流程、NAS lock 協議、初始設置 SOP。純能力/做法，不記狀態。
- **本專案（backup-maintain）**：現在是什麼狀況——origin/nas 是否同步、卡在哪、為什麼卡、下一步誰來處理。

動手修復時照 SKILL 的流程做；做完/卡住時回來這裡更新狀態。

## 真相優先序

```
git fetch 後現場查證（git log / git rev-list 落差數）   ← 最高
  > runtime/RESUME.md（上次記錄的落後狀態，可能已過時）
  > runtime/PROCESS_LOG.md 的歷史事件
```

**任何回報「NAS 落後幾個 commit」之前，一律重新 `git fetch origin && git fetch nas` 現場算，不要沿用 RESUME.md 裡的舊數字**——多 session 環境下這個數字變動很快。
