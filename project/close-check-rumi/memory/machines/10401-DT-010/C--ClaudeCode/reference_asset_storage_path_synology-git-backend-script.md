---
name: reference-asset-storage-path-synology-git-backend-script
description: synology-git-backend.ps1 在本機的實體位置，asset-storage-path 的 backend script slug
metadata: 
  node_type: memory
  type: reference
  originSessionId: 50177dd2-df5e-493b-8046-cb6f1aaae896
  modified: 2026-10-03T18:47:01.105Z
---

## Slug
synology-git-backend-script

## Backend
local

## 本機路徑（2026-10-02 更正；2026-10-04 補充 symlink 細節）
呼叫入口：C:\Users\User\.claude\skills\synology-git-backend\synology-git-backend.ps1
（此為 symlink，實際指向 /c/Users/User/.claude/agent-space-rumi/skill/synology-git-backend/synology-git-backend.ps1）

舊記錄的 `C:\Users\User\.claude\tools\synology-git-backend\synology-git-backend.ps1`
是落後的次要副本（2026-10-01 確認僅 v2.8.2，缺 `write-commit`/`verify-published`/
`delete-branch`/`publish-partial-force`），不是 canonical 版本；該副本本身的
`SKILL.md`（位於 `skills/synology-git-backend/SKILL.md`）明文規定「script 永遠跟
SKILL.md 放在一起、用 `$env:USERPROFILE` 相對路徑解析、不要發明替代路徑」，
`skills/` 下這份才是 v2.11.1、含完整 18 個動作的正本。2026-10-01 處理
close-check-rumi item 13 時因沿用這筆舊記錄呼叫到 `tools/` 副本，誤以為
`write-commit` 不存在是「本機 runtime 落後於文件」，改用傳統 write+status+publish
三步驟繞過——該繞過本身無害且結果正確，但診斷原因錯誤，已於
`00-SNQ-wiki/inbox/` 補一篇更正筆記。

## 說明（選）
`asset-storage-path` §A resolve 對 remote slug（例 `claude-skills-repo`）取得 `## Backend Script` 巢狀引用時，遞迴解到這筆，取回 `path` 作為 `scriptPath`。對應的連線資訊見 [[reference-synology-git-connection]]（host/port/key/repo 位置），2026-08-01 已實際驗證過 status/read 動作成功（當時驗證的仍是舊 `tools/` 路徑，新路徑的 status/read 已於 2026-10-02 close-check-rumi 執行中實測成功，見 describe 輸出比對）。
