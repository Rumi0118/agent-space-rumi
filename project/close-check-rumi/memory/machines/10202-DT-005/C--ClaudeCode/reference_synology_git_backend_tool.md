---
name: reference-synology-git-backend-tool
description: synology-git-backend.ps1 本機安裝資訊：路徑、版本、呼叫方式（2026-12-08 更新）
metadata:
  node_type: memory
  type: reference
  originSessionId: cc5dc790-f446-4f4f-b937-9b2b41c2c812
  modified: 2026-12-08T09:44:10.873Z
---

## 本機路徑（2026-12-08 確認）

C:\Users\rumilu\.claude\skills\synology-git-backend\synology-git-backend.ps1（v2.39.0，以 SKILL.md 的 version 為準）

舊的 `~/.claude/scripts/synology-git-backend/` v1.6.0（2026-08-07 SMB seed 安裝）已退役、不存在，不要再用。

## 呼叫方式

從 Git Bash：`powershell -NoProfile -File "C:\Users\rumilu\.claude\skills\synology-git-backend\synology-git-backend.ps1" -Action <action> -RemoteRoot <path> ...`

- 身分（RemoteHost/Port/SshUser/SshKey）可省略，從 `%APPDATA%\synology-git-backend\config.json` 帶入。
- `-RemoteRoot` 會自動還原 Git Bash 改寫的 `/home/...`；`/tmp/...` 要寫 `//tmp/...`。
- 動作清單與規則看 skill 的 SKILL.md / README.md。

## 相關 MEMORY

- [[feedback-agent-workspace-auto-commit-push]]：寫入流程
- [[feedback-read-git-synology-inc-via-nas]]：讀 git.synology.inc 其他 repo 的方式
