---
name: synology-git-backend-read-localfile-baseline
description: synology-git-backend.ps1 的 write 動作要求先用 -LocalFile（不是 shell redirect）read 過同一份本機檔案才有 baseline 紀錄，且參數是 -LocalFile 不是 -LocalPath
metadata: 
  node_type: memory
  type: feedback
  originSessionId: f45dba41-651c-44e2-87a0-dc1127df64c9
  modified: 2026-09-08T05:43:11.208Z
---

`synology-git-backend.ps1` 的 `-Action write` 會檢查本機檔案是否有「baseline sha256」紀錄，若沒有就直接 refuse（"no baseline recorded"），即使本機檔案內容其實就是最新遠端內容的修改版也一樣。

**兩個具體坑**：
1. 參數名稱是 `-LocalFile`，不是 `-LocalPath`（後者會被判定為 unbound parameter 直接報錯）。
2. baseline 紀錄只在用 `-Action read -LocalFile <path>` 時才會寫入；如果用 shell redirect（`... -Action read ... > local.md`）取得內容，即使內容逐字相同，之後對同一個 `local.md` 執行 `-Action write` 一樣會被 refuse（因為 baseline 是綁在「呼叫方式」而非「內容」上）。

**Why**：這是 `synology-git-backend` 的 anti-overwrite 安全機制，設計上要求 read→edit→write 走同一個 local file 且用工具自己的 read 動作記錄 hash，防止盲寫覆蓋掉中途被別人改過的遠端內容。用 redirect 繞過 read 動作等於繞過這個安全檢查，所以工具刻意不採信。

**How to apply**：只要打算之後要 `write` 回同一份檔案，一開始就用 `-Action read -RemotePath <remote> -LocalFile <local>`（不要用 `>` redirect、不要之後才臨時找一個檔案去 read 補登記），一次到位建立 baseline，省掉「write 被拒 → 補讀一次 → 再 write」的往返。
