# /project-run 指定的 item `todo-auto-project-run-prompt-too-long-record-into-item-20261029.md` 在四個 repo 都不存在，run 未開始

## 現象

2026-10-29 使用者以 `/project-run /home/jenkins/agent-space-rumi/project/space-install/items/todo-auto-project-run-prompt-too-long-record-into-item-20261029.md`（要求照 item 的「2026-10-29 規劃（交給 /project-run）」段處理、處理機制而非單一問題）啟動 run。檢查結果：NAS 主工作樹 `project/space-install/items/` 沒有該檔（只有 9 個其他 item）、`origin/master` 的 tree 沒有、本機 clone 與四個 repo 的 `git grep` 及檔名搜尋都沒有。item 與其「規劃」段從未被發布，run 沒有寫 `start` mark、沒有改動任何 repo，此 session 在 Contract 起草前停止。

```reverify
check: nas ls /home/jenkins/agent-space-rumi/project/space-install/items
still-true-if: not-contains todo-auto-project-run-prompt-too-long
```

## 為什麼 agent 不能直接處理

item 的「規劃」段是使用者／規劃 session 的內容，不存在就沒有可核對的原話與範圍；agent 自行起草等於替使用者決定要修什麼機制，違反 project-run「不加使用者沒要求的規則」。很可能 item 寫在另一台機器、尚未 publish。

## 建議下一步

找到寫 item 的那台機器／session，把 item 發布到 `project/space-install/items/`（並補 STATE.md 列）後，重跑同一個 `/project-run` 指令；若 item 已遺失，改由使用者重述需求（auto-project-run 遇到 Prompt is too long 時如何把紀錄寫進 item），再重新建立 item。
