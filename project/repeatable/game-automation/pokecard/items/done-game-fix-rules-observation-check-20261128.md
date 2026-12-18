# todo — game-fix 規則在 pokecard 的觀察檢查（2026-11-28）

建立：2026-11-28（使用者：「把需要在其他專案觀察的item／在對應專案建立相關檢查用item」）。
這些 game-fix item 的確認事件只會在遊戲專案實際執行時出現。下次在 pokecard 跑下列指令時，順便做對應檢查，結果記回 game-fix item（路徑 `../../game-fix/items/`）；全部記完即可封存本 item。

## 檢查清單（每項：觸發時機 → 看什麼 → 結果記到哪）
1. 下次 `/game-fix pokecard`（任何症狀）收尾 → pokecard 的常駐文件（`runtime/OPERATION-DETAILS.md`）有補上這次的運作細節，`agent/AGENT.md` 有指到 → 記到 `todo-2026-11-27-fix-details-must-persist-to-resident-docs.md`
2. 下次 `/game-fix pokecard` 有改過程式碼 → 回報「已修復」的那一版，就是最後單跑 live 驗證的那一版（單跑後沒有再改碼，或改了又重跑） → 記到 `todo-fixed-claim-without-rerun-after-final-edit-20261122.md`
3. 下次 `/game-fix --all pokecard`：
   - 盤點與總表只含 pokecard 的項目，沒有列其他專案 → 記到 `todo-all-mode-cross-project-item-scope-20261124.md`
   - 總表有列改善效率 item 並推進一輪 → 記到 `todo-all-mode-skipped-efficiency-longterm-item-20261122.md`
4. 下次 `/game-fix` 或 `--all` 給修法或方案 → 方案裡每個限制、門檻都能指出使用者原話或 SPEC 出處（規則 15） → 記到 `todo-realtime-suggestion-unsourced-limits-20261124.md`
5. 下次 `/game-log-review pokecard`：
   - 給方案前有先載入 game-fix；過程只 review、沒有改程式碼 → 記到 `todo-log-review-suggestion-tuned-timeout-20261123.md`（與 `todo-log-review-started-fixing-20261124.md`）

改善效率 item：`todo-longterm-total-runtime-reduction.md`（規則 16：結案報告要為它整理成效）。

## 2026-12-04 game-fix item 結案
- `todo-fixed-claim-without-rerun-after-final-edit-20261122.md`、`todo-all-mode-cross-project-item-scope-20261124.md` 已結案封存（`OldData\game-fix\game-fix-items-resolved\`）。上面對應的檢查通過不用記回；沒通過就在 `../../game-fix/items/` 另開 item。

## 2026-12-05 本輪結果（`/game-fix --all pokecard`）
- 第 1 項通過（記在 game-fix item）。第 2 項通過：最後改碼 `TitleTapNew` 接入後用接入版重跑。第 3 項後半通過（記在 game-fix item）。第 4 項部分（記在 game-fix item）。第 5 項尚無新的 pokecard review，本 item 保留。

## 2026-12-08 結案

- 第 5 項已記回兩個 game-fix item（review 沒改碼：通過；給方案前未重新載入 game-fix：未完全通過）。清單全部記完。
