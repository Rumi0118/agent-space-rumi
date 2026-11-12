---
name: feedback-agent-repos-push-via-backend-lf
description: 四庫（agent-knowledge 等）遠端是非 bare repo，本機 clone 直接 git push 會被拒；改用 synology-git-backend write+publish，且上傳 LF blob 避免整檔 CRLF churn
metadata:
  node_type: memory
  type: feedback
  originSessionId: 47026006-e6e7-47c9-89a5-ad5579999a8b
  modified: 2026-10-30T06:55:13.617Z
---

本機 `~/.claude/agent-knowledge` 雖是 git clone，但遠端 `/home/jenkins/agent-knowledge` 是非 bare、master 被 checkout，`git push` 回 `refusing to update checked out branch`。本機 git 也沒設 user.name/email。

**Why:** 2026-10-30 新建 credential-security 時先 commit+push 被拒；改走 backend 後，第一次上傳的是本機工作目錄檔案（CRLF），遠端整檔變 CRLF（含既有 tools/README.md），需再補一個 LF 修正 commit。

**How to apply:**
- 四庫上傳一律 `synology-git-backend.ps1 -Action write` 逐檔 + `-Action publish -Paths a,b,c -MessageFile`（見 [[reference-sync-tool]]）；Git Bash 呼叫先 `MSYS_NO_PATHCONV=1`（[[feedback-synology-git-backend-msys-pathconv]]）。
- 覆寫既有檔要 `-BaseCommit <遠端 head sha>`，`-Force` 不能代替。
- 上傳內容用 `git show HEAD:<path> > staging` 取 LF blob，不要直接傳工作目錄檔（autocrlf 下是 CRLF）。
- 上傳後本機 clone 用 `git fetch` + `git reset origin/master`（內容一致時）對齊，並逐檔 `rm -f` 清 `.basehash` sidecar。
