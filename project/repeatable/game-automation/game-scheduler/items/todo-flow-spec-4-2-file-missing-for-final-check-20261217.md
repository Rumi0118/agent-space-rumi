# project-run 總檢查依賴的流程 SPEC（contract-plan-execute-qa-spec §4.2）本機找不到檔案

## 事實
- 2026-12-17 /project-run（v4.0.2）對 `done-scheduler-paused-overnight-1216-20261217.md` 跑總檢查：fresh agent 在 agent-framework、agent-knowledge、agent-space-rumi、workflow-backup 都找不到 `contract-plan-execute-qa-spec`；它只在 `skills\project-run\SKILL.md:157`、`README.md:12` 被引用，沒有檔案。
- 因此 qa-1..qa-6 六道固定題無從作答，該 item `## Final check log` round 1 為 6 個 no（皆 record-gap: no-spec）。
- 目標 SPEC 逐條題（0 條改動、1 列 covered）fresh agent 答 yes。

## 待做
- 把流程 SPEC（含 §4.2 六道固定題、§5 週期規則）放到本機 agent-framework（或給出現有位置），再重跑該 item 的總檢查（新 fresh agent 重跑全部題目）。
- 此為框架層缺口，非 game-scheduler 內容；game-scheduler 本身沒有程式碼改動。
