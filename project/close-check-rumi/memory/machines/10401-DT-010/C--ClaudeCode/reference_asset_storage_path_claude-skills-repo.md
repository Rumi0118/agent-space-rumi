---
name: reference-asset-storage-path-claude-skills-repo
description: "[已過時] claude-skills repo 的遠端存放位置——repo 已拆分為 agent-framework/agent-knowledge/agent-workspace，見 reference-agent-workspace-three-repo-split"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 50177dd2-df5e-493b-8046-cb6f1aaae896
  modified: 2026-09-29T06:38:01.394Z
---

**已過時（2026-09-29）**：`claude-skills` monorepo 已拆分為三個獨立 repo（`agent-framework`／`agent-knowledge`／`agent-workspace`），詳見 [[reference-agent-workspace-three-repo-split]]。舊 `/home/jenkins/claude-skills` 目錄雖仍存在於 host 上，但已非現行讀寫目標。以下為歷史記錄。

## Slug
claude-skills-repo

## Backend
synology-git

## Backend Script
[[reference-asset-storage-path-synology-git-backend-script]]

## Connection Identity
RemoteHost: rumi725p.synology.me
port: 23231
sshUser: root
sshKey: C:\Users\User\.ssh\id_ed25519
remoteRoot: /home/jenkins/claude-skills

## Remote Path
.

## 說明（選）
Slug 代表整個 repo 根目錄；consumer 對特定資產（例如 work-mode）讀寫時，把 `Remote Path` 與該資產在 repo 內的相對路徑組合（例：`03-skills/behaviors/work-mode/SKILL.md`）再傳給 backend script 的 `-RemotePath`。詳細連線資訊與同步流程見 [[reference-synology-git-connection]]。
