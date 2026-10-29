---
name: reference-asset-storage-path-todo-management-remote
description: todo-management-remote 遠端存放位置（asset-storage-path Remote 型登記；指向 claude-skills repo TODO.md）
metadata: 
  node_type: memory
  type: reference
  originSessionId: 47806c7c-4b1b-4f96-b6d0-5d584c0f3413
  modified: 2026-07-31T04:39:36.320Z
---

## Slug

todo-management-remote

## Backend

synology-git

## Backend Script

[[reference-asset-storage-path-synology-git-backend-script]]

## Connection Identity

RemoteHost: rumi725p.synology.me
Port: 23231
SshUser: root
SshKey: C:\Users\Synology\.ssh\id_ed25519
RemoteRoot: /home/jenkins/claude-skills

## Remote Path

TODO.md

## 說明

由計畫 06-plans/asset-storage-path-unified.md §6 Step 6（改寫 todo-manager.ps1）建立。todo-manager.ps1 v4+ 讀本 MEMORY 取 identity + `Remote Path`（`TODO.md`），呼叫 `synology-git-backend.ps1` 做 read / write / publish。

Identity 內容與 [[reference-asset-storage-path-claude-skills-repo]] 相同（同一台 host / 同一個 repo）；本 slug 差異在 `Remote Path = TODO.md`（scoped 給 todo-management 用），因此獨立成一筆便於 asset-storage-path §A resolve 一次拿全部（identity + remotePath）。若未來 identity 有改，兩筆都要更新。

Status 驗證通過（2026-07-31）：`synology-git-backend.ps1 -Action status` exit 0。
