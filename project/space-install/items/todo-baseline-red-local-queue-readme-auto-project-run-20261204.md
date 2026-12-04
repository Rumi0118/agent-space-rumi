# 基準線紅：skills/local-queue/README.md:30 提到 /auto-project-run，使 self-test-framework-no-personal-command 紅

**狀態**：待辦
**記錄日期**：2026-12-04
**來源**：2026-12-04 todo-unify-checks-spec-initiative-simply-check-20261203 的 /spec-check 把這項標為基準線紅（改動前就已存在，不擋該 item）；依 contract-plan-execute-qa-spec 第 3 節，補修排在其他待辦之前

## 歸屬

`/auto-project-run` 屬個人使用，歸 agent-space-rumi 的 space-install；2026-12-04 使用者指示由 agent-workspace-maintain 移入本專案。

## 目標

`skills/local-queue/README.md` 第 30 行提到 `/auto-project-run`（個人指令），使 `self-test-framework-no-personal-command` 自測紅；改動前就存在。agent-framework 的檔案不該提個人指令。

## 要做的事

1. 讀 README 第 30 行前後，確認該句要表達什麼。
2. 改成不點名個人指令的寫法（或改指向框架內的對應說明）；若該句描述的是個人流程，改把說明移到 agent-space-rumi 的 auto-project-run 相關文件。
3. agent-framework 發布，重跑該自測到綠。
