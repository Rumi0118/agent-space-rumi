---
狀態: 待辦
日期: 2026-12-03
---

# sgb 同步守門拒絕：DIVERGED／NAS 未推上游／主樹未快轉／上游尖端無法驗證等結果沒有下一步引導

- 建立：2026-12-03（來自 [todo-office-sheet-tid16-fail-collect-and-prevent-20261128](../archive/done-office-sheet-tid16-fail-collect-and-prevent-20261128/item.md) 的 FAIL 分類）
- 類型：功能增強（synology-git-backend／synology-agent-script，結果欄補 SafeNext）
- 依據：使用者 2026-11-27 常設裁示「不要用封堵的方式去做，看有沒有辦法用引導的或者其他方法」

## 現況（tid=16 蒐集）

涵蓋的失敗碼（折疊後列數）：DIVERGED_DIRTY_WORKTREE 19、DIVERGED_REBASE_CONFLICT 17、UPSTREAM_TIP_UNVERIFIABLE 13、NAS_NOT_PUSHED_TO_UPSTREAM 11、MAIN_TREE_NOT_FAST_FORWARDED 10、BUNDLE_NOT_CREATED 5、CHECKOUT_B_FAILED 3、RECLAIM_FOREIGN_CHANGES 2、UPLOAD_BASE_BEHIND 2、BRANCH_NOT_ARCHIVED 2、NOT_FOUND 4、NOT_A_FILE 2，以及單筆碼。

這些是守門拒絕，不是呼叫端打錯；但結果欄沒有告訴呼叫端下一步（要跑哪個動作、哪個條件要先滿足）。

## 要做的事

1. 逐碼調查實際成因（讀對應 backend 程式與 tid=16 列的 summary／detail），不能只分類。
2. 每個碼的結果補 `SafeNext`（下一步動作與範例），不新增封堵。
3. 與 [todo-prunestale-resurrects-bundled-branches-20261112](todo-prunestale-resurrects-bundled-branches-20261112.md) 是否相關（BUNDLE_NOT_CREATED）要讀確認。
4. 每個方法過 initiative 檢查；先 Contract 再 TDD；改 backend 要同步 SPEC 並跑 /sgb-spec-gate。
