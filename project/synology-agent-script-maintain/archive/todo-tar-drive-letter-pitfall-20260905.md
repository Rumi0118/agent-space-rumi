---
source: STATE.md
source_heading: "踩雷 / 工具限制（2026-09-05，補充）"
original_date: 2026-09-05
status: todo
disposition_note: tar磁碟機代號bug最終於2026-09-20章節RESOLVED
---

## 踩雷 / 工具限制（2026-09-05，補充）

- **`archive-plan` action 自己的本機 tar 打包，今天實測確實重現了 `Cannot connect to C: resolve failed` 這個 bsdtar 磁碟機代號 bug**：上方 2026-09-04 O3/O4 redo 段落記載「這台機器目前沒有重現」，但這次直接呼叫 `archive-plan -LocalFile 'C:\ClaudeCode\tmp2\...'` 確實在 `& tar -czf $tempArchive -C $sourceDir $sourceName` 這行炸掉（`tar (child): Cannot connect to C: resolve failed`），跟舊記錄的假設矛盾。**未深究是否為 PATH 上 tar.exe 版本又變了**（舊記錄提到本機同時有 Git 版 tar 與 System32 版 tar，優先順序可能因環境而異），本次繞法是不呼叫 `archive-plan`，改在 Git Bash 用原生 `tar -czf` 打包後，改呼叫既有 `write` action 上傳到 `08-archive/plans/`，再用 `remove` 清掉 `07-plans/` 來源——效果等價，只是少了 `archive-plan` 內建的「同日同名碰撞檢查」這一步。**待辦**：確認現在 PATH 上實際被呼叫到的 tar.exe 是哪個版本，更新上方 2026-09-04 段落的「disposition: accept」判斷（現狀應改為「環境不穩定，需重新驗證」而非「不會重現」）。

  **追記（2026-09-11，第三度重現，根因已精確定位到參數形狀而非版本漂移）**：對
  `07-plans/hook-check-run-check-path-fix-20260911/` 呼叫 `archive-plan` 再次撞到同一錯誤
  （`tar (child): Cannot connect to C: resolve failed` / `tar failed (exit 2)`）。這次沒有停在
  「懷疑 PATH 版本又變了」，做了三組孤立重現實驗才定位真正觸發條件：
  1. bash 下 `tar -czf <相對檔名> -C <含磁碟機代號的來源目錄> <檔名>` → **成功**（`-C` 帶磁碟機代號路徑本身沒問題）。
  2. PowerShell 下完全比照 `archive-plan` 現行程式碼的呼叫形狀（`-czf` 帶**絕對磁碟機代號路徑**如
     `C:\Users\...\file.tar.gz` 當輸出目標）→ **重現失敗**。
  3. 把同一個絕對磁碟機代號路徑當 `-czf` 輸出目標，直接在 bash（非 PowerShell）下再測一次 → **同樣失敗**。

  三組實驗排除了「呼叫殼層是 PowerShell 還是 bash」這個變因——**真正根因是 Git 內建 MSYS
  `tar.exe` 把 `-czf` 這個輸出參數本身、只要它是「帶磁碟機代號的絕對路徑」（`C:\...`），就誤判成
  GNU tar 的 `user@host:path` 遠端主機語法**，跟呼叫殼層、跟這台機器 PATH 上是哪個 tar 版本都無關；
  舊記錄「懷疑版本又變了」的方向本身就沒抓對變因。**已驗證繞法**：先 `cd` 到目標目錄，`-czf` 只傳
  **相對檔名**（不含磁碟機代號路徑），即可避開這個誤判——本次即用此繞法手動完成
  `hook-check-run-check-path-fix-20260911.md` 的封存（詳見本檔案下方對應段落）。

  **待辦（更新後的正確方向，取代上一版「確認 tar.exe 版本」）**：修 `synology-git-backend.ps1` 的
  `archive-plan` action 本體（`$tempArchive = Join-Path $env:TEMP "sgb-archive-plan-$procId-$archiveName"`
  這行之後的 `& tar -czf $tempArchive -C $sourceDir $sourceName` 呼叫）：改成先 `Push-Location
  $env:TEMP`（或用 `Set-Location`）、`-czf` 只傳檔名本身（`"sgb-archive-plan-$procId-$archiveName"`，
  不含 `$env:TEMP` 路徑前綴），完成後 `Pop-Location`，其餘 scp/mkdir/清理邏輯不變。**判斷完成的方法**：
  對一個真實 plan 檔案呼叫 `archive-plan`，確認不再需要任何手動繞法即可成功產生並上傳 tar.gz。

