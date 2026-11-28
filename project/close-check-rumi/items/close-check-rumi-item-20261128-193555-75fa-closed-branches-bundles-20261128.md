# 2026-11-28 以 bundle 收尾的三條分支（保存路徑紀錄）

## 現象

2026-11-28 /close-check-rumi 步驟 3 Part A 步驟 9，下列分支以 `git-delete-branches -Bundle` 收尾（三層皆已刪除，bundle 已驗證可還原）：

- agent-space-rumi `tmp-local-5d64` → `/home/jenkins/git-bundles/agent-space-rumi/tmp-local-5d64-5d64398c0fc7.bundle`
- agent-workspace `backup/pre-sync-20261128-105710`（branch-absorb 新增行 100% 已在 master）→ `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261128-105710-648a8f2149f2.bundle`
- agent-framework `backup/pre-sync-20261128-111517-clone` → `/home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261128-111517-clone-616f247024e1.bundle`

另 NAS agent-framework 的 `__pycache__` 已移到 NAS `/tmp/trash-20261128/agent-framework/`。

```reverify
check: nas ls /home/jenkins/git-bundles/agent-framework
still-true-if: contains backup__pre-sync-20261128-111517-clone-616f247024e1.bundle
```

## 為什麼 agent 不能直接處理

`tmp-local-5d64` 與 framework clone 備份分支未 100% 併入 master，是否仍有值得手動併回的行需熟悉當時脈絡的人判斷；機械比對只能確定「不是 100% 吸收」。

## 建議下一步

需要時 `git fetch <bundle> <branch>` 還原，以 `git diff master...FETCH_HEAD` 檢視缺的行；確認無價值後把 bundle 移到 `/home/jenkins/agent-space-rumi/archived`。
