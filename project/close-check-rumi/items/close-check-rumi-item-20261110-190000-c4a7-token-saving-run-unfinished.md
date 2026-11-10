# token-saving /auto-project-run --run 被中途收尾：queue-collect 項目與約 13 個 runnable 項目未完成

現象：2026-11-10 對 `/home/jenkins/agent-workspace/asset-maintain/token-saving` 跑 `/auto-project-run --run`，使用者中途改下 `/close-check-rumi`，run 沒有到 `RUNNABLE-COUNT 0` 就停。
- 目前項目 `todo-queue-collect-rewrites-tracker-when-task-missing-in-item-20261031`：程式已發布（agent-framework 2bc01af，local-queue v0.9.10，測試套件 PASS），但沒有 `## Contract`、沒跑 Contract review、`/gate-qa`、封存；State Tracker 過時。
- 已完成：userprofile 項目（已封存）。3c8a 項目與 slides-visual-check、worker-alive 三項各有 待裁決。
- 其餘 runnable 約 13 項：high-level-planning-long-running-integration、idle-improve-1/2/3、idle-local-wiki-ingest、local-autonomous-run、local-classify-precision-9b、local-classify-verbatim-non-ascii-piece-c4、local-dispatch-mechanism、local-queue-worker-alive-but-stops-taking-tasks、local-split-rows-mostly-rejected、project-run-local-improve-in-use、split-task-review-rows-inline-paths-fail-lint。
- 已知不處理：舊 `sp-awm-*-1029` 帶 CR 的佇列列（屬另一專案 item，purge 會連帶刪掉未回收的 1031 PASS 輸出，CR 已被忽略所以不必）。

為什麼 agent 不能直接處理：本輪收尾指令執行完使用者即關窗，run 是需要連續長時間的迴圈，收尾流程不能續跑；且 token-saving 專案的 item 與 NAS 狀態由 --run 的流程治理。

建議下一步：重新對 token-saving 跑 `/auto-project-run <path> --run`，先接續 queue-collect 項目（補 Contract 後走 review、gate、封存），再依序處理其餘 runnable；跑完後用 review 模式（Opus）處理待裁決項。另：本地 `C:/ClaudeCode/tsrun/work/` 暫存檔可在 run 結束後清掉。

```reverify
manual: needs a full run of the token-saving project to tell whether runnable items remain
```
