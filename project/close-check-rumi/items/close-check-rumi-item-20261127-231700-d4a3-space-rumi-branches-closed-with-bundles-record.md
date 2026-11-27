# agent-space-rumi 三個未完全吸收的備份分支已以 bundle 收尾（保存路徑紀錄）

## 現象

2026-11-27 /close-check-rumi 步驟 3 Part A 步驟 9：branch-absorb 顯示下列三個分支未 100% 併入 master，且與 master 後續改動衝突，依 `git-fix` 以 `git-delete-branches -Bundle` 收尾（三層皆已刪除，bundle 已驗證可還原）：

- `backup/pre-item51-option3-reset-20261004-121135`（`310bc50e`）→ `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-item51-option3-reset-20261004-121135-310bc50e82f7.bundle`
- `backup/pre-sync-20261029-142546`（`ef1621dd`）→ `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261029-142546-ef1621ddc730.bundle`
- `backup/pre-sync-20261118-clone-space`（`591b07c3`）→ `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261118-clone-space-591b07c318a9.bundle`

另 8 個 100% 吸收的 backup 分支已直接刪除，agent-framework（1 個）與 agent-knowledge（5 個）的 backup 分支亦同。

```reverify
check: nas ls /home/jenkins/git-bundles/agent-space-rumi
still-true-if: contains backup__pre-sync-20261029-142546-ef1621ddc730.bundle
```

## 為什麼 agent 不能直接處理

這三個分支內容是否還有值得手動併回 master 的行，需要熟悉當時 item 51 等專案脈絡的人判斷；機械比對只能確定「不是 100% 吸收」。

## 建議下一步

需要時 `git fetch <bundle> <branch>` 還原後，用 `git diff master...FETCH_HEAD` 看缺的行；確認無價值後可把這三個 bundle 移到 `/home/jenkins/agent-space-rumi/archived`。
