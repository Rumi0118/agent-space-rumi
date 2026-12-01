# agent-space-rumi 本機 clone 有執行中 session 正在寫 delete-bundle item 的 Contract，收尾時未提交

## 現象

2026-12-01 /close-check-rumi 步驟 6 發布後（機器 10401-DT-010，clone 已 ff 到 `6d4dbf4f`），本機 clone 出現 1 個未提交修改：`project/synology-agent-script-maintain/items/todo-nas-git-bundle-delete-action-20261126.md` 新增 64 行 `## Contract`（delete-bundle action、v2.38.0、13 條驗收標準），檔案修改時間 15:53，比當時（15:54）早一分鐘，判斷是另一個執行中的 project-run session 正在寫。收尾沒有動這個檔案，沒有 commit，也沒有搬走。

```reverify
check: git -C C:/Users/User/.claude/agent-space-rumi status --porcelain -- project/synology-agent-script-maintain/items/todo-nas-git-bundle-delete-action-20261126.md
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

這是別的 session 還在寫的內容，收尾 agent 不知道它是否寫完；替它 commit、改寫或搬走，都可能讓該 session 後續發布衝突或內容遺失。

## 建議下一步

等該 session 依 project-run 流程發布（`git-sync-upload-ahead`）。下一次收尾若 reverify 仍顯示 dirty，而且檔案修改時間已超過一天，就把該檔備份到 `backup/pre-sync-*` 分支，再讓 clone 對齊上游，並通知 synology-agent-script-maintain 接手。相關：[[close-check-rumi-item-20261201-103800-2c1d-space-rumi-clone-live-session-wip]]。
