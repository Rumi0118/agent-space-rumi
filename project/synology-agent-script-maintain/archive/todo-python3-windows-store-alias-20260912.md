---
source: STATE.md
source_heading: "2026-09-12 新增待辦：本機 git-bash 環境下 `python3` 指令解析到 Windows Store 空殼、呼叫時靜默無效果"
original_date: 2026-09-12
status: todo
---

## 2026-09-12 新增待辦：本機 git-bash 環境下 `python3` 指令解析到 Windows Store 空殼、呼叫時靜默無效果

**來源**：`C--ClaudeCode` session，`/close-session-check` 收尾檢查（Intent 2：token-saving opportunities），使用者指示記錄到本專案（依 `intent-2-check-project-collector-before-memoizing` 規則，不寫入本機 MEMORY）。

**現象**：這台機器的 Git for Windows Bash 環境下，`python3` 指令解析到的是 `C:\Users\User\AppData\Local\Microsoft\WindowsApps\python3`——這是 Windows 內建的 App Execution Alias 空殼，並非真正的 Python 直譯器。在未安裝對應套件（Microsoft Store 版 Python）的情況下呼叫它，**不會報任何錯誤，也不會執行任何動作**，指令回報結束碼視同成功，但實際上什麼都沒做。

**實際踩雷經過**：本 session 中曾用 `python3 -c "..."` 嘗試修改 `claude-fail-count/INDEX.md` 的分類則數欄位（8 → 9），指令執行後沒有任何錯誤訊息，一開始誤判為已成功；直到後續用 `grep` 核對檔案內容時，才發現該檔案完全沒有被改動，多花了一輪查證才抓到根因。

**正確修法**：改用 `python`（解析到 `C:\Users\User\AppData\Local\Programs\Python\Python313\python`，是真正安裝的 CPython 3.13）取代 `python3`，同樣的替換邏輯正常生效，並已用 `grep` 驗證變更確實落地。

**待辦動作**：這台機器（User 的 `C:\ClaudeCode` / synology-agent-workspace 相關環境）日後若需要用 Python 做文字處理／腳本操作，一律呼叫 `python`，不要用 `python3`；若後續要固化進工具腳本（例如 `synology-git-backend.ps1` 或其他呼叫 Python 的 wrapper），呼叫端也應統一使用 `python` 避免同樣的靜默 no-op 陷阱。

**disposition**：已記錄，待日後若固化進工具腳本時一併套用此修法（非阻斷性，純屬環境踩雷記錄）。

**Priority**：Low-Medium（不會報錯、容易誤判成功，浪費一輪查證 token；但已有明確、簡單的替代做法，不影響任務最終完成）。

---

