# 2026-11-26 agent-space-rumi NAS 主樹有 2 個他機 memory 快照 commit，realign 被擋，致 a7e2 commit 無法發布

## 現象

- NAS `/home/jenkins/agent-space-rumi` 主樹 HEAD = `a1fc74a8`，相對上游 `18423eb3`（"memory snapshot 10401-DT-010 (redacted)"）ahead 2、behind 1；dirty=false。
- 這 2 個 NAS commit（`da7df67c` 未遮罩、`a1fc74a8` 遮罩）是機器 10401-DT-010 的 MEMORY 快照；未遮罩版含被 GitLab secret scanner 拒收的 URL 樣式，上游改收了遮罩後的 `18423eb3`。
- 已驗證 `a1fc74a8` 與 `18423eb3` 的整棵 tree 相同（`git diff --stat` 為空）；只有中間 commit `da7df67c` 的 2 個檔案（`project/close-check-rumi/memory/machines/10401-DT-010/C--ClaudeCode/MEMORY.md`、`.../feedback_gitlab_secret_scanner_url_pattern.md`）與上游 `[content-differs]`（遮罩差異）。
- 結果：backend `realign-main-tree` 回 `BLOCKED LOCAL_COMMITS_NOT_SUPERSEDED`，wrapper `git-sync-upload-ahead` 回 `NOT PUSHED TO UPSTREAM`。本機 clone `master` 領先 1 個 commit `2f582cc`（item a7e2，內含 wiki 筆記全文），無法發布。

```reverify
manual: 需比對 NAS 主樹 HEAD 與上游 tip（backend nas-rev-sync）；非白名單指令
```

## 為什麼 agent 不能直接處理

- `realign-main-tree` 的證明逐 commit 比對，中間 commit `da7df67c` 的未遮罩內容不等於上游，所以拒絕；工具沒有「只比最終 tree」的選項。
- 備份路徑（`snapshot-backup` / `push-branch`）會把未遮罩 commit 推上游，必被 secret scanner 擋（GL-HOOK-ERR）。
- 在 NAS 上用原生 ssh `git checkout -B` 對齊屬繞過 backend 規則，且那是他機 session 的 commit，不可擅動。

## 建議下一步

1. 先確認 10401-DT-010 的 session 已不再需要 `da7df67c`/`a1fc74a8`（其內容已由上游 `18423eb3` 完整取代）。
2. 補工具缺口：讓 `realign-main-tree` 在「HEAD tree 與上游 tip tree 完全相同」時放行（最終 tree 相同即無內容損失），再執行 `realign-main-tree`。
3. NAS 對齊後，在本機 clone 跑 `git-sync-upload-ahead`（Git Bash 加 `MSYS_NO_PATHCONV=1`，ClonePath 用正斜線）發布 `2f582cc`；之後處理 [[close-check-rumi-item-20261126-143900-a7e2-wiki-save-inbox-note-blocked-by-agent-workspace-lock]] 的 wiki 筆記。
