# auto-project-run 測試在本機 clone 留下 `__pycache__`，讓 `/space-verify` 誤判 DIRTY

## 現象
- 2026-10-24 `/space-verify` 步驟 1 回 `DIRTY`，原因只有 `skill/auto-project-run/script/__pycache__/` 與 `skill/auto-project-run/tests/__pycache__/` 下 4 個 `.pyc`（15:31 前一天由 python 跑測試產生），沒有任何真正的未提交內容。
- `agent-space-rumi/.gitignore` 沒有 `__pycache__` 規則，`/space-verify` 的 `-IgnorePatterns` 也沒有。只要有人在本機 clone 跑 `skill/auto-project-run/tests/` 的 python 測試，就會再發生一次，並且讓 `/space-install` 因 `DIRTY` 拒絕執行。
- 本輪已把 4 個 `.pyc` 逐檔刪除（可重新產生），`git status` 回到空。

```reverify
check: nas grep -F __pycache__ /home/jenkins/agent-space-rumi/.gitignore
still-true-if: empty
```

## 為什麼 agent 不能直接處理
- 修法要改 repo 的 `.gitignore`（所有機器共用）或 `/space-verify` 指令的 `-IgnorePatterns`（共享部署指令），本次收尾不屬於被授權的改動範圍。

## 建議下一步
- 在 `agent-space-rumi/.gitignore` 加 `__pycache__/` 與 `*.pyc`，一次 commit 發布；之後各機器 fetch 即可，不必動 `/space-verify`。

## 本地佇列

（2026-10-25 /auto-project-run 加入）

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/close-check-rumi/items/close-check-rumi-item-20261024-093100-7d2a-pyc-cache-makes-space-verify-dirty.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ccr-cls-7d2a | delegate/ccr-cls-7d2a/out/classify.tsv | 待回收 |

## State Tracker

- 2026-10-25：分類 task `ccr-cls-7d2a` 已上本地佇列，回收前不要自行製作。
