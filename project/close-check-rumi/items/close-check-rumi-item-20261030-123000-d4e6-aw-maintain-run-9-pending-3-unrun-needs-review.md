# agent-workspace-maintain run 模式收尾：9 項待裁決、3 項未跑，需 Opus review 輪

## 現象

2026-10-30 `/auto-project-run /home/jenkins/agent-workspace/asset-maintain/agent-workspace-maintain --run` 結束時：1 項 DONE（bullet-41）、9 項在 `## 待裁決` 留下 `- [ ]` 條目並已發布（最新 commit 4941df25）、3 項未跑：`todo-framework-verify-nas-master-behind-own-upstream-not-reported-20261022`、`todo-01intro-install-update-repair-triad`、`todo-project-systematize-skill-extraction-planning-command`。這 3 項各需完整 Contract、/gate-qa，並改動共用 agent-framework。NAS agent-workspace 主工作樹另有 8 個本機 commit 未在上游（verify-published 判定不在 origin/master）、落後上游 33 個。

```reverify
check: nas ls /home/jenkins/agent-workspace/asset-maintain/agent-workspace-maintain/items
still-true-if: contains todo-01intro-install-update-repair-triad
check: nas ls /home/jenkins/agent-workspace/asset-maintain/agent-workspace-maintain/items
still-true-if: contains todo-framework-verify-nas-master-behind-own-upstream-not-reported-20261022
```

## 為什麼 agent 不能直接處理

待裁決條目要使用者價值裁示（review 模式用 AskUserQuestion）；3 項未跑項目涉及共用框架且需 gate，run 模式不得自行決定；NAS 主工作樹的 8 個 commit 屬他 session 的未發布內容，歸屬不明。

## 建議下一步

開 Opus 跑 `/auto-project-run /home/jenkins/agent-workspace/asset-maintain/agent-workspace-maintain`（review 模式）逐條裁決；NAS agent-workspace 未發布 commit 與 peer WIP 見 [[close-check-rumi-item-20261030-114700-c3d5-nas-peer-wip-aw-unpushed-commits-and-space-tarball]]，由其所屬 session 經 backend 發布。
