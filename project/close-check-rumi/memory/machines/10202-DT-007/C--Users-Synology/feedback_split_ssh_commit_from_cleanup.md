---
name: feedback-split-ssh-commit-from-cleanup
description: 對 claude-skills repo 做 commit-push 時，把 ssh commit-push 跟 cleanup／Remove-Item 拆成兩個 PowerShell tool call，不要塞同一塊
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 1891c6ea-c2b8-4541-a658-732bdad44be4
  modified: 2026-07-24T08:25:24.517Z
---

對 claude-skills repo（或任何長流程遠端操作）做 commit-push 時，**ssh 那段** 一定要單獨一個 PowerShell tool call，**後面不接** `Remove-Item` 或任何本機 cleanup。

**Why**：Windows PowerShell 環境有一個會擋 `Remove-Item` 的 guard（見 [[reference-synology-git-commit-gotchas]] Gotcha 1），即使刪的是 `$env:TEMP` 內的合法暫存檔也可能中鏢。一旦命中，**整個 tool call 中止**，前面看似跑過的 ssh 動作實際到底提交/推送了沒無法從 output 直接判斷。使用者在 v1.4.0 sync 時就撞到這一次——第一次以為 commit 完了，`git status` 一查其實還在 unstaged。

**How to apply**：
- ssh commit-push 那塊 tool call **只做**：`git add / commit / push / log`；**不加**任何 `Remove-Item`、`Remove-*`、`del` 之類的 cleanup 指令
- 本機暫存檔要清就**另開一個 tool call**跑；沒清也不會出事（`$env:TEMP` 自然回收）
- 執行完 push 後一定要用另一次 tool call 跑 `git log --oneline -3 && git status` 驗證有真的進 remote

搭配 [[reference-synology-git-commit-gotchas]] 的完整 pattern 使用。
