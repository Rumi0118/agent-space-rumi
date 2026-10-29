---
name: feedback-adhoc-work-needs-item-record
description: 對話中臨時展開的專案工作（裝模型、跑對照、改 Worker 狀態）要當下開 item 記錄，不能只留在對話與本機暫存目錄
metadata:
  node_type: memory
  type: feedback
  originSessionId: 4382442f-7639-4f6c-beab-f0a22918574f
  modified: 2026-10-28T15:48:44.075Z
---

使用者 2026-10-28 在我替 token-saving 裝三個本地模型、暫停 Worker、跑對照到一半時問「你現在在處理的內容有 item 記錄嗎」——當時沒有，只在對話與 `C:\ClaudeCode\bench-1028\`；之後開了 `todo-local-model-comparison-20261028`。

**Why:** token-saving SPEC 2.4 規定工作狀態只寫在 item 的 State Tracker／Session Log；session 中斷時別的 session／機器要能接手（為什麼 Worker 停了、Mac mini 為何多了模型）。本機暫存路徑別台機器讀不到。

**How to apply:** 使用者一同意做某件不在既有 item 範圍內、會改動環境或要跑超過幾分鐘的工作，先開（或找到）item 寫 State Tracker 再動手；腳本與結果放進專案（例如 `delegate/_tools/<name>/`），不要只放 `C:\ClaudeCode\<暫存>`。相關：[[feedback-method-is-not-a-gate]]。
