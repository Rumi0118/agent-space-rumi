---
name: reference-asset-storage-path-asset-script
description: （已退休）script-steward.ps1 唯一 agent-facing script 登記 → 後繼為 synology-git-tools
metadata: 
  node_type: memory
  type: reference
  originSessionId: 4a415704-d38e-4e0f-be1f-6a16147bf5b5
  modified: 2026-09-02T11:58:10.675Z
---

## 狀態：已退休（2026-08-27 起，v1.6.0 之後）

`script-steward.ps1`（原路徑 `C:\ClaudeCode\work-script\script-steward\`）已退休，功能併入後繼統一工具 **[[reference-synology-git-tools-script]]**。

## Slug（沿用）

asset-script → 建議之後改指向 synology-git-tools

## 後繼者

- Skill: `synology-git-tools`
- Script: `C:\Users\User\.claude\skills\synology-git-tools\script\synology-git-tools.ps1`
- 呼叫方式：`synology-git-tools.ps1 -Action <name>`（git-* / todo-* / skills-* / memory-* 共 24 actions）
- Identity 參數不再用 `Init-RemoteBackend -Domain`，改走 config 檔：`%APPDATA%\synology-git-tools\config.json`

## Consumer

- [[reference-asset-storage-path-todo-management-remote]]（Backend Script 需改指向新 slug）
- [[reference-asset-storage-path-asset_memory_script]]（memory-* 已併入新工具，該 memory 亦應標記退休）

## 說明

2026-09-02 發現本機仍殘留大量指向 script-steward.ps1 的舊記憶，導致 session 重複手動打完整 SSH identity 參數。詳情見 wiki `00-SNQ-wiki-Rumi/wiki/entity/script-steward.md`。
