# todo：`synology-git-backend` 三個既有 self test 失敗待釐清

來源：2026-10-07 `/project-run` 跑 tests 時看到，未確認是否改動前就失敗。

## 現象

- `tests/self/asset-set-suite-reverified.ps1`：期望 40 個 bullet 測試，實際 41。
- `tests/self/local-files-match-draft.ps1`：`.basehash` 過期。
- `tests/check-asset-shape.tests.ps1`：README 含 `##` 標題。

## 為什麼 agent 不能直接處理

治理資產，須走 `/asset-set` + `/execute-division`。

## 建議下一步

1. 在 v2.12.0 之前的 commit 重跑這三個測試，確認是否既有失敗。
2. 決定修測試或修資產，再走治理流程。
