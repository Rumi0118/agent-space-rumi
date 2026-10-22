---
status: todo
original_date: 2026-10-23
source: /project-run 2026-10-23 todo-state-table-header-count-not-maintained-20261022 gate qa round 3 note
---

# auto-project-run SKILL.md 的 description 沒列出 helper 的表頭計數改寫

gate qa 第 3 輪 note（不影響結果）：`skill/auto-project-run/SKILL.md` 第 3 行 description 仍寫 helper 的效果是「STATE.md rows, move to archive/, link rewrite」，helper 現在還會改寫兩張表的表頭計數（`sync_heading_counts`）。description 是摘要而非窮舉，沒有矛盾，只是摘要比實際少一項。
處理方向：由 auto-project-run 的下一次修改順手補上，並照 project-run 的做法確認 description 與實際效果同步。
