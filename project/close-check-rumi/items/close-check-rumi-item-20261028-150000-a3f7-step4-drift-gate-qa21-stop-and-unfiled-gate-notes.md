# token-saving 的 step4-vs-spec-3-2-drift 在 /gate-qa 第 4 輪因 qa-21 no 非收斂停止、gate notes 未個別開 todo、agent-workspace 有 synocam 他人 WIP 未同步

## 現象
- NAS `agent-workspace/asset-maintain/token-saving/items/todo-auto-project-run-step4-vs-spec-3-2-drift/item.md` 停在「/gate-qa 第 4 輪 FAIL（qa-21 no，其餘 yes）、非收斂停止」，已 publish（agent-workspace commit 67d53ced），item 內有交接段「第 4 輪 gate 之後的交接」。該 item 尚未改名 `done-`、未封存。
- 第 4 輪的 8 條 gate notes 只有 2 條（未列明來源的 simply-1 no 項、已部署 command 副本過期）另開了 todo，其餘 4 類未個別開 todo：STATE.md 該列文字寫「18 個 item」實為 17、qa-17 的 `exec-*` 資料夾找不到、simply-1 第 11 輪行號漂移、block 標題用字缺口。
- NAS `agent-workspace` working tree 有他人未提交內容：`synocam/synocam-web-ui-autotest/STATE.md`、`agent/DECISION.md`、`runtime/items/todo-phase3-fix-failing/item.md`、一筆 `todo-p3-test_0058.md` → `archive/done-p3-test_0058.md` 的 staged rename，以及未追蹤的 `runtime/round-20261027a/ci.pid`。本輪未碰，agent-workspace 以「有他人 WIP，未完全同步」計。

```reverify
check: nas git -C /home/jenkins/agent-workspace status --short
still-true-if: nonempty
manual: item 是否仍停在 qa-21 FAIL、gate notes 是否已個別開 todo，需讀 item 內文判斷，無法機械重驗
```

## 為什麼 agent 不能直接處理
- qa-21 的修法（刪 State Tracker 的 17 行說明、只留一筆總紀錄）依 project-run §16 必須由新的 agent、新一輪 cycle 重做：同一輪內連續兩輪同題 no，規則禁止本輪再派 reviewer 或豁免。
- gate notes 該不該各開一個 todo，是否值得開（有些只是文字措辭）需要決定取捨，不是機械事實。
- synocam WIP 屬另一個 project-run 的進行中工作，歸屬與是否寫完無法由本 session 判定，依規則不碰。

## 建議下一步
1. 新 agent 依該 item「第 4 輪 gate 之後的交接」執行：只重做 items-align（刪 17 行說明、保留一筆總紀錄）→ qa-15.7 grep → fresh simply-1 → `check-gate-ready.ps1` exit 0 → 整輪新的 /gate-qa；PASS 後改名 `done-`、封存、搬 STATE 列、把 `todo-token-saving-unsourced-only-x-clauses-in-items-20261027` 的來源連結改指向 `archive/done-auto-project-run-step4-vs-spec-3-2-drift/item.md`，再跑 `check-state-items-consistency.ps1`。
2. 結案時由該 agent 把上述 4 類 gate notes 依價值個別開 todo 或在 item 註明不開的理由。
3. synocam 的 session 結束後，確認 `git -C /home/jenkins/agent-workspace status --short` 為空；`ci.pid` 見 [[close-check-rumi-item-20261028-120500-9be1-synocam-p3-local-scratch-not-on-remote]]。
