# contract-review-loop-no-stop-rule 項目未完成：gate-qa 的 qa-19 為 no、R10 無準則涵蓋、§6 規則爭議尚未登記

## 現象
- 2026-10-22 `/project-run` 接手 `asset-maintain/project-running-maintain/items/todo-contract-review-loop-no-stop-rule-20261021/item.md`：Contract 接手週期 2 審查 PASS、`check-gate-ready.ps1` exit 0，但 `/gate-qa` 第 2 輪為 FAIL（qa-19：這次改動有超出 Contract 範圍的 stash 與 `merge-ff` 動作，且沒有逐字授權紀錄；停止條件 c 觸發）。
- R10 沒有被改寫後的準則 13 涵蓋；新增準則要重新做 Contract 審查，但接手週期上限 2 次已用完，依 SKILL §6 必須先登記規則爭議並以 BLOCKED 結束。這個爭議 item 尚未在 `project-running-maintain` 登記（含自己的 STATE.md 列）。
- 原 item 與 `items/todo-contract-review-loop-no-stop-rule-stalled-contract-wording-20261022` 仍是 `todo-`，尚未改 `done-` 與封存。`items/todo-deployed-commands-drift-install-blocked-by-dirty-clone.md` 的內容已過期（安裝已靠 stash 與 `merge-ff` 解決），尚未更新。
- 問題與判斷已逐項寫回原 item 的「問題紀錄」。

```reverify
manual: item status needs a judgment on the rule dispute and Contract scope
```

## 為什麼 agent 不能直接處理
- 準則要再增修必須通過新的 Contract 審查，而接手週期已用盡，這是規則本身的限制（SKILL §6：兩條規則無法同時滿足時，留在 Contract 範圍內者優先，另一邊登記而不是繞過）。qa-19 涉及的 stash／`merge-ff` 是否算範圍內，是 Contract 範圍的判斷，不是 agent 可自行放寬的。

## 建議下一步
1. 在 `project-running-maintain` 新增規則爭議 item（寫明 SKILL §6、接手週期上限 2 次與 R10 的衝突、本次 run 的來源），並登記 STATE.md 列。
2. 更新過期的 `todo-deployed-commands-drift-install-blocked-by-dirty-clone` item。
3. 該爭議裁示後，再決定 R10 是新增準則（新的 Contract 審查）還是標為範圍外，之後重跑 gate-qa，PASS 才做 done- 改名與封存。

## 2026-10-25 /auto-project-run 判定：dropped（前提已不成立）

剩餘的「等裁示」由 project-running-maintain 的爭議 item 承載，該 item 已結案封存為 `asset-maintain/project-running-maintain/archive/merged-rule-dispute-install-prerequisite-actions-in-qa19-scope-20261022.md`。
