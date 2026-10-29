---
name: reference-synology-git-tools-script
description: "[已退休 2026-09-04] synology-git-tools 舊版統一 agent CLI 登記，已被 synology-agent-workspace 取代"
metadata: 
  node_type: memory
  type: reference
  modified: 2026-09-04T07:10:59.930Z
  originSessionId: ad64bab9-466a-4e1c-9184-cbe4ad40b3d3
---

**[已退休 2026-09-04]** 本機已完成遷移：`~/.claude/skills/synology-git-tools` Junction 已移除，改為 `~/.claude/skills/synology-agent-workspace`（指向 clone 內 `03-skills/tools/synology-agent-workspace/`）。新版只吸收 skills-*/memory-*，不含 git-*/todo-*（原本 todo-* 就已斷線未用）。Config 改在 `%APPDATA%\synology-agent-workspace\config.json`，本機正確的 `skillsManagerPath`/`synologyGitBackendPath` 見 [[reference_synology_agent_workspace_config_paths]]。以下內容保留供歷史對照，實際呼叫請改用新路徑。


## Skill

synology-git-tools（`C:\Users\User\.claude\skills\synology-git-tools\`）

## Script 本機路徑

`C:\Users\User\.claude\skills\synology-git-tools\script\synology-git-tools.ps1`

## 呼叫方式

`synology-git-tools.ps1 -Action <name>`，identity 參數（RemoteHost/Port/SshUser/SshKey/RemoteRoot）內化在 config，不需每次手動帶。

## Config 路徑

`%APPDATA%\synology-git-tools\config.json`
（欄位含 remoteHost/port/sshUser/sshKey/remoteRoot、todoPath/planDir、remoteSkillsPrefix/localSkillsDir/localCommandsDir/localClaudeToolsDir、synologyGitBackendPath）

## Actions（24 個）

- git-*: git-read / git-write / git-list / git-status / git-publish / git-push-files
- todo-*: todo-list / todo-add / todo-edit / todo-done / todo-delete / todo-show-plan
- skills-*: skills-drift / skills-sync-folder / skills-add / skills-delete / skills-init / skills-show-config
- memory-*: memory-read / memory-write / memory-list / memory-find / memory-update-index
- meta: describe（回傳 JSON: name/version/actions[]）

## 說明

2026-08-27 起取代 [[reference-asset-storage-path-asset-script]]（script-steward.ps1，v1.6.0 後退休）。底層仍依賴 [[reference-asset-storage-path-synology-git-backend-script]]（synology-git-backend.ps1）。
