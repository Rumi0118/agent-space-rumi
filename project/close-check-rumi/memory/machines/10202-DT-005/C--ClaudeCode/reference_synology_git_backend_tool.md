---
name: reference-synology-git-backend-tool
description: synology-git-backend.ps1 本機安裝資訊：路徑、版本、用途與 Claude Code allow rule
metadata: 
  node_type: memory
  type: reference
  originSessionId: 8c6e24f2-4b1a-414e-bb15-7314604ed731
  modified: 2026-08-07T10:49:15.616Z
---

## 本機安裝路徑

C:\Users\rumilu\.claude\scripts\synology-git-backend\synology-git-backend.ps1

## 版本

v1.6.0

## 安裝日期

2026-08-07

## 安裝來源

SMB seed：\\10.17.173.1\File Storage - Rumi\synology-git-bootstrap\latest\scripts\synology-git-backend\

## Claude Code Allow Rule

已登記於 C:\Users\rumilu\.claude\settings.local.json：

PowerShell(& "C:\Users\rumilu\.claude\scripts\synology-git-backend\synology-git-backend.ps1" *)

## 用途說明

Synology git backend script。實作 asset-storage-path SKILL 定義的 backend 契約（status/read/write/list/publish/describe 等動詞）。供 todo-management、asset-governance 等 consumer 透過 asset-storage-path §A resolve 呼叫，不直接暴露給使用者。

## 相關 MEMORY

- [[reference-asset-storage-path-synology-git-backend-script]]：asset-storage-path §A resolve 用的 local slug
- [[reference-sync-tool]]：標記此 script 為當前首選同步工具
