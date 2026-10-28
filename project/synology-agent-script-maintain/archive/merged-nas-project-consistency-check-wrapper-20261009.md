---
source: close-check-rumi
original_date: 2026-10-09
status: todo
---

## 2026-10-09 新增待辦（`/close-check-rumi` Intent 2）：在 NAS 專案目錄跑 `check-state-items-consistency.ps1` 的固定機械步驟

**現象**：`/project-run` 結案後必須重跑 `check-state-items-consistency.ps1`（SKILL §9），但專案實體在 NAS（`/home/jenkins/agent-workspace/asset-maintain/<project>`），NAS 沒有 pwsh，腳本只能在本機跑。本 session 每次都手工做：`ssh ... tar cf - <project>` → 本機建暫存目錄解開 → `powershell -File check-state-items-consistency.ps1 -ProjectPath <暫存>` → 看 exit code，共 5 次以上（暫存目錄還一度留在 `C:\ClaudeCode`，被 rm 攔截 hook 擋住無法刪）。
重驗方式：`ls ~/.claude/scripts ~/.claude/skills/synology-agent-script` 看是否已有此包裝動作。

**為什麼 agent 不能直接處理**：這是「新增 synology-agent-script action 或 project-run script」，屬治理資產變更，需使用者裁示放在哪個資產（synology-agent-script 新 action，或 project-run/script 加 `-RemoteHost` 參數）。

**建議下一步**：新增一個固定入口（輸入：遠端專案路徑；行為：tar 到 `$env:TEMP` 唯一子目錄 → 跑腳本 → 回傳 exit code 與輸出 → 用 `archive-move` 或 `.trash` 清暫存），讓 `/project-run` 與 `/close-check-rumi` 一行呼叫。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-nas-project-consistency-check-wrapper-20261009.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-nas-project-consistency-check-wrapper | `delegate/ts-cls-sasm-nas-project-consistency-check-wrapper/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-nas-project-consistency-check-wrapper executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-nas-project-consistency-check-wrapper-20 | `delegate/sp-sasm-nas-project-consistency-check-wrapper-20/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-nas-project-consistency-check-wrapper-20 executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |

2026-10-27 第 14 輪：ts-cls-sasm-nas-project-consistency-check-wrapper BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 2、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-27 collect ts-cls-sasm-nas-project-consistency-check-wrapper BLOCKED secs=221 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-nas-project-consistency-check-wrapper-20 BLOCKED secs=159 model=ollama/qwen3.5-9b-16k J=0

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-nas-project-consistency-check-wrapper-20261009.md | simply-1 | no | evidence: items/todo-nas-project-consistency-check-wrapper-20261009.md:12, :14 | deviation: The new consistency entry point overlaps the fetch-tree verb proposed in todo-fresh-project-copy and can be merged with it, and the 2026-10-27 ruling replaces the line 12 limit that waits for a user ruling.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 封存（2026-10-28，/auto-project-run 第 15 輪）

併入 [todo-fresh-project-copy-fetch-and-baseline-reread-20261022](../items/todo-fresh-project-copy-fetch-and-baseline-reread-20261022.md)：NAS 專案一致性檢查入口：與 fresh project copy 的取回專案副本／重讀基準同一條路，一致性檢查在取回的副本上跑。
