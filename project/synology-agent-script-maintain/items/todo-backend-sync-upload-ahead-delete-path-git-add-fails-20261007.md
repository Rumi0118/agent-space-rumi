---
source: items/todo-git-sync-upload-ahead-force-not-forwarded-20261006.md（AC-4 實機驗證，2026-10-07）
source_heading: "backend sync-upload-ahead 遇到含刪檔的批次會在 git add 失敗"
original_date: 2026-10-07
status: todo
---

## backend `sync-upload-ahead` 對含刪檔的批次必定失敗（`git add` 已刪除路徑）

**來源**：`git-sync-upload-ahead` Force 修復項的 AC-4 實機上傳（2026-10-07）。Force 修好後不再出現
`no baseline recorded`，但本機領先 commit 含一個刪檔（`tests/self/script-version-v1-3-2.ps1`）時，
backend 於 `Invoke-PublishCore` 的 scoped `git add -- <paths>` 失敗：

```
fatal: pathspec 'skill/synology-agent-script/tests/self/script-version-v1-3-2.ps1' did not match any files
SSH step failed (exit 128): git add (scoped)
```

**根因**：`sync-upload-ahead` Phase 4 先 `git rm -r --ignore-unmatch -- <DeletePaths>`，之後把
`$suaWritten + $suaDeleteList` 全部當 `-PathList` 傳給 `Invoke-PublishCore`；對「已 `git rm`、工作樹不存在」
的路徑再 `git add --` 會 pathspec 失敗。上傳階段（scp）此時已完成，NAS 工作樹留在「已上傳、已 staged 刪除、
未 commit」的半完成狀態（可用 `nas-commit-native` 收尾，本次即如此落地）。

**影響**：任何含刪檔或 `git mv`（= 刪 + 增）的本機領先批次都無法用 `git-sync-upload-ahead` 一次落地，
包含本專案收尾時的「item 搬進 archive/」。

**建議方向**：backend 對 delete 路徑改用 `git add -A -- <paths>` 或只對 upload 路徑做 scoped add（刪除已由
`git rm` staged）；加測試（批次含刪檔）。為 `synology-git-backend` 範圍，依該資產治理流程處理。

## 目前的手動繞法（backend 修好前）

本機領先批次含刪檔或 `git mv` 時，`git-sync-upload-ahead` 無法一次落地，改用下列步驟
（2026-10-07 實際用過兩次，皆成功）。前提：本機工作樹乾淨、`git-sync-status` 為 `LOCAL_AHEAD`、
`origin/<branch>` 是 HEAD 的祖先。

1. 確認 NAS 工作樹是乾淨的（`git status --porcelain` 為空）；若上一次 `git-sync-upload-ahead` 失敗過，
   NAS 會留著已上傳、已 staged 刪除、未 commit 的半完成狀態，這時改為核對髒檔都是自己的，再接續步驟 3。
2. 在 NAS 端對每個被刪除的路徑執行 `git rm -q -- <path>`。
3. 對每個新增／修改的路徑，把本機 blob 轉成 LF 後 scp 上去：`git show HEAD:<path> | tr -d '\r' > tmp`，
   再 scp 到 `<RemoteRoot>/<path>`。不要直接 scp 工作樹檔案（autocrlf 會帶入 CRLF）。
4. 逐檔比對 NAS 端 `sha1sum` 與本機 `tmp` 的 `sha1sum`，任一不符就停下來查。
5. 用 `synology-git-backend.ps1 -Action nas-commit-native -BranchName <branch> -Message <訊息> -RemoteRoot <RemoteRoot>`
   （連同 RemoteHost／Port／SshUser／SshKey）commit 並 push；它只 commit NAS 工作樹當下的髒檔。
6. 本機 `git fetch origin`，確認 `git diff --ignore-cr-at-eol HEAD origin/<branch>` 為空，
   然後 `git branch backup/pre-sync-<時間>` 並 `git checkout -B <branch> origin/<branch>` 對齊。
7. 以 `git-sync-status` 確認為 `OK`。

注意：Git Bash 呼叫時要設 `MSYS_NO_PATHCONV=1`，否則 `/home/...` 會被轉成 Windows 路徑（見
`todo-git-sync-status-nonposix-remoteroot-silent-unreachable-20261007.md`）。NAS 上會是單一 commit，
不保留本機的多個 commit 歷史，這與 `git-sync-upload-ahead` 正常行為相同。

此繞法在 backend 修好、`git-sync-upload-ahead` 能處理含刪檔批次之後即可移除。
