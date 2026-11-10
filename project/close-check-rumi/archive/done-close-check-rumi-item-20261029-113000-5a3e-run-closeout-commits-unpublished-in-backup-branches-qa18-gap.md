# project-run 結案 item 的產出 commit 沒有發布，只留在兩個 backup 分支；qa-18 缺口也尚未補

## 現象

2026-10-29 執行 /close-check-rumi 步驟 2 時，本機 clone 有 NAS 沒有的 commit，依規則先備份再對齊 origin：

- `C:\Users\User\.claude\agent-framework`：備份分支 `backup/pre-sync-20261029-105924`，內含 4 個獨有 commit（7199aeb、d187d3e、049881e、a6c865c）。
- `C:\Users\User\.claude\agent-space-rumi`：備份分支 `backup/pre-sync-20261029-105924`，內含 2 個獨有 commit（398a2ad、25785f7）。

這些 commit 是 `/project-run`（item `close-check-rumi-item-20261023-131500-7d2e-project-run-closeout-not-using-archive-item-py`）執行時在本機寫的產出，該次 run 在 gate-qa 第 5 輪以不收斂停止（NON-CONVERGENCE）結束，產出一直沒有經 NAS 端發布。停止原因是 qa-18 答 no：`skill/auto-project-run/USER-PROMPT.md` 最後一筆仍是 2026-10-27，沒有附加觸發這次更新的使用者原話（asset-set Completion 第 6 步）。分析與 handoff 已發布在 agent-workspace commit 1ae86c6d、d9876241。

```reverify
check: git -C C:/Users/User/.claude/agent-framework branch --list backup/pre-sync-20261029-105924
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

步驟 2 規定本機 clone 是唯讀鏡像，獨有內容只能備份、不得自動發布到 NAS，是否需要經 NAS 端重做要由使用者日後裁示。另外該 run 已以不收斂停止結束，重開一輪屬於 project-run 的 takeover 流程，不是收尾步驟的權限範圍。

## 建議下一步

1. 依 handoff 紀錄的四步：先對 project-run 與 auto-project-run 兩個變更 skill 逐項核對 asset-set Completion，把使用者原話附加到 `skill/auto-project-run/USER-PROMPT.md`；在明確路徑 commit；以 takeover 開新一輪 gate-qa。
2. 該內容要進 NAS 時，從兩個備份分支 cherry-pick 或重做到 NAS 端，framework 用 git-sync-upload-ahead 路線，space 注意備份分支裡有未追蹤的 `skill/auto-project-run/script/__pycache__/` 不可發布。
3. 備份分支內容確認已進 origin 後才可刪除這兩個分支。
