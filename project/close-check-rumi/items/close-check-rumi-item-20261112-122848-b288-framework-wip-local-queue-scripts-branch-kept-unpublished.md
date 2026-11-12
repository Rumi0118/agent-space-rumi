# agent-framework 的 `wip/local-queue-scripts-20261111` 為進行中分支，保留未動（含 local-queue queue.py／split-task.py 未發布修改）

## 現象

2026-11-12 /close-check-rumi 步驟 3：framework 分支只剩 `master` 與 `wip/local-queue-scripts-20261111`（三層皆 `d0e397d7`，SYNCED）。後者與 master 的行吸收率 97%，內容是 local-queue 的 `queue.py`、`split-task.py` 等尚未走治理流程併入 master 的修改，屬進行中的 wip，git-fix 規則下不關閉、只列入報告。

```reverify
check: git -C C:/Users/Synology/.claude/agent-framework branch --list wip/local-queue-scripts-20261111
still-true-if: contains wip/local-queue-scripts-20261111
```

## 為什麼 agent 不能直接處理

local-queue 是 governed asset，修改只能走 /asset-set + /execute-division；本 session 的 handoff（`asset-maintain/token-saving/items/todo-local-chain-split-cut-run-without-claude-stops-20261110`）仍在進行中，分支是否完成需該 run 的 agent 判斷。

## 建議下一步

接手 handoff 的 /project-run 把 wip 內容經 execute-division 併入 master 後，用 `git-delete-branches` 刪三層；若放棄，改用 `-Bundle` 存檔再刪。
