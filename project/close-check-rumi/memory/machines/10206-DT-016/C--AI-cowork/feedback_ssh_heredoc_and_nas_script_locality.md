---
name: feedback-ssh-heredoc-and-nas-script-locality
description: 經 ssh 包 heredoc 要用引號 heredoc；reverify.py 要在本機 clone 跑；NAS 無 pwsh，consistency 腳本要在有 pwsh 的副本跑
metadata:
  node_type: memory
  type: feedback
  originSessionId: 9c011afb-5ce1-4e2a-8c5a-dbc05cd9991f
  modified: 2026-10-22T07:53:58.781Z
---

1. 透過 `/tmp/r.sh '<cmd>'` 傳含 heredoc 的內容時，內層 `<<PY` 沒加引號會讓反引號與 `$` 被展開，改壞檔案內容（STATE「輪目錄」行曾因此損壞）。**Why:** 外層字串展開在遠端 shell。**How to apply:** 一律 `<<'PY'` 引號 heredoc，或把 python 寫成獨立腳本檔再執行，改完 grep 驗證。
2. close-check-rumi 的 `reverify.py` 必須在本機 clone 跑；在 NAS 上跑 nas/ssh 類檢查全部回 "ssh failed"（誤報 ERROR）。
3. NAS 沒有 pwsh，`check-state-items-consistency.ps1 -FixOrphan` 要在有 pwsh 的副本執行，再把 STATE 變更帶回 NAS 提交。
4. 本機 clone 是唯讀鏡像：誤寫 item 後 `git clean -f` 會被 hook 擋，用 `git restore --staged --worktree` 加逐檔 `rm -f` 還原，然後到 NAS 重做。

相關：[[feedback-close-check-mirror-sync-after-push]]
