## 現象

對沒有本機 clone 的 repo（例如 agent-workspace）上傳一整個暫存目錄時，沒有現成動作可用，必須手寫腳本，2026-11-30 這個 session 手寫了 `C:\ClaudeCode\tmp\publish-staged.ps1` 並踩了四個坑：

1. 取得 `-BaseCommit` 沒有現成途徑：`-Action read -Ref origin/master` 要求 `-LocalFile`，且 `read` 的路徑參數是 `-RemotePath`；只好自己 ssh 到遠端跑 `git fetch -q origin master && git rev-parse FETCH_HEAD`。不指定分支的 `git fetch -q origin` 會讓 `FETCH_HEAD` 變多行，之後 `sync-upload-ahead` 被 upload-guard 擋下（`UPLOAD_BASE_STALE`，`FETCH_HEAD is not a commit`）。
2. 掃描暫存目錄建 FileMap 時，後端在該目錄留下的 `*.basehash` sidecar 第二次上傳會被列進 `requested_paths`，必須自行排除。
3. 遠端 mutex 被其他 session 持有時（agent-workspace 有一次持有超過 600 秒），預設 `LOCK_TIMEOUT` 直接 BLOCKED；腳本要自己加 `-LockTimeoutSec`。
4. `TempWorktree` 上傳只推到 upstream，不前進 NAS 主樹；NAS 主樹因此落後 1 個 commit，要再手動跑 `merge-ff` 才收斂。

## 為什麼 agent 不能直接處理

這是「固定的非 LLM 動作」（取 base、組 FileMap、排除 sidecar、帶鎖等待、上傳、快轉 NAS 主樹），應該是 synology-agent-script wrapper 的一個動作；補動作屬治理資產 synology-agent-script 的維護流程（需 tests、SKILL／README、升版），收尾 session 不在這裡定案介面。

## 建議下一步

在 synology-agent-script 補 `git-publish-staged`（參數：`-RepoName -RemoteRoot -StageDir -MessageFile -Branch`，可選 `-LockTimeoutSec`）：內部以 backend 取上游 tip 當 BaseCommit（只 fetch 指定分支）、掃 StageDir（排除 `*.basehash`）建 FileMap、呼叫 `sync-upload-ahead -TempWorktree -BaseCommit`，成功後若 NAS 主樹乾淨且純落後就呼叫 `merge-ff`，最後 `verify-published`。補 tests 與 SKILL／README、升版。暫存腳本可參考 `C:\ClaudeCode\tmp\publish-staged.ps1`（本機暫存，不保證長存）。
