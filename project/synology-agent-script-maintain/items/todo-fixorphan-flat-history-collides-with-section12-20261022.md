---
original_date: 2026-10-22
---

# check-state-items-consistency.ps1 treats a flat `<item>.history.md` as an item (collides with project-run section 12)

## 觀察到的現象

project-run SKILL section 12 says an item without a folder keeps its superseded Contract text in `<item-file-stem>.history.md` next to the item. `check-state-items-consistency.ps1` scans `items/*.md` and reports that file ORPHANED, and `-FixOrphan` appends a bogus STATE.md row for it (seen 2026-10-22 while running todo-item-created-without-state-row-20261021; worked around by converting that item to folder form and deleting the row).

## 機制缺口

The script's flat scan has no rule for `*.history.md`, and section 12 names a path the script cannot accept.

## 讓問題不再出現的方向

Make the script skip `*.history.md` in the flat scan (like it skips README.md), document it in SKILL section 11, add a tests/self case; or change section 12 to always use the folder form. Pick one in a separate run. Found by: item todo-item-created-without-state-row-20261021.
