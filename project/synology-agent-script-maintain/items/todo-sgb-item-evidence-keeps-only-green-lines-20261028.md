# 這類 item 的紀錄只留 runner 的 GREEN 行，沒有各測試自己的完整輸出

## 現象

（2026-10-28，/project-run 處理 todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025 的 /gate-qa 第 1 輪 note，不影響該 item 的判定，依 project-run 第 6 節另開）：`version-above-baseline.ps1`、`merge-ff-head-verified.ps1` 與 wrapper 的 `upload-base-real-tip.ps1` 在 item 內只有 `run-self-tests` 的一行 GREEN；標準要求的「完整輸出」靠審查者自行重跑補齊（qa-15.9、qa-15.6、qa-15.7 的 note）。修前 RED 輸出已於第 1 輪補進 item。

## 方向

讓 `check-gate-ready.ps1` 或 record-command 的使用慣例，對每個新增測試各記一次單測完整輸出（不用 runner 的摘要行代替）。
