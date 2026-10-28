---
source: close-check-rumi 收尾（session be23d32d，2026-10-15 經使用者允許發布 agent-framework）
original_date: 2026-10-16
status: todo
---

## `git-sync-upload-ahead` 把本機多個 commit 壓成一個 `sync:` commit，並改變 CR 行尾

**現象**：2026-10-15 本機 agent-framework 比 NAS 多 4 個 gate commit（rebase 後是 `53871e2`..`a9d8795`）。直接 `git push` 被拒（`branch is currently checked out`），所以改用 `git-sync-upload-ahead` 發布，NAS／上游結果是 `002f884`，出現兩個副作用：

1. 4 個 commit 的訊息都沒有保留，只剩一個 `sync: upload 8 file(s)...`。原始 commit 只留在本機備份分支 `backup/pre-sync-20261015-092538`。
2. `skills/gate/USER-PROMPT.md` 原本混有 CR／CRLF 行尾，上傳時被統一成 LF，原本的單一 CR 變成換行，檔案多出幾個空行。文字內容不變；發布後 gate `tests/self` 11 個全部 GREEN。

重驗方式：`git -C ~/.claude/agent-framework log --format=%s -1 002f884` 仍是 `sync:` 開頭；`git diff --ignore-cr-at-eol a9d8795 002f884 --stat` 仍顯示 USER-PROMPT.md 有差異。

**為什麼 agent 不能直接處理**：要改 synology-agent-script／backend 的發布語意（保留 commit 序列，或另做 CR 處理），屬於治理資產決策；USER-PROMPT.md 是使用者原話紀錄，要不要回復原本的行尾也要由使用者決定。

**建議下一步**：
- 讓 `git-sync-upload-ahead` 在 commit message 帶上被上傳的本機 commit 摘要（`git log --format=%h %s origin..HEAD`），或改走 [[todo-agent-framework-sidebranch-push-ff-merge-20261011]] 的側分支 ff-merge，保留原 commit。
- 正規化行尾時，把孤立的 CR 視為「刪除」而不是「換行」，避免多出空行；也可以在上傳前檢查到孤立 CR 就警告。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-upload-ahead-squash-messages-and-lone-cr-20261016.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-upload-ahead-squash-messages-and-lone-cr | `delegate/ts-cls-sasm-upload-ahead-squash-messages-and-lone-cr/out/classify.tsv` | 已回收 |

## State Tracker

- 本地佇列：已回收 1、待回收 0、BLOCKED 0、取消 0；下一步：無

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-upload-ahead-squash-messages-and-lone-cr-20261016.md | simply-1 | no | evidence: items/todo-upload-ahead-squash-messages-and-lone-cr-20261016.md:16 | deviation: Sending the decision to the user has no source, and the item has no 2026-10-27 ruling section that would let the SPEC decide instead.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## Session Log

- 2026-10-28 collect ts-cls-sasm-upload-ahead-squash-messages-and-lone-cr 已回收 secs=163 model=ollama/qwen3.5-9b-16k J=1454

## 2026-10-28 /auto-project-run：併入

本項內容已併入 [todo-sync-upload-ahead-eol-20261019](../items/todo-sync-upload-ahead-eol-20261019.md)：孤立 CR 被轉成空行（synology-agent-script.ps1:985）；commit 訊息保留部分已在程式碼內（:994,1001）但無驗收。
