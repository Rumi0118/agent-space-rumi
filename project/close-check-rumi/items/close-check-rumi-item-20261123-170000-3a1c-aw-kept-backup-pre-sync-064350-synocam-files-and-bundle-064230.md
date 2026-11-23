# agent-workspace：保留的 backup/pre-sync-20261123-064350（他人 synocam 未提交檔）與 064230 bundle

## 現象

2026-11-23 /close-check-rumi 步驟 3：本機 agent-workspace clone 有他人未提交的 synocam 檔案，已存入 `backup/pre-sync-20261123-064350`（tip `e8e76f48`，clone／NAS／上游三層 SYNCED）後才對齊。另一個 `backup/pre-sync-20261123-064230-clone` 因含 37 個 11/20 本地獨有 commit（吸收率 97%）與 delegate 殘檔，已做成 NAS bundle `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261123-064230-clone-bf88afd3d04a.bundle` 後刪分支。
branch-absorb 對 064350 回報「100%、0/0」（空洞結果），我曾據此誤刪一次，查 `git show --stat` 才發現內容是他人檔案，已從 NAS 取回 sha 重建分支。

```reverify
check: git -C C:/Users/User/.claude/agent-workspace branch --list backup/pre-sync-20261123-064350
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

分支裡的 synocam 檔案屬另一個 session／專案，是否已被原作者以較新版本取代，只有原作者能判斷；bundle 內 37 個 commit 吸收率未達 100%，是否有未併入的價值也需原作者確認。

## 建議下一步

1. synocam 所屬專案的 session 用 `git show --stat backup/pre-sync-20261123-064350` 核對內容，需要者併回其專案，確認後以 `git-delete-branches -Bundle` 結案。
2. 確認 bundle 內 3% 未吸收部分無價值後，bundle 才可清除。
