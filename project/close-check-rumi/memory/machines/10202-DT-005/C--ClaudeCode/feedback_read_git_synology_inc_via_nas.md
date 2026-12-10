---
name: feedback-read-git-synology-inc-via-nas
description: 本機 Windows 不能直接 clone/讀 git.synology.inc 的 repo（金鑰沒註冊），一律在 NAS clone 再用 synology-git-backend 讀
metadata:
  node_type: memory
  type: feedback
  originSessionId: cc5dc790-f446-4f4f-b937-9b2b41c2c812
  modified: 2026-12-08T09:43:45.769Z
---

本機 Windows 連 `git@git.synology.inc` 一定失敗，不要再嘗試本機 `git clone` / `git ls-remote`：

- 2026-12-08 查證：本機 `known_hosts` 原本沒有 git.synology.inc（錯誤 `Host key verification failed`）；補上 host key 後仍是 `Permission denied (publickey)`——本機 `~/.ssh/id_ed25519` 沒註冊在 git.synology.inc。能連 git.synology.inc 的只有 NAS（rumi725p，jenkins host）。
- 這是 [[synology-git-backend]] 的設計：本機 → NAS working tree → git.synology.inc 兩跳，本機從不直連上游。

**Why:** 使用者 2026-12-08：「你讀不到 repo 這個問題記錄老是發生 只要開啟新 session 你就會犯病」，要求照 synology-git-backend 的方式做。

**How to apply:** 使用者給 `https://git.synology.inc/<group>/<repo>` 要讀內容時：
1. 在 NAS clone 到 `/tmp/<名稱>`：`ssh -p 23231 root@rumi725p.synology.me "git clone --depth 20 git@git.synology.inc:<group>/<repo>.git /tmp/<名稱>"`（NAS 這端可直連）。
2. 用 backend 讀（`-RemoteRoot` 在 Git Bash 寫 `//tmp/<名稱>`）：
   `powershell -NoProfile -File "C:\Users\rumilu\.claude\skills\synology-git-backend\synology-git-backend.ps1" -Action list -RemoteRoot //tmp/<名稱>`；讀檔用 `-Action read`、搜尋用 `-Action grep` / `find`、歷史用 `-Action log`。
3. 讀完請使用者刪 `/tmp/<名稱>`（`rm -rf` 會被 permission-lifecycle hook 擋）。
- 寫入 agent-workspace 等 repo 一律走 backend（見 [[feedback-agent-workspace-auto-commit-push]]），不在 NAS 上手動 `git push`。
