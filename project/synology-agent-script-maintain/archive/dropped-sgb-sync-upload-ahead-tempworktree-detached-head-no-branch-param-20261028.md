---
status: todo
original_date: 2026-10-28
source: close-check-rumi 2026-10-28 收尾（/auto-project-run project-running-maintain 第 2 輪發布時遇到）
---

# sync-upload-ahead -TempWorktree 遇到 NAS 主樹 detached HEAD 只能拒絕，沒有參數可指定要發布的分支

## 現象

2026-10-27 發布 agent-workspace 的 project-running-maintain 變更（最後落地 commit `7242959`）時，NAS 主工作樹 `/home/jenkins/agent-workspace` 處於 detached HEAD，而且有別的 session 留下的 UU 衝突。`sync-upload-ahead -TempWorktree` 回報：

```
sync-upload-ahead -TempWorktree refused: the NAS main tree is on a detached HEAD, cannot tell which branch to publish t...
```

這個 action 沒有 `-BranchName`（或同義）參數，呼叫端無法明講「發布到 master」。結果只能等別的 session 把主樹整理好，才能發布。`-TempWorktree` 的發布本來就在一次性 worktree 裡從 `origin/<branch>` 起算，不需要主樹的 HEAD，所以這個拒絕擋到的其實是一個可以安全發布的情況。

## 為什麼不能直接處理

這要改 `synology-git-backend.ps1` 的 action 介面：新增參數、加測試、更新 SKILL、SPEC 與版本號。依本專案規則，這類修改要走 /project-run 加 gate，不能在收尾時順手修改。

## 建議下一步

為 `sync-upload-ahead -TempWorktree` 新增 opt-in 的 `-BranchName <branch>`。只有主樹是 detached HEAD 時，才用它決定 worktree 的起點與 push 目標；主樹在某個分支上時，如果 `-BranchName` 和該分支不一致，就拒絕。

測試用 live NAS 拋棄式 repo 做出 detached HEAD 加上無關 UU 檔的情境，驗證兩件事：

- 指定 `-BranchName master` 後可以發布，而且主樹的 HEAD、index 和 UU 檔都沒有被動到。
- 沒有指定 `-BranchName` 時，維持現在的拒絕訊息。

```reverify
manual: 檢查 synology-git-backend.ps1 的 sync-upload-ahead 是否已有可在 detached HEAD 主樹下指定發布分支的參數；有則現象不成立
```

## 2026-10-28 /auto-project-run 合併

下列 item 與本項可一起處理，已併入本項（原 item 封存為 `merged-`）：
- [todo-sgb-stale-rebase-merge-autostash-recover-20261021](../archive/merged-sgb-stale-rebase-merge-autostash-recover-20261021.md)：rebase-merge 殘留的成因（--autostash）已移除；剩下 detached HEAD 情境與本項重疊

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: item:25-30; Synology-git-backend-SPEC.md §2.4, §2.5, §4 action table | deviation: The new opt-in `-BranchName` parameter points to no SPEC section or user ruling. Refusing on a detached main tree is the SPEC §2.4 fail-closed behaviour, not a proven contract defect (§2.5), and existing actions in the §4 table (`push-files`, or `merge-ff` once the tree is fixed) can be used instead of a new parameter.

## 本地佇列

2026-10-28 `/auto-project-run` 步驟 4 上佇列（Split）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-sync-upload-ahead-tempworktree-detached-head-no-branch-param-20261028.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| sp3-sasm-sgb-sync-upload-ahead-tempworktree-detac | `delegate/sp3-sasm-sgb-sync-upload-ahead-tempworktree-detac/out/split.tsv` | 已回收 |
| todo-sgb-sync-upload-ahead-tempworktree-detached-head-no-branch-param-20261028-split | `delegate/todo-sgb-sync-upload-ahead-tempworktree-detached-head-no-branch-param-20261028-split/out/` | 待回收 |

## State Tracker

- 本地佇列：已回收 1、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-sgb-sync-upload-ahead-tempworktree-detached-head-no-branch-param-20261028-split
- 回收前不要自行製作

## Session Log
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-sgb-sync-upload-ahead-tempworktree-detac
- 2026-11-27 collect sp3-sasm-sgb-sync-upload-ahead-tempworktree-detac 已回收 secs=154 model=ollama/qwen3.5-9b-16k J=772

## 封存判定（2026-11-27，/auto-project-run review-7）

- dropped：主樹 detached HEAD 時拒絕發布是 Synology-git-backend-SPEC §2.4 的 fail-closed 行為，不新增 -BranchName；主樹整理好後用既有 action 即可發布。
- 使用者 2026-11-27 AskUserQuestion 回答「不加，封存（建議）」。
