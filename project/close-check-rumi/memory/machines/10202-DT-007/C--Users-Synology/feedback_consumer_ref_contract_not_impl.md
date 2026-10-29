---
name: feedback-consumer-ref-contract-not-impl
description: Consumer SKILL 依賴應該指向契約層（asset-storage-path 這種 dispatcher SKILL），不是具體 backend 實作（如 synology-git-backend）
metadata: 
  node_type: memory
  type: feedback
---

Consumer SKILL 敘述引用「同步／存取」職責時，一律指向契約層 SKILL（例：`[[asset-storage-path]]`），**不**把契約與實作並列（例：`[[asset-storage-path]] + synology-git-backend`）也**不**只指實作。

**Why**：契約 SKILL 內部 §A resolve 派發到當前註冊的 backend。同時提兩層等於把實作細節洩漏出契約，讀者以為 backend name 是穩定依賴；只提實作則使 consumer 綁死在某一 backend，未來換 backend（SMB / GitHub / 其他）時 consumer 端全部要改。使用者原話「怎麼你會想要我指向 BACKEND」（2026-08-03 session，asset-governance v2.2.1 patch 當時的架構修正）。

**How to apply**：寫 SKILL / README / CHANGELOG 提到 git sync / remote read/write / publish 之類 consumer 動作時，只寫契約 SKILL 名稱；backend 是否 mention 只限於：CHANGELOG 歷史紀錄、契約 SKILL 自身 §B register / §A resolve 段落、backend 自己的 README。若不確定「這是契約還是實作」，去該 SKILL 的 §Boundary 或 §使用方法 看它是否描述 dispatcher 語意。