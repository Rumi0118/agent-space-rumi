---
name: reference-synology-git-backend-remote-path
description: synology-git-backend.ps1 這個資產在遠端 claude-skills repo 的正確路徑（2026-08-15 遷移後更新）
metadata: 
  node_type: memory
  type: reference
  originSessionId: 30b63704-caac-4c8e-a75a-2987144f7af3
  modified: 2026-08-15T15:35:29.095Z
---

## 遠端 git 相對路徑（現行）

`06-utils/claude-tools/`

（舊路徑 `03-skills/tools/synology-git-backend` 已於 2026-08-15 歸檔至 `08-archive/skill/synology-git-backend-archived-20260815.tar.gz`）

## Why

2026-08-15 asset-set 重構（v2.3.0）時依 TAXONOMY.md 規則：`03-skills/tools/` 收 SKILL 專用工具，`06-utils/` 收可獨立執行的 CLI 工具。`synology-git-backend` 本質是 CLI script，應歸 `06-utils/claude-tools/`，同時完成 asset-set v0.7 遷移（README 重寫、TAXONOMY.md Loading 規則新增）。

舊路徑歷史：
- 最初建立（2026-08-06）：`03-skills/tools/synology-git-backend/`
- 現行（2026-08-15+）：`06-utils/claude-tools/`

## How to apply

任何 session 要對 `synology-git-backend` 做 write / publish 時，遠端相對路徑一律用 `06-utils/claude-tools/<檔名>`，不要用舊的 `03-skills/tools/synology-git-backend`（已刪）。
