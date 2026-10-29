---
name: feedback-wiki-save-full-conversation-scope
description: /wiki-save 要涵蓋整個對話串的完整內容，不能只挑最近一段或最後變更
metadata: 
  node_type: memory
  type: feedback
  modified: 2026-09-14T02:21:07.751Z
  originSessionId: dd934cba-3032-44f1-a013-8501d4a9f1b0
---

**規則**：執行 `/wiki-save` 時，範圍是**整個 session 對話串從頭到尾**，不是只有最近幾輪、或觸發前的那一小段。

**Why**：使用者在 2026-09-14 明確指出 `/wiki-save` 應該做「整個完整對話串」的沉澱，避免只挑最後幾個動作導致中段的踩雷/決策被漏掉。與 [[feedback-close-session-check-intent4-and-wiki-save]] 的「`/close-session-check` 收尾後自動接續 `/wiki-save`」搭配：接續執行時，也要回顧整段對話，不只看收尾當下的狀態。

**How to apply**：呼叫 `/wiki-save` 前，先重新掃過本次 session 從開始到現在的完整對話（不只是最近的 tool 呼叫或訊息），抓出所有值得存的踩雷/決策/事實，再一起沉澱進 wiki。
