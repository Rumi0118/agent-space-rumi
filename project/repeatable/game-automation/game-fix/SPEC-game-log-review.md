# SPEC — /game-log-review 規格

> 用途：讓人一次看懂 `/game-log-review` 現在規定了什麼、出處在哪，方便校對。
> 整理日期：2026-11-24。依據 `commands/game-log-review.md`（9 條規則）。
> 管轄：使用者 2026-11-22「另外也幫我把 /game-log-review 也併到 game-fix 專案的管轄內」；「另外game-log-review也要存SPEC」。
> 範圍：只寫 `/game-log-review`。`/game-fix` 規則見 `SPEC-game-fix.md`；專案目的、檔案地圖見 `SPEC.md`。

## 1. 目的

例行 log 檢查：查 log、記錄、提構想；程式碼修改走 `/game-fix`。

觸發：`/game-log-review <project>`。`gf`、`ankulua` 指 `ankulua-gf`；`gf2` 指 GF2（與 `/game-fix` 同一套；requirements-raw.md 2026-12-04～05「Ankulua 納入」節）。

舊版的蒐集 log、對照 item、寫回 STATE／PROCESS_LOG 等細步驟因無使用者原話，已移出指令，原文留在 `runtime/LOG_REVIEW_PROCEDURE.md`（agent 整理，非使用者原話，不屬指令）。

## 2. 規則與出處（皆在 `skills/game-fix/history/requirements-raw.md`）

| # | 規則 | 出處行 |
|---|---|---|
| 1 | 不影響每天排程進行 | 242 |
| 2 | 不說「已修復」，除非 live 實跑看到確認事件 | 232（使用者對 game-fix 規則 7：「是我要求的，保留」） |
| 3 | 多個症狀分開記成獨立 item | 516、522 |
| 4 | review 只做 review：查 log、記錄、提構想；不修改程式碼、不跑遊戲腳本，要修走 `/game-fix`；review 中使用者回答了提問，只記進 item，不執行 | 544；2026-12-04「review 變成 fix」節 |
| 5 | 給方案或建議前先載入 skill `game-fix`（含連到 `/initiative`） | 542 |
| 6 | 給修法或方案時依 skill `simply-check` 的標準自檢 | 546、550（範圍「修法或方案」同 SKILL.md 規則 15 的脈絡） |
| 7 | 每次 review 都記錄跑的時間，記在該專案改善效率的 item | 558 |
| 8 | 掃描到歸屬其他專案的 item，搬到負責專案的 `items/` | 2026-12-01，requirements-raw.md 581-582 |
| 9 | 專案有 `agent/LOG-COMPLETION-MARKERS.md` 時依該表逐日核對完成標記 | 2026-11-22「做成 Game-log-review 會發現有問題的設計」（nikke `items/todo-pvprookie-enter-arena-wait-failed-1122.md`）；2026-12-03 裁示（nikke `items/todo-log-review-key-function-completion-check.md`） |

## 3. 校對方式

用 `/simply-check`。
