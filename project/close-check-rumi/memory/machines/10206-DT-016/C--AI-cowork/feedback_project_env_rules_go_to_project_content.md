---
name: feedback-project-env-rules-go-to-project-content
description: 特定專案/機器的操作準則要寫進遠端專案內容，不要存進本機 MEMORY
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 65bd4b50-8670-41aa-9479-10d64d910057
  modified: 2026-09-01T03:39:09.090Z
---

當使用者交代的是**某個專案或特定機器的操作準則**（例如「這台機器可以改 code 但不能 commit/push」），要寫進該專案在遠端 repo 的內容裡（例如 `runtime/RESUME.md` 或對應的規則文件），**不要**存成本機 MEMORY 條目。

**Why**：MEMORY 系統是本機 `~/.claude/projects/.../memory/`，不會跨機器同步。使用者在另一台電腦接續同一個專案時，MEMORY 是空的，等於得重新交代一次；但專案內容（透過 [[reference-sync-tool]] / synology-git-backend 存在遠端 git repo）任何機器都能讀到。

**How to apply**：
- 收到「幫我記錄一個準則」時，先判斷這條準則的作用域：
  - 綁定特定專案/機器/環境的操作限制 → 寫進該專案的權威進度文件（如 `RESUME.md`）或適合的專案內文件，並 publish 到遠端。
  - 跨專案、關於「我（Claude）該怎麼跟這個使用者協作」的通用準則 → 才存進 MEMORY（feedback 類型）。
- 只有「這件事本身要不要記住」（即這條 meta 規則）才適合存 MEMORY——因為這是關於協作方式的通用準則，不是專案特定內容。
