---
kind: project
name: project-gf2
description: "GF2 長期專案——少女前線2追放 SikuliX 點擊腳本（GF2.py）的修改與維護。只管腳本層；排程層見 project/repeatable/game-automation/game-scheduler。"
---

# 目標

- 協助修改與維護 `GF2.sikuli/GF2.py` 這支 24hr 常駐 SikuliX 遊戲點擊腳本——邏輯、圖片資源、資料夾模式部署（`SKL\GF2.bat` 直接跑 `GF2.sikuli`，不打包 `.skl`；2026-10-15 實測）、GF2 自身的 log 健康度
- 持續追蹤 log 裡浮現的 fail/異常（`pic_click` wait-Failed、run 未正常結束、限時活動到期等），逐項查根因、決定 fix/accept/defer，直到收斂
- **不管**：`game-scheduler.ps1` 的觸發規則／semaphore／log 同步封存（→ `../game-scheduler/`）；Nikke.py（→ `../nikke/`）；PokeCard.py／`common.py` 通則（→ `llm-wiki/wiki/game-automation-system.md` 背景/事故史 ＋ `commands/game-shared-change-guard.md` 協作流程）。`common.py` 本專案只在「GF2 用到的部分」範圍內處理，要改 `common.py` 本體＝跨專案，先照 `commands/game-shared-change-guard.md` 走協作檢查

# 真相優先序（衝突時的裁決依據）

| 序 | 來源 | 可信度 |
|---|---|---|
| 0 | `D:\...\Sikulix-new\GF2.sikuli\GF2.py` 源碼 | **唯一權威**。文件與它不符 = 文件錯 |
| 1 | 本專案 `agent/PROJECT.md`（CODE INDEX） | 以源碼校對過（2026-08-28） |
| 2 | `llm-wiki/wiki/game-automation-system.md` | 全系統敘事，GF2 條目部分過期 |
| 3 | `skills/_inbox/game-sikulix-gf2/SKILL.md` | **CODE INDEX 已全面過期，勿用**（見 `items/done-f1-code-index-regenerated.md`） |

# 檔案結構（2026-09-17 起改採此樣式，參考 `asset-maintain/project-running-maintain` 架構）

見 [STATE.md](STATE.md) 的「檔案結構」表。
