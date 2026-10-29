---
name: feedback-active-monitoring
description: 背景任務跑起來時要主動追蹤進度（定期讀 log/output），不是丟給背景通知被動等待
metadata: 
  node_type: memory
  type: feedback
  originSessionId: f2d05e70-5c25-4739-b6ee-f0454814ce21
---

當使用者要求「專心監控」或「mask 掉其他事」等背景任務執行時，代表要**主動、定期查看該任務的即時輸出**（例如背景 SSH session 寫出的 log 檔），而不是單純呼叫 `run_in_background` 後什麼都不做，只等最終的 task-notification 完成通知。

**Why**：使用者曾誤以為 Claude 有在盯著流程進度，結果只是在被動等待背景任務結束，中間沒有主動回報進度。

**How to apply**：
- 對於預期會跑較久（數分鐘以上）的背景任務，主動每隔一段時間讀取其 output/log 檔案，跟使用者回報目前跑到哪一步
- 「等他跑完」不等於「什麼都不做直到收到完成通知」——使用者要的是持續關注 + 適時回報階段性進度
- 若使用者明確說「監控」、「盯著」、「mask 狀況」等字眼，優先理解成主動輪詢，而非被動等待
