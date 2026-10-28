---
status: todo
original_date: 2026-10-28
source: [[done-sgb-publish-contract-spec-20261020]] /project-run /gate-qa 第 3 輪備註與 QA 報告 F2–F12（2026-10-28 收尾）
---

# check-state-items-consistency 對 items/README.md、archive/README.md 的 ORPHANED 誤報

從 [[done-sgb-publish-contract-spec-20261020]] 收尾拆出（不影響該 item 的 DONE 判定）：

`check-state-items-consistency.ps1` 對 `items/README.md`、`archive/README.md` 固定印 `ORPHANED`（非 item 檔、既有誤報），每次收尾都要人工區分。處理機制：腳本辨識並略過 README.md，或在 STATE.md 登記，二選一並補測試。
