# /game-fix 開頭先跑 /game-log-review，抓最新狀況再進行

- 狀態：todo（2026-12-11 使用者要求，存成 item）
- 建立：2026-12-11

## 使用者原話（2026-12-11）
> 幫我把 /game-fix 開頭加一個/game-log-review,先抓最新狀況再進行，存成item

## 要做的事
`/game-fix <project>` 動手前，第一步先對同一專案跑 `/game-log-review <project>`，取得最新 log 狀況後再往下走（盤點、排序、修）。

## 落地時要核對的點（待處理，未改 SKILL）
- 要改的地方：skill `game-fix` 的流程表（`skills/game-fix/SKILL.md`「流程」）與 `--all` 模式階段 A；SKILL 改動需使用者許可，所以先存 item，等下一次 `/game-fix` 時由使用者確認再寫入。
- 與 game-log-review 規則 4 的關係：review 只做 review（查 log、記錄、提構想），不修程式。接在 game-fix 開頭時，review 段只產出狀況，修的部分仍由 game-fix 流程執行。
- game-log-review 規則 7：每次 review 要記錄跑的時間到該專案「改善效率」item；開頭接入後這一步也照做。
- `/game-fix --all` 階段 A 已要求「看 log 現在還有沒有發生」；接入後要決定是取代該步，還是階段 A 沿用 review 結果，避免重複查 log。

## 狀態
2026-12-11 已改 SKILL 流程表第 1 列（見下方「處理」）；原「尚未修改」已過期。

## 2026-12-11 處理（`/game-fix --all game-fix`）
- 使用者 AskUserQuestion「寫進去（建議）」。已改：`skills/game-fix/SKILL.md` 流程表第 1 列（開頭先跑 `/game-log-review <project>`，`--all` 階段 A 沿用結果）、`SPEC-game-fix.md` §3。
- 與 review 規則 4（只 review 不改碼）、規則 7（記錄時間）不衝突，引用不改寫。
- simply-check：第 1 輪 no（無出處的「階段 A 沿用結果」已刪），複驗 yes。實際行為待下一次 `/game-fix` 觀察：開頭有沒有先跑 review。

## 2026-12-13 結案
- 完成條件＝規則在位：SKILL 流程表第 1 列已寫「開頭先跑 /game-log-review」。
