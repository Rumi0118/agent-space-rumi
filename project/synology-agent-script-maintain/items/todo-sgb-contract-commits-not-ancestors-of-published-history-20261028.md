# 發布流程重寫歷史，Contract commit 在上游歷史裡不是各 branch commit 的祖先

## 現象

（2026-10-28，/project-run 處理 todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025 的 /gate-qa 第 1 輪 note，不影響該 item 的判定，依 project-run 第 6 節另開）：本機 `git log` 顯示 Contract commit 先於目標檔 commit，但經 `sync-upload-ahead -TempWorktree` 發布後，上游歷史裡 Contract 只出現在第一個 branch commit 內（`git merge-base --is-ancestor f6eea33 58ec5fb` 為 1；qa-15.15 的 note）。「Contract 先於變更」只在本機 log 成立。

## 方向

決定「Contract 先於變更」的證據來源：本機 log、或發布時各自獨立發布 Contract commit；屬 project-run／發布契約的設計題，不在本次範圍。

- 2026-10-28 /auto-project-run 機制化：本項是機制缺口的症狀，機制 item 為 [todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025](todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025/item.md)。

## 本地佇列

2026-10-28 `/auto-project-run` 步驟 4 上佇列（Split）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-contract-commits-not-ancestors-of-published-history-20261028.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| sp3-sasm-sgb-contract-commits-not-ancestors-of-pu | `delegate/sp3-sasm-sgb-contract-commits-not-ancestors-of-pu/out/split.tsv` | 待回收 |

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收
- 回收前不要自行製作

## Session Log
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-sgb-contract-commits-not-ancestors-of-pu
