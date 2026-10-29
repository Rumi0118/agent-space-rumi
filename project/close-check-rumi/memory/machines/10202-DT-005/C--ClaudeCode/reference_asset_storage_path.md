---
name: reference-asset-storage-path
description: asset-storage-path SKILL 安裝位置與角色說明，取代已刪除的 asset-local-path
metadata: 
  node_type: memory
  type: reference
  originSessionId: aef10a92-fbe7-4811-8731-0c68d552a6fb
  modified: 2026-07-31T07:32:23.829Z
---

## 本機安裝位置

`C:\Users\rumilu\.claude\skills\asset-storage-path\`

## 說明

取代舊 `asset-local-path` SKILL（已刪除）。提供「資產抽象路徑 → 實體位置」統一解析，支援 local / synology-git / SMB 等可插拔 backend；換 backend 只改 MEMORY，consumer SKILL 不動。

- 連線資訊：[[reference-remote-git-host]]
- 遠端 SKILL 原始碼：`/home/jenkins/claude-skills/02-skills/behaviors/asset-storage-path/`
