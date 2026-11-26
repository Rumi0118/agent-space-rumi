# 2026-11-26 token-saving：todo-over-limit-row-needs-fragment-cut-20261110 以 BLOCKED 收尾，等待 todo-local-queue-skill-version-not-bumped-20261126

## 現象

/auto-project-run asset-maintain/token-saving --run 的 run-8 結束時，`todo-over-limit-row-needs-fragment-cut-20261110` 為 BLOCKED，等待外部事件：item `todo-local-queue-skill-version-not-bumped-20261126`（local-queue SKILL 版本沒升）處理完。

```reverify
check: nas ls /home/jenkins/agent-workspace/asset-maintain/token-saving/items
still-true-if: contains todo-local-queue-skill-version-not-bumped-20261126
```

## 為什麼 agent 不能直接處理

local-queue 是 governed asset，改版本須走 /asset-set + /execute-division，不在本 run 的 Contract 範圍；run 規則規定範圍外需求另開 item、本 run BLOCKED。

## 建議下一步

處理 todo-local-queue-skill-version-not-bumped-20261126（asset-set 流程升版），完成後重跑 /project-run todo-over-limit-row-needs-fragment-cut-20261110。該 item 封存後本 item 轉 RESOLVED。
