# 2026-10-21 收尾：agent-workspace NAS 停在他人 rebase 中途，本 session 的 wiki-save commit 已在本地但尚未 push

## 現象
close-check-rumi 步驟 1 第二層 `/wiki-save` 用 synology-git-backend 發布到 agent-workspace 時，`publish` 的 `pull --rebase` 步驟失敗（SSH step failed exit 1）。事後查 NAS `/home/jenkins/agent-workspace`：`git status` 顯示「You are currently rebasing」（`.git/rebase-merge/` 只有 `autostash` 一個檔）、master 與 origin/master 分岔（本地 ahead 2、behind 1）。本地 log 頂端為 a5509a42（synocam-web-ui-autotest D011，他人 commit），其下是本 session 的 5f4d548b（`wiki: save session-20261021-150000-local-queue-overlap`，內容為 `00-SNQ-wiki/inbox/session-20261021-150000-local-queue-overlap.md`），origin/master 另有 9b1db54f（unblock-all-remaining）。工作區另有 synocam 舊輪次未追蹤檔。本 session 的 wiki 檔因此已在 NAS 工作區與本地 commit，但尚未到上游。

## 為什麼 agent 不能直接處理
rebase 中途的狀態與 autostash 歸屬不明（commit a5509a42 與 synocam 未追蹤檔都不是本 session 產生），可能是另一個 session 正在進行或半途中斷的 rebase；對它做 `rebase --continue`／`--abort`／`pull --rebase`／push 都會動到他人內容（規則：他人併發未提交內容一律不碰、判不準視為可能還在寫）。

## 建議下一步
下一輪先 `git -C /home/jenkins/agent-workspace status`：若 rebase 已結束且分岔已消失，確認 `git log origin/master` 含 5f4d548b（或其 rebase 後的版本）；若 rebase 仍停在原狀超過數小時，由 synocam 該輪的負責 session／使用者決定 `--continue` 或 `--abort`，完成後 push；之後若 wiki 檔不在上游，用 `synology-git-backend write`＋`publish` 重發。本 item 與 [[close-check-rumi-item-20261021-163000-a2b4-aw-peer-wip-skipped-at-r18-close]] 同源。

```reverify
check: nas git -C /home/jenkins/agent-workspace status -sb
still-true-if: contains ahead
```
