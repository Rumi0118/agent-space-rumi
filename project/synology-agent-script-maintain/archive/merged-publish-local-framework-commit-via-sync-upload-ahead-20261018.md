---
source: close-check-rumi 收尾（Intent 2，2026-10-18 local-ai-delegate v0.7.0 發布）
original_date: 2026-10-18
status: todo
---

## 「把本機 agent-framework 的 commit 發布到 NAS」做成單一腳本動作

**現象**：2026-10-18 使用者要求「推送 agent-framework 到 NAS」。本機 clone 是唯讀鏡像，不能直接 push，只能走 backend `sync-upload-ahead`，而這條路每次都要手寫同一串固定步驟：

1. 用 `git show <commit>:<path>` 匯出每個檔案的 LF blob（clone 是 `core.autocrlf=true`，直接上傳工作區檔案會帶 CRLF）。
2. 組 `-FileMapFile`（`{local, remote}` JSON）與訊息檔。
3. 對每個已追蹤檔案先 `read` 一次建立 `.basehash`，否則 baseline guard 回「no baseline recorded」；讀完再把內容還原。
4. 不帶 `-Force` 上傳（`-Force` 會被 PreToolUse hook 擋下，需要使用者明確授權，不能拿來繞）。
5. 驗證 NAS HEAD 與檔案雜湊，再 `fetch` + `merge --ff-only` 對齊本機。

這次 7 個檔案前後重做了兩輪，共多花約十來次工具呼叫，並在 heredoc 內寫 `\n`／`\0` 被轉義弄壞腳本。

重驗方式：`ls ~/.claude/skills/synology-git-backend/` 與 `synology-agent-script` 的 action 清單中仍沒有「發布本機 commit」這類單一 action 即成立。

**為什麼 agent 不能直接處理**：要改 backend／synology-agent-script 屬治理資產（SKILL／script 版本變動），需走 `/asset-set`＋`/execute-division`，且要不要保留原 commit 序列（見 [[todo-upload-ahead-squash-messages-and-lone-cr-20261016]]）是使用者裁示。

**建議下一步**：
- 在 `synology-agent-script` 加一個 action，輸入「本機 repo、commit 範圍」，自動做上述 1-5，baseline 缺少時用 `read` 補（對應 [[todo-basehash-guard-no-baseline-helper-20260911]]），內容雜湊不符就停下回報；全程不使用 `-Force`。
- 與 [[todo-publish-changed-files-wrapper-and-allow-rule-sync-20261016]] 的 A 項合併設計，避免做出兩個相近的 action。

## 2026-10-22 補充

再次發生：token-saving converge item 第 2 步，agent-framework 共 6 個 commit（c556839、a6d47dd、4c5daf4、cb49748、131f968、e48d6d8）分兩輪發布，又手寫了 `C:\ClaudeCode\_lqi\export_commits.py`（逐 commit 用 `git diff-tree -M` 取改名／刪除、`git show` 匯出 blob、產 filemap／deletes／msg）與 `mk_basehash.py`（補 `.basehash`），再逐 commit 跑 sync-upload-ahead -TempWorktree、merge-ff、verify-published、本機 `reset --hard origin/master`。這兩支腳本可直接當作新 action 的參考實作（已隨本 session 暫存檔封存，見 close-check-rumi 回報）。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-publish-local-framework-commit-via-sync-upload-ahead-20261018.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-publish-local-framework-commit-via-sync | `delegate/ts-cls-sasm-publish-local-framework-commit-via-sync/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-publish-local-framework-commit-via-sync executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-publish-local-framework-commit-via-sync | `delegate/sp-sasm-publish-local-framework-commit-via-sync/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-publish-local-framework-commit-via-sync executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp2-sasm-publish-local-framework-commit-via-sync | `delegate/sp2-sasm-publish-local-framework-commit-via-sync/out/split.tsv` | 已回收 |

2026-10-27 第 14 輪：ts-cls-sasm-publish-local-framework-commit-via-sync BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。

## State Tracker

- 本地佇列：已回收 1、待回收 0、BLOCKED 2、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-27 collect ts-cls-sasm-publish-local-framework-commit-via-sync BLOCKED secs=235 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-publish-local-framework-commit-via-sync BLOCKED secs=176 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 第 15 輪：sp-sasm-publish-local-framework-commit-via-sync BLOCKED（[C4] 連兩輪 piece 非逐字或超出 6–120 字），加失敗原因與 input/lines.txt 後以 sp2-sasm-publish-local-framework-commit-via-sync 重上佇列
- 2026-10-28 collect sp2-sasm-publish-local-framework-commit-via-sync 已回收 secs=92 model=opencode/big-pickle J=890

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-publish-local-framework-commit-via-sync-upload-ahead-20261018.md | simply-1 | no | evidence: item:24; Synology-git-backend-SPEC.md:75 (§4) | deviation: The proposed action still fills in a missing `.basehash` with `read`, but SPEC §4 makes the upload guard depend on `-BaseCommit` and not on `.basehash`, so that step can be deleted.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 2026-10-28 /auto-project-run：併入

本項內容已併入 [todo-git-sync-upload-ahead-tempworktree-aligns-local-onto-lagging-nas-origin-20261028](../archive/done-git-sync-upload-ahead-tempworktree-aligns-local-onto-lagging-nas-origin-20261028/item.md)：本機 agent-framework commit 發布後的 NAS ff／本機 ff／verify 鏈。
