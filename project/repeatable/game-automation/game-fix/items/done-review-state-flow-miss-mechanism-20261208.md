# game-fix 審核：state flow 規則一再漏做，機制要怎麼改（2026-12-08）

**狀態**：待辦（open）——等 game-fix 專案審核做法與處理。SKILL／SPEC 未改。

## 使用者原話
- 2026-12-08（先前）：「如果是 game-fix 漏做再幫我記錄到 game-fix item 修改機制」
- 2026-12-08（GF `/game-fix --all` 提問時的回答）：「做一個item給game-fix專案寫前因後果讓他審核做法跟處理」

## 前因
1. 2026-11-22 使用者要求把步驟改用 state flow；2026-12-01 使用者：「怎麼改game-fix你才會聽話」→ 寫成硬規則 18。
2. 2026-12-06 擬 Nikke 修法時漏掉規則 18（流程表沒有任何一列走到它）→ 使用者裁示「加指向（建議）」→ SKILL 流程表加第 3 列「設計改動時，動到的多步驟函式依規則 18」。
3. 同日 ankulua-gf 的 `GFExitGameNew` 沒轉 state flow 就接進主流程，`GFLivingRoomGo` 只換了部分段落；2026-12-08 使用者問了才查出。
前兩段細節見同資料夾 `todo-fix-plan-omitted-state-flow-rule18-20261206.md`。

## 後果
- 同一條規則使用者提醒了三次（12-01、12-06、12-08）。
- 已接線的函式要再轉一次、再單跑一次（ankulua-gf `items/todo-exitgamenew-livingroomgo-not-state-flow-1208.md`）。

## 成因（agent 自己的說明，不是 log 證據）
- `GFExitGameNew` 是複製舊 `GFExitGame` 再加一個分支，當成小改動，沒判斷它是不是多步驟函式。
- 流程表第 3 列只寫「依規則 18」，做了沒、哪幾支要轉，過程中沒有留下看得到的東西。

## 待審核的做法（agent 的設計，尚未採用）
流程表第 3 列加一句：寫程式前，把本次動到的函式逐支列進該 item，多步驟的寫出 FLOW 狀態表（name／check／action），照表寫；複製舊函式做 `XxxNew` 也算動到。

審核時要回答：
1. 這個形式能不能擋住「當成小改動就沒判斷」。
2. 有沒有更省的做法（例如改寫第 3 列文字、併入 6A 檢查步驟）。
3. 要改 SKILL 的話，使用者許可後才動。

自檢紀錄：simply-check 2026-12-08 yes（使用者 12-06／12-08 原話、規則 18、`/initiative`「在前期把流程做對」）。

## 2026-12-11 處理（`/game-fix --all game-fix`）
- 使用者 AskUserQuestion 回答「加script檢查」（沒採用「逐支列進 item＋FLOW 狀態表」那句）。
- 已做：`work-script/sikulix-flow-check/flow-check.ps1`（與快照比對，列動到的函式、RunFlow 有無；只讀、不設通過門檻）。實測對 Nikke.py 與 `D:\GameKnownGood\Nikke\2026-12-09_0913` 比對可列出 17 支，如 `BuyShopNew` RunFlow=是、`EnterGame` RunFlow=否。SKILL.md 流程表第 3 列指向該腳本。
- 待觀察：下一次改多步驟函式時，有沒有先跑腳本、並把 RunFlow=否 的判斷寫進 item。
- simply-check 12-11：第 1 輪 no（「結論寫進 item」、ActionCalls 欄無出處，已刪），複驗 `simply-1 | yes`。

## 2026-12-11 結案（第 4 次 `/game-fix --all game-fix`）
- 機制已在位：`work-script\sikulix-flow-check\flow-check.ps1` 存在，game-fix SKILL 流程表第 3 列已寫「寫程式前先跑 flow-check.ps1」，出處為使用者答 AskUserQuestion「加script檢查」（12-11）。本 item 要的「機制，不要再漏」已完成。
- 本輪沒有新增或修改任何多步驟函式，flow-check 的實際輸出留待 `/game-fix` 下次動多步驟函式時由流程第 3 列自然產生，這屬於流程使用，不是本 item 的未完成項。
