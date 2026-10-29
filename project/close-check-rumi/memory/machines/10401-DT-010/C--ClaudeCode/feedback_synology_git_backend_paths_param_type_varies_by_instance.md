---
name: synology-git-backend-paths-param-type-varies-by-instance
description: 不同 repo 的 synology-git-backend.ps1 instance，-Paths 參數型別不一致——agent-space-rumi 這份是單一逗號分隔字串，不是 PowerShell 陣列
metadata:
  node_type: memory
  type: feedback
  originSessionId: d236e78b-a302-4fce-a1d6-822b47c426a8
  modified: 2026-10-01T06:51:28.244Z
---

`synology-git-backend.ps1` 的 `-Paths` 參數在不同 repo 的 wrapper instance 之間型別不一致，不可假設所有 instance 都接受同一種語法。

**`agent-space-rumi` 這份 instance**（`C:\Users\User\.claude\agent-space-rumi\skill\synology-git-backend\synology-git-backend.ps1`）：`-Paths` 宣告為 `[string]`，刻意設計成單一逗號分隔字串（script 內部自己 `.Split(',')`），不是陣列——這是為了避免透過 `-File` 呼叫時 PowerShell 把後續字串吃成陣列元素的 binding 風險。

- 正確：`-Paths 'path1,path2'`（單一字串，逗號分隔，無空白）
- 錯誤：`-Paths 'path1','path2'` 或 `-Paths @('path1','path2')` → 兩者都會報 `ParameterArgumentTransformationException`（無法將引數轉換為 System.String 類別）

**Why**：這次在 `/close-check-rumi` 執行中，對 `agent-space-rumi` 同時 publish 兩個檔案（`STATE.md` + 新 todo item）時，先後試了陣列字面值與逗號分隔多重引號兩種寫法都失敗，最後用 `Select-String -Pattern 'Paths'` 查 script 原始碼第 404 行的 `[string]$Paths` 宣告與第 311-319 行的設計註解，才確認這份 instance 刻意選擇單一字串設計。

**How to apply**：往後呼叫任何一份 `synology-git-backend.ps1`（不論在哪個 repo 底下）要一次 publish 多個路徑時，先用 `Select-String -Pattern 'Paths'` 確認該份 instance 的 `-Paths` 宣告型別（`[string]` 單一逗號字串 vs `[string[]]` 陣列），不要沿用另一個 repo 剛驗證過的語法直接套用——不同 instance 可能已經各自演化出不同設計。
