# agent-framework 的 record-command UTF-8 修正（e8b6755）只在本機備份分支，尚未上傳

## 現象

- 2026-11-03 `/close-check-rumi` 步驟 3（`/git-fix` Part A）：本機 `~/.claude/agent-framework` 有一個 NAS 與上游都沒有的本機獨有 commit `e8b6755`（「record-command: give PowerShell children UTF-8 so CJK output is not recorded as ?」，含自測）。
- 依 `/git-fix` Part A 步驟 5，已建 `backup/pre-sync-20261103-094128` 保存該 commit，master 已對齊 `origin/master`；`e8b6755` 目前只存在於這台電腦的備份分支。
- 相關：[[close-check-rumi-item-20261103-020229-926c-fw-project-run-b5-commit-only-on-local-backup-branch]]（同類問題，b5 `f20bcab`）；project-running-maintain 已有 `todo-record-command-pwsh-child-no-self-test-20261103`。

```reverify
manual: local path not portable
```

## 為什麼 agent 不能直接處理

- agent-framework 是共用治理資產，push 需使用者授權；收尾沒有人可授權。
- `/git-fix` 規定不得自行把本機獨有內容發布到 NAS。

## 建議下一步

1. 使用者確認 `e8b6755` 要不要上傳：要的話在該機把 `backup/pre-sync-20261103-094128` 的 commit cherry-pick 到 master 後，走 `git-sync-upload-ahead` 發布。
2. 發布後四台 PC 跑 `/framework-install` 與 `/framework-verify`；不要的話刪除該備份分支。
