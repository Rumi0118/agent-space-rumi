---
name: feedback-git-backend-publish-ignorenoise-rebase-gap
description: synology-git-backend publish 的 -IgnoreNoise 與工具內建 git pull --rebase 衝突；已知工具落差與人工繞法
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 21074e93-f4b5-42e6-84b7-174b8ac7be57
  modified: 2026-09-18T08:32:38.613Z
---

`synology-git-backend.ps1 publish` 遇到 `-Paths` 範圍外的雜訊檔（其他 session 的未 commit 改動）時會 refuse，用 `-IgnoreNoise` 可只 commit 指定的 `-Paths` 檔案、刻意不動雜訊檔。但工具在該次 commit 之後仍會自動跑內建的 `git pull --rebase origin` 步驟，只要雜訊檔還留在工作樹上未 commit，這一步就會被 git 拒絕（`cannot pull with rebase: You have unstaged changes`）——這是工具本身的落差（`-IgnoreNoise` 沒有連動跳過後續的 pull-rebase），不是使用者操作錯誤。

**Why**：本 session（2026-09-18）在 publish `svs-camera-api-mismatch` 相關 backlog item 時遇到兩次，皆靠手動 SSH 診斷才排除，若不記錄下次還會重新診斷一遍。

**How to apply**：遇到 `-IgnoreNoise` 之後的 publish 卡在 pull-rebase 失敗時，不要當成 push 失敗去重試整個 publish；改為手動 SSH 進 remote repo，確認：(1) `git status`／`git log` 核對剛才那次 commit 確實存在且正確疊在既有 history 之上；(2) 本機分支名稱是否與 `remote.origin.push` 的 refspec 相符（見該 repo若有固定 refspec，例如 `refs/heads/master:refs/heads/Rumi`，push 時要用該 refspec，不能單純 `git push`）；(3) 確認無誤後直接 `git push origin <local-branch>:<remote-branch>`，繞過工具的 pull-rebase 步驟即可，因為此情境下 remote 端沒有真的需要 pull 進來的新內容，只是雜訊檔卡住了工具的自動流程。

[[reference-synology-git-backend-tool]]
