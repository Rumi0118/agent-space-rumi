---
name: reference-todo-management-skill-backup
description: todo-management SKILL 在 claude-skills git repo 的備份位置與操作規範
metadata:
  node_type: memory
  type: reference
---

## 備份位置

Backend: synology-git（[[reference-asset-storage-path-claude-skills-repo]]）
Remote Path: `03-skills/behaviors/todo-management/`

## 核心文件

asset-set 規範的 4 份文件：

- `PURPOSE.md`
- `SKILL.md`
- `KNOWLEDGE.md`
- `CHECKLIST.md`
- `script/todo-manager.ps1`（附掛 script）

## 操作規範

- `.basehash` 檔不推送 remote
- 更新時用 `synology-git-backend.ps1 -Action publish -Paths` 指定範圍提交，避免捲入其他 session 的未 commit 變更
- SKILL.md 已重寫（local basehash 過期），寫入 remote 時需加 `-Force`
- 本機執行位置：`~/.claude/skills/todo-management/`（canonical，無需額外 deploy）
