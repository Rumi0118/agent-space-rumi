---
source: STATE.md
source_heading: "2026-09-16 新增待辦：`-Action write` 在缺 MSYS 環境變數時會靜默回報成功但實際沒寫入 remote，且失敗後補寫會被殘留 `.basehash` sidecar 擋下"
original_date: 2026-09-16
status: todo
---

## 2026-09-16 新增待辦：`-Action write` 在缺 MSYS 環境變數時會靜默回報成功但實際沒寫入 remote，且失敗後補寫會被殘留 `.basehash` sidecar 擋下

**來源**：`C--ClaudeCode` session，`/close-session-check` 收尾檢查（Intent 2：token-saving opportunities），使用者明確指示記錄到本專案並評估能否工程化處理。

**現象**：呼叫 `synology-git-backend.ps1 -Action write` 時，若呼叫端（Git-Bash）沒有先設定 `MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*'`，指令回報 `OK write: <path> (from <local>)`——看起來成功——但實際上遠端目錄裡**沒有**這個檔案（事後用 `ssh ... "ls -la <remote dir>"` 才發現）。這跟本檔案既有記錄的「MSYS 路徑轉譯導致 scp/tar 直接報錯失敗」不同：這次 script 沒有噴任何錯誤、也沒有非 0 exit code，是**看似成功、實際沒生效**的靜默失敗，比已知案例更難察覺（呼叫端若不主動 SSH 回頭驗證，會誤以為檔案已經在 remote）。

**連帶的第二個問題**：發現寫入沒生效後，補設環境變數重跑同一個 `write` 指令，卻被擋下：
```
Refusing to write <path> : sidecar exists but remote file is gone.
  sidecar:      <local>.basehash
  remote path:  <remote path> (does not exist)
```
原因是第一次「假成功」的呼叫已經在本機留下 `.basehash` sidecar 檔（用來做後續 write 的 base-hash 比對），但因為那次呼叫實際沒有把檔案寫到 remote，導致 sidecar 記錄的狀態（「這個 remote 檔案存在」）跟 remote 實況（檔案不存在）互相矛盾，script 判斷這是「remote 檔案在我讀過之後被刪除」的危險情境而拒絕覆寫。對這個案例來說，加 `-Force` 可以繞過，但呼叫端得先自行判斷「這是不是安全的 -Force」，而不是 script 主動提示「這是我自己上次假成功造成的」。

**根因假設（待驗證）**：`write` 動作的 scp 上傳步驟本身很可能也受同一個 MSYS 路徑轉譯問題影響（呼叫 scp 時遠端 `user@host:/path` 目的地參數被誤轉成 Windows 路徑），導致實際檔案被寫到錯誤位置或根本沒送出；但 script 目前沒有在 scp 之後做「回頭確認 remote 檔案真的存在且內容相符」的驗證步驟，才會誤判並回報 `OK write`。

**待辦動作**：評估能否在 `synology-git-backend.ps1` 的 `write` 動作內加一個寫入後驗證步驟（例如 scp 上傳完立即 `ssh ... "test -f <remote path>"` 或比對 hash），一旦驗證失敗就照實回報 FAIL，而不是照 scp 的 exit code 就直接宣稱 OK。可能方向（供評估，非定案）：
- 在既有「pre-commit status」之類的既有 SSH round-trip 機制上，順手加一段「upload 後立即用 ssh 確認檔案存在＋(可選) 內容 hash 相符」再回報 OK。
- 若 `.basehash` sidecar 的「remote 檔案消失」偵測邏輯保留，至少讓錯誤訊息分辨「使用者主動刪除 remote 檔案」與「上一次 write 本身就沒成功」這兩種情境，避免呼叫端誤判要不要 `-Force`。
- 與上一則（2026-09-16 `MSYS2_ARG_CONV_EXCL` 待固化）合併評估：若這兩個環境變數的問題能在 script/wrapper 端根治，本則的靜默失敗現象可能隨之消失，不需要額外的寫入後驗證；但驗證步驟本身仍是良好的防禦性設計，即使環境變數問題修好也建議保留。

**disposition**：待評估／待固化（尚未動手；本次呼叫端靠手動 SSH `ls` 才發現問題，補設環境變數＋`-Force` 重寫後驗證成功）。

**Priority**：Medium-High（比單純的 scp/tar 報錯更危險——因為它不報錯，容易讓呼叫端誤以為資料已經安全備份到 remote，屬於「看起來成功但其實沒做到」的靜默資料遺失風險）。

