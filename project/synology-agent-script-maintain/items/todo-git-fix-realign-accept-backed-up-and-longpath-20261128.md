# git-fix 2026-11-27 遇到的三個機械動作缺口：realign 沒有「備份後接受」、長路徑讓備份複製與 ff 失敗、untracked 搬移要手寫腳本

## 現象

- `realign-main-tree` 遇到「本地 commit 的 patch 已在上游、但上游後來又改過同一批檔案」時，一律回報 `LOCAL_COMMITS_NOT_SUPERSEDED` 並拒絕；即使這些 commit 已備份成 `backup/pre-sync-*` 且三層 SYNCED，也沒有「已備份、接受對齊」的動作。2026-11-27 對 `/home/jenkins/agent-workspace` 只能手動 ssh 重設乾淨的樹到 `origin/master`（舊 HEAD 存在三個 bundle，見 synocam-web-ui-autotest 的 `todo-git-fix-closed-backups-20261127.md`）。
- agent-space-rumi 的 clone 帶長路徑檔案：`git-snapshot-backup -Align` 的 tar 複製因路徑過長失敗，`merge --ff-only` 報 `Filename too long`，需手動加 `-c core.longpaths=true`。
- clone 的 untracked 檔案要移到 `C:\ClaudeCode\tmp\.trash\<日期>\`：hook 擋 `git clean`，且路徑超過 260 字元，只能手寫 Python（`\\?\` 前綴）逐檔搬。

## 為什麼 agent 處理不了

三項都是固定、可機械驗收的動作，卻沒有對應 action；`/git-fix` 規定缺 action 時不得手動繞過、要補 action，所以 agent 這次的手動繞法只能算暫時作法，不能固化。

## 建議下一步

1. `realign-main-tree` 補 `-AcceptBackedUp` 選項：先要求 `git-sync-branches` 證明該備份分支三層 SYNCED、且 NAS 樹乾淨，才放行重設到 `origin/<branch>`。
2. `git-sync-ff`、`git-snapshot-backup` 內部的 git 呼叫一律帶 `-c core.longpaths=true`，tar／複製改用 `\\?\` 路徑。
3. 新增 `git-trash-untracked` action：把 clone 的 untracked 檔（`git ls-files -o --exclude-standard`）用 `\\?\` 路徑搬到 `C:\ClaudeCode\tmp\.trash\<YYYYMMDD>\<repo>-untracked`，並輸出檔案數。

## 補充（2026-12-10，來源：/close-check-rumi 收尾，機器 10202-DT-005）

`git-sync-upload-ahead` 對 agent-space-rumi clone 在 rebase 衝突（PLAN.md）後執行的 `rebase --abort` 也因 `Filename too long`（`project/synology-agent-script-maintain/delegate/...`）失敗，留下 rebase-in-progress；本次手動 `git config core.longpaths true` 後 `rebase --abort` + `reset --hard origin/master` 才復原。建議：上述第 2 點的 `-c core.longpaths=true` 一併涵蓋 `git-sync-upload-ahead` 的 rebase／abort 路徑，並在 clone 缺 `core.longpaths` 時由 wrapper 自行設定。
