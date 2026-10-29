---
name: feedback-bash-tool-for-scripts
description: 呼叫固化 script 時用 PowerShell 工具（.ps1 原生），不用 Bash 工具，才能命中 auto-allow 規則
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 4740c266-6352-419f-86b6-5f33b9f748cd
  modified: 2026-08-08T08:22:12.005Z
---

呼叫固化 script（crystallized scripts，即 `.ps1`）時，一律使用 **PowerShell 工具**，不用 Bash 工具。

**Why:** `.ps1` 是 PowerShell 原生格式，PowerShell 工具才是直接路徑。Bash 工具需要繞道 `powershell -ExecutionPolicy Bypass -File ...`，語意上不直覺，也容易造成 auto-allow 規則寫法不一致。統一後：PowerShell 工具 → `.ps1` scripts；Bash 工具 → git / ssh / ls 等 POSIX 指令。

**How to apply:** 所有固化 script 的呼叫一律走 PowerShell 工具，範例（本機當前仍存在的 script）：
- `PowerShell: powershell -ExecutionPolicy Bypass -File "C:\ClaudeCode\work-script\memory-manager\memory-manager.ps1" ...`
- `PowerShell: powershell -ExecutionPolicy Bypass -File "C:\ClaudeCode\work-script\synology-git-sync\synology-git-sync.ps1" ...`
- `PowerShell: powershell -ExecutionPolicy Bypass -File "C:\Users\Synology\.claude\skills\asset-workflow\script\asset-workflow.ps1" ...`

Auto-allow 規則對應格式：`PowerShell(powershell -ExecutionPolicy Bypass -File "C:\\ClaudeCode\\work-script\\<name>\\<name>.ps1" *)`

新增固化 script 時，在 settings.json 加的是 `PowerShell(...)` 格式，不是 `Bash(...)`。
