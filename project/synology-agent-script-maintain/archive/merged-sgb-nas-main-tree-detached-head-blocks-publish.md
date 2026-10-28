# synology-git-backend：NAS 主樹 detached HEAD 時所有發布動作失敗，且無現成動作能還原（缺口 item）

**狀態**：待辦（2026-10-27 已用 /close-check-rumi 手動排除，缺口仍在）
**記錄日期**：2026-10-27
**來源**：/project-run `todo-local-queue-failure-pattern-feedback` 卡在發布 Contract 修訂。

## 現象

agent-workspace 的 NAS 主樹目前 HEAD 為 detached（`6fa5767a`，比 `origin/master`=`9c6f4521` 多 3 個 commit，樹乾淨）。在這個狀態下：

- `publish` / `write-commit` / `push-files`：commit 成功，`pull --rebase` 因 detached HEAD 失敗，commit 不會進 upstream。
- `sync-upload-ahead -TempWorktree`：拒絕（"main tree is on a detached HEAD"）。
- `merge-ff`：拒絕 detached HEAD。`rebase-continue`：要 UU 路徑（沒有進行中的 rebase）。`verify-published`：NOT PUSHED。
- `-SkipRebase` publish：沒有新變更可 commit，失敗。

沒有現成動作能把 detached HEAD 接回 `master`，或把這 3 個 commit 推上 upstream。

## 要做的事

backend 加一個動作（或讓 `merge-ff`／`publish` 在 detached 且 HEAD 是 origin/<branch> 的後代時，推 `HEAD:refs/heads/<branch>` 並把主樹接回該 branch）。完成條件：detached 主樹上 `publish` 成功且 `verify-published` 為真。

## 影響

被卡的 run：`/home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-local-queue-failure-pattern-feedback/item.md`（Contract 修訂與交接紀錄只在 NAS 3 個 commit 與本機 `C:\ClaudeCode\run-lqfp\item.md`）。

## 根因（/close-check-rumi 查明）

NAS 主樹不是單純 detached：`.git/rebase-merge` 殘留一個停住的 interactive rebase（`head-name=refs/heads/master`，`onto=9c6f4521`，內容為 `drop_redundant_commits`），所以 `git branch --show-current` 為空、`git status` 顯示 `no branch, rebasing master`。backend 的 `publish` 在這個狀態下把它當一般 detached HEAD，commit 後 `pull --rebase` 失敗。

手動排除（原生 git，/close-check-rumi 授權）：把本 run 自己的 3 個檔案 commit、`rm -rf .git/rebase-merge`、`git checkout -B master HEAD`、`git push origin master`，upstream 已到 `d42c37d5`。

## 缺口（仍待修）

backend 應在動作開頭偵測 `.git/rebase-merge`／`.git/rebase-apply` 殘留，印出明確訊息（「有停住的 rebase：<head-name>」）；並提供動作（例如 `rebase-abort-and-reattach`）在樹乾淨或只有自己的檔案時還原，不要求原生 ssh。完成條件：殘留 rebase 的主樹上 `publish` 給出可執行的錯誤訊息，且該動作可還原。

## 移出（2026-10-27，第 6 輪 /auto-project-run token-saving 步驟 1）

- 來源專案：`/home/jenkins/agent-workspace/asset-maintain/token-saving`（原檔 `items/todo-sgb-nas-main-tree-detached-head-blocks-publish.md`）。
- 依據：本項要改的是 synology-git-backend；使用者裁示「synology-git-backend 屬於這一個 /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain」。
- 目標專案：`/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain`。
- 同機制既有 item：[todo-sgb-stale-rebase-merge-autostash-recover-20261021](todo-sgb-stale-rebase-merge-autostash-recover-20261021.md)（殘留 `.git/rebase-merge` 使發布在 `pull --rebase` 失敗，修復序列應做成 backend action）。本項是同一機制的再次發生（wiki `session-20261021-153800-local-queue-gap5-and-nas-stale-rebase` 記過前一次），處理時兩項一起看。
- 「影響」段原相對連結改成 token-saving 的 NAS 絕對路徑。

## 簡化檢查（2026-10-28，/auto-project-run 第 15 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-sgb-nas-main-tree-detached-head-blocks-publish.md | simply-1 | no | evidence: items/todo-sgb-nas-main-tree-detached-head-blocks-publish.md:28-34,41; items/todo-sgb-stale-rebase-merge-autostash-recover-20261021.md (現象, 建議下一步) | deviation: The new detect-and-recover action for a leftover `.git/rebase-merge` is the same mechanism the stale-rebase-merge item already asks for. The item itself says "同機制…處理時兩項一起看", so merging it into that item would replace it.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 封存（2026-10-28，/auto-project-run 第 15 輪）

併入 [todo-sgb-stale-rebase-merge-autostash-recover-20261021](../items/todo-sgb-stale-rebase-merge-autostash-recover-20261021.md)：NAS 主工作樹 detached HEAD 擋住發布：偵測並 reattach 到分支（與殘留 .git/rebase-merge 同屬「NAS 主工作樹異常狀態自動偵測與復原」）。
