# fetch-upstream-ref 偵測落後 NAS 主工作樹的案例只有離線測試，沒有在真實遠端跑過

## 現象

（2026-10-28，/project-run 處理 todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025 的 /gate-qa 第 1 輪 note，不影響該 item 的判定，依 project-run 第 6 節另開）：標準 12 的唯讀真實遠端驗證是在主工作樹 `behind 0` 時跑的，只證明 fetch-upstream-ref、verify-published、nas-rev-sync、read -Ref 四者一致；真實 SSH 路徑偵測「落後」只靠 `fetch-upstream-ref-real-tip.ps1` 的靜態原始碼比對與離線三層 repo 案例（qa-15.1、qa-15.12 的 note）。

## 方向

在不改動任何遠端的前提下，找出可重現的落後狀態（例如測試用的拋棄式 clone 作為「主工作樹」，其 origin 指向真 repo），用 backend 走一次真實 `fetch-upstream-ref` 並記錄輸出；或在 SPEC 明寫此案例由離線測試負責。

- 2026-10-28 /auto-project-run 機制化：本項是機制缺口的症狀，機制 item 為 [todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025](todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025/item.md)。

## 本地佇列

2026-10-28 `/auto-project-run` 步驟 4 上佇列（Split）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-lagging-main-tree-not-exercised-on-real-remote-20261028.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| sp3-sasm-sgb-lagging-main-tree-not-exercised-on-r | `delegate/sp3-sasm-sgb-lagging-main-tree-not-exercised-on-r/out/split.tsv` | 待回收 |

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收
- 回收前不要自行製作

## Session Log
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-sgb-lagging-main-tree-not-exercised-on-r

## 合併（2026-11-27，/auto-project-run review-3）

- merged：併入 [todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025](../items/todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025/item.md)；理由：同一個機制缺口：fetch-upstream-ref 取落後的 NAS 主工作樹。
