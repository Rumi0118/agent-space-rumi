---
name: reference-asset-storage-path-permission-lifecycle-hook-script
description: permission-lifecycle hook script 的實體安裝路徑（<permission-lifecycle-hook-script> 佔位符解析值）
metadata: 
  node_type: memory
  type: reference
  originSessionId: 518345c0-b550-4ddc-ac76-275c5a355c9a
  modified: 2026-09-05T04:42:17.762Z
---

`<permission-lifecycle-hook-script>` 解析為：`C:\Users\User\.claude\hooks\permission-lifecycle`

底下結構（v1.10.0 起）：
- `hooks\` — 三個 hook 進入點（hook-session-start.ps1 / hook-pretooluse-block.ps1 / hook-userpromptsubmit-analysis-check.ps1）
- `script\` — 支援腳本（lib-analysis.ps1 / analyze-execution-log.ps1 / permission-lifecycle-clean.ps1）
- 根目錄 — 所有 log/state 檔（rule-log.jsonl / execution-log.jsonl / deny-log.jsonl / whitelist-log.jsonl / watermark.json / pending-audit.json / analysis-check-state.json / 每日 flag）

用途：跑 [[permission-lifecycle]] §C-3 稽核流程時，直接用這個路徑組出 `permission-lifecycle-clean.ps1` 的完整指令，不用再靠 [[asset-storage-path]] §Scenario A 重新登記。
