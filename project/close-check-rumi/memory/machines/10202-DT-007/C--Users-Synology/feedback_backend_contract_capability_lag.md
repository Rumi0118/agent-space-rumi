---
name: feedback-backend-contract-capability-lag
description: backend script（如 synology-git-backend）新增契約能力（如 -Paths）後，既有 consumer wrapper（asset-todo/asset-git）不會自動跟進，需要逐一手動比對更新；目前無機制強制稽核
metadata: 
  node_type: memory
  type: feedback
  originSessionId: af7db2d3-f56c-4766-9164-6de81bb0dd18
  modified: 2026-08-05T06:48:10.107Z
---

`synology-git-backend.ps1` v1.1.0 新增 `-Paths`（scoped `git add`）後，consumer wrapper 是一個一個手動改的：`asset-todo.ps1` 先跟進，`asset-git.ps1` 是使用者事後追問「asset-ops 需要更新這件事情嗎」才連帶想起還沒補。backend 契約新增能力不會自動 propagate 到既有 consumer，也沒有機制能一眼列出「目前有哪些 consumer 呼叫這支 backend、各自是否已用上新能力」。

**Why**：asset-storage-path 分層架構（backend 實作 vs consumer wrapper）刻意讓兩者獨立版本演進，換取「backend 換掉不用動 consumer」的彈性；代價是反過來——backend **加**能力時，也沒有反向通知機制，容易漏改，只能靠人記得或使用者事後發現。

**How to apply**：
- backend script 新增一個「建議所有 consumer 採用」的能力時，順手在該 backend 的 CHANGELOG 裡列一份「已知呼叫此 backend 的 consumer 清單 + 是否已跟進」——`synology-git-backend` v1.1.0 CHANGELOG 已經這樣做，可當範本
- 之後要新增一個呼叫 `synology-git-backend.ps1 -Action publish` 的新 consumer，先查 backend CHANGELOG 最新版有沒有「建議採用」清單，一次補齊
- 若同型 lag 再發生第三次，考慮在 [[asset-ops]] Registry 表加一欄「已知呼叫的 backend + 對應能力版本」，作半自動稽核依據——但目前只發生兩次，先用上面的 CHANGELOG 清單解法，不急著改 asset-ops（呼應 [[feedback-consumer-ref-contract-not-impl]] 的邊界原則：asset-ops 不管 backend 實作細節）

**適用範圍**：所有 asset-storage-path §A 分層下的 backend/consumer 組合，不限 synology-git。

**與其他 memory 的關係**：
- [[feedback-synology-git-backend-publish-stages-all]] 記的是這次具體的 bug 與修法（-Paths 本身）；本 memory 記的是更上層的「backend 加能力、consumer 沒跟上」流程風險。
