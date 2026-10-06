# item 74：`agent-space-rumi` 本機 clone 第六度 `DIVERGED`（ahead 2 / behind 7），測試合併 `project/synology-agent-script-maintain/STATE.md` 內容衝突，已 `merge --abort` 停下

來源：`/close-check-rumi` 2026-10-07 步驟 2／步驟 4。與 [[close-check-rumi-item-64-agent-space-rumi-fifth-diverged-wider-gap-clean-merge-commit-blocked-again]] 同型。

## 現象

- NAS `/home/jenkins/agent-space-rumi` 與上游 `git.synology.inc` 一致（HEAD `fa216f1`）且工作樹乾淨。
- 本機 `~/.claude/agent-space-rumi` 在 `2c85286`，`ahead 2 / behind 7`：
  - 本機獨有（作者 rumilu，另一個 session 在本機 clone 直接 commit、沒有發布到 NAS）：
    - `a4db83a` synology-agent-script-maintain: Contract for git-sync-upload-ahead Force-not-forwarded fix (heavy path)
    - `2c85286` synology-agent-script-maintain: Plan for upload-ahead Force fix, incl. ancestor check and tests/self scope (Plan QA Gate passed)
    - 兩者只動 `project/synology-agent-script-maintain/STATE.md`、`items/todo-nas-basehash-guard-no-baseline-helper-20260911.md`、新檔 `items/todo-git-sync-upload-ahead-force-not-forwarded-20261006.md`。
  - NAS 獨有 7 個 commit（`fa216f1`、`d5c255c`、`830af21`、`a6a3ad1`、`39aec7b`、`795b1f5`、`e2d2a64`）：close-check-rumi items 68–73、script-maintain 的 publish-moved-path 待辦、permission-lifecycle 硬擋規則還原。
- 本輪做 `git merge --no-commit --no-ff origin/master` 測試：只有 `project/synology-agent-script-maintain/STATE.md` 內容衝突（雙方都改了待辦索引表同一區段），其餘檔案自動合併。已 `merge --abort`，本機 clone 回到原狀（工作樹乾淨，未丟任何東西）。
- 因同步狀態是 `DIVERGED`，步驟 4 `/space-verify` 依規定不跑部署層檢查，`/space-install` 也依規定拒絕執行（DIVERGED 需要人工決定）。

## 為什麼 agent 不能直接處理

- 本機獨有的兩個 commit 是另一個 session 正在進行的重量路徑（Contract→Plan）工作，Plan QA Gate 剛通過、Execute 還沒開始；代為合併或對齊會動到對方進行中的 STATE.md 與待辦檔。
- STATE.md 衝突是索引表內容（雙方各新增／改寫不同列），保留哪些列、順序怎麼排要看擁有者意圖，不是機械可定。
- 步驟 2 的規則：測試合併有衝突就 `merge --abort`、列清單停下，不自動決定合併策略。

## 建議下一步

1. 負責 git-sync-upload-ahead Force 修復的 session（或使用者）在本機 clone 執行：先 `git fetch`，再 `git merge origin/master`，手動解 `project/synology-agent-script-maintain/STATE.md`（保留雙方新增的索引列，注意 `fa216f1` 已改寫 publish-moved-path 那幾列的摘要），commit 後用「差異上傳到 NAS 由 NAS 端唯一一次 commit+push」的做法把兩個 Contract/Plan commit 的內容發布出去（本機不能直接 push，origin 是 NAS 的工作樹）。
2. 發布後本機 `checkout -B master origin/master`（先建 `backup/pre-sync-<時間戳>` 分支），再重跑 `/space-verify`（預期 `OK`）與 `/space-install`（若部署層非 OK）。
3. 結構性對策：本機 clone 上不要直接 commit 到 master（應走 backend 發布），避免每輪都重複 DIVERGED；可併入 [[close-check-rumi-item-64-agent-space-rumi-fifth-diverged-wider-gap-clean-merge-commit-blocked-again]] 與 [[close-check-rumi-item-63-concurrency-guard-needed]]。
