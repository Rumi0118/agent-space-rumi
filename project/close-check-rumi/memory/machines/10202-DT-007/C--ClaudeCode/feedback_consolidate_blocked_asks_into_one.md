---
name: feedback-consolidate-blocked-asks-into-one
description: 多個需要使用者手動操作/授權的步驟要一次整合成一則訊息問完，不要分好幾輪逐條問
metadata:
  node_type: memory
  type: feedback
  originSessionId: 2db88885-72f9-4bb2-b1be-1002c6330ac6
  modified: 2026-09-30T06:30:16.355Z
---

遇到 hook/guardrail 擋下、需要使用者手動執行的動作時，若當下已經知道後續還有其他同類需要使用者動手的步驟，要一次列清楚、一次問完，不要每擋一條才問一次、分好幾輪。

**Why**：使用者在 [[feedback_gui_verify_end_to_end_not_screenshot]]（GUI 驗收）已經表達過同一種不耐煩——不要把本來能一次交代清楚的事，拆成好幾段來回。這次是 git 操作被 permission-lifecycle 擋下（見 [[feedback_blocked_command_needs_user_authorization_not_workaround]]：擋下時要授權不是繞過，不能換工具/shell 硬闖），但「請使用者手動跑」這件事本身，若還有第二條、第三條要跑，要一次攤開講完，不要每次只給一條、等對方跑完再擋下一條才又講。

**How to apply**：任何時候要請使用者手動執行一個以上的動作（不管是因為 guardrail 擋下、還是因為某些步驟本來就設計成要人在場按），先盤點清楚總共有幾條、順序為何，一次性列成清單交給使用者，而不是逐條擋、逐條問。若確定只剩一條，要明講「這是最後一條，跑完就結束」，避免對方誤以為還會有更多輪。
