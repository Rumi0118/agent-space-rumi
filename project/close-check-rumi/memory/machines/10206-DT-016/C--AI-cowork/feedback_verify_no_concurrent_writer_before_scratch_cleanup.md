---
name: feedback-verify-no-concurrent-writer-before-scratch-cleanup
description: close-session-check Intent 4 批次清理本機暫存/scratch 目錄前，要用當下最新的目錄快照，不能沿用稍早的列表快照
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 21074e93-f4b5-42e6-84b7-174b8ac7be57
  modified: 2026-09-18T08:32:53.823Z
---

執行 `/close-session-check` Intent 4（本機殘留清理）批次刪除一個暫存/scratch 目錄（例如 `.tmp_stage/`）前，如果距離「上次列出該目錄內容」已經過了幾輪對話或幾分鐘，刪除前要**重新 `ls` 一次拿最新快照**，不能沿用稍早那次列出的檔案清單直接下刪除指令。

**Why**：2026-09-18 收尾時，先前一輪已完整列出 `C:\AI_cowork\.tmp_stage\` 內容（全是本 session 自己的檔案），使用者確認要刪除其中一批後，執行刪除當下才發現目錄裡多了 3 個全新子目錄（`evidence/`、`pending/`、`split/`，內含近幾分鐘內才寫入的檔案）——研判是另一個並行 process（可能是使用者提到的「另一台電腦接手」已經開始動作）正在即時寫入同一個本機目錄。若刪除指令是無差別地對整個目錄下手（例如 `rm -rf` 整個資料夾），而不是逐一核對「這次列出的清單」，就有可能誤刪別的 process 剛寫入的即時工作內容。

**How to apply**：對 scratch/staging 類目錄做批次刪除時，一律用「本次即時列出的檔案清單」逐檔刪除（而非萬用字元整包刪除該目錄），且刪除前後都各 `ls` 一次比對，一旦發現刪除前後清單對不上（多了刪除清單之外的新檔案/新目錄），立刻停手並回報使用者，不要假設那是自己遺漏列出的東西。
