---
name: feedback-synology-git-backend-first-upload-no-guard
description: synology-git-backend write 的 baseline guard 只保護 overwrite，first-upload（遠端不存在）直接放行
metadata: 
  node_type: memory
  type: feedback
  originSessionId: ceae7d65-3b56-4159-a496-8fa5d367d9c1
  modified: 2026-08-07T17:50:14.719Z
---

synology-git-backend.ps1 `-Action write` 的 stale-baseline guard 行為：

- **遠端已存在 + 無 sidecar** → BLOCKED（要求先 read）
- **遠端不存在（first-upload）** → 直接放行，不論有無 sidecar

**Why:** script 設計是「保護 overwrite，允許 first-upload」。批次上傳前若不先 `status`/`list` 確認遠端狀態，無法偵測「另一個 session 剛 write 了同路徑的 new 檔案但還沒 publish」的競爭情況。

**How to apply:** 批次上傳大量 new 檔案前，若有多 session 並行風險，先呼叫 `-Action status` 或 `-Action list` 確認遠端乾淨；single-session 上傳可安全跳過。用戶認為此處缺少保護（2026-08-08），可能是未來版本要補的 batch-level index 前置檢查。
