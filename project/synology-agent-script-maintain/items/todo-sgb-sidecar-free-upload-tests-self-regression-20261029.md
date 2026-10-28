# synology-git-backend v2.26.0 的 sidecar-free 行為只有 Live 測試，`tests/self` 沒有對應檢查

來源：2026-10-29 `todo-sgb-sync-upload-ahead-auto-read-baseline-20261021` 的 /gate-qa qa-21 note。新行為（帶 `-BaseCommit` 時不看 `.basehash`）只由 Live 測試 `tests/sidecar-free-upload.tests.ps1` 覆蓋，`run-offline.ps1` 列為 SKIP-LIVE、`run-self-tests.ps1` 不含它。要做：在 `tests/self/` 加一個不連 NAS 的靜態檢查（四個上傳動作的守門呼叫都帶 `-not $BaseCommit` 條件），走 /asset-set + /execute-division。

## State Tracker

- 2026-10-29：建立，未開始。
