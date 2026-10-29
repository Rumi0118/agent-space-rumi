---
name: reference-asset-storage-path-close-canonical
description: /close command asset canonical 位置（class=command，asset-set v2.0.0）
metadata:
  node_type: memory
  type: reference
---

## Slug

close-canonical

## Class

command

## Kind

functional

## Canonical Location (non-scanned local)

`C:\ClaudeCode\work-script\close\`

含五檔：
- `PURPOSE.md`（中文）
- `SKILL.md`（英文，version v2.0.0）
- `KNOWLEDGE.md`（中文）
- `CHECKLIST.md`（中文）
- `close.md`（英文 runnable，deploy 對象）
- `archive/`（歷史版本 tar.gz）

## Deploy Target

`~/.claude/commands/close.md`

Deploy step：`Copy-Item C:\ClaudeCode\work-script\close\close.md → ~/.claude/commands/close.md`

**保護**：deploy artifact 由 PreToolUse deny rule 擋直接編輯；改動走 canonical。

## Remote Backup

Backend: `synology-git`（[[reference-asset-storage-path-claude-skills-repo]]）
Remote Path: `04-commands/close/`

含五檔 + `archive/` 全部 push 到 remote。

## 說明

/close slash command 於 2026-08-11 用 asset-set 重構為 class=command asset。前身：
- 舊 `~/.claude/commands/close.md`（單檔）
- 舊 remote `04-commands/close.md`（單檔）+ `04-commands/close-governance/`（舊 4 檔 governance stub：SKILL/PURPOSE/README/CHANGELOG）

v2.0.0 refactor 把兩處合併為單一 canonical asset，並廢除 close-governance 子目錄。歷史履歷保留在 `archive/v0.9.0.tar.gz` / `v1.0.0.tar.gz` / `v1.0.1.tar.gz`（來自 close-governance/archive/）+ `v1.1.0.tar.gz`（2026-08-10 pre-refactor 版）。

Refactor plan：`07-plans/close-asset-set-refactor.md`（commit `68fe3e5`）
