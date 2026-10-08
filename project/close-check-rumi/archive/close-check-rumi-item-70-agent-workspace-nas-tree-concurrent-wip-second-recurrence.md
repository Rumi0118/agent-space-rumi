# item 70：`agent-workspace` NAS working tree 再度有併發 session 的未提交異動，本輪未代為提交

來源：`/close-check-rumi` 2026-10-06 步驟 2（本 session 為 test-failure-attribution／asset-maintenance 的 `/project-run`）。與 [[close-check-rumi-item-68-agent-workspace-nas-tree-concurrent-session-wip-uncommitted]] 同型，這是第二次出現。

## 現象

- `agent-framework`（`ec362d3`）、`agent-knowledge`（`1a6f6a7`）、`agent-space-rumi`（`a6a3ad1`）NAS／上游一致且乾淨；本機 clone 的 `agent-framework`、`agent-space-rumi` 已 `merge --ff-only` 對齊上游。
- `agent-workspace` NAS／上游 HEAD 一致（`eff1f7e`），但工作樹有 10 筆未提交變動，且 mtime 在執行當下（17:29）前 2 分鐘仍在更新：`asset-maintain/agent-workspace-maintain/{STATE.md,items/todo-slides-ai-collab-update-refs.md}`、`asset-maintain/project-running-maintain/{STATE.md,slides/project-run-operation/README.md,items/todo-align-plan-qa-failure-handling-with-spec.md,items/todo-unify-tier-terminology-to-spec.md,items/todo-slides-project-run.md→archive/done-slides-project-run.md（已 staged 的 rename）}`、`synocam/synocam-web-ui-autotest/runtime/items/{INDEX.md,test_0006-*.md ×2}`。
- 本 session 自己的變更（asset-maintenance 的 item、STATE、USER-PROMPT）已全部 commit 並 push（`12f6f15`…`eff1f7e`），不在這批內。

## 為什麼 agent 不能直接處理

這批異動屬另一個仍在進行的 session，半成品代為提交會把未完成內容發布上游，也可能讓對方的 `pull --rebase` 衝突。其中 `project-running-maintain` 有已 staged 的 rename，代表對方已進行到收尾中途。與 item 68 的理由相同，且 close-check-rumi 目前沒有判斷「作者 session 是否已結束」的機制（見 [[close-check-rumi-item-63-concurrency-guard-needed]]）。

## 建議下一步

1. 下次 `/close-check-rumi` 先 `git status --porcelain`，確認這批檔案 mtime 已靜止數小時、且對應 session 已結束，再以明確 pathspec 按目錄分組提交（`project-running-maintain/**`、`agent-workspace-maintain/**`、`synocam/.../runtime/items/**` 各一個 commit）。
2. 提交前以 `git diff --stat -- <path>` 核對範圍；尤其 `project-running-maintain` 的 staged rename 要連同新舊路徑一起提交，注意見 [[close-check-rumi-item-71-publish-paths-git-mv-deletion-half-lost]] 的 publish 刪除半邊遺漏問題。
