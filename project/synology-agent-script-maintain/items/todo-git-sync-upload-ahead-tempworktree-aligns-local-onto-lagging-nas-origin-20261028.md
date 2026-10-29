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

## 2026-10-28 再次發生：別的 session 發布時把本 session 未發布的 commit 丟掉

- 本 session 在本機 agent-space-rumi commit `9177528`（只改 space-install keeper）後、發布前，另一個 session 用同一 wrapper 發布了自己的 commit（上游 `6ec1d8e`）。wrapper 對齊本機時 `checkout -B` 到 origin，本機 HEAD 變成 `6ec1d8e`，`9177528` 只剩 reflog 可找；接著本 session 跑 `git-sync-upload-ahead` 回 `no locally-ahead commits -- nothing to upload`，沒有任何警告。
- 處理：`git cherry-pick 9177528` 後重新發布（上游 `07dea2c`），本機與上游 tree 相同後 `git reset --keep origin/master`。
- 對修正的影響：對齊前要檢查本機有沒有不屬於這次上傳、也不在上游的 commit；有就不對齊、回 `ok:false` 並列出 sha（同一 clone 有多個 session 共用時才會出現，前一段的 merge-ff 修正不能涵蓋這種情況）。

## 2026-10-28 /auto-project-run 合併

下列 item 與本項可一起處理，已併入本項（原 item 封存為 `merged-`）：
- [todo-diverged-clone-publish-sequence-as-single-action-20261028](../archive/merged-diverged-clone-publish-sequence-as-single-action-20261028.md)：本機 clone 分岔時 fetch→rebase→upload→merge-ff→ff→verify-published 的整串序列
- [todo-agent-framework-sidebranch-push-ff-merge-20261011](../archive/merged-agent-framework-sidebranch-push-ff-merge-20261011.md)：本機 commit 發布到 NAS 的剩餘部分（NAS 端 merge-ff／delete-branch 已有，v2.19.0）
- [todo-governed-asset-publish-closing-sequence-20261016](../archive/merged-governed-asset-publish-closing-sequence-20261016.md)：發布收尾步驟 1–3（commit、upload、對齊本機 clone）；步驟 4 bootstrap-install 屬 space-install、步驟 5 屬 execute-division
- [todo-publish-local-framework-commit-via-sync-upload-ahead-20261018](../archive/merged-publish-local-framework-commit-via-sync-upload-ahead-20261018.md)：本機 agent-framework commit 發布後的 NAS ff／本機 ff／verify 鏈

## 本地佇列

2026-10-28 `/auto-project-run` 步驟 4 上佇列（Split）。2026-10-29 `/auto-project-run` 選定本項交 `/project-run`，本地佇列已撤下（sp3-sasm-git-sync-upload-ahead-tempworktree-align 以 `queue.py cancel` 取消），不再等本地 AI，由 `/project-run` 自己做。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| sp3-sasm-git-sync-upload-ahead-tempworktree-align | `delegate/sp3-sasm-git-sync-upload-ahead-tempworktree-align/out/split.tsv` | 取消 |

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 0、取消 1；下一步：無

## Session Log
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-git-sync-upload-ahead-tempworktree-align
- 2026-10-29 /auto-project-run 步驟 5：選定本項，撤下本地佇列（取消 sp3-sasm-git-sync-upload-ahead-tempworktree-align）
