---
name: feedback-gitlab-via-jenkins
description: GitLab (git.synology.inc) 的 git 操作必須透過 Jenkins DS725+ SSH，不能從 Windows 直連
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 70951591-95d8-4d73-b34d-c44cd74e2753
  modified: 2026-10-02T04:29:02.929Z
---

不要直接從 Windows 嘗試連線或測試 git.synology.inc（無論 HTTPS 或 SSH）。

**Why:** GitLab 的認證/token 設定在 DS725+ Jenkins 機器上，Windows 端沒有對應憑證。

**How to apply:** 所有 GitLab repo 的 git 操作（clone/pull/push/show 等）一律透過 SSH 到 Jenkins，套用到任何 repo（不限舊 claude-skills——2026-10-02 起新四庫 `agent-framework`/`agent-knowledge`/`agent-workspace`/`agent-space-rumi` 的安裝流程本身就是走這個模式）：
```
ssh -p 23231 -i ~/.ssh/id_ed25519 root@rumi725p.synology.me "git -C /home/jenkins/<repo> <command>"
```
