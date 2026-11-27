# git-sync-upload-ahead 在 dirty-worktree 時上傳後不輸出 verified，且之後無法補驗

## 現象

2026-11-16 execute-item-tdd-maintain 的 synocam item：`git-sync-upload-ahead -RepoName agent-framework` 在本機工作樹有未提交（僅換行字元差異）檔案時，先上傳成功（e9616ca..650d023），再回 `{"ok":false,"reason":"dirty-worktree","published_sha":...}`，不含 `"verified":true`；清掉 tree 重跑只印 `nothing to upload`，同一次發布已上傳的 commit 沒有任何方式再得到 `"verified":true`。依賴該字串的驗收（如該 item 準則 8）因此補不出來。

## 細節

- 腳本：`C:/Users/User/.claude/skills/synology-agent-script/script/synology-agent-script.ps1`，`"verified"` 只在實際上傳且本機對齊後的成功路徑輸出。
- 需要的結果：已上傳的 commit 能再輸出可記錄的 verified 結果（或在上傳前就因 dirty tree 拒絕，不先上傳）。

## 移出（2026-11-16，/auto-project-run review-1 負責範圍檢查）

- 原專案：`agent-workspace/asset-maintain/execute-item-tdd-maintain`
- 判定不在範圍的依據：本專案 `README.md` 目標與 `TARGET.md`（Division → Design → Verify 的 Authority 邊界）只涵蓋 execute-item／execute-division；本 item 要改的是 `synology-agent-script` 的 `git-sync-upload-ahead`，屬 `synology-agent-script-maintain`（其 `STATE.md` 範疇段，且已有同腳本的 dirty-worktree 相關 item）。
- 移往：`agent-space-rumi/project/synology-agent-script-maintain`
- 相關但不重複的 item：[todo-upload-ahead-dirty-worktree-from-stale-index-stat-20261113](todo-upload-ahead-dirty-worktree-from-stale-index-stat-20261113.md)（假 dirty 判定）、[todo-upload-ahead-refuses-on-others-dirty-files-needs-manual-stash-20261111](todo-upload-ahead-refuses-on-others-dirty-files-needs-manual-stash-20261111.md)（他人 dirty 時拒絕）；本 item 是「已上傳後無法再得到 verified 輸出」。

## 合併（2026-11-27，/auto-project-run review-3）

理由：同一個機制缺口：upload-ahead 遇 dirty worktree（含 stale index stat）不回 verified。以下 item 併入本項，各自要處理的內容：

- [todo-upload-ahead-dirty-worktree-from-stale-index-stat-20261113](../archive/merged-upload-ahead-dirty-worktree-from-stale-index-stat-20261113.md)：git-sync-upload-ahead 本機對齊被「只是 index stat 過期」的假 dirty 擋下，需手打 git add -u 刷新
