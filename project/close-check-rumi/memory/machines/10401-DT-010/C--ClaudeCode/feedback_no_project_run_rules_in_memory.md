---
name: no-project-run-rules-in-memory
description: project-run／gate／execute-item 的運作規則不寫進本機記憶，只寫進 SKILL／SPEC／item
metadata:
  node_type: memory
  type: feedback
  originSessionId: d7653ce9-692d-402d-9d8d-978e422d9e44
  modified: 2026-10-16T09:24:48.185Z
---

不要把 project-run（含 gate、execute-item、Tier、分段、QA 等）怎麼運作的規則或技巧存成本機記憶；使用者的裁示要落到 SKILL／SPEC 或 PRM item。

**Why:** 2026-10-16 使用者要求刪除這類記憶：「會干擾 project-run 的運作，我會不知道他是照 SKILL 在運作還是照 MEMORY 在運作，然後不同電腦不同 MEMORY 又會不同結果」。

**How to apply:** 想記 project-run 相關裁示時，改開／更新 project-running-maintain 的 item；本機記憶只留與 project-run 無關的環境、工具事項。
