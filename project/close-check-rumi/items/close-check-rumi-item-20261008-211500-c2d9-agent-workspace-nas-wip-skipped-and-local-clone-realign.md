# agent-workspace NAS 端他人未提交異動被跳過；本機 clone 因本地獨有 commit 做了對齊

## 現象
1. `/home/jenkins/agent-workspace`（NAS 端）有 staged 未提交異動：`RM asset-maintain/agent-workspace-maintain/items/todo-framework-install-dirty-wiki-save-conflict.md -> .../archive/done-framework-install-dirty-wiki-save-conflict.md`。最近 commit 時間 2026-10-08T20:24:28+08:00，檢查當下 20:26:59，疑為其他 session 剛做到一半的封存，本輪未 commit／未 push／未碰。該 repo 本輪以「有他人 WIP，未完全同步」計。（本機無 agent-workspace clone。）
2. 本 session 在本機 clone（`agent-framework`、`agent-space-rumi`）直接 commit（違反「本機唯讀鏡像」），本輪處理：以 `git rebase origin/master` 後經 `format-patch | git am` 在 NAS 端重放並 push（agent-framework d109c85；agent-space-rumi 4 個 commit，含解 STATE.md 已完成表衝突），再把本機對齊 origin。備份分支保留：`backup/pre-sync-*`、`backup/pre-sync-aligned-*`（兩個 repo 各兩個，內容已全數在上游）。
- 重驗方式：`ssh ... "cd /home/jenkins/agent-workspace && git status --porcelain"`（空即已處理）；`git -C ~/.claude/agent-framework branch --list "backup/*"`。

## 為什麼 agent 不能直接處理
1. 無法確認該 staged 異動的作者 session 已結束且內容完整，依「他人併發未提交內容一律不碰」不得代為 commit。
2. 備份分支可否刪除屬破壞性清理，且本機 clone 為何會被直接 commit（project-run 的 Tier 1 流程在本機 clone 上跑）涉及流程設計，屬使用者裁示。

## 建議下一步
1. 下一輪檢查 agent-workspace NAS 端該 staged 異動：若已被作者 commit 則本項結案；若超過數小時仍殘留，查 `git log` 與 `todo-framework-install-dirty-wiki-save-conflict` 的 STATE 對應列，確認完整後 `commit --only` 發布。
2. 確認 backup 分支內容已在上游後刪除；並評估讓 /project-run 在本機 clone 完成後固定走「rebase → format-patch → NAS 端 am → push → 本機對齊」的包裝腳本（與既有待辦 `todo-nas-item-file-publish-wrapper` 同類）。
