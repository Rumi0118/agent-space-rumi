# sync-upload-ahead：-DeletePaths 一次給 79 個路徑（約 10KB）時遠端 git rm 被截斷

來源：/close-check-rumi 範疇整理（2026-12-01）

## 現象

`synology-git-backend.ps1 -Action sync-upload-ahead -TempWorktree` 帶 79 個逗號分隔路徑（約 10,011 bytes）的 `-DeletePaths`，上傳階段全部成功，到 Phase 4 `git rm` 失敗：

```
bash: -c: line 2: syntax error: unexpected end of file
FAIL: SSH step failed (exit 2): sync-upload-ahead git rm
```

路徑只含 `[A-Za-z0-9/._-]`，沒有特殊字元。拆成兩次（約 5KB／次）就都成功（agent-space-rumi `572e005e`、`b6fbf7bd`）。原因看起來是腳本約 2403 行把全部路徑串成單一 `Invoke-SSH -RemoteCmd "cd … && git rm -r --ignore-unmatch -- <全部路徑>"`，指令太長，傳到遠端時被截斷。

## 為什麼 agent 不能直接處理

要改 backend 腳本本體（屬本專案維護的資產），而且要照本專案流程跑測試與 gate，不在收尾整理的範圍內。

## 建議下一步

把 Phase 4 的刪除改成分批執行（例如每批不超過 4KB），或改用 stdin／`git rm --pathspec-from-file` 傳路徑，讓同一個 commit 能刪除任意數量的檔案；另外補一個 100 個以上路徑的測試案例。
