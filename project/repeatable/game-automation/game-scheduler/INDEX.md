# Game Scheduler — INDEX

> **長期專案**：遊戲點擊自動化的**排程層**維護。
> 建立 2026-08-28 ｜ 狀態 active（24hr 常駐運作中）

## 這個資料夾怎麼讀

| 檔案 | 放什麼 | 什麼時候讀 |
|---|---|---|
| `INDEX.md` | 本頁，導覽 | 第一次接觸本專案 |
| `requirements-raw.md` | 使用者原始需求（verbatim，不改寫） | 需求有歧義時回頭查原話 |
| `SPEC.md` | **使用者原話規則**（觸發、semaphore、凍結只告警、B10 整併要求）；現況不在內，以源碼為準 | 改行為前／做 B10 整併時 |
| `agent/AGENT.md` | **新 session 進入點** | 每個新 session 的第一份 |
| `agent/PROJECT.md` | 專案規格 + 關聯資產 + 待辦 + 決策 | 要動手改東西前 |
| `runtime/RESUME.md` | **最權威的進度／下一步** | 想知道「現在做到哪、接下來做什麼」 |
| `runtime/PROCESS_LOG.md` | 逐 session 紀錄（append-only） | 追溯某個決定是哪次做的 |

## 讀取順序

```
新 session 開場   → agent/AGENT.md → runtime/RESUME.md
要動排程器源碼   → agent/PROJECT.md §2 §4 §5
排查線上問題     → agent/PROJECT.md §5（排查順序，不可跳步）
收尾             → 更新 runtime/RESUME.md + append runtime/PROCESS_LOG.md
```

## 真相優先序（重要）

```
D:\...\Game\game-scheduler\SKILL.md（源碼本體）   ← 唯一權威
  > agent/PROJECT.md（本專案，已對源碼校對）
  > llm-wiki/wiki/game-automation-system.md
  > skills/game-scheduler-index、skills/game-sikulix-index   ← 已知有 5 處過期，勿直接採信
```

## 本專案不管的事

腳本層（`Nikke.py` / `GF2.py` / `PokeCard.py` / `common.py` 的內容與歷史事故）→ 看
`llm-wiki/wiki/game-automation-system.md`；跨腳本共用資源的協作流程 → 看
`commands/game-shared-change-guard.md`（原 `project/repeatable/game-automation/sikulix-game-automation/` 專案已於 2026-09-09 拆解，內容分散到這兩處）。
本專案只管「什麼時候觸發、怎麼排隊、怎麼同步封存、怎麼部署」。
