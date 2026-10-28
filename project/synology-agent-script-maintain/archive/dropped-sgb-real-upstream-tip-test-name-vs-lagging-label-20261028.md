# fetch-upstream-ref-real-tip 測試檔名與 Contract 寫的「名稱含 lagging」不一致

## 現象

（2026-10-28，/project-run 處理 todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025 的 /gate-qa 第 1 輪 note，不影響該 item 的判定，依 project-run 第 6 節另開）：Contract 標準 1 寫案例名稱含 `lagging`，實際檔名是 `fetch-upstream-ref-real-tip.ps1`，`lagging` 只出現在檔內段落標題與失敗字串（qa-15.1 的 note）。行為已覆蓋，屬命名落差。

## 方向

二擇一：把 Contract 的字面改成「測試檔涵蓋落後案例」，或在檔名／案例標題加入 `lagging`；後者需同步更新引用該檔名的紀錄與 check 腳本。

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: item:5, item:9 | deviation: The item itself says the behaviour is covered and the gap is only naming in a closed Contract. Neither option points to a SPEC section or user ruling, and deleting the item or writing a "not checked" note replaces it.

## 2026-10-28 /auto-project-run：前提已不成立

前提已不成立：本輪 simply-check（見上方答案行）判定本項要求的限制或機制沒有 SPEC 章節或使用者原話出處，可由刪除或「未檢查」註記取代。使用者裁示（2026-10-28，AskUserQuestion 原文選項）：「全部封存 dropped（建議）」。
