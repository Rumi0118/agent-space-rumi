# AGENT — game-fix 專案

1. 改 game-fix 規則前先讀 `skills/game-fix/history/requirements-raw.md`：沒有使用者原話的限制不新增。
2. 處理規則時先自己擬出能通過 simply-check 的做法（每條限制指到使用者原話、不加自創細節）；確實需要使用者裁示才用 AskUserQuestion 口語詢問，一次一條；答案記進 requirements-raw.md（含原話）。（使用者 2026-11-22：「你先擬出可以通過 simply-check 的方法，需要裁示再口語化 ASK 問我」）
3. 屬於單一遊戲的規則 → 記到該遊戲專案的 USER-PROMPT.md，從 game-fix 刪除（使用者 2026-11-22）；使用者說「記在遊戲專案」「刪掉」的，不要在 game-fix 再出現，刪除時同檔其他處的重複敘述要一併找。
4. game-fix 修改過後還需要通過 `/simply-check` 才能算完成（使用者 2026-11-22：「Game-fix修改過後還需要通過 /simply-check 才能算完成」）。全部處理完用 [[simply-check]] 的 `/simply-check game-fix` 重跑，出處只在 game-fix 確認（使用者 2026-11-22：「原話應該存在 game-fix／只在 game-fix 確認／分散在其他各專案的不算數」）。
