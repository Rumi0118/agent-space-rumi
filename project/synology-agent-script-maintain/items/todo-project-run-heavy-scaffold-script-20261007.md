---
source: /close-check-rumi 2026-10-07 Intent 2（token-saving，固定動作）
original_date: 2026-10-07
status: todo
---

## 「新增 slash command」的固定機械步驟可以包成一支 script

**現象**：本日連續處理 wiki-ingest、wiki-lint 兩條「新增 command」待辦，每次都重複同一串固定動作：產生 execute-target 與 execution context、跑 done 並寫 `_audit.log`、在 agent-workspace 做 item 轉資料夾、封存與 STATE 改列、commit 並 push 兩個 repo。每次都要重新寫約 8 支一次性 python／sh 腳本，耗費大量 token。

**為什麼是固定動作**：流程沒有 LLM 判斷，輸入只有 slug、標準清單與測試腳本路徑。

**建議下一步**：在 `synology-agent-script` 新增 action（例如 `project-run-heavy-scaffold` 與 `project-run-heavy-close`），涵蓋 item 轉資料夾、context 產生與完成標記、封存與 STATE 改列；同時處理 `build-execute-target.ps1` 的 target_id 必須帶 `target-` 前綴、從 PowerShell pipe 會卡住的問題（目前只能在 bash 用 STDIN 重導向）。動手實作仍需使用者另外裁示。
