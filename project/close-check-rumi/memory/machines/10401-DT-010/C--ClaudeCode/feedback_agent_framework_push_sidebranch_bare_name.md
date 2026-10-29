---
name: feedback-agent-framework-push-sidebranch-bare-name
description: agent-framework 本機 clone push 時，NAS 主機端 merge 側分支要用裸名稱、不可加 origin/ 前綴
metadata:
  node_type: memory
  type: feedback
  originSessionId: 7517cfba-fe27-4962-a076-09193dc3a8ae
  modified: 2026-10-16T06:20:37.052Z
---

`agent-framework` 在 NAS 端是非 bare、checked-out-branch 的 working tree，本機可寫 clone 無法直接
`git push` 到它（目標分支正被 checkout 會被拒絕）。既有 workaround：本機建側分支（如 `_sync-<sha>`）
push 上去，再 ssh 進 NAS 主機對該側分支 `git merge` 到目標分支。

**關鍵細節**：NAS 主機端 merge 時必須用側分支的**裸名稱**（如 `_sync-<sha>`），不可加 `origin/` 前綴。

**Why**：NAS 主機自己的 `origin` 指向另一個完全不同的上游（`git@git.synology.inc:snq/agent-framework.git`），
側分支 push 上去後在 NAS 本機落地為單純本地分支，不在任何 remote-tracking 命名空間（`origin/...`）底下；
誤用 `origin/_sync-<sha>` 會因為該 ref 不存在而 merge 失敗。

**2026-10-15 補充**：不必 ssh 的現成路徑是 `synology-agent-script.ps1 git-sync-upload-ahead -RepoName agent-framework -ClonePath ~/.claude/agent-framework -RemoteRoot /home/jenkins/agent-framework -Branch master`（git-bash 下要先 `export MSYS_NO_PATHCONV=1`；本機若落後就先 rebase 到 origin/master）。已驗證可以推到 NAS 和上游，代價有兩個：本機多個 commit 會被壓成一個 `sync:` commit（原 commit 留在 `backup/pre-sync-*` 分支），檔案裡孤立的 CR 會變成空行。已記錄為 synology-agent-script-maintain 的待辦 `todo-upload-ahead-squash-messages-and-lone-cr-20261016`。

**How to apply**：往後任何需要從本機 `agent-framework` clone push 到 NAS 的場合，side-branch push 後，
ssh 進 NAS 執行 `git merge <側分支裸名稱>`（不要寫成 `origin/<側分支>`）。已同步記錄一筆待辦到
`agent-space-rumi/project/synology-agent-script-maintain`（2026-10-03），建議固化成腳本封裝整套
side-branch push → NAS merge → NAS push 上游 → 清側分支的流程，見該專案 item
`todo-agent-framework-push-sidebranch-bare-name-20261003.md`。
