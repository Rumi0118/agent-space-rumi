---
original_date: 2026-10-22
---

# space-install STATE.md does not register archive/20260930-space-verify-install-publish-session.md

## 觀察到的現象

Running check-state-items-consistency.ps1 on project/space-install (upstream 67f10e6) prints `ORPHANED: archive/20260930-space-verify-install-publish-session.md` and exits 1. It is not a MISPLACED finding and was already so before this run; seen while scanning every project in todo-state-pending-rows-outside-pending-table-20261022.

## 機制缺口

The archived session record has no row in space-install/STATE.md.

## 讓問題不再出現的方向

Run the consistency script with -FixOrphan on space-install (it now inserts into the matching table) in a separate run and check the row is sensible. Found by: item todo-state-pending-rows-outside-pending-table-20261022.
