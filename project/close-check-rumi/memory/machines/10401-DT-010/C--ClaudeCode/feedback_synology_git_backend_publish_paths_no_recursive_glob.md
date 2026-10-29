---
name: feedback-synology-git-backend-publish-paths-no-recursive-glob
description: synology-git-backend.ps1 的 publish -Paths 目錄尾斜線寫法不會遞迴收進子目錄檔案，含巢狀子目錄的新增內容要逐檔展開
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 9be14a3b-7015-401e-a1a3-f8e09f50da70
  modified: 2026-09-08T07:22:05.043Z
---

`synology-git-backend.ps1 -Action publish -Paths` 傳入目錄尾斜線寫法（如 `evidence/`）時，noise-guard 不會遞迴收進該目錄底下**巢狀子目錄**裡的新檔案（例如 `evidence/diffs/*.diff`），會被誤判為 scope 外的 noise 而整個拒絕 publish。

**Why**: 2026-09-08 於 `permission-lifecycle-project-rules-cleanup-command` Contract 執行 Phase-4 QA 修正批次收尾時實際踩到——對 `evidence/` 目錄呼叫 `-Paths '...,evidence/'`，`evidence/diffs/` 底下 5 個新 `.diff` 檔全數被列為 noise 拒絕；改成逐檔展開 9 個精確路徑才成功（commit `0729a14`）。這是同類「目錄式 `-Paths` 失效」陷阱的第三個維度（正交於既有已知的「既有目錄增量新增少數檔案」與「全新目錄單一檔案 vs 多檔案」兩種情境），[[reference-synology-git-backend-tool]] 尚未涵蓋這個維度，容易再次重演。

**How to apply**: 任何呼叫 `publish -Paths` 且新增內容包含巢狀子目錄結構時，一律逐檔展開完整路徑清單，不要假設目錄前綴寫法會遞迴收錄子目錄檔案。已同步歸檔到 remote `02-project/repeatable/asset-maintain/synology-agent-workspace-maintain/STATE.md`（2026-09-08 新增待辦段落，commit `cfcb6ee`），該檔案是這類 synology-git-backend 工具限制的長期追蹤位置，含更完整的三維度陷阱比較與工具層根治方向評估。
