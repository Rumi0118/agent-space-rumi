# guide-agents-to-done item 的 /project-run 停在 b5：有 start 標記沒有 end，item 沒記 b5

## 現象

- agent-workspace `asset-maintain/project-running-maintain/items/todo-project-run-guide-agents-to-done-20261102/item.md` 的狀態：
  - Session Log 有 `PROJECT-RUN-MARK: start at=2026-11-02T23:47:08+08:00`，沒有 end 標記。
  - 最後一筆紀錄是 b4 COMPLETE（framework `07b8c8e`）。
  - State Tracker 裡 b5 仍寫「未開始」。
- 實際上 b5 已在本機完成，exec id 是 `exec-20261103-gd-b5`，但沒有寫回 item，見 [[close-check-rumi-item-20261103-020229-926c-fw-project-run-b5-commit-only-on-local-backup-branch]]。
- b6 以後的分支、/gate-qa 總檢查和結案都還沒做。

```reverify
check: nas git -C /home/jenkins/agent-workspace log --oneline -1 -S exec-20261103-gd-b5 -- asset-maintain/project-running-maintain/items/todo-project-run-guide-agents-to-done-20261102/item.md
still-true-if: empty
```

## 為什麼 agent 不能直接處理

- 使用者在 b5 完成後中止了 run，要求先匯報、不上傳。b5 的成果還需要使用者裁示是否刪除無出處內容（見上方相關 item）。
- 在裁示前把 b5 寫成已完成並往下跑 b6，會違背使用者的停止指示。

## 建議下一步

1. 由使用者以 /project-run 接續這個 item。
2. 先處理 b5 的發布：取回、刪除無出處內容、gate-maintain、發布。
3. 在 Session Log 補 b5 COMPLETE 紀錄，State Tracker 改為 COMPLETE。
4. 依序跑 b6 以後的分支、/gate-qa 和結案。
