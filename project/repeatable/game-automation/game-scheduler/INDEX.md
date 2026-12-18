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

## 舊 plans 與 TODO.md 轉入（2026-12-19）

舊備份 repo 的 `plans/` 與 `TODO.md` 依內容性質分到本專案。plan 的完成狀態只認 plan 內的 `status` 記錄：全 GREEN 或帶 `(done)` 才放 `archive/`；有 RED 或沒有 status 記錄的放 `items/`，備註欄寫明。證據檔放 `runtime/plan-evidence/<名稱>/`，圖片與超過 1 MB 的檔案沒有帶入。

| item | 內容 | 備註 |
|---|---|---|
| [items/todo-dropbox-game-bridge-changelog-align.md](items/todo-dropbox-game-bridge-changelog-align.md) | 舊 plan：dropbox-game-bridge-changelog-align | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-dropbox-game-bridge-readme-align.md](items/todo-dropbox-game-bridge-readme-align.md) | 舊 plan：dropbox-game-bridge-readme-align | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-game-scheduler-freeze-detection.md](items/todo-game-scheduler-freeze-detection.md) | 舊 plan：game-scheduler-freeze-detection | plan 內有 RED outcome，未完成 |
| [items/todo-game-scheduler-junction-single-copy.md](items/todo-game-scheduler-junction-single-copy.md) | 舊 plan：game-scheduler-junction-single-copy | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-game-scheduler-lock-hold-cap.md](items/todo-game-scheduler-lock-hold-cap.md) | 舊 plan：game-scheduler-lock-hold-cap | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-game-scheduler-project-init.md](items/todo-game-scheduler-project-init.md) | 舊 plan：game-scheduler-project-init | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-game-scheduler-version-divergence-sync.md](items/todo-game-scheduler-version-divergence-sync.md) | 舊 plan：game-scheduler-version-divergence-sync | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-game-wiki-scheduler-queue-claims-stale.md](items/todo-game-wiki-scheduler-queue-claims-stale.md) | 舊 plan：game-wiki-scheduler-queue-claims-stale | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-scheduler-paused-overnight-close.md](items/todo-scheduler-paused-overnight-close.md) | 舊 plan：scheduler-paused-overnight-close | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-todo-dropbox-bridge-stale-items.md](items/todo-todo-dropbox-bridge-stale-items.md) | 舊 plan：todo-dropbox-bridge-stale-items | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-game-scheduler-docs-update-20260816.md](items/todo-game-scheduler-docs-update-20260816.md) | 舊 plan：game-scheduler-docs-update-20260816 | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-movelog-integration-plan.md](items/todo-movelog-integration-plan.md) | 舊 plan：movelog-integration-plan | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-oldtodo-27.md](items/todo-oldtodo-27.md) | 舊 TODO.md： SikuliX 啟動 BAT 的 Done echo 作用不如預期且 LOG 位置需� | 待辦 |
| [archive/done-oldtodo-49.md](archive/done-oldtodo-49.md) | 舊 TODO.md： RebootV4 排程責任拆分（主計畫） | 已完成 |
| [archive/done-oldtodo-57.md](archive/done-oldtodo-57.md) | 舊 TODO.md： RebootV4 縮減（移除已拆出邏輯，依賴 #1~4 穩定 1 週後 | 已完成 |
| [items/todo-oldtodo-150.md](items/todo-oldtodo-150.md) | 舊 TODO.md： Semaphore卡死缺乏自動釋放機制 | 待辦 |
| [items/todo-oldtodo-201.md](items/todo-oldtodo-201.md) | 舊 TODO.md： NAS舊Game Log依分類自動壓縮（家用機負責）：<NAS-SMB> | 待辦 |
| [items/todo-oldtodo-230.md](items/todo-oldtodo-230.md) | 舊 TODO.md： 驗證 2604-06.exe SFX 雙擊解壓縮  | 待辦 |
| [items/todo-oldtodo-234.md](items/todo-oldtodo-234.md) | 舊 TODO.md： 確認 Q3 自動壓縮觸發（2026-10-01）  | 待辦 |
| [items/todo-oldtodo-242.md](items/todo-oldtodo-242.md) | 舊 TODO.md： 手動刪除 D:DropboxRealSync  | 待辦 |
| [archive/done-oldtodo-247.md](archive/done-oldtodo-247.md) | 舊 TODO.md： dropbox-game-bridge README.md 對齊現況（已完成 2026-10-14：c | 已完成 |
| [archive/done-oldtodo-255.md](archive/done-oldtodo-255.md) | 舊 TODO.md： dropbox-game-bridge CHANGELOG.md 補 v1.3.0（已完成 2026-10-14： | 已完成 |
| [items/todo-oldtodo-267.md](items/todo-oldtodo-267.md) | 舊 TODO.md： game-scheduler 運行中是舊碼，需重跑 deploy.ps1  | 待辦 |
| [items/todo-oldtodo-274.md](items/todo-oldtodo-274.md) | 舊 TODO.md： game-sync log 每日 227MB，輪替有效但產出量過大  | 待辦 |
