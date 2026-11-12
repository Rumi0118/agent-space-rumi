---
name: backup-and-branch-disposal
description: 備份／暫存檔一律照 /close-check-rumi 收尾規則處理、git 分支問題一律照 /git-fix 處理，都不必問使用者
metadata:
  node_type: memory
  type: feedback
  originSessionId: 0436e524-9180-4910-a2ba-a3a5b5c9af44
  modified: 2026-11-06T07:40:33.151Z
---

備份與暫存檔（Office 文件覆蓋前備份、/tmp 暫存、匯出檔等）一律依 `/close-check-rumi` 的「Session 收尾要求」2～4 條自行處理，不要問使用者「可以刪嗎」：確定零價值就直接刪；有疑慮就打包後用 synology-agent-script `archive-move` 搬到 NAS（SHA256 驗證後才刪本機）；hook 擋刪除就移到 `C:\ClaudeCode\tmp\.trash\<YYYYMMDD>\`。線上（Drive）備份先匯出到本機一起 archive-move，再 `drive delete`。

git 分支問題（多餘的 backup 分支、只在某一層的分支等）一律依 `/git-fix` 處理，不要叫使用者手動 `git branch -D`：先讀 agent-space-rumi upstream 最新版 git-fix SKILL（本機 clone 可能落後），`branch-absorb.py` 量到 100% 的分支用 wrapper `git-delete-branches` 三層一起刪。

**Why:** 使用者 2026-11-06 說「備份都依照 /close-check-rumi 裡面的方法處理 / 幫我記錄下來不要再問」「git branch 的問題依照 /git-fix 處理 / 也是記錄下來」。

**How to apply:** 任何專案收尾遇到備份、暫存或分支殘留時直接照做，事後在回覆與 STATE 說明處理結果即可。archive-move 前先確認 shell 工作目錄不在要搬的資料夾裡，否則本機刪除會失敗。相關：[[decide-by-spec-not-user]]
