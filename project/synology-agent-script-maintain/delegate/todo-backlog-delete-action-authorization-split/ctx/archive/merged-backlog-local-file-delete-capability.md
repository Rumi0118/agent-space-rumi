---
source: STATE.md
source_heading: "待辦 (sub-item: lines 80-92)"
original_date: n/a
status: todo
---

- [ ] **新增本機檔案／目錄刪除能力**：`synology-git-tools` 目前的 ValidateSet 只涵蓋
  `git-*` / `todo-*` / `skills-*` / `memory-*`，**沒有任何刪除本機檔案或目錄的動作**
  （`skills-delete` 刪的是 skill 資產，不是任意路徑）。2026-08-30 清理一個殘留的 git worktree
  空目錄（`C:\ClaudeCode\wtB`，`git worktree remove --force` 回 `Permission denied`）時，
  只能退回用 `rmdir`。
  補這個動作的理由不是方便，是**可控**：`rm -rf` / `Remove-Item -Recurse` 會被 permission hook
  擋下（正確行為），但擋下之後 agent 就只剩「請使用者自己跑」或「繞過 hook」兩條路，
  前者把工作丟回去、後者不可接受。由工具提供一個帶護欄的刪除動作，才有第三條路。
  設計要求（實作時逐條驗）：
  1. 預設只刪**空目錄**（`rmdir` 語意）；要刪非空目錄必須另一個明確參數
  2. 拒絕刪除 repo 內路徑、`~/.claude/skills/` 的 junction 目標、以及任何 `.git` 目錄
  3. 先印出將刪除的完整清單（dry-run 語意），確認後才執行
  4. 每次執行寫入 audit log，含呼叫者、路徑、授權來源

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-backlog-local-file-delete-capability.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-backlog-local-file-delete-capability | `delegate/ts-cls-sasm-backlog-local-file-delete-capability/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-backlog-local-file-delete-capability executor=mac-mini reason=same failure: [C2] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-backlog-local-file-delete-capability | `delegate/sp-sasm-backlog-local-file-delete-capability/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-backlog-local-file-delete-capability executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp2-sasm-backlog-local-file-delete-capability | `delegate/sp2-sasm-backlog-local-file-delete-capability/out/split.tsv` | 已回收 |

2026-10-27 第 14 輪：ts-cls-sasm-backlog-local-file-delete-capability BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## State Tracker

- 本地佇列：已回收 1、待回收 0、BLOCKED 2、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-27 collect ts-cls-sasm-backlog-local-file-delete-capability BLOCKED secs=154 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-backlog-local-file-delete-capability BLOCKED secs=160 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 第 15 輪：sp-sasm-backlog-local-file-delete-capability BLOCKED（[C4] 連兩輪 piece 非逐字或超出 6–120 字），加失敗原因與 input/lines.txt 後以 sp2-sasm-backlog-local-file-delete-capability 重上佇列
- 2026-10-28 collect sp2-sasm-backlog-local-file-delete-capability 已回收 secs=45 model=opencode/big-pickle J=267

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-backlog-local-file-delete-capability.md | simply-1 | no | evidence: item:17-20; STATE.md:156, STATE.md:87 | deviation: The new delete action and its guard list (refuse repo paths, junction targets and .git) have no source and duplicate the existing done saferm wrapper and archive-move.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 2026-10-28 /auto-project-run：併入

本項內容已併入 [todo-backlog-delete-action-authorization](../items/todo-backlog-delete-action-authorization.md)：本機刪除能力（新 action 與守門清單）；與一次性授權同一個 delete-guard 缺口。
