# check-all-items wrapper 被使用者要求還原後待重做；本機 clone 因本地獨有 commit 再度做了對齊

## 現象
1. `synology-agent-script-maintain` 的 `todo-check-all-items-wrapper-20261008`（Tier 1）上一輪未走 execute-item（無 Execution Context、無 coverage-pass），使用者裁示「不接受、還原、之後重作」。還原已在本機 clone 做完（revert commits），但這些 commit、Contract／Plan／Plan QA Gate 的 commit（2c90656、94b868b）從未發布到 NAS。使用者最後一個問題是「提案怎麼不偷懶」，已提出提案（A 本次重作自律項、B 結案 Gate 系統層），使用者尚未回覆是否照 A 重做。
2. 本輪步驟 2：本機 clone `agent-framework`（ahead 4）與 `agent-space-rumi`（ahead 7）有 NAS 沒有的本地獨有 commit，已建備份分支 `backup/pre-sync-20261009-023033`（兩個 clone 各一）後對齊 origin/master。備份分支內含：item `items/todo-check-all-items-wrapper-20261008/item.md`（Contract 10 條、Plan、QA Gate 補充）與 hook follow-up todo `todo-verify-hook-use-check-all-items-20261008.md`，這兩份在 NAS 上不存在（NAS 的 `todo-check-all-items-wrapper-20261008.md` 仍是舊單檔 pending 版）。
3. 重做用的草稿仍在本機：`~/.claude/executions/cov-artifacts/exec-20261008-check-all-items/{baseline,draft}/`、`~/.claude/execute-targets/target-20261008-check-all-items-wrapper.json`、`~/.claude/check_all_items_payload.json`。
- 重驗方式：`git -C ~/.claude/agent-space-rumi branch --list "backup/pre-sync-20261009-*"`；`ls ~/.claude/executions/cov-artifacts/exec-20261008-check-all-items`；NAS 端 `ls /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items | grep check-all-items`（只有單檔 todo 即尚未重做）。

## 為什麼 agent 不能直接處理
1. 是否重做、以及是否採用 A 提案的自律機制，使用者尚未裁示。
2. 備份分支是否可刪、備份內的 Contract／Plan 是否要經 NAS 端重做後發布，屬使用者裁示；依規則不自動把本地獨有內容發布到 NAS。
3. 草稿檔仍是重做的輸入，不可刪。

## 建議下一步
1. 使用者回覆後，以 A 提案重做：先建 Execution Context，逐分支 execute-item，RED/GREEN 與 `_audit.log` COMPLETE 為證據；重做開始時從備份分支取回 item.md 的 Contract/Plan，並透過 NAS 端流程（write-commit）發布。
2. 重做完成後刪除備份分支與草稿；結案 Gate 的系統層方案（B 的 1、2）併入 `project-running-maintain` 的 `todo-tier1-execute-item-skip-passes-all-gates`。
3. 相關：[[close-check-rumi-item-20261008-211500-c2d9-agent-workspace-nas-wip-skipped-and-local-clone-realign]]（同型：本機 clone 上直接 commit）。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: human judgement
```

## 本地佇列

（2026-10-25 /auto-project-run 加入）

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/close-check-rumi/items/close-check-rumi-item-20261009-024500-f3b1-check-all-items-redo-pending-and-clone-realign.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ccr-cls-f3b1 | delegate/ccr-cls-f3b1/out/classify.tsv | 待回收 |

## State Tracker

- 2026-10-25：分類 task `ccr-cls-f3b1` 已上本地佇列，回收前不要自行製作。

## 2026-12-01 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：主要待辦是重做 sasm 的 `todo-check-all-items-wrapper-20261008`（使用者裁示還原後重作）；次要：兩個 clone 的 `backup/pre-sync-20261009-023033` 歸 close-check-rumi，結案 Gate 系統層歸 project-running-maintain
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）
