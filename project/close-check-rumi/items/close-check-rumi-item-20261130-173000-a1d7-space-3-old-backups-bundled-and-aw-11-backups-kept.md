# agent-space-rumi 三個舊 backup 分支以 Bundle 封存；agent-workspace 11 個 backup 分支保留未關閉

## 現象

2026-11-30 /close-check-rumi 步驟 3（電腦 10206-DT-016）依 git-fix Part A 第 9 步處理分支：

- agent-space-rumi：三個含未吸收內容的舊分支已用 `git-delete-branches -Bundle` 存到 NAS `/home/jenkins/git-bundles/agent-space-rumi/`（已驗證可還原）後在三層刪除：`backup__pre-item51-option3-reset-20261004-121135-310bc50e82f7.bundle`、`backup__pre-sync-20261029-142546-ef1621ddc730.bundle`、`backup__pre-sync-20261118-clone-space-591b07c318a9.bundle`。這些分支的 commit 與缺行數記在本 session 的 `branch-absorb.py` 輸出（transcript `43d4a893-abba-4d01-91e2-7c19a9933460`）。收尾後 agent-space-rumi 只剩 master，三層 HEAD 一致。
- agent-workspace：無本機 clone，NAS 與上游兩層 HEAD 皆 `9aeedcd1`，11 個 `backup/pre-sync-*` 分支兩層 SHA 一致，未關閉（另一個 live session 的 WIP 備份，由 [[close-check-rumi-item-20261130-062000-7be2-web-ui-peer-wip-backup-branches]] 追蹤）。

```reverify
manual: 需 ssh 查 NAS 分支與 git-bundles 目錄，無白名單唯讀指令可查
```

## 為什麼 agent 不能直接處理

- bundle 內的未吸收 commit 與其後的 master 編輯有衝突，自動合併可能蓋掉較新內容，是否仍要保留屬作者的價值判斷。
- 11 個 agent-workspace 備份屬仍可能在寫入的 peer session，git-fix 規定進行中的分支不關閉。

## 建議下一步

1. 若需要 bundle 內容：`git fetch <bundle> <branch>` 到暫存 repo，逐 commit 比對後以 cherry-pick 套到 master。無需要則保留 bundle 即可。
2. 7be2 處理完後，用 `git-delete-branches -Bundle` 關閉 agent-workspace 的備份分支。
