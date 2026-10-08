# close-check-rumi-item-20261008-132000-a1c3：cross-machine-audit-log-aggregation 已完成 Plan、Execute 尚未開始，需新 session 接手並裁示兩件事

## 現象

2026-10-08 `/project-run` 處理 `project-running-maintain` 的 `todo-cross-machine-audit-log-aggregation`（Tier 1）。Contract 與 Plan 已完成，Plan QA Gate 歷經 5 輪後 PASS（agent-workspace commit `72c770d`），使用者要求改由新 session 接手，狀態已存回 `asset-maintain/project-running-maintain/items/todo-cross-machine-audit-log-aggregation/item.md` 的 State Tracker 與 Session Log（commit `daae7fb`，已推上游）。agent-framework 完全未改動（HEAD `60a078b`）。回歸基線只跑到 project-run 111/140 支且全 exit 0，需重錄。

有兩件事需要使用者日後裁示：

1. 本機 `~/.claude/commands/contract-check.md` 是舊且漂移（與來源差約 179 行）的部署副本，不在 framework-lifecycle manifest。本待辦完成後，本機直接輸入 `/contract-check` 仍不會走新的鏡像規則；是否另案同步該副本未決定。
2. 使用者原話是「TODO 當下狀態存進資料夾讓其他電腦接手」；Plan 把「當下狀態」收斂為只鏡像 execute-item 完工審計行（進行中狀態由 State Tracker 承載）。使用者尚未明確確認這個收斂。

## 為什麼 agent 不能直接處理

- 第 1 項涉及未納管的部署副本與共享 command 定義，屬難以逆轉／影響共享治理檔案的範圍，且不在原待辦授權內。
- 第 2 項是對使用者原意的詮釋，只有使用者能確認。
- Execute 本身需要在 agent-framework 實際改檔與跑完整回歸，使用者已指定改由新 session 進行。

## 建議下一步

新 session 讀該 item 的 State Tracker「下一步」：重錄回歸基線（project-run 140、contract-check 5、framework-lifecycle 58 支）→ `build-execute-target.ps1` 建 target → b1／b2／b3／publish 逐一 execute-item。同時向使用者詢問上述兩項裁示（可直接用 AskUserQuestion，口語簡短）。
