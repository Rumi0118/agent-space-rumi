---
name: feedback-agent-space-rumi-nas-repo-push-topology
description: agent-space-rumi 本機 clone 的 origin 直接指向 NAS 上那份 checked-out working tree 本身，不是 git.synology.inc，直接 push 一定被拒
metadata:
  node_type: memory
  type: feedback
  originSessionId: bb93bc9f-ec3d-44a8-9109-e38aae102dde
  modified: 2026-09-30T07:29:43.890Z
---

`C:\Users\User\.claude\agent-space-rumi`（本機 Windows clone）的 `git remote origin` 指向 `ssh://root@rumi725p.synology.me:23231/home/jenkins/agent-space-rumi`——這正是 `synology-git-backend.ps1` 透過 SSH 操作的同一份 NAS 端 non-bare、已 checkout 的 working tree repo。那份 NAS 端 repo 自己的 origin 才是 `git.synology.inc:rumilu/agent-space-rumi.git`。

**Why**：從本機 clone 直接 `git push` 到這個 origin 會被 git 擋下（"refusing to update checked out branch"），因為目標是別人正在 checkout 的分支，不是純 bare repo。唯一能落地改動的管道是 `synology-git-backend.ps1 -Action publish`——它是在 NAS 端本地對 NAS 自己的 upstream（`git.synology.inc`）做 commit+push，這條路徑才被允許。

**How to apply**：在 `agent-space-rumi` repo（或任何類似「本機 clone + NAS 端 working tree」雙層結構的 repo）需要真正發布改動時，一律走 `synology-git-backend.ps1 -Action publish`，不要嘗試從本機 clone 直接 `git push`。本機 clone 只適合拿來 diff/比對，不是發布管道。相關連線參數見 [[reference_synology_git_connection]]（雖然該篇記的是 claude-skills/agent-workspace repo，連線 host/port/user/key 共用）。
