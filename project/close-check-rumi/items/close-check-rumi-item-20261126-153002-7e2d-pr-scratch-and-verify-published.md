# C:\ClaudeCode\pr（80MB project-run 暫存）未清理，且先前 project-run 發布未跑 verify-published

## 現象

- `C:\ClaudeCode\pr\` 約 80MB，內含已發布的 project-run 暫存與 fm.json；另有 `C:\ClaudeCode\run\pr\` worktree 與 `C:\ClaudeCode\work-af`、`C:\tmp\base-wt` 殘留 worktree（指向已刪分支）。
- 先前 project-run 的發布未執行 `verify-published`。
- agent-workspace 本輪備份分支：`backup/pre-sync-20261126-145004`（5 個 deploy-state-model item commit）、`backup/pre-sync-20261126-065108-clone`（item.md 未提交修改），皆三層同步；該 item 為其他 session 進行中，內容待其合併。

```reverify
manual: 需確認這些目錄是否仍被進行中的 project-run 使用
```

## 為什麼 agent 不能直接處理

目錄與 worktree 可能仍被進行中的 session 使用，判不準；備份分支上的 commit 屬他人未完成工作。

## 建議下一步

相關 session 結束後：`git worktree prune`，將 `C:\ClaudeCode\pr` 以 `archive-move` 封存；對先前發布跑 `verify-published`；由 deploy-state-model item 的 session 將備份分支 rebase／cherry-pick 回 master 後以 `git-delete-branches -Bundle` 關閉。
