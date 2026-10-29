---
name: feedback_method_is_not_a_gate
description: 做法不是目標；某個取得資料的工具壞了，換來源繼續，不要把做法升格成必要步驟卡住整輪；也不要用最暴力的逐檔方式取資料。
metadata:
  node_type: memory
  type: feedback
  originSessionId: 3a523975-9545-46c5-b2f9-a26d0533b9d3
  modified: 2026-10-23T17:43:39.192Z
---

目標要求的是「比對內容」，不是「用某個工具取得內容」。某個做法（例如線上匯出投影片）失敗時，先找同等的資料來源（例如 repo 內產生投影片的腳本），不要停下整輪、也不要問使用者要不要繼續。取遠端大量檔案時一次在遠端打包取回，不要逐檔一次 SSH。

**Why:** 2026-10-23 token-saving-check 重跑，synoagentcli 匯出投影片 I/O error 後我停下來問，使用者：「為什麼要 deck / 你是不是又在創造規矩卡自己」；逐檔 139 次 SSH read 取副本，使用者：「是不是你的做法太直接暴力」。

**How to apply:** 遇到工具失敗，先問「目標真正要的是什麼、還有哪個來源能給」；設計取資料流程時先估呼叫次數，>10 次就改成一次打包。相關：[[feedback_blocked_command_needs_user_authorization_not_workaround]]（護欄擋下是另一回事，那要授權）。
