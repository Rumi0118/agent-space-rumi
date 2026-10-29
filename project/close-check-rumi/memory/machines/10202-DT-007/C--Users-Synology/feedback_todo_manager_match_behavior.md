---
name: feedback-todo-manager-match-behavior
description: todo-manager.ps1 complete -Match 要用摘要中文原文片段，不能用概念關鍵字
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 8fbfa248-9279-4e55-a6f4-18e03a1d12f9
  modified: 2026-08-04T04:30:34.610Z
---

`todo-manager.ps1 -Action complete -Match` 對 `**[分類] 摘要**` 整行做 substring match。

**Why:** 用英文概念關鍵字（如 "Contract"）會找不到，因為摘要是中文。用「加 Contract 章節採集」才匹配到「asset-governance: 加 Contract 章節採集(minor bump)」。

**How to apply:** 呼叫 complete 前先用 `list-open` 看到摘要原文，再從中取片段作為 `-Match` 值。不要用概念詞；要用摘要裡的中文原文片段。
