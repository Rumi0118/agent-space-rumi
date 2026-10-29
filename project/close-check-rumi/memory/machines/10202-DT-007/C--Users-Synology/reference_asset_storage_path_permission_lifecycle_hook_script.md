---
name: reference-asset-storage-path-permission-lifecycle-hook-script
description: "permission-lifecycle-hook-script 在本機的實體位置（asset-storage-path Local 型登記；供 SKILL.md `<permission-lifecycle-hook-script>` 佔位符解析用）"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 47806c7c-4b1b-4f96-b6d0-5d584c0f3413
  modified: 2026-08-03T01:45:49.794Z
---

## Slug

permission-lifecycle-hook-script

## Backend

local

## 本機實體位置

C:\Users\Synology\.claude\hooks\permission-lifecycle

## 說明

permission-lifecycle SKILL.md 中所有 `<permission-lifecycle-hook-script>` 佔位符，在這台機器上解析為此目錄。

settings.json 中 hook command 也指向此目錄：

- `hook-session-start.ps1`
- `hook-pretooluse-block.ps1`
- `hook-userpromptsubmit-analysis-check.ps1`

狀態檔（`execution-log.jsonl` / `rule-log.jsonl` / `watermark.json` / `pending-audit.json`）一律寫在此目錄下。

（2026-08-03 遷移：原路徑 `C:\ClaudeCode\work-script\permission-lifecycle` 已刪除；NAS ClaudeConfig pull 後統一改為 `~/.claude/hooks/` 下。）
