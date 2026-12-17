# SPEC — game-fix 專案總覽

> 本檔只放兩個指令共通的內容（目的、管轄、檔案地圖、維護慣例）。各指令自己的規則不寫在這裡：
> - `/game-fix` → `SPEC-game-fix.md`
> - `/game-log-review` → `SPEC-game-log-review.md`
> 整理日期：2026-11-22。真相優先序：使用者原話（`skills/game-fix/history/requirements-raw.md`、本專案 `USER-PROMPT.md`）＞ 各指令檔本體 ＞ SPEC。

## 1. 目的與管轄

- **主要目的**（使用者 2026-11-22）：「這個專案的主要目的是維護 /game-fix 這個指令和內容／把一些狀況都記錄在這個專案／保持 SKILL 和 slash command 的精準和乾淨」
- **管轄**：`/game-fix` 與 `/game-log-review`（使用者：「另外也幫我把 /game-log-review 也併到 game-fix 專案的管轄內」）。
- **兩指令分工（一句話）**：查 log、記錄、提構想 → `/game-log-review`；修改程式碼 → `/game-fix`。

## 2. 檔案地圖

| 內容 | 位置 |
|---|---|
| 指令檔 | `~/.claude/commands/game-fix.md`、`game-log-review.md`（workflow-backup `commands/` 為備份來源） |
| `/game-fix` 的規則、流程、`--all` | `skills/game-fix/SKILL.md` |
| `/game-fix` 的 SOP／方法論 | `skills/game-fix/references/*.md` |
| 使用者原話與裁示歷史 | `skills/game-fix/history/requirements-raw.md`、`CHANGELOG.md` |
| 專案記錄 | 本目錄：`README.md`、`STATE.md`、`USER-PROMPT.md`、`agent/AGENT.md`、`items/`、`runtime/` |
| 規格 | 本目錄：`SPEC.md`（本檔）、`SPEC-game-fix.md`、`SPEC-game-log-review.md` |

## 3. 共通維護慣例（`agent/AGENT.md`）

- 改規則前先讀 requirements-raw.md：沒有使用者原話的限制不新增。
- 先自己擬出能過 simply-check 的做法；確實需要裁示才 `AskUserQuestion`，一次一條、口語化（使用者 2026-11-22：「你先擬出可以通過 simply-check 的方法，需要裁示再口語化 ASK 問我」）。不要對同一段重複問。
- 單一遊戲的規則 → 該遊戲專案 `USER-PROMPT.md`，從 game-fix 刪除。
- 不談 git／commit。
- 修改後要通過 `/simply-check` 才算完成（使用者 2026-11-22）；`/game-fix` 的逐項完成檢查見 `SPEC-game-fix.md` 第 4 節。
