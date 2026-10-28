---
status: todo
original_date: 2026-10-28
source: /auto-project-run asset-maintenance 2026-10-28 步驟 6 發布時遇到
---

# git-sync-upload-ahead -TempWorktree 發布成功後，把本機 clone 對齊到落後的 NAS origin，本機看起來像沒改過

## 現象

2026-10-28 用 `synology-agent-script.ps1 git-sync-upload-ahead -TempWorktree` 發布 agent-workspace（本機 commit 2cb2d29d，rebase 後為 1 個 ahead commit）：

- 上游已收到：`8aa2c063..83ee6841  HEAD -> master`。
- 回傳 JSON `ok:true`，但 `head_sha` 是 `8aa2c063`（推送前的舊 tip），訊息寫 `aligned onto origin/master`。
- 本機 clone 的 HEAD 與工作樹變回 `8aa2c063`，本輪的 120 個上傳、14 個刪除在本機都不見了（`backup/pre-sync-20261028-062745` 保有原 commit）。此時跑 `check_state_items_consistency.py` 得到 ORPHANED 106（應為 94），會誤判成發布弄壞了 STATE。
- 手動 `git fetch origin` 再 `git merge --ff-only origin/master` 後本機到 `83ee6841`，ORPHANED 回到 94、DANGLING 0。agent-space-rumi 同輪發布（`ac72c83..138e50d`）也一樣，`head_sha` 回報 `ac72c83`。

## 原因

本機 clone 的 `origin` 是 NAS 主工作樹。`-TempWorktree` 從一次性 worktree 直接推上游，NAS 主樹不前進（backend SKILL「Upstream baseline rule (v2.21.0)」已寫明 TempWorktree 後主樹會落後上游）。wrapper 在發布後 `git fetch origin` 拿到的是 NAS 主樹的舊 tip，再對齊（`checkout -B` 到 `origin/<branch>`）——等於把本機退回推送前的狀態。程式位置：`skill/synology-agent-script/script/synology-agent-script.ps1` 約第 1030–1059 行。

## 建議下一步

`-TempWorktree` 路徑在對齊前先讓 NAS 主樹跟上上游（backend `merge-ff -BranchName origin/<branch>`，主樹 dirty 被拒時改用 `fetch-upstream-ref` 的上游 tip），或直接對齊到 backend 回報的 `PUBLISHED sha`；對齊後 `head_sha` 必須等於上游新 tip，不等就回 `ok:false` 並說明。測試用 live NAS 拋棄式 repo：TempWorktree 發布後本機 HEAD＝上游 tip、`head_sha` 同值；主樹 dirty 無法快轉時不退回本機、回報原因。

這要改 wrapper 行為、加測試、更新 SKILL 與版本號，走 /project-run 加 gate。
