---
name: project-gf2
description: "GF2 長期專案——少女前線2追放 SikuliX 點擊腳本（GF2.py）的修改與維護。只管腳本層；排程層見 project-game-scheduler。"
metadata:
  type: project
---

# GF2（長期專案）— 導覽索引

> **建立日期**：2026-08-28
> **狀態**：active，24hr 常駐運作中
> **目的**：協助修改與維護 `GF2.py` 這支遊戲點擊腳本

---

## 這個專案管什麼

| | |
|---|---|
| **管** | `GF2.sikuli/GF2.py` 的邏輯、圖片資源、`.skl` 打包部署、GF2 自身的 log 健康度 |
| **不管** | `game-scheduler.ps1` 的觸發規則／semaphore／log 同步封存 → `../game-scheduler.md` |
| **不管** | Nikke.py / PokeCard.py / common.py 的通則 → `llm-wiki/wiki/game-automation-system.md`（背景/事故史）＋ `commands/game-shared-change-guard.md`（協作流程） |

`common.py` 只在「GF2 用到的部分」範圍內處理；要改 `common.py` 本體 = 跨專案，先照 `commands/game-shared-change-guard.md` 走協作檢查再談。

---

## 檔案地圖

| 檔案 | 內容 | 什麼時候讀 |
|---|---|---|
| `INDEX.md`（本頁） | 導覽索引 | 第一次接觸這個專案 |
| `requirements-raw.md` | 使用者原始需求 verbatim | 需要確認「他到底要什麼」 |
| `agent/AGENT.md` | **新 session 進入點**：讀取順序 + 硬性規則 | **每個新 session 第一份讀** |
| `agent/PROJECT.md` | 專案規格：事實表、CODE INDEX、部署流程、關聯資產 | 動手改碼前 |
| `runtime/RESUME.md` | **最權威的進度／下一步** | 接手續做 |
| `runtime/PROCESS_LOG.md` | 逐 session 紀錄 | 回溯「上次為什麼這樣決定」 |

**讀取順序**：`agent/AGENT.md` → `runtime/RESUME.md` → 需要時才 `agent/PROJECT.md`。

---

## 真相優先序

| 序 | 來源 | 可信度 |
|---|---|---|
| 0 | `D:\...\Sikulix-new\GF2.sikuli\GF2.py` 源碼 | **唯一權威**。文件與它不符 = 文件錯 |
| 1 | 本專案 `agent/PROJECT.md` | 以源碼校對過（2026-08-28） |
| 2 | `llm-wiki/wiki/game-automation-system.md` | 全系統敘事，GF2 條目部分過期 |
| 3 | `skills/_inbox/game-sikulix-gf2/SKILL.md` | **CODE INDEX 已全面過期，勿用**（見 RESUME F1） |
