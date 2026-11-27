# git-sync-* action 不帶 -Branch 就 throw，應預設為 repo 主分支

## 現象

`synology-agent-script.ps1` 的 `git-sync-upload-ahead`、`git-sync-ff`、`git-snapshot-backup` 等 action 在沒傳 `-Branch` 時直接 `throw "-Branch required"`（script 第 701、737、832、1110 行）。2026-11-18 /git-fix 對四個 repo 收尾時，每次都是先撞這個錯再補 `-Branch master` 重跑；四個 repo 的主分支都是 `master`，這個參數每次都是固定值。

## 為何 agent 不能直接處理

這是不需要 LLM 判斷的固定動作，只是記錄它存在；改 wrapper 預設值屬於 synology-agent-script 的行為變更，要依本專案流程（SPEC／測試）處理，不在 session 收尾中順手改。

## 建議下一步

1. 沒傳 `-Branch` 時改用 clone 的 `git symbolic-ref --short refs/remotes/origin/HEAD`（去掉 `origin/`），取不到再退回 `master`，並在輸出 JSON 裡標示 `branch_source: default`。
2. 補測試：不帶 `-Branch` 跑 `git-sync-ff` 對乾淨 clone 回 OK。

## 來源

2026-11-18 /git-fix session（close-check-rumi 步驟 1 Intent 2）。

## 合併（2026-11-27，/auto-project-run review-3）

- merged：併入 [todo-repo-registry-config-for-sync-actions-20261002](../items/todo-repo-registry-config-for-sync-actions-20261002.md)；理由：branch 預設值屬 repo registry 設定的一部分。
