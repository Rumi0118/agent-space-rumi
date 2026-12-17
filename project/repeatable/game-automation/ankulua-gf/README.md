---
kind: project
name: project-ankulua-gf
description: "ankulua-gf 長期專案——舊版少女前線（GirlsFrontline）在本機夜神模擬器(Nox)上以 Ankulua Lua 腳本跑日常的修改與維護。只管 Lua 腳本層；排程層見 ../game-scheduler，SikuliX 版 GF2 見 ../gf2。"
---

# 目標

- 協助修改與維護 `D:\Dropbox\ImageShare\Dropbox\Game\Ankulua\GirlsFrontline\*.lua`（含入口 `Auto1.lua`、共用 `GeneralFunction.lua`）——邏輯、`image/` 樣板圖、log 健康度
- 持續追蹤 `0AutoLog\GirlsFrontline_<Mon>_<DD>.txt` 浮現的異常，逐項查根因、決定 fix/accept/defer
- **不管**：`game-scheduler.ps1`（→ `../game-scheduler/`）；GF2.py（→ `../gf2/`，那是 SikuliX 版「少女前線2：追放」，與本專案**不同遊戲不同引擎**）；Nikke／PokeCard；`RebootV4.py` 的 Nox 重啟能力（Lua 內無 `restartNox()`，在外層）

# 命名注意

- 專案名 `ankulua-gf` = Ankulua 引擎 + GF（舊版 GirlsFrontline）。log／`common.init_paths` 的 `<Project>` 名稱是 `GirlsFrontline`，不是 `ankulua-gf`。
- 排程器把「Ankulua」當一款遊戲項目，每 5 分鐘觸發、Hidden 視窗、遇鎖 skip（見 `../game-scheduler/agent/PROJECT.md`）。

# 真相優先序（衝突時的裁決依據）

| 序 | 來源 | 可信度 |
|---|---|---|
| 0 | `D:\...\Game\Ankulua\GirlsFrontline\*.lua` 源碼 ＋ 當日 log | **唯一權威** |
| 1 | 本專案 `agent/PROJECT.md`（CODE INDEX，2026-10-01 以源碼 grep 校對） | 函式行號會漂移，以 grep 為準 |
| 2 | `llm-wiki/wiki/game-automation-system.md`「Ankulua 系統」段 | 只有 4 行，且「不再更新」已與 live 不符（見 STATE.md） |
| 3 | `skills/game-sikulix-index/SKILL.md` | 僅一行帶過，不展開 |

# 檔案結構

見 [STATE.md](STATE.md) 的「檔案結構」表。
