---
source: close-check-rumi 收尾（session 6ad4151f，2026-10-18 project-running-maintain 其他待辦處置）
original_date: 2026-10-18
status: todo
---

## `sync-upload-ahead` 的 `-DeletePaths` 過長會讓 `git rm` 失敗，且失敗後本機 `.basehash` 已被改寫

**現象**：
1. 2026-10-18 用 `sync-upload-ahead -TempWorktree` 一次搬移約 90 個檔案，`-DeletePaths` 約 9,670 字元，NAS 端 `git rm` 的 ssh 指令出現 bash 意外 EOF 而失敗。`publish` 已有 v2.14.1 分批處理，`sync-upload-ahead` 的 `git rm` 沒有分批。
2. 同一次失敗時，scp 前的 baseline 檢查已通過，本機各檔的 `.basehash` sidecar 已被改寫成新內容的雜湊，但遠端沒有 commit。重試時 baseline 檢查會以為遠端已是新內容，只能手動把 sidecar 改回原雜湊。
3. 當次的繞法：把 `-DeletePaths` 拆成每批 3,500 字元以內、分 3 次呼叫（agent-workspace `143e656`、`0e61143`、`236c366`）。

重驗方式：讀 `synology-git-backend.ps1` 的 `sync-upload-ahead` 段，確認 `git rm` 是否已分批（或改用 `--pathspec-from-file`）、sidecar 是否只在 commit 成功後才寫入。

**為什麼 agent 不能直接處理**：要改治理資產 `synology-git-backend.ps1` 的行為與版本，屬於本專案的維護工作，需要使用者另外裁示動手。

**建議下一步**（不需要 LLM 判斷的固定動作）：
- `sync-upload-ahead` 的 `git rm` 改用 `--pathspec-from-file`（或比照 `publish` 分批）。
- `.basehash` 改為 push 成功後才寫入；失敗時保持原值。
- 相關：從 `core.autocrlf=true` 的本機 clone 複製檔案上傳會把 LF 檔推成 CRLF，見 agent-workspace `asset-maintain/project-running-maintain/items/todo-aw-local-clone-autocrlf-pushes-crlf-into-lf-files.md`；[[todo-upload-ahead-squash-messages-and-lone-cr-20261016]] 是另一個行尾問題。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sync-upload-ahead-long-deletepaths-and-failed-run-basehash-20261018.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-sync-upload-ahead-long-deletepaths-and-f | `delegate/ts-cls-sasm-sync-upload-ahead-long-deletepaths-and-f/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-sync-upload-ahead-long-deletepaths-and-f executor=mac-mini reason=same failure: [C2][C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp3-sasm-sync-upload-ahead-long-deletepaths-and-f | `delegate/sp3-sasm-sync-upload-ahead-long-deletepaths-and-f/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp3-sasm-sync-upload-ahead-long-deletepaths-and-f executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| todo-sync-upload-ahead-long-deletepaths-and-failed-run-basehash-20261018-split | `delegate/todo-sync-upload-ahead-long-deletepaths-and-failed-run-basehash-20261018-split/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：長 deletePaths 分批 git rm；失敗留下的 basehash 不再干擾

- 目標：長 deletePaths 分批 git rm；失敗留下的 basehash 不再干擾。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：動手前先依 `[[simply-check]]`「Fixing a no」刪掉 item 裡沒有出處的限制，再依剩下的內容做。 .basehash 部分若已被 v2.26.0 免 sidecar 上傳取代，標記並附證據，只做剩下的分批。
- 已裁決：（無）

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 2、取消 0；下一步：等佇列回收 todo-sync-upload-ahead-long-deletepaths-and-failed-run-basehash-20261018-split
- 回收前不要自行製作

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-sync-upload-ahead-long-deletepaths-and-failed-run-basehash-20261018.md | simply-1 | no | evidence: items/todo-sync-upload-ahead-long-deletepaths-and-failed-run-basehash-20261018.md:16 | deviation: The "需要使用者另外裁示動手" stop condition has no source and goes against the 2026-10-27 ruling 「遇到缺口先自己走現成的工具，不把工作轉給使用者」.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## Session Log

- 2026-10-28 collect ts-cls-sasm-sync-upload-ahead-long-deletepaths-and-f BLOCKED secs=217 model=ollama/qwen3.5-9b-16k J=0

- 2026-10-28 /auto-project-run 機制化：本項是機制缺口的症狀，機制 item 為 [todo-sgb-sync-upload-ahead-auto-read-baseline-20261021](../archive/done-sgb-sync-upload-ahead-auto-read-baseline-20261021/item.md)。
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-sync-upload-ahead-long-deletepaths-and-f
- 2026-11-27 collect sp3-sasm-sync-upload-ahead-long-deletepaths-and-f BLOCKED secs=146 model=ollama/qwen3.5-9b-16k J=

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: items/todo-sync-upload-ahead-long-deletepaths-and-failed-run-basehash-20261018.md:16 | deviation: The stop condition "需要使用者另外裁示動手" has no source. It goes against the 2026-10-27 ruling 「遇到缺口先自己走現成的工具，不把工作轉給使用者」 recorded in sibling items.

- 2026-10-29（/project-run todo-sgb-sync-upload-ahead-auto-read-baseline-20261021 收尾後驗證）：本項涉及的「缺 sidecar／sidecar 過時／殘留舊 sidecar 而被拒」已由 synology-git-backend v2.26.0 處理：帶 `-BaseCommit` 時上傳守門只看上游、不看 `.basehash`（Live 測試 `tests/sidecar-free-upload.tests.ps1` PASS；本輪發布 6 個檔一次完成、沒有 `-Force`、沒有 .basehash）。本項其餘部分不屬該機制，狀態不變，仍待各自處理。

## 2026-12-16 再現（project-running-maintain 封存資料夾型 item）

- **現象**：`git-sync-upload-ahead`（agent-workspace，本機 commit 為 `items/todo-project-run-contract-misses-completion-user-prompt-append-spec-rewrite-20261214/` 整個資料夾 rename 到 `archive/done-...`，118 個檔案）在 117 個檔案 scp 完成後，NAS 端出現 `bash: -c: line 1: unexpected EOF while looking for matching `''`，exit 1，沒有 commit；NAS 留下 `M STATE.md` 與未追蹤的新資料夾，舊資料夾未刪。backend 第 2473 行的 `git rm -r --ignore-unmatch -- <全部 DeletePaths>` 仍是單一 ssh 指令、未分批（`git add` 已分批）。
- **當次的處理（只用既有 action）**：backend `remove -RemotePath <舊資料夾>`，再 `nas-commit-native -BranchName master -Paths "<舊資料夾>,<新資料夾>,STATE.md"`，產生 `d1b2f517a` 並 push；本機 clone 以 `git checkout -B master origin/master` 對齊（與本機 commit 只差 7 個 json 檔結尾換行，`git diff -w` 為空）。三層 HEAD 皆為 `d1b2f517a`。
- **建議**：Phase 4 的 `git rm` 比照 `git add` 分批（每批字元數上限），或對整個資料夾改用目錄層級的 pathspec。
