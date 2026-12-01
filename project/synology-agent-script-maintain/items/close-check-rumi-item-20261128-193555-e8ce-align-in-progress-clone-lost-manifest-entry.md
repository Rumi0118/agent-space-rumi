# 對齊進行中的 clone 讓上游 e440b8b 的 asset-set-command manifest 條目遺失（已補回 21594e6c）

## 現象

2026-11-28 /close-check-rumi 步驟 3：上游 agent-framework commit `e440b8b` 在 `skills/framework-lifecycle/manifest/install-items.json` 新增的 `asset-set-command` 條目（`commands/asset-set.md`）在後續 HEAD 中消失；推測是本 session 19:15 對 framework clone 做 `git-snapshot-backup -Align`／對齊時，另一 session 正在編輯同一 clone，其後的 commit 基於舊內容而覆蓋。已把條目重新發布為上游 `21594e6c5083800cdc346e73fae111ee79710ab4`（base `e440b8b`），步驟 4 `/framework-verify` 全部 OK。

此問題本身已修好；留下的是機制缺口：`/git-fix` 的 backup-then-align 沒有「clone 正被其他 session 編輯中」的偵測，對齊會讓對方 session 以舊樹繼續 commit。

```reverify
manual: 機制缺口（git-fix 對齊前無併發編輯偵測）無法以單一指令重驗
```

## 為什麼 agent 不能直接處理

要在 `/git-fix`（agent-space-rumi `skill/git-fix`）或 `synology-agent-script` 加併發偵測（例如對齊前檢查 clone 檔案 mtime／其他 session 的 lock），屬改共用治理資產與 SPEC，需使用者裁示做法；本輪收尾無人可確認。相關的 LEFTOVER README 誤報已由既有 item 涵蓋：[[close-check-rumi-item-20261127-023611-d5e1-state-consistency-leftover-readme-false-positive]]、[[close-check-rumi-item-20261127-005955-dd9d-consistency-script-items-readme-leftover-blocks-sasm-todo-publish]]（本輪 2026-11-28 在 synology-agent-script-maintain 再次 exit 1，仍照既有判定發布 space `0d5f74d`）。

## 建議下一步

在 synology-agent-script-maintain 或 git-fix 專案開機制 item：`git-snapshot-backup -Align` 對齊前，若 clone 內有 N 分鐘內修改的檔案或存在其他 session 的工作標記，改為只備份不對齊並回報 `IN-PROGRESS`；並在 `/git-fix` 步驟 4 寫明此判定。

## 2026-12-01 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：manifest 條目已補回，剩 git-fix backup-then-align 缺少對 clone 正被其他 session 編輯的偵測，屬 git-fix 流程缺陷
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）
