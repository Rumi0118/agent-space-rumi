---
original_date: 2026-10-22
---

# project-run README, SKILL section 9 and token-saving-check name only ORPHANED/DANGLING, but the script now also exits 1 on MISPLACED

## 觀察到的現象

check-state-items-consistency.ps1 now exits 1 and prints `MISPLACED:` for an items/ row outside every table. project-run SKILL section 9 (closeout step 3) and README, and token-saving-check, still describe the findings as ORPHANED/DANGLING only, so a closeout reader does not know what to do with a MISPLACED line.

## 機制缺口

Only SKILL section 11 was updated in todo-state-pending-rows-outside-pending-table-20261022 (Contract scope); the other wording was outside it.

## 讓問題不再出現的方向

Add MISPLACED to the finding lists of section 9, README and token-saving-check, with the fix (move the row into the table) in a separate run. Found by: item todo-state-pending-rows-outside-pending-table-20261022.

Same script, related gap seen in this run: `-FixOrphan` appends a row to the pending table but does not update the `（N 項）` count in the table's heading, so after the fix the heading is stale (it was corrected by hand here, 78 -> 81). Decide in the same separate run whether -FixOrphan should keep the heading count in step.
