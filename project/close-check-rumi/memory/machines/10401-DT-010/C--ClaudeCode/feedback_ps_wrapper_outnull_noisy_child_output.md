---
name: feedback-ps-wrapper-outnull-noisy-child-output
description: PowerShell 函式若內部呼叫會印診斷訊息到 stdout 的 child script、且函式最後 return 值，必須把 child 呼叫 pipe 到 Out-Null，否則 caller assign 拿到 array
metadata: 
  node_type: memory
  type: feedback
  originSessionId: e55701e3-242b-4bac-8e25-bde451c00c83
  modified: 2026-08-03T09:40:20.087Z
---

**規則**：PS 函式若同時滿足以下三條件——(a) 內部 `& child.ps1 ...` 呼叫；(b) child 會 emit 診斷訊息到 stdout（例 `OK write: ...`、`baseline sha256=...`）；(c) 函式最後有 `return $obj`（或隱式 return 一個 value）——則 child 呼叫**必須** `| Out-Null`，否則 child 的 stdout 會 join 進函式 return，caller 拿到 array of `["OK write ...", "baseline ...", $obj]` 而非 `$obj`。

**Why**：2026-08-03 session — `lib-sync.ps1 :: Read-LastSync`：

```powershell
function Read-LastSync {
    $tmp = ...
    Read-BackendFile -Backend $... -Path $... -LocalFile $tmp    # ← 這行 emit "OK read: ..." + "baseline sha256=..."
    $obj = Get-Content $tmp -Raw | ConvertFrom-Json
    return @{ last_push = $obj.last_push; ... }   # ← 拿到的是 array 不是 hashtable
}

# caller
$ls = Read-LastSync ...
$ls.last_push = ...   # ← throws: property 'last_push' cannot be found on this object
```

`Read-BackendFile` 內呼叫 backend script `& synology-git-backend.ps1 -Action read ...`，backend 印 "OK read: ..." + "baseline sha256=..." 到 stdout。這些訊息無 explicit capture、成為 `Read-LastSync` pipeline output。加上 `return @{...}` 的 hashtable，caller assign 拿到 `["OK read ...", "baseline ...", @{...}]` array。

修法（v1.1.2）：`Read-BackendFile -Backend ... | Out-Null`。診斷仍會由 backend script 印到 console（給使用者看），但不進 Read-LastSync 的 return pipeline。

**How to apply**：
- 寫 PS lib function 時，先想「這函式 return 什麼」；若 return 具體值，內部所有呼叫其他 script 都要顯式 `| Out-Null` 或用 `[void](...)`
- Code review: grep `return \$` 或 `return @{`，往上看 5 行有無 unguarded `& child.ps1`
- 或改用 explicit `$out = @()` 收集 + `return $out[-1]`（但更繞）
- 診斷輸出設計上該用 `Write-Host` / `Write-Verbose` 而非 stdout，但 PS 5.1 native command 沒這個彈性——所以 caller 端管好即可

**適用範圍**：任何 PS lib 包 backend script、任何 wrapper 函式 return value。跨 SKILL 通用型 workflow 觀察，2026-08-03 追加到 [[07-plans/workflow-observations-collector.md]] 作為觀察 H。
