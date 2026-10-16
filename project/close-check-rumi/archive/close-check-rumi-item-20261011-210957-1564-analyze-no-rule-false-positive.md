# permission-lifecycle analyze 把已有 user-wide rule 涵蓋的指令標成 [NO RULE]

## 現象
2026-10-11 /close-check-rumi 步驟 6 跑 `permission-lifecycle-clean.ps1 -Action analyze`，[NO RULE] 前幾名包含 `ssh -i ~/.ssh/id_ed25519 -p 23231 root@rumi725p…`（296 次）、`powershell -File "C:\Users\User\.claude\tools\synology-git-backend…"`（1365 次）、`powershell.exe -NoProfile -Command …`（784 次）；但 user-wide `~/.claude/settings.json` 已有 `Bash(ssh *)`、`Bash(powershell *)`、`Bash(powershell.exe *)`、`Bash(powershell -File *synology-git-backend.ps1*)`。
重驗方式：`powershell -NoProfile -ExecutionPolicy Bypass -File <permission-lifecycle-clean.ps1> -Action analyze`，看上述 pattern 是否仍列在 [NO RULE]。

## 為什麼 agent 不能直接處理
無法判斷是 analyze 的比對邏輯錯（例如未處理 `~`、引號、複合指令），還是 execution-log 是 rule 新增前的歷史筆數未依時間過濾；兩者修法不同，需讀 script 原始碼並改 permission-lifecycle 治理資產，超出收尾稽核範圍。

## 建議下一步
讀 permission-lifecycle-clean.ps1 analyze 段：確認是否只計 watermark 之後的 log、比對是否與 Claude Code 實際 matcher 一致；修正後重跑 analyze 驗證上述 pattern 消失。
