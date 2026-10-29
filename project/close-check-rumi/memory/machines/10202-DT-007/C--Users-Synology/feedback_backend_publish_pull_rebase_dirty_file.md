---
name: feedback-backend-publish-pull-rebase-dirty-file
description: synology-git-backend publish 遇到遠端 working tree 有其他 session 未 commit 的 M 檔會在 pull-rebase 停下；commit 已成功但 push 未完成，需手動 SSH stash+push 補救
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 311d6c1f-b748-4d8a-b517-1c9586e67ac4
  modified: 2026-08-06T15:00:39.576Z
---

synology-git-backend.ps1 -Action publish 的內部流程是 `git add → commit → pull --rebase → push`。當遠端 working tree 有其他 session 留下的未 commit M 檔（例如 `02-project/.../TODO.md`），`git pull --rebase` 會 abort with `error: cannot pull with rebase: You have unstaged changes`，但 commit 已建成功——push 未執行。

**Why**：2026-08-06 一場 session 內連續撞 6 次（三個 workflow-\* SKILL + work-mode + TODO complete + plan archive）；每次都要手動 SSH 走 `git stash push -- <other-file>` → `git pull --rebase origin` → `git push origin HEAD` → `git stash pop` 補救。單一 session 的 6 次重工代表這是高頻 pattern，不是偶發。

**How to apply**：
- backend publish throw with `SSH step failed (exit 128): pull --rebase` → 檢查遠端 `git status --short` 有沒有無關 M 檔；若有，走 stash-push-pop 補救而非重跑 publish（會建重複 commit）
- 補救指令範本：`ssh <host> "cd <repo> && git stash push -- <unrelated-path> && git pull --rebase origin && git push origin HEAD && git stash pop"`
- 已有 chip `task_810fb386` 記錄 backend 應自動 stash 抗 dirty file 的改進；改進落地前，此 workaround 為標準流程
- 相關：[[feedback-synology-git-backend-publish-stages-all]]（-Paths scoped add，不影響本問題）、[[feedback-backend-baseline-needs-force-post-promote]]（另一種 backend 需人介入情境）
