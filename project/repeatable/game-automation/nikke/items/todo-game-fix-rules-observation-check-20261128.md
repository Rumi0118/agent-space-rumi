# todo — game-fix 規則在 nikke 的觀察檢查（2026-11-28）

建立：2026-11-28（使用者：「把需要在其他專案觀察的item／在對應專案建立相關檢查用item」）。
這些 game-fix item 的確認事件只會在遊戲專案實際執行時出現。下次在 nikke 跑下列指令時，順便做對應檢查，結果記回 game-fix item（路徑 `../../game-fix/items/`）；全部記完即可封存本 item。

## 檢查清單（每項：觸發時機 → 看什麼 → 結果記到哪）
1. 下次 `/game-fix nikke`（任何症狀）收尾 → nikke 的常駐文件（`runtime/OPERATION-DETAILS.md`）有補上這次的運作細節，`agent/AGENT.md` 有指到 → 記到 `todo-2026-11-27-fix-details-must-persist-to-resident-docs.md`
2. 下次 `/game-fix nikke` 有改過程式碼 → 回報「已修復」的那一版，就是最後單跑 live 驗證的那一版（單跑後沒有再改碼，或改了又重跑） → 記到 `todo-fixed-claim-without-rerun-after-final-edit-20261122.md`
3. 下次 `/game-fix --all nikke`：
   - 盤點與總表只含 nikke 的項目，沒有列其他專案 → 記到 `todo-all-mode-cross-project-item-scope-20261124.md`
   - 總表有列改善效率 item 並推進一輪 → 記到 `todo-all-mode-skipped-efficiency-longterm-item-20261122.md`
4. 下次 `/game-fix` 或 `--all` 給修法或方案 → 方案裡每個限制、門檻都能指出使用者原話或 SPEC 出處（規則 15） → 記到 `todo-realtime-suggestion-unsourced-limits-20261124.md`
5. 下次 `/game-log-review nikke`：
   - 給方案前有先載入 game-fix；過程只 review、沒有改程式碼 → 記到 `todo-log-review-suggestion-tuned-timeout-20261123.md`（與 `todo-log-review-started-fixing-20261124.md`）

改善效率 item：`todo-2026-11-16-runtime-speedup-longterm.md`（規則 16：結案報告要為它整理成效）。

## 2026-12-01 已核對
- 檢查 1（運作細節進常駐文件）：通過，見 `runtime/OPERATION-DETAILS.md` 12-01 各節；已記回 game-fix item。
- 檢查 3 的效率 item 部分：通過，見改善效率 item 12-01 節；已記回 game-fix item。
- 檢查 2（最後交付版有重跑）、3 的「總表只含 nikke」、4（方案限制有出處）：沒有可核對的 log／總表紀錄（搜尋 session 逐字稿無結果），留待下次 `/game-fix nikke`。

## 2026-12-04 已核對
- 檢查 2：通過，已記回 game-fix item。
- 檢查 3「總表只含 nikke」：通過，已記回 game-fix item。
- 檢查 5：通過，已記回 game-fix item。
- 檢查 1：12-01 已過。檢查 4：本輪收尾的 simply-check 結果決定。
- 檢查 4：沒通過（三個重試次數上限無出處），已記回 game-fix item；下次 `/game-fix nikke` 再看。

## 2026-12-12 /game-fix --all 查證
本輪照規則用 observation-check、flow-check、dup-check、all-gate 執行；次數上限無出處一事併入 todo-2026-12-05-game-window-frozen。
