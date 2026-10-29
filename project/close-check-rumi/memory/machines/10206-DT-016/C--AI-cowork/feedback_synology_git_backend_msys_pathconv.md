---
name: feedback-synology-git-backend-msys-pathconv
description: synology-git-backend.ps1 write/publish 在本機 Git Bash 環境下會被 MSYS path conversion 靜默吃掉，需設 MSYS_NO_PATHCONV=1
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 5eae9ebe-54c8-4f68-bb74-14752014b230
  modified: 2026-09-08T19:45:40.976Z
---

呼叫 `synology-git-backend.ps1` 的 `write`／`publish` action 時，若透過 Git-for-Windows 的 MSYS bash 呼叫 PowerShell（本 session 是 subagent 從 Bash 工具呼叫 `powershell -Command`），MSYS 的路徑轉換層會把 `-RemoteRoot` 這類 POSIX 風格路徑參數（例如 `/home/jenkins/claude-skills`）誤轉換，導致：
- `write` 回報 `OK` 但實際沒有寫到遠端檔案（後續 `read` 讀到的是本機殘留的舊 artifact，造成「明明寫過為什麼還是舊內容」的假象）。
- `publish` 的 `git commit` 失敗，報 "too many arguments" 或找不到 commit message 檔案。

**Why**：MSYS bash 對長得像 Unix 路徑的參數會自動做 `/c/...` 這類轉換，即使目標其實是要原樣傳給遠端 SSH 指令的字串參數，也會被誤傷。這不是 script 本身的 bug，是呼叫環境（Git Bash）的預設行為。

**How to apply**：在同一個 shell session 呼叫 `synology-git-backend.ps1` 的 `write`／`publish`（尤其是帶 `-RemoteRoot` 參數時）之前，先 `export MSYS_NO_PATHCONV=1`（或呼叫該指令那一行前綴 `MSYS_NO_PATHCONV=1 powershell -Command ...`）。確認方式：懷疑寫入沒生效時，直接 SSH 到遠端跑 `git status`/`git diff` 核對，不要只信 script 回報的 "OK write"。

參考：[[reference-sync-tool]]
