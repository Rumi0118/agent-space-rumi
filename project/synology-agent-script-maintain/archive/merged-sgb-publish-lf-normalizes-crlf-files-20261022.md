---
status: todo
original_date: 2026-10-22
source: project-run todo-state-table-header-count-not-maintained-20261022 gate-qa 的 note
---

# synology-git-backend 發布 agent-framework 時把 CRLF 檔整檔改成 LF，commit diff 變成整檔差異

## 觀察到的現象

- 2026-10-22 以 `synology-git-backend.ps1 sync-upload-ahead` 發布 agent-framework commit 183a919（NAS 上）：`skills/project-run/SKILL.md`、`USER-PROMPT.md`、`script/check-state-items-consistency.ps1` 在 e700fda 以 CRLF 存放，183a919 以 LF 存放，raw `git diff` 是整檔改寫（430、843、424 行），`--ignore-space-at-eol` 只剩 8、0、70 行。
- 與 `todo-sync-upload-ahead-eol-20261019`（上傳時 CRLF 進倉庫）是同類問題的另一個方向：後端重新 commit 時把 blob 行尾正規化，與倉庫既有檔案慣例不一致。
- 重驗方式：`git -C ~/.claude/agent-framework diff --stat e700fda 183a919 -- skills/project-run`。

## 讓問題不再出現的方向（待 Plan 決定）

- 在 `sync-upload-ahead` 上傳前比對遠端 blob 與本機檔案的行尾，不一致時拒絕並列出檔案；與上述 todo 併為同一個行尾預檢機制。

## 2026-10-27 合併

2026-10-27 `/auto-project-run` 第 13 輪：本項與 [todo-sync-upload-ahead-eol-20261019](../items/todo-sync-upload-ahead-eol-20261019.md) 是同一個機制，合併過去，後續在該 item 追蹤。
