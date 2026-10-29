---
name: feedback-dont-bounce-work-as-decision
description: 測試失敗的查因與修復是自己的工作，不要包裝成「要不要調查」丟回給使用者決定
metadata:
  node_type: memory
  type: feedback
  originSessionId: 54febce9-82eb-4517-aacb-9805b0f322ae
  modified: 2026-10-18T02:32:02.498Z
---

整理「待使用者決定」清單時，只列真正只有使用者能決定的事：對外動作（送單、push）、改動使用者自己的內容、放寬規則、超出授權範圍的變更。「要不要查某項失敗」「要不要修測試碼」這類屬於任務本身的工作，直接排進下一輪執行。

**Why:** 2026-10-18 synocam-web-ui-autotest 收斂迴圈中，我把「SVS 8 項穩定失敗要不要調查」當成決定題問使用者，使用者回：「你要查出原因然後修復阿，怎麼把事情丟回來了」。

**How to apply:** 列決定清單前先逐項自問「這件事是不是只有使用者能決定？」答案是否的就改成工作項。仍然要守既有硬規則：不放寬斷言、不加大等待上限、不 kill 程序、不 commit lib，修正也只在原因確認後才做（見 [[feedback-log-first-fix-on-confirmed-cause]]）。
