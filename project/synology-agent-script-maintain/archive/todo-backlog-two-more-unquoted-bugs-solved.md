---
source: STATE.md
source_heading: "待辦 (sub-item: lines 406-434)"
original_date: n/a
status: done
---

- [x] **`synology-git-backend.ps1` 另兩處相同「未加引號」bug（2026-09-01 安裝教學撰寫任務發現，與上一條同源）——已解決（2026-09-04 O3/O4 redo）**：

  1. **`mkdir` 未加引號**（line 773 write action、line 886 另一 action，同一 pattern）：
     `Invoke-SSH -RemoteCmd "mkdir -p $parentDir" -Desc ...` 對 `$parentDir` 沒加引號，
     含空白路徑（例如 `01-intro/7. syno-agent-cli-install`）會被 shell 拆成多個 mkdir 目標，
     建錯目錄。
     **修法**：`mkdir -p '$parentDir'`（單引號包起來）。
     **已解決**：此項在更早一輪（O3/O4 第一輪）已修好並確認，本輪 redo 重新逐行核對現行程式碼
     （06-utils/03-skills/本機 work-script 副本三處 `mkdir -p '$parentDir'`）確認仍是加引號狀態，
     無回歸。

  2. **publish-noise-guard 的 git status 雙引號比對**（約 line 1018-1036）：比對
     `git status --short` 輸出路徑時，git 對含空白/特殊字元的路徑會用雙引號包起來
     （例如 `?? "01-intro/7. syno-agent-cli-install/"`），但比對邏輯用的是純路徑字串，
     沒處理這個 git quoting 慣例，導致誤判為 scope 外的 noise。
     **修法**：組 `-Paths` 期望值時考慮兩種格式都算相符，或在 PowerShell 端解析
     `git status` 輸出後先 strip 前後雙引號再比對。
     **已解決**：`Invoke-PublishCore` 的 noise-guard 現行程式碼為
     `$entryPath = ($line.Substring(3)).Trim().Trim('"')`，已去除頭尾雙引號。2026-09-04 O3/O4
     redo（`07-plans/synology-agent-workspace-split-and-path-space-fix` 的 O3 finding
     `F-NOISEGUARD`）重新讀程式碼確認此邏輯確實存在，disposition=accept（確認已修復，非本輪
     新修，method 維持 sample、不宣稱窮盡搜尋同類輸出解析 bug）。

  **驗證要求**：修完三處後，至少用一個含空白的路徑（可用 `/tmp` 或既有 repo 內某個安全的
  測試路徑）跑過 `write` → `publish` 全流程驗證，不要只改程式碼不測試。
  **已於 2026-09-04 O3/O4 redo 完成端到端驗證**（見 07-plans 同名 Contract 的 O4 Evidence）：對
  `02-project/one-shot/20260904-o3o4-redo-space-verify/sub dir/` 這個真實含空白路徑跑過
  read/list/remove/write(scp) 四類動作，修復前後對照 transcript 皆附在 Evidence 中，非僅改程式碼
  未測試。
