# 本機暫存 worktree wt-sgbbase／wt-sgbguard 殘留，移除被 hook 擋下

## 現象
- 2026-10-22 sgb upload guard 工作留下兩個 git worktree：`C:\Users\rumilu\AppData\Local\Temp\wt-sgbbase`（RED 基準樹，已無用）與 `C:\Users\rumilu\AppData\Local\Temp\wt-sgbguard`（內容已全數發布到上游，commit `77c403e` 對應上游 `fd11d28`）。移除目錄需要遞迴刪除，PreToolUse hook 會擋遞迴強制刪除指令。

```reverify
manual: local path not portable
```

## 為什麼 agent 不能直接處理
- hook 硬擋遞迴刪除；依收尾規則 4 應移到 `C:\ClaudeCode\tmp\.trash\<日期>\`，但 worktree 目錄含 `.git` 連結檔，需先 `git worktree remove`，該步仍需確認無他 session 使用。

## 建議下一步
- 下次收尾在確認無其他 session 使用後，`git worktree remove` 兩個目錄；wt-sgbguard 的 `execution/` 證據副本已在上游 archive 內，可一併移除。

## 本地佇列

（2026-10-25 /auto-project-run 加入）

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/close-check-rumi/items/close-check-rumi-item-20261022-130600-b2e5-wt-sgbbase-worktree-removal-blocked.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ccr-cls-b2e5 | delegate/ccr-cls-b2e5/out/classify.tsv | 待回收 |

## State Tracker

- 2026-10-25：分類 task `ccr-cls-b2e5` 已上本地佇列，回收前不要自行製作。
