# agent-framework 的 project-run b5 成果只存在本機備份分支，NAS／上游都沒有

## 現象

- 2026-11-03 的 /project-run 跑 `todo-project-run-guide-agents-to-done-20261102`。b5 是規則文字分支，橫跨 README、command、hook 和 gate。execute-item 已記錄 COMPLETE：`2026-11-02T17:47:42Z exec-20261103-gd-b5 COMPLETE items=89`。
- b5 的成果目前只有本機 commit `f20bcab`，標題是 "project-run b5: cycle-end/handoff/3-cycle BLOCKED rule text across README, command, hook and gate"。使用者在對話中擋下了上傳，所以沒有發布。
- 同一台機器（10401-DT-010）上，併發的 /close-check-rumi 跑了 git-fix Part A 步驟 4／5，把它存進兩個本機分支：
  - `backup/pre-sync-20261103-014349`（54f490a）：提交前的未提交內容快照。
  - `backup/pre-sync-20261103-015241`：f20bcab 本身。
- 之後本機 clone 已對齊 origin/master 07b8c8e。
- 新增的兩支測試 `self-test-spec-20261102-text.ps1`、`self-test-spec-20261102-sources.ps1` 都還沒出現在 NAS 上。
- 這兩個備份分支只在本機 clone，沒有推到上游。換機器或清掉 clone，內容就會遺失。

```reverify
check: nas git -C /home/jenkins/agent-framework log --oneline -1 -- skills/project-run/tests/self/self-test-spec-20261102-text.ps1
still-true-if: empty
```

## 為什麼 agent 不能直接處理

- 使用者在當次對話中明確擋下 b5 的上傳。依 /git-fix Part A 步驟 5，本機獨有內容不得自行發布到 NAS。
- 以 /simply-check 標準自評，b5 內有幾處沒有出處的內容：
  - README bullet 5「連續兩次沒結果也結束週期」。
  - README bullet 14 寫進了腳本參數細節。
  - 為了讓舊測試通過，回改了 SKILL 措辭："Tool or rule limit"、"filed in project-running-maintain"。
- 要不要先刪掉這些再發布，屬於規則內容的裁示，agent 不能自己定案。

## 建議下一步

1. 由使用者以 /project-run 接續 [[todo-project-run-guide-agents-to-done-20261102]]。
2. 從 `backup/pre-sync-20261103-015241` 取回 b5（例如 `git cherry-pick f20bcab`）。
3. 先刪除上面列出的無出處內容，讓測試跟著出處修改，不是回頭改規則去遷就測試。
4. 以 /gate-maintain 檢查，再經 `sync-upload-ahead -TempWorktree` 發布。
5. 發布後刪除兩個本機備份分支，並在 Session Log 補上 b5 的 COMPLETE 紀錄。

相關：[[close-check-rumi-item-20261103-020229-93bc-guide-agents-item-run-open-b5-unrecorded]]、[[close-check-rumi-item-20261103-020218-3f90-git-fix-backup-branches-await-merge]]（併發 session 從 git-fix 角度記的同一批備份分支）
