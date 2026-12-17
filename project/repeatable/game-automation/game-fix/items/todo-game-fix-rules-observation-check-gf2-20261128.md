# todo — game-fix 規則在 gf2 的觀察檢查（2026-11-28）

建立：2026-11-28（使用者：「把需要在其他專案觀察的item／在對應專案建立相關檢查用item」）。
這些 game-fix item 的確認事件只會在遊戲專案實際執行時出現。下次在 gf2 跑下列指令時，順便做對應檢查，結果記回 game-fix item（路徑 本資料夾）；全部記完即可封存本 item。

## 檢查清單（每項：觸發時機 → 看什麼 → 結果記到哪）
1. 下次 `/game-fix gf2`（任何症狀）收尾 → gf2 的常駐文件（`runtime/OPERATION-DETAILS.md`）有補上這次的運作細節，`agent/AGENT.md` 有指到 → 記到 `todo-2026-11-27-fix-details-must-persist-to-resident-docs.md`
2. 下次 `/game-fix gf2` 有改過程式碼 → 回報「已修復」的那一版，就是最後單跑 live 驗證的那一版（單跑後沒有再改碼，或改了又重跑） → 記到 `todo-fixed-claim-without-rerun-after-final-edit-20261122.md`
3. 下次 `/game-fix --all gf2`：
   - 盤點與總表只含 gf2 的項目，沒有列其他專案 → 記到 `todo-all-mode-cross-project-item-scope-20261124.md`
   - 總表有列改善效率 item 並推進一輪 → 記到 `todo-all-mode-skipped-efficiency-longterm-item-20261122.md`
4. 下次 `/game-fix` 或 `--all` 給修法或方案 → 方案裡每個限制、門檻都能指出使用者原話或 SPEC 出處（規則 15） → 記到 `todo-realtime-suggestion-unsourced-limits-20261124.md`
5. 下次 `/game-log-review gf2`：
   - 給方案前有先載入 game-fix；過程只 review、沒有改程式碼 → 記到 `todo-log-review-suggestion-tuned-timeout-20261123.md`（與 `todo-log-review-started-fixing-20261124.md`）
6. 下次改腳本的 `/game-fix gf2`：第一次上實機跑之前，該遊戲 item 尾端有 simply-check 回答行（流程表第 3 列） → 記到 `todo-unsourced-retry-counts-not-caught-before-wiring-20261213.md`（符合即可結案）

改善效率 item：`../../gf2/items/todo-longterm-speedup-total-runtime.md`（規則 16：結案報告要為它整理成效）。

## 2026-12-04 game-fix item 結案
- `todo-fixed-claim-without-rerun-after-final-edit-20261122.md`、`todo-all-mode-cross-project-item-scope-20261124.md` 已結案封存（`OldData\game-fix\game-fix-items-resolved\`）。上面對應的檢查通過不用記回；沒通過就在 本資料夾 另開 item。

## 2026-12-11 /game-fix --all gf2 對照
- 項目 3：盤點與總表只含 gf2；改善效率 item 已推進（見 longterm-speedup 本日成效段）→ 符合。
- 項目 2：OpsClaimNew／EscalateRetry／LRDailyClaim 改完後皆再單跑最後一版（rt16、rt17、rt14）才記觀察中 → 符合。
- 項目 4：本輪方案的限制（逾時升級、4 輪、重開遠端）出處為規則 10／19 與使用者 12-11 原話 → 符合。

## 2026-12-13 /game-fix --all gf2 對照
- 項目 3：盤點只含 gf2、改善效率 item 已寫本日成效 → 符合。
- 項目 4：**第一次不符合**——當天早上寫的重試次數上限沒有出處，事後 simply-check 抓出才刪。前案已結案，另開 game-fix `todo-unsourced-retry-counts-not-caught-before-wiring-20261213.md`。

## 2026-12-13 晚 /game-fix --all gf2
- 依規則 2（2026-12-13）從 gf2 items 搬來：內容是 game-fix 機制的檢查。項目 4 晚上又一次不符合，記在 `todo-unsourced-retry-counts-not-caught-before-wiring-20261213.md`。
