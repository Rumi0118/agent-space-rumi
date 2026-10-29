---
name: reference-asset-storage-path-synology-git-backend-script
description: synology-git-backend-script 在本機的實體位置（asset-storage-path SKILL Local 型登記）
metadata: 
  node_type: memory
  type: reference
  originSessionId: 47806c7c-4b1b-4f96-b6d0-5d584c0f3413
  modified: 2026-09-07T09:00:00.000Z
---

## Slug

synology-git-backend-script

## Backend

local

## 本機實體位置

C:\Users\Synology\.claude\skills\synology-git-backend\

（**2026-09-07 修正**：舊登記 `C:\ClaudeCode\work-script\synology-git-backend\` 已失效——該目錄本身已不存在，不是暫時性故障。現行架構已改成 clone + Junction（見 `/home/jenkins/claude-skills` repo 的 `01-intro/02-repo-clone/README.md`）：`C:\Users\Synology\.claude\claude-skills\` 是本機唯一實體 git clone，`C:\Users\Synology\.claude\skills\synology-git-backend\` 是指到 clone 內 `03-skills\tools\synology-git-backend\` 的 Windows Junction，兩者內容一致。`identity.local.json`／`auto-sync-cache.json` 也隨之在這個 Junction 路徑下，不在舊路徑。)

## Script File Name

synology-git-backend.ps1

## 說明

synology-git backend script（`synology-git-backend.ps1`）的所在目錄。實作 [[asset-storage-path]] SKILL §Backend 契約的 6 動詞（status / read / write / list / publish / describe）。

Remote 型 slug 記錄的 `## Backend Script` 欄以巢狀引用指向本記錄：`[[reference-asset-storage-path-synology-git-backend-script]]`。

由計畫 06-plans/asset-storage-path-unified.md §6 Step 3 建立；由 asset-storage-path §B-2 註冊。前身 `synology-git-sync-script`（`C:\ClaudeCode\work-script\synology-git-sync\`）保留過渡期，由計畫 §6 Step 9 刪除。2026-09-07 再次遷移：`work-script` 副本本身也已淘汰，改以 clone + Junction 為唯一 source of truth（詳見上方「本機實體位置」註記）；若其他 asset-storage-path 登記（如 `permission-lifecycle-hook-script`、`script-steward-script`、`ask-chatgpt-web-script`）仍指向 `C:\ClaudeCode\work-script\` 底下路徑，下次使用前應先驗證是否也已遷移，不能預設仍然有效。
