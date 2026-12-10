---
name: feedback-agent-workspace-auto-commit-push
description: agent-workspace 與 agent-space-rumi 兩個 repo，完成改動後自動 commit 並透過 synology-git-backend push，不必詢問
metadata:
  node_type: memory
  type: feedback
  modified: 2026-12-08T09:44:31.302Z
  originSessionId: a11028d7-3835-444c-b686-ecc3466e074b
---

只限 `agent-workspace`（遠端 `/home/jenkins/agent-workspace`，含 `asset-maintain/`）與 `agent-space-rumi` 兩個 repository：我完成改動後，commit 並 push 一律自動進行，不再詢問。push 必須走 `synology-git-backend`（見 [[reference-synology-git-backend-tool]]）。

**Why:** 使用者 2026-10-08 表示每次 push 都要同意很厭煩；2026-10-15 再確認範圍為這兩個 repo，並要求 push 走 synology-git-backend、不要再問。直接 `git push origin HEAD` 會被遠端拒絕（non-bare repo，master 已 checked out：「branch is currently checked out」）。

**How to apply:**
- 範圍僅限上述兩個 repo；其他 repo（agent-framework、agent-knowledge、claude-skills 等）仍維持「使用者要求才 commit／push」。
- 本機照常 `git add -- <paths>`／`git commit -- <paths>`（只碰自己的檔案），commit 加 `Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>`。
- 推到遠端（backend v2.22.0 起）：所有上傳路徑都要 `-BaseCommit <sha>`（上游 guard，強制參數也不能豁免；v1.6.0 舊部署複本不認此參數）。先 `-Action read -Ref origin/master` 取檔，輸出 `ref-commit=<sha>` 即 `-BaseCommit`；再用 `-Action sync-upload-ahead -TempWorktree -BaseCommit <sha> -FileMapFile <json> -MessageFile <txt>`（刪檔加 `-DeletePaths`）一次上傳＋發布，輸出 `PUBLISHED sha:`。多次增量發布時 base 用上一次發布後的上游 commit（範例 `~/.claude/executions/cov-artifacts/exec-20261022-sgb-upload-guard/publish.ps1 -Since/-Base`）。guard 偶爾因共用主樹 FETCH_HEAD 競爭 fail-closed 拒絕（"FETCH_HEAD is not a commit"），重跑即可。舊式流程：`-Action write`、刪除 `-Action remove`、`-Action publish -Message ... -Paths "a,b,c"`（逗號字串）。身分：`RemoteHost rumi725p.synology.me`、`Port 23231`、`SshUser root`、`SshKey $env:USERPROFILE\.ssh\id_ed25519`、`RemoteRoot /home/jenkins/agent-workspace`（agent-space-rumi 的 RemoteRoot 同理，先 list 確認）。
- 呼叫方式見 [[reference-synology-git-backend-tool]]（v2.13.1 起 `-RemoteRoot` 的 Git Bash 改寫會自動還原，不必再包 `.ps1`）。
- **不可**在 NAS 上用 ssh 手動 `git pull --rebase && git push`（2026-12-08 domotz 專案犯過三次）；改檔一律 `read -Ref` 取 base → `sync-upload-ahead`，push 後用 `verify-published` 查第二跳。
- publish 後遠端有自己的 commit hash，本機歷史會分岔：確認內容相同（`git diff --ignore-space-at-eol` 為空）後，先建備份 branch，再 fetch 並把本機 master 對齊 origin/master。對齊那一步會被 permission-lifecycle hook 擋下時，改請使用者手動執行。
- 不寫入密碼、token。
