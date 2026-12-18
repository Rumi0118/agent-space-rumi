---
name: project-pokecard
description: "PokeCard 長期專案——Pokemon TCG Pocket SikuliX 點擊腳本（PokeCard.py）的修改與維護。只管腳本層；排程層見 project-game-scheduler。"
metadata:
  type: project
---

# PokeCard（長期專案）— 導覽索引

> **建立日期**：2026-09-03
> **狀態**：active，manual-only 觸發（非每日自動排程，tray 手動點擊 / queue）
> **目的**：協助修改與維護 `PokeCard.py` 這支遊戲點擊腳本

---

## 這個專案管什麼

| | |
|---|---|
| **管** | `PokeCard.sikuli/PokeCard.py` 的邏輯、圖片資源、`.skl` 打包部署、PokeCard 自身的 log 健康度 |
| **不管** | `game-scheduler.ps1` 的觸發規則／semaphore／log 同步封存 → `../game-scheduler/` |
| **不管** | Nikke.py → `../nikke/`；GF2.py → `../gf2/`；common.py 通則 → `llm-wiki/wiki/game-automation-system.md`（背景/事故史）＋ `commands/game-shared-change-guard.md`（協作流程） |

`common.py` 只在「PokeCard 用到的部分」範圍內處理；要改 `common.py` 本體 = 跨專案（會同時影響 Nikke / GF2 / GF），先照 `commands/game-shared-change-guard.md` 走協作檢查再談。

---

## 檔案地圖

| 檔案 | 內容 | 什麼時候讀 |
|---|---|---|
| `INDEX.md`（本頁） | 導覽索引 | 第一次接觸這個專案 |
| `requirements-raw.md` | 使用者原始需求 verbatim | 需要確認「他到底要什麼」 |
| `agent/AGENT.md` | **新 session 進入點**：讀取順序 + 硬性規則 | **每個新 session 第一份讀** |
| `agent/PROJECT.md` | 專案規格：狀態機、已知 bug pattern、部署流程 | 動手改碼前 |
| `runtime/RESUME.md` | **index**：已完成/待辦索引表（2026-09-17起改採此格式） | 接手續做，第一個看 |
| `items/done-*.md` / `items/todo-*.md` | 個別項目的濃縮敘事 | 從 `RESUME.md` 索引連結進來 |
| `runtime/PROCESS_LOG.md` | 逐 session 紀錄（**2026-09-17起凍結，不再新增**） | 回溯 2026-09-17 前「上次為什麼這樣決定」 |

**讀取順序**：`agent/AGENT.md` → `runtime/RESUME.md`（index）→ 需要時才展開對應 `items/*.md` 或 `agent/PROJECT.md`。

---

## 真相優先序

| 序 | 來源 | 可信度 |
|---|---|---|
| 0 | `D:\...\Sikulix-new\PokeCard.sikuli\PokeCard.py` 源碼 | **唯一權威**。文件與它不符 = 文件錯 |
| 1 | 本專案 `agent/PROJECT.md` | 以源碼校對過（2026-09-03） |
| 2 | `llm-wiki/wiki/game-automation-system.md` | PokeCard 章節大致可信，**但「2026-08-22 stuck_count 修復」條目與源碼不符（源碼查無此字），該條目文件錯** |
| 3 | `Skill("game-sikulix-index")` | 索引與路徑可用；未逐項校對過 PokeCard 專屬細節 |
