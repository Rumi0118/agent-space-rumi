---
name: reference-asset-storage-path-todo-management-remote
description: "[已退休] TODO.md 在 claude-skills repo 的遠端存放位置——todo-management SKILL 已退役，見 reference-asset-maintain-todo-location"
metadata: 
  node_type: memory
  type: reference
  originSessionId: c51a8252-80c6-4f1a-b97e-f831fe827c90
  modified: 2026-09-29T06:37:52.948Z
---

**已退休（2026-09-29）**：`todo-management` SKILL 已退役，此檔以下為歷史記錄。現行 TODO 追蹤機制見 [[reference-asset-maintain-todo-location]]。

## Slug

todo-management-remote

## Backend

synology-git

## Backend Script

底層 backend：[[reference-asset-storage-path-synology-git-backend-script]]
Agent-facing wrapper（2026-09-02 更新，script-steward.ps1 已退休）：[[reference-synology-git-tools-script]]

## Connection Identity

RemoteHost: rumi725p.synology.me
port: 23231
sshUser: root
sshKey: C:\Users\User\.ssh\id_ed25519
remoteRoot: /home/jenkins/claude-skills

## Remote Path

TODO.md

## 說明（選）

claude-skills repo 根目錄下的 TODO.md（絕對路徑 /home/jenkins/claude-skills/TODO.md）。
作為 `todo-*` domain 的 default slug，由 asset-script MEMORY 的 `## Domain Defaults` 指向。
連線資訊與 [[reference-asset-storage-path-claude-skills-repo]] 相同；此檔僅指向 TODO.md 單檔。
