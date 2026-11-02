# 2026-11-02 token-saving review 收尾留下的分支與 .trash 目錄，刪除被 hook 擋，待人工清理

## 現象

2026-11-02 `/close-check-rumi`（10202-DT-005，token-saving `/auto-project-run` review 收尾）留下下列殘留。內容都已經發布到上游，留著只佔空間：

- `C:\ClaudeCode\agent-workspace` 的分支 `trash/20261102-ts-review-pub`（`b2e56ded`）：review 發布用的暫存分支。內容已發布為 agent-workspace 上游 `1dd711f9`。用 `git branch -D` 刪除會被 permission-lifecycle hook 擋，所以改名成 `trash/` 前綴留著。
- `C:\ClaudeCode\tmp\.trash\20261102\`（約 1.4 MB）：`rv/`、`ts-pub-lf/`、`tscol/`。這是 review 期間的重驗、LF 匯出與佇列回收暫存，依收尾規則 4 移到這裡，等之後清理。
- `C:\Users\rumilu\.claude\agent-space-rumi` 由 wrapper `git-sync-upload-ahead` 自動建立的備份分支：
  - `backup/pre-sync-20261102-030459`（`1ce986a`，等價內容已發布為 `f7c060d`）
  - `backup/pre-rebase-20261102-031132`（`d3420a4`）
  - `backup/pre-sync-20261102-031234`（`bd1daec`）
  - 後兩個是同一筆 MEMORY 快照刷新，等價內容已發布為 `9d0ecfb`。

```reverify
check: git -C C:/ClaudeCode/agent-workspace branch --list trash/20261102-ts-review-pub
still-true-if: nonempty
check: test -d C:/ClaudeCode/tmp/.trash/20261102
still-true-if: exit0
check: git -C C:/Users/rumilu/.claude/agent-space-rumi branch --list backup/pre-sync-20261102-031234
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

- 強制刪除分支（大寫 D）和遞迴強制刪除目錄，會被 permission-lifecycle 的 PreToolUse hook 擋下。收尾規則 4 規定被擋的刪除只能移到 `.trash` 留待人工清理，不得繞過 hook。
- 一般的 `git branch -d` 會因為這些分支沒有合併進本機 master 而拒絕：內容是用 temp worktree 或 squash 發布的，commit 不同，只有內容等價。

## 建議下一步

1. 在終端機自己執行以下動作：
   - 在 `C:\ClaudeCode\agent-workspace` 刪除 `trash/20261102-ts-review-pub`。
   - 在 `C:\Users\rumilu\.claude\agent-space-rumi` 刪除上列 3 個 `backup/*-20261102-03*` 分支。
   - 刪除 `C:\ClaudeCode\tmp\.trash\20261102\` 整個目錄。
2. 刪除前如果要再確認一次內容等價，可以跑以下指令（2026-11-02 已跑過一次）：
   - `git -C C:/ClaudeCode/agent-workspace diff --stat b2e56ded 1dd711f9 -- asset-maintain/token-saving`：2026-11-02 的結果是 8 個 `delegate/*/check.sh` 只差檔案模式，`0 insertions(+), 0 deletions(-)`，內容一致。
   - `git -C C:/Users/rumilu/.claude/agent-space-rumi diff bd1daec 9d0ecfb -- project/close-check-rumi/memory/machines/10202-DT-005`：輸出為空。
   - `git -C C:/Users/rumilu/.claude/agent-space-rumi diff 1ce986a f7c060d -- project/synology-agent-script-maintain`：輸出為空。
3. 清完後，下一輪 reverify 會判為 RESOLVED，屆時封存本 item。同類先例見 [[close-check-rumi-item-20261028-101331-77c4-trash-20261028-cleanup]]。
