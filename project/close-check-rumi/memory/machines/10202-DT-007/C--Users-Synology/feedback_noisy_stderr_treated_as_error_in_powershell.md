---
name: feedback-noisy-stderr-treated-as-error-in-powershell
description: "PowerShell 5.1 對原生命令的 stderr（ssh 的 \"Permanently added\" warning、robocopy 的成功 exit code 1-3、git 的一般訊息）會 wrap 成 ErrorRecord，$ErrorActionPreference='Stop' 或 2>&1 下會讓後續指令直接中止；chain 多個此類命令時必須逐次 try/catch 或設 Continue"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: f851c800-51aa-4b17-976d-c3585ec00df5
  modified: 2026-08-06T02:04:34.424Z
---

Windows PowerShell 5.1 有個 landmine：對原生命令（.exe / native）的 **stderr 每行都會 wrap 成 NativeCommandError**，`$? = $false`，即便該命令實際 exit code = 0。

**受影響的常見命令**：
- `ssh -p <port> ...`：第一次連新 host 會印 `Warning: Permanently added '<host>' (ED25519) to the list of known hosts.` 到 stderr
- `robocopy`：正常成功 exit code = 0/1/2/3（0=nothing to do, 1=some copied, 3=copied+skipped）——PowerShell 對非 0 exit code 直接視為 error
- `git`：某些操作把進度訊息寫 stderr

**症狀**：ChainScript 或 `try { A; B; C } catch {}` 中，A 成功但因 stderr wrap 觸發 error，B/C 直接不跑；`.ps1` 內連續 statement 遇上 `$ErrorActionPreference = 'Stop'` 也一樣中斷。

**Why**：本 session 撞到 3 次
1. 執行 asset-todo.ps1 complete 一次批 4 個 TODO 時，第一個 SSH 剛連 remote 印 warning → 整批視為 fail
2. robocopy 對 SMB 完成回 exit 3（copied + skipped）→ tool call 回 error 但檔案其實已同步
3. 連續呼叫 asset-todo.ps1 chain 4 個 complete，第一個成功但後三個因前一個「fail」被跳過

**How to apply**：
- 執行原生命令 chain 時，把每個 command 用 `try { ... } catch { }` 包起來、或設 `$ErrorActionPreference = 'Continue'` 覆蓋外層 Stop 設定
- **不要輕易信賴 `2>&1`**：native command 的 stderr 通常是 informational，redirect 進 pipeline 反而觸發 error semantics（cf Bash 說明檔已警告：「Avoid `2>&1` on native executables」）
- 判斷成功要看實際結果，不看 `$?`：例如 robocopy 檢查 `$LASTEXITCODE -lt 8`（0-7 皆為成功），ssh 檢查 stdout 有沒有預期字串
- 遠端操作 chain 完後**另起一個 tool call** 驗證真實狀態（`git status` / `sha256sum` / 目標檔存在檢查）

**通用性**：任何 PowerShell + native command 的 workflow 都可能撞——非單一 SKILL 特有。

**相關**：[[feedback-split-ssh-commit-from-cleanup]] 是相關但不同的觀察（那是 Remove-Item guard）；本條專門講 stderr wrap。落點於 07-plans/workflow-observations-collector.md「觀察 Q」。
