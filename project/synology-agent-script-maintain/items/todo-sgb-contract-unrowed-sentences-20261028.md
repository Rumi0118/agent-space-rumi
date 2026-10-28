---
status: todo
original_date: 2026-10-28
source: [[done-sgb-publish-contract-spec-20261020]] /project-run /gate-qa 第 3 輪備註與 QA 報告 F2–F12（2026-10-28 收尾）
---

# synology-git-backend Contract 內未編列對照列的本文句（L10／L14／L16）

從 [[done-sgb-publish-contract-spec-20261020]] 收尾拆出（不影響該 item 的 DONE 判定）：

item 的 Contract 本文有三句（原 L10、L14、L16）沒有對到 R 列。補 R 列或標範圍外並寫理由；之後的 Contract 審查才不必每輪重問。

## 簡化檢查（2026-10-28，/auto-project-run 第 15 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-sgb-contract-unrowed-sentences-20261028.md | simply-1 | no | evidence: items/todo-sgb-contract-unrowed-sentences-20261028.md:9-11; STATE.md:179 | deviation: The ask to add R rows, or mark out of scope, for three sentences in an already-DONE item's Contract (gate PASS) points to no SPEC section or user ruling. Since that Contract is closed, deleting the item or writing a "not checked" note would replace it.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。
