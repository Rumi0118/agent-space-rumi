# agent-workspace 在 10202-DT-005 沒有本機 clone，`git-sync-branches` 無法檢查其分支三層狀態

## 現象

2026-11-27 /close-check-rumi 步驟 3：對 `C:/Users/rumilu/.claude/agent-workspace` 執行 `git-sync-branches` 回 `not a git clone`。該 repo 只有 NAS 與上游兩層，本機沒有 clone，所以 Part A 步驟 9 的「三層分支 `missing_count`／`mismatch_count` 為 0」對它無法機械驗證；NAS 端舊 `backup/pre-sync-*` 分支數量未知。

```reverify
check: ls C:/Users/rumilu/.claude/agent-workspace/.git
still-true-if: exit-nonzero
```

## 為什麼 agent 不能直接處理

是否在每台機器 clone agent-workspace（容量大、內容多為共用資產）是使用者／框架的部署決策；git-fix 的「若存在才有本機層」規則允許不存在，但步驟 9 缺少兩層版本的檢查方式。

## 建議下一步

由 synology-agent-script 維護 session 讓 `git-sync-branches` 支援「無本機 clone」模式（只比較 NAS 與上游分支）；或以 backend 列出 NAS 端 agent-workspace 的 `backup/*` 分支，再依 git-fix 步驟 9 結案。

## 2026-12-01 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：git-sync-branches 對無本機 clone 回 not a git clone，建議讓 wrapper 支援只比 NAS 與上游兩層
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）
