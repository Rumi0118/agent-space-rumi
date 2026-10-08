# item 84：`project-running-maintain` 的 STATE.md 對 slides 項目持續回報 ORPHANED／DANGLING（使用者指示暫不動）

來源：`/close-check-rumi` 2026-10-07 步驟 5，承接同 session `/project-run` 收尾時 `check-state-items-consistency.ps1` 的輸出。

## 現象

對 `agent-workspace/asset-maintain/project-running-maintain` 執行 `check-state-items-consistency.ps1`，仍回報兩筆：`archive/done-slides-project-run.md` ORPHANED、`items/todo-slides-project-run.md` DANGLING（STATE.md 索引列與實際檔案位置不符）。project-run SKILL §9 要求收尾後須修到 exit 0。

## 為什麼 agent 不能直接處理

使用者在 2026-10-07 明確裁示「投影片還在處理中，有相關投影片的都先不動」「投影片相關的待辦都不要動」。修正索引列等於動到 slides 項目，違反該裁示；§9 的「須修到 exit 0」與使用者指示衝突時，以使用者指示為準，且該回報不是本次變更造成。

## 建議下一步

slides 工作告一段落（使用者解除暫不動）後，由 `/project-run` 於 `project-running-maintain` 核對 slides 項目實際位置（items 或 archive），修正 STATE.md 索引列使腳本 exit 0。
