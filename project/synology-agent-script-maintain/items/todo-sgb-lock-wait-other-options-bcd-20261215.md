# synology-git-backend 鎖等待的其他處置（B 量測、C 自動背景重試、D 讀寫分流）

來源：`todo-sgb-async-publish-outbox-single-drainer-20261215` 的 /initiative 方案比較。使用者選了 A（需求進表、單一處理者消化），B、C、D 未被要求，未在該次執行內做。

- B：量測 NAS 鎖實際持有時間，確認等待是被誰、被什麼動作拉長。
- C：wrapper 遇到鎖占用時自動轉背景重試，session 不必自己等。
- D：讀取與寫入分流，讀取不取 NAS 鎖。

使用者原話（2026-12-15）：「再建一個 item / 我想解決鎖占用的問題 / /initiative 幫我想解法 / 例如把需求都加到表格之後 / 一律由一個 session 專門處理表格 / 或者其他的處置方法」

## State Tracker

- 目前步驟：待辦，尚未開始。使用者決定要不要做之前，不改任何程式。
