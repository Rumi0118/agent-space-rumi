# sync-upload-ahead 從 autocrlf worktree 上傳，會把遠端 LF 檔整檔改成 CRLF

來源：/close-check-rumi 收尾（2026-12-01，Intent 2：不需要 LLM 介入的固定動作）

## 現象

在 Windows 上用 `git worktree add` 建的 worktree（`core.autocrlf=true`）checkout 後檔案是 CRLF；拿它當 `-FileMapFile` 的 local 來源執行 `sync-upload-ahead -TempWorktree`，backend 照原始位元組 scp 上去，原本 LF 的檔案被整檔改成 CRLF。agent-workspace `28d7e688`：8 個 `STATE.md` 加 53 個新 item 被改成 CRLF，`git diff` 每行都算變動（token-saving `STATE.md` +225/-209，實際只新增 16 列）。後來在 `3ecc537c` 改回 LF 才修好。backend 沒有任何警告。

## 為什麼 agent 不能直接處理

要改 backend 腳本本體，而且要照本專案流程跑測試與 gate，不在收尾範圍內；這是每次都會發生的固定檢查，適合讓腳本做，不該靠 agent 自己記得。

## 建議下一步

`sync-upload-ahead`（以及 write-commit 等上傳 action）在上傳前比對：遠端既有 blob 是 LF、local 檔是 CRLF 時，自動正規化成遠端的換行字元，或至少印出 `EOL-MISMATCH:` 警告；新檔則依 `.gitattributes` 或 repo 主流換行字元判斷。補一個 CRLF 來源的測試案例。相關：[[close-check-rumi-item-20261201-153000-7d3c-sync-upload-ahead-long-deletepaths-overflows-ssh]]。
