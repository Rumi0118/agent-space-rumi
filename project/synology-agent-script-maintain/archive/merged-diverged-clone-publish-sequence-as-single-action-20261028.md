---
status: todo
original_date: 2026-10-28
source: /close-check-rumi 2026-10-28（asset-maintenance 發布流程反覆手跑）
---

# 「本機 clone 與 NAS 分歧時發布」的固定序列，應做成單一 action

## 現象

2026-10-28 的 `/project-run` 每次發布（共 4 次）都要手跑同一串固定動作：`git fetch` → `git rebase origin/master` → `git-sync-upload-ahead -TempWorktree` → backend `merge-ff -BranchName origin/master`（要手帶 `-RemoteHost/-Port/-SshUser/-SshKey`，否則 `Identity config not found`）→ `git fetch` → `git merge --ff-only origin/master` → `verify-published -Commit <sha>`。本輪為此在 `C:\tmp\pub.ps1` 寫了一支腳本才穩定。這串動作完全不需 LLM 判斷。

```reverify
manual: 確認 synology-agent-script 是否已有單一 action 涵蓋此序列（看 skill/synology-agent-script/script/synology-agent-script.ps1 的 action 清單）
```

## 原因

wrapper 的 `git-sync-upload-ahead -TempWorktree` 發布後 NAS 主樹與本機都落後上游（見 `[[todo-git-sync-upload-ahead-tempworktree-aligns-local-onto-lagging-nas-origin-20261028]]`），所以多出 merge-ff 與 ff 兩步與身分參數。

## 建議下一步

該 wrapper 問題修好時，一併讓發布 action 在內部完成「NAS 主樹快轉、本機 ff、verify-published」，並自動沿用已設定的身分，呼叫端一行即可；`C:\tmp\pub.ps1` 的序列可作測試案例的參照。走 /project-run 加 gate。

## 2026-10-28 /auto-project-run：併入

本項內容已併入 [todo-git-sync-upload-ahead-tempworktree-aligns-local-onto-lagging-nas-origin-20261028](../archive/done-git-sync-upload-ahead-tempworktree-aligns-local-onto-lagging-nas-origin-20261028/item.md)：本機 clone 分岔時 fetch→rebase→upload→merge-ff→ff→verify-published 的整串序列。
