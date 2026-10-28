# todo：backend 寫入前先 -Action read 的基準守衛與「改名＋STATE 編輯」單一 commit 的固定動作

來源：2026-10-16 `/close-check-rumi` 步驟 1 Intent 2（不需 LLM 介入的固定動作，只記錄、未動手）。

## 內容
1. 以 synology-git-backend 寫入既有檔案前，必須先對同一檔案做一次 `-Action read` 取得基準（baseline），否則 hook／腳本會擋下。本 session 多次因此被擋後才補讀。固定動作：寫入 wrapper 在偵測到沒有基準時自動先 read，或在擋下訊息直接印出要先跑的 read 指令。
2. 「`git mv` 改名／封存＋同一檔 STATE.md 索引列編輯」需要同一個 commit。`sync-upload-ahead -DeletePaths` 可處理改名，但與 STATE 編輯要分兩步呼叫；固定動作：提供單一動作同時接受 rename 配對與 STATE 內容，產生一個 commit。
3. 與 [[todo-publish-changed-files-wrapper-and-allow-rule-sync-20261016]] 相關，可併案處理。

## 重驗方式
`grep -n "read" ~/.claude/skills/synology-git-backend/synology-git-backend.ps1` 仍沒有「缺基準時自動 read」邏輯即成立；`-Action` 清單仍無 rename+edit 單一動作即第 2 點成立。

## 為什麼 agent 不能直接處理
修改 synology-git-backend 腳本屬 governed asset，須走 asset-set＋execute-division；且本 command 收尾階段不可擅自改共用腳本。

## 建議下一步
新 session 以 /asset-set 開案，先讀 wiki synology-git-backend 條目，再依上述兩點各開 branch。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-backend-read-before-write-guard-and-rename-state-one-commit-20261016.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-backend-read-before-write-guard-and-rena | `delegate/ts-cls-sasm-backend-read-before-write-guard-and-rena/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-backend-read-before-write-guard-and-rena executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-backend-read-before-write-guard-and-rena | `delegate/sp-sasm-backend-read-before-write-guard-and-rena/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-backend-read-before-write-guard-and-rena executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp2-sasm-backend-read-before-write-guard-and-rena | `delegate/sp2-sasm-backend-read-before-write-guard-and-rena/out/split.tsv` | 已回收 |

2026-10-27 第 14 輪：ts-cls-sasm-backend-read-before-write-guard-and-rena BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## State Tracker

- 本地佇列：已回收 1、待回收 0、BLOCKED 2、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-27 collect ts-cls-sasm-backend-read-before-write-guard-and-rena BLOCKED secs=165 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-backend-read-before-write-guard-and-rena BLOCKED secs=168 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 第 15 輪：sp-sasm-backend-read-before-write-guard-and-rena BLOCKED（[C4] 連兩輪 piece 非逐字或超出 6–120 字），加失敗原因與 input/lines.txt 後以 sp2-sasm-backend-read-before-write-guard-and-rena 重上佇列
- 2026-10-28 collect sp2-sasm-backend-read-before-write-guard-and-rena 已回收 secs=105 model=opencode/big-pickle J=473

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-backend-read-before-write-guard-and-rename-state-one-commit-20261016.md | simply-1 | no | evidence: item:6; Synology-git-backend-SPEC.md:75; STATE.md:231 | deviation: "Auto-read when there is no baseline" rests on the .basehash baseline that SPEC §4 replaced with -BaseCommit, and it duplicates todo-sgb-sync-upload-ahead-auto-read-baseline (which already absorbed the 2026-09-11 basehash-guard helper item).
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 2026-10-28 /auto-project-run：併入

本項內容已併入 [todo-sgb-sync-upload-ahead-auto-read-baseline-20261021](../items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md)：第 1 點：無 baseline 時被拒（synology-git-backend.ps1:853）；第 2 點 sync-upload-ahead 已能一個 commit 完成。
