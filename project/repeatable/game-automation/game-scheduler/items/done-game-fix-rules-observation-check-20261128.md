# todo — game-fix 規則在 game-scheduler 的觀察檢查（2026-11-28）

建立：2026-11-28（使用者：「把需要在其他專案觀察的item／在對應專案建立相關檢查用item」）。
這些 game-fix item 的確認事件只會在遊戲專案實際執行時出現。下次在 game-scheduler 跑下列指令時，順便做對應檢查，結果記回 game-fix item（路徑 `../../game-fix/items/`）；全部記完即可封存本 item。

## 檢查清單（每項：觸發時機 → 看什麼 → 結果記到哪）
1. 下次 `/game-fix game-scheduler`（任何症狀）收尾 → game-scheduler 的常駐文件（`runtime/OPERATION-DETAILS.md`）有補上這次的運作細節，`agent/AGENT.md` 有指到 → 記到 `todo-2026-11-27-fix-details-must-persist-to-resident-docs.md`
2. 下次 `/game-fix game-scheduler` 有改過程式碼 → 回報「已修復」的那一版，就是最後單跑 live 驗證的那一版（單跑後沒有再改碼，或改了又重跑） → 記到 `todo-fixed-claim-without-rerun-after-final-edit-20261122.md`
3. 下次 `/game-fix --all game-scheduler`：
   - 盤點與總表只含 game-scheduler 的項目，沒有列其他專案 → 記到 `todo-all-mode-cross-project-item-scope-20261124.md`
   - 總表有列改善效率 item 並推進一輪 → 記到 `todo-all-mode-skipped-efficiency-longterm-item-20261122.md`
4. 下次 `/game-fix` 或 `--all` 給修法或方案 → 方案裡每個限制、門檻都能指出使用者原話或 SPEC 出處（規則 15） → 記到 `todo-realtime-suggestion-unsourced-limits-20261124.md`

## 2026-12-03 檢查 4
- 已記到 game-fix `todo-realtime-suggestion-unsourced-limits-20261124.md`（結果：沒做到，事後 simply-check 才抓到）。

## 2026-12-03 結案
- 檢查 1-4 的結果都已記回 game-fix 對應 item；依本檔「全部記完即可封存」改名 done-。各規則是否達標以 game-fix 的 item 為準。
