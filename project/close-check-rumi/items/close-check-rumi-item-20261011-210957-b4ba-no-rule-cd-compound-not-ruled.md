# [NO RULE] 高頻 cd 開頭複合指令與 powershell -Command／-ExecutionPolicy Bypass -File 任意檔不加 rule

## 現象
2026-10-11 analyze [NO RULE] 高頻項：`cd ~/.claude/agent-workspace/...`（646）、`cd /c/Users/User/.claude/agent-workspace/...`（389）、`cd /c/Users/User/.claude/agent-framework/...`（292+116）、`cd "C:/Users/User/.claude/agent-workspace/..."`（284）、`powershell -NoProfile -ExecutionPolicy Bypass -File …`（246）、PowerShell 工具 `& "C:\Users\User\.claude\tools\synology-git-backend…"`（120）。
重驗方式：同 analyze 指令，看這些 pattern 次數是否仍居前列。

## 為什麼 agent 不能直接處理
`cd …&& <任意指令>` 與 `-ExecutionPolicy Bypass -File <任意檔>` 屬可執行任意內容的詞幹，依 /permissions-organize 不合併清單不得加萬用 rule；降低次數要改工作方式（固定 wrapper script，如 C:\ClaudeCode\aw-*.sh 已涵蓋部分 agent-workspace 發布），屬設計取捨。

## 建議下一步
統計 cd 複合指令後半段常見動作（git status/log、grep、publish），把固定組合收成 agent-workspace 下的 wrapper script 並為該 script 加 rule；PowerShell 工具呼叫 synology-git-backend 可評估加 `PowerShell(& *synology-git-backend.ps1*)` 類 rule（需先確認 PowerShell 工具 rule 語法）。
