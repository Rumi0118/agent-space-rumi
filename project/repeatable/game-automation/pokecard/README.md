---
kind: project
name: project-pokecard
description: "PokeCard 長期專案——Pokemon TCG Pocket SikuliX 點擊腳本（PokeCard.py）的修改與維護。只管腳本層；排程層見 project/repeatable/game-automation/game-scheduler。"
---

# 目標

- 協助修改與維護 `PokeCard.sikuli/PokeCard.py` 這支遊戲點擊腳本——邏輯、圖片資源、`.skl`（實際是folder mode，不打包）部署、PokeCard 自身的 log 健康度
- manual-only 觸發（非每日自動排程，tray 手動點擊 / queue），這點跟 Nikke/GF2 的24hr常駐排程不同
- 持續追蹤每日任務收取鏈路（friend_click→daily_get→daily_reward→mail_receive）的卡點，逐項查根因、決定fix/accept/defer，直到「兩個帳號都確認收取成功」這個使用者原始總目標達成
- **不管**：`game-scheduler.ps1` 的觸發規則／semaphore／log 同步封存（→ `../game-scheduler/`）；Nikke.py（→ `../nikke/`）；GF2.py（→ `../gf2/`）；`common.py` 通則（→ `llm-wiki/wiki/game-automation-system.md` 背景/事故史 ＋ `commands/game-shared-change-guard.md` 協作流程）。`common.py` 本專案只在「PokeCard 用到的部分」範圍內處理，要改 `common.py` 本體＝跨專案，先照 `commands/game-shared-change-guard.md` 走協作檢查

# 真相優先序（衝突時的裁決依據）

| 序 | 來源 | 可信度 |
|---|---|---|
| 0 | `D:\...\Sikulix-new\PokeCard.sikuli\PokeCard.py` 源碼 | **唯一權威**。文件與它不符＝文件錯 |
| 1 | 本專案 `agent/PROJECT.md`（Contract修復索引） | 以源碼校對過（2026-09-03起持續更新） |
| 2 | `llm-wiki/wiki/game-automation-system.md` | PokeCard章節大致可信，**但「2026-08-22 stuck_count修復」條目與源碼不符（源碼查無此字），該條目文件錯** |
| 3 | `Skill("game-sikulix-index")` | 索引與路徑可用；未逐項校對過PokeCard專屬細節 |

# 檔案結構（2026-09-17 起改採此樣式，參考 `asset-maintain/project-running-maintain` 架構）

見 [STATE.md](STATE.md) 的「檔案結構」表。
