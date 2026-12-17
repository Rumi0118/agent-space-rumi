---
kind: project
name: project-nikke
description: "NIKKE 長期專案——勝利女神：妮姬 SikuliX 點擊腳本（Nikke.py）的修改與維護。只管腳本層；排程層見 project/repeatable/game-automation/game-scheduler。"
---

# 目標

- 協助修改與維護 `Nikke.sikuli/Nikke.py` 這支 24hr 常駐 SikuliX 遊戲點擊腳本——邏輯、圖片資源、部署、Nikke 自身的 log 健康度
- 連帶維護 `NikkeCheck.sikuli`（Nikke 專用視覺驗證工具）
- 持續追蹤 log 裡浮現的 fail/異常（`pic_click` wait-Failed、run 未正常結束、遊戲端流程卡死等），逐項查根因、決定 fix/accept/defer，直到收斂
- **不管**：`game-scheduler.ps1` 的觸發規則／semaphore／log 同步封存（→ `../game-scheduler/`）；GF2.py（→ `../gf2/`）；PokeCard.py／`common.py` 通則（→ `llm-wiki/wiki/game-automation-system.md` 背景/事故史 ＋ `commands/game-shared-change-guard.md` 協作流程）。`common.py` 本專案只在「Nikke 用到的部分」範圍內處理，要改 `common.py` 本體＝跨專案，先照 `commands/game-shared-change-guard.md` 走協作檢查

# 真相優先序（衝突時的裁決依據）

| 序 | 來源 | 可信度 |
|---|---|---|
| 0 | `D:\...\Sikulix-new\Nikke.sikuli\Nikke.py` 源碼 | **唯一權威**。文件與它不符＝文件錯 |
| 1 | 本專案 `agent/PROJECT.md`（CODE INDEX） | 以源碼校對過（2026-08-29） |
| 2 | `llm-wiki/wiki/game-automation-system.md` | 全系統敘事＋事故史可信；**引用的 Nikke.py 行號全部偏移，勿直接用** |
| 3 | `Skill("game-sikulix-index")` | 索引與路徑可用；**架構數字已過期勿信**（見 `agent/PROJECT.md` §7） |

**使用者裁決（2026-08-29）**：wiki 與 `game-sikulix-index` SKILL 衝突時，一律以 wiki 為準。

# 檔案結構（2026-09-17 起改採此樣式，參考 `asset-maintain/project-running-maintain` 架構）

見 [STATE.md](STATE.md) 的「檔案結構」表。
