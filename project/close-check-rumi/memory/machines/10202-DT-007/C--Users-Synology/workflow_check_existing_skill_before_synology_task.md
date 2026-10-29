---
name: workflow-check-existing-skill-before-synology-task
description: 開始任何工作前，先查 claude-skills repo 有沒有現成 SKILL 可以參照/抓來用，避免重新嘗試浪費時間
metadata: 
  node_type: memory
  type: feedback
  originSessionId: cc55ed45-1378-4e96-b4c3-896a59e6b14a
  modified: 2026-08-04T00:00:00.000Z
---

開始任何工作前，先檢查 claude-skills repo 的 `skills/` 目錄有沒有現成、相關的 SKILL 可以直接參照或抓下來用，不要憑空重新嘗試、重新設計。

**Why**：使用者明確要求——repo 裡已累積不少現成規範跟工具，重新嘗試會浪費時間精力，應優先善用既有內容。

**How to apply**：任何話題涉及 claude-skills repo 相關工作時就要主動這樣做。具體查找步驟：先列出/搜尋 repo `skills/<domain>/` 底下相關內容，找到就抓下來用，真的沒有才重新設計，完成後考慮回饋進 repo 供以後參照。