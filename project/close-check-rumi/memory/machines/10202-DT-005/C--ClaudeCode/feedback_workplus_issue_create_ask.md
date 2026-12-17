---
name: feedback-workplus-issue-create-ask
description: 建立 WorkPlus 工單一律要使用者確認，不得為了測試 API 而建探針工單（SRM-28121 事件）
metadata:
  type: feedback
---

不得用 `synoagentcli workplus issue create`（或 workplus MCP create_issue）建測試／探針工單。

**Why:** 2026-12-11 17:26 有 session 建了 SRM-28121「test-probe-minimal」（內容只有 test），算進使用者週報 QC Dashboard 的 Create 數，被主管質疑漏填；使用者要求「想辦法讓它不要再誤發」。建單本來就規定要先出草稿、使用者明確送出才建（見 qa-issue-polish）。

**How to apply:** 要驗證建單參數時用 `--help` 或讀文件，不真的建；真要建先給使用者看草稿。`~/.claude/settings.json` 已加 `permissions.ask` 規則，建單指令每次都會跳確認（2026-12-14）。
