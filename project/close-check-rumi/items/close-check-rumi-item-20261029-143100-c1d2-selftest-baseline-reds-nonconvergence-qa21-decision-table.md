# project-run `todo-framework-lifecycle-selftest-baseline-reds-20261029` 以 NON-CONVERGENCE 停止：產品已發布，只差 item 的決定記錄表

## 現象

2026-10-29 `/project-run` 處理 agent-workspace-maintain 的 `todo-framework-lifecycle-selftest-baseline-reds-20261029`，12:26:02 以 end mark `NON-CONVERGENCE` 結束（已發布）。

- 產品（agent-framework `3a14022`、v0.11.0）已發布：42 支 `tests/self` 改用 `$PSScriptRoot`、新增 `clean-runtime.ps1`、`run-self-tests.ps1` 未改；兩個 clone 跑出 run=61 green=41 red=20，RED 名單一致。
- `/gate-qa` 共 3 輪，其餘題目（15.1–15.9、16–20）每輪皆 yes，只有 qa-21（「每個被移除或削弱的驗證都在 item 記錄原因」）三輪皆 no：第 1 輪缺 bundle 內兩段被移除的斷言；第 2 輪缺 `skill-md-hook-wording`、`sync-status-not-installed`、`framework-lifecycle-remaining-bullets` 三處；第 3 輪缺 `asset-set-compliance-bundle.ps1`、`asset-set-compliance.ps1`、`command-files-exist.ps1` 的改指向斷言。
- 原因：我第 2 輪自檢時把含 `USERPROFILE`／`PSScriptRoot` 的 diff 行濾掉，而被改指向的斷言正好在這些行裡，因此每輪都有新發現。
- item 仍是 `todo-`，`STATE.md` 列未移到已完成。

```reverify
check: ls C:/ClaudeCode/agent-workspace/asset-maintain/agent-workspace-maintain/items/todo-framework-lifecycle-selftest-baseline-reds-20261029
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

本輪依 project-run 第 16 節「不收斂」停止規則（這輪「no」的數量不低於上一輪）停下；同一個 run 不可以繼續補記再跑第 4 輪。要再做，必須是新的接手週期（新的 `start` mark 與新的局外 reviewer），而 close-check-rumi 收尾流程不是那個週期。

## 建議下一步

1. 新開 `/project-run` 接手該 item（不需改產品）：不加任何行篩選，對 42 個被轉換的檔案執行 `git diff --ignore-cr-at-eol -U0 6cd24843eaf368c89aa1314ae38d9eb05eaca972..3a14022 -- skills/framework-lifecycle/tests/self`，每個被改動的斷言、目標或訊息寫一列（檔案、斷言、原因、驗證現在在哪裡），尤其是 `asset-set-compliance-bundle.ps1`、`asset-set-compliance.ps1`、`command-files-exist.ps1`。
2. 發布後用新的局外 reviewer 重跑 `/gate-qa`；全部 yes 後依 project-run 第 9 節結案（`todo-` 改 `done-` 並封存、`STATE.md` 移列）。
3. 該 item 的 Handoff record（Session Log）有完整輪次記錄可直接接手。
