---
source: STATE.md
source_heading: "2026-09-07 新增待辦：`synology-git-backend.ps1` identity 參數呼叫慣例應 consolidate 成 wrapper"
original_date: 2026-09-07
status: todo
---

## 2026-09-07 新增待辦：`synology-git-backend.ps1` identity 參數呼叫慣例應 consolidate 成 wrapper

**來源**：`/close` session 收尾掃描（Intent 2 token-saving opportunities），本次 session 執行兩個獨立 `/project-run` 專案（F-O4-1+F-O1b-2、F-O1-1）期間，多次需要獨立查證遠端狀態，每次都要在 Bash 手打完整 identity 參數呼叫 `synology-git-backend.ps1`：

```
-RemoteHost rumi725p.synology.me -Port 23231 -SshKey "C:\Users\User\.ssh\id_ed25519" -RemoteRoot /home/jenkins/claude-skills
```

**問題**：這組 identity 參數在同一 session 內幾乎不變，但目前沒有任何預設值/wrapper 機制，每次呼叫都要重新打一遍，浪費大量 token（尤其是在需要多次獨立查證、不能一次把所有查詢串進單一呼叫的情境下）。

**建議方向**：consolidate 成一個 bash wrapper function 或簡短 script（例如 `sgb <action> [其他易變參數...]`），把上述 identity 參數包成預設值/環境變數，只需傳 `-Action`／`-RemotePath` 等每次呼叫都會變動的參數。**尚未執行、也尚未設計介面**，僅記錄觀察與方向，待後續評估是否要走 `/asset-set` 或簡單新增一支 work-script。

