---
name: feedback-migration-transfer-then-delete
description: MEMORY / 資產 schema 遷移時不做 rename，改做「轉內容到新格式 + 刪舊檔」，避免舊檔遺忘變孤兒
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 47806c7c-4b1b-4f96-b6d0-5d584c0f3413
  modified: 2026-07-31T04:30:21.425Z
---

遷移 MEMORY 檔 / 資產到新 schema（例 `reference_asset_local_path_*.md` → `reference_asset_storage_path_*.md`）時，**不要用 rename**。

**How to apply**：
1. 讀舊檔全部內容
2. 依新 schema 建新檔（新檔名 + 新欄位齊全，例加 `## Backend`）
3. 驗證新檔內容正確可讀（Test-Path、parse 關鍵欄位）
4. **確認無誤後刪掉舊檔**（`Remove-Item`）
5. 掃一次是否有 dangling reference 指向舊檔名

**Why**：使用者原話「更名之後容易忘記就殘留變成被遺忘的閒置資產」——rename 表面看等效於 move+delete，但心智上容易在遷移完後忘記刪，殘留成孤兒檔，未來 agent 讀到舊 schema 混淆或當成真實狀態。此原則也對齊 asset-governance §封存/移除 的「移除就是刪除」。

**適用範圍**：MEMORY schema 版本升級、SKILL 目錄改名、任何「同一份資訊換位置或換格式」的操作。git repo 內的資產走 asset-governance 流程本身已涵蓋此原則；本 feedback 主要針對本機 MEMORY 這類機器專屬檔。
