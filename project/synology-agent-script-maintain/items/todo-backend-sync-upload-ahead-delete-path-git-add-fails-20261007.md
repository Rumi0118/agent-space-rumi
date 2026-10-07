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
