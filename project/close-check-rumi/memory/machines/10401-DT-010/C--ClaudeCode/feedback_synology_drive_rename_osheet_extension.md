---
name: synology-drive-rename-osheet-extension
description: Synology Office .osheet 改名時必須帶副檔名，否則 content_type 變 file，permanent link 開不了
metadata: 
  node_type: memory
  type: feedback
  originSessionId: de11ef2b-009f-4972-a3ab-ecbd4e9583f1
  modified: 2026-08-24T04:16:40.707Z
---

drive_rename 時必須在名稱中帶 `.osheet` 副檔名（例：`MyFile.osheet`），否則 Drive 會把 content_type 從 `document` 改成 `file`，導致 Synology Office 透過 permanent_link 開啟時顯示「檔案不存在」。

**Why:** 不帶 .osheet 的 rename 導致兩個 checklist 無法開啟，使用者損失大量時間排查。根本原因是 Drive API 用副檔名判斷 content_type。

**How to apply:** 每次呼叫 drive_rename 改名 .osheet 檔案時，名稱一律帶上 `.osheet`，例：`IP CAM support checklist (i-Pro (Panasonic) WV-S6110-DP 6.3.1-6913).osheet`。
