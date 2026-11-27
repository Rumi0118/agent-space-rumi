# sgb：NAS working tree 殘留只含 autostash 的 .git/rebase-merge 時，所有發布在 pull --rebase 失敗，修復序列應做成 backend action

## 現象

```reverify
manual: 在任一 NAS repo 建立只含 autostash 檔的 .git/rebase-merge 後跑 synology-git-backend sync-upload-ahead，看是否仍在 pull --rebase 失敗且沒有自動診斷/修復提示
```

2026-10-21 14:45 agent-workspace 的 NAS working tree 留下 stale `.git/rebase-merge`（只剩 `autostash`，sha `f33bcd25…`，內容為 peer 的 synocam watchdog log 與 2 個 item 修改）。之後 `sync-upload-ahead` 在 `pull --rebase` 一律失敗。人工修復固定四步：
1. `git stash store -m "recovered autostash..." <autostash sha>`
2. `mv .git/rebase-merge /tmp/rebase-merge-stale-<date>`
3. `git stash apply stash@{0}`（還原 peer 的未提交修改）
4. backend `-Action rebase-continue`（無 rebase 進行中時推送待推 commit）

修復後 push `6f5bb1c0..8651f63e` 成功。殘留物：NAS agent-workspace `stash@{0}`、`/tmp/rebase-merge-stale-20261021-1445`。

## 為什麼 agent 不能直接處理

這四步完全機械化，但要改 synology-git-backend（治理資產），須走 /asset-set + /execute-division；且目前每次遇到都要使用者授權動 NAS `.git` 內部狀態。

## 建議下一步

在 synology-git-backend 新增診斷：偵測「`.git/rebase-merge` 存在但沒有 rebase 進行中（只剩 autostash）」時輸出明確狀態碼；再新增一個需顯式旗標的 recover action，執行上述 1→2→3 並保留 autostash 為具名 stash。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-stale-rebase-merge-autostash-recover-20261021.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-sgb-stale-rebase-merge-autostash-recover | `delegate/ts-cls-sasm-sgb-stale-rebase-merge-autostash-recover/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-sgb-stale-rebase-merge-autostash-recover executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 1、取消 0；下一步：處理 BLOCKED

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-sgb-stale-rebase-merge-autostash-recover-20261021.md | simply-1 | no | evidence: items/todo-sgb-stale-rebase-merge-autostash-recover-20261021.md:19 | deviation: Requiring the fix to go through /asset-set + /execute-division and to get user authorization case by case has no SPEC section or user ruling behind it.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## Session Log

- 2026-10-28 collect ts-cls-sasm-sgb-stale-rebase-merge-autostash-recover BLOCKED secs=180 model=ollama/qwen3.5-9b-16k J=0

## 合併（2026-10-28，/auto-project-run 第 15 輪）

以下 item 與本項為同一機制缺口，修好本項就一起解決，併入本項處理：

- [merged-sgb-nas-main-tree-detached-head-blocks-publish](../archive/merged-sgb-nas-main-tree-detached-head-blocks-publish.md)：NAS 主工作樹 detached HEAD 擋住發布：偵測並 reattach 到分支（與殘留 .git/rebase-merge 同屬「NAS 主工作樹異常狀態自動偵測與復原」）

## 2026-10-28 /auto-project-run：併入

本項內容已併入 [todo-sgb-sync-upload-ahead-tempworktree-detached-head-no-branch-param-20261028](../items/todo-sgb-sync-upload-ahead-tempworktree-detached-head-no-branch-param-20261028.md)：rebase-merge 殘留的成因（--autostash）已移除；剩下 detached HEAD 情境與本項重疊。
