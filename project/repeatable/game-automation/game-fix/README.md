---
kind: project
name: project-game-fix
description: "game-fix SKILL（修正 Nikke/GF2/PokeCard 函式的標準流程）本身的長期維護專案——references 規則清理、simply-check 通過、使用者裁示記錄。只管 SKILL 文件層；各遊戲腳本見 ../nikke ../gf2 ../pokecard。"
---

# 目標

- **主要目的**：維護 `/game-fix` 與 `/game-log-review` 兩個指令（`~/.claude/commands/game-fix.md`、`game-log-review.md`）和它們的內容；把各種狀況都記錄在這個專案；保持 SKILL 和 slash command 精準、乾淨（2026-11-22 使用者：「這個專案的主要目的是維護 /game-fix 這個指令和內容／把一些狀況都記錄在這個專案／保持 SKILL 和 slash command 的精準和乾淨」「另外也幫我把 /game-log-review 也併到 game-fix 專案的管轄內」）。
- 維護 `~/.claude/skills/game-fix`（＝ `workflow-backup\skills\game-fix`，兩者為同一目錄）：SKILL.md、references/、history/、CHANGELOG.md。
- 讓 game-fix 通過 `/simply-check`：每條限制都能指到使用者原話（出處只在 game-fix 確認，使用者 2026-11-22：「分散在其他各專案的不算數」）。
- 屬於某款遊戲的規則，記到該遊戲專案（`../nikke`、`../gf2`、`../pokecard`），不留在 game-fix。
- **不管**：遊戲腳本本身、排程器。

# 真相優先序

| 序 | 來源 |
|---|---|
| 0 | `skills/game-fix/history/requirements-raw.md`（使用者原話與逐條裁示） |
| 1 | `skills/game-fix/SKILL.md`、`references/*.md`（現行規則） |
| 2 | 本專案 STATE／items（進度與待辦） |
