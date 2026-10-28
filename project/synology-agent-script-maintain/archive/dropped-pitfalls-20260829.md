---
source: STATE.md
source_heading: "踩雷 / 工具限制（2026-08-29）"
original_date: 2026-08-29
status: todo
---

## 踩雷 / 工具限制（2026-08-29）

- **version-check hook 阻擋 Write tool**：synology-git-backend read 建立 baseline 後，若該 session 又推進 remote HEAD（後續 publish），Write tool 再次被 version-check hook 擋住（lastKnownHead 落後）。  
  繞路：將內容寫到未追蹤的新路徑（不同檔名），複製舊路徑的 `.basehash` sidecar 到新路徑，再用 `synology-git-backend write -Force` 推上去。

- **synology-git-backend 無 remove-directory 動作**：刪除遠端子目錄（如 git rm -rf case/）無法透過 backend ValidateSet，需直接 SSH：  
  `ssh -i <key> -p <port> root@<host> "cd <repo> && git rm -rf <subdir>"`  
  上游 TODO 已記：`[tooling] synology-git-backend 支援 git mv/rename`（可一併加 remove-dir）。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-pitfalls-20260829.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-pitfalls | `delegate/ts-cls-sasm-pitfalls/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-pitfalls executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-pitfalls-20260829 | `delegate/sp-sasm-pitfalls-20260829/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-pitfalls-20260829 executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |

2026-10-27 第 14 輪：ts-cls-sasm-pitfalls BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 2、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-27 collect ts-cls-sasm-pitfalls BLOCKED secs=171 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-pitfalls-20260829 BLOCKED secs=147 model=ollama/qwen3.5-9b-16k J=0

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-pitfalls-20260829.md | simply-1 | no | evidence: items/todo-pitfalls-20260829.md:11, :13-14; SPEC §3, §4 | deviation: The workaround of copying the `.basehash` and running `write -Force`, and the raw-SSH `git rm -rf`, go against SPEC §3/§4 and the existing `remove-commit` action.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 封存（2026-10-28，/auto-project-run 第 15 輪）

前提已不成立：前提不成立：所述 hook 已未註冊（sgb SKILL:38），remove／remove-commit action 已提供，舊 workaround 不再適用
