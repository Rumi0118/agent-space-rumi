---
status: todo
---

# 2026-09-21 新增待辦：資產改名／STATE.md 重整後，README.md「目標」節未同步更新的風險

- 本次（2026-09-21）修正 `synology-agent-script-maintain/README.md` 時發現：其「目標」節仍描述
  一個已失效的舊 CLI 整併計畫（`synology-git-tools` 成為唯一入口、`todo-sync`/`skills-manager`
  等整併項目），與本 session 全程實際使用的工具（`synology-git-backend`）及資產目前真實範疇
  （追蹤 `synology-agent-script` 維護待辦、與 `synology-git-backend` 的邊界協調）完全脫節，且
  這個落差已存在一段時間未被發現。
- 根因：資產改名（`synology-git-tools`→`synology-agent-workspace`→`synology-agent-script`）與
  `STATE.md` 內容演進時，沒有一個固定檢查點會回頭比對 `README.md`「目標」節是否仍準確。
- 建議（機械式檢查，不需要 LLM 介入判斷細節，只需執行）：每次對本專案做「資產改名」或
  「STATE.md 重大重整（如瘦身整理）」這類 done 項目時，順手用 grep 掃一次 `README.md` 是否含有
  已改名前的舊資產名稱（例如 `synology-git-tools`、`synology-agent-workspace`）或已退役工具名稱
  （`script-steward`、`skills-manager` 等），有命中就標記待覆核，不要求自動修正。
- 狀態：待評估是否要固化成腳本／checklist 項目，或維持人工每次改名時順手檢查。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-readme-goals-drift-check-20260921.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-readme-goals-drift-check | `delegate/ts-cls-sasm-readme-goals-drift-check/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-readme-goals-drift-check executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-readme-goals-drift-check-20260921 | `delegate/sp-sasm-readme-goals-drift-check-20260921/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-readme-goals-drift-check-20260921 executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp2-sasm-readme-goals-drift-check-20260921 | `delegate/sp2-sasm-readme-goals-drift-check-20260921/out/split.tsv` | 已回收 |

2026-10-27 第 14 輪：ts-cls-sasm-readme-goals-drift-check BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。

## State Tracker

- 本地佇列：已回收 1、待回收 0、BLOCKED 2、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-27 collect ts-cls-sasm-readme-goals-drift-check BLOCKED secs=153 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-readme-goals-drift-check-20260921 BLOCKED secs=142 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 第 15 輪：sp-sasm-readme-goals-drift-check-20260921 BLOCKED（[C4] 連兩輪 piece 非逐字或超出 6–120 字），加失敗原因與 input/lines.txt 後以 sp2-sasm-readme-goals-drift-check-20260921 重上佇列
- 2026-10-28 collect sp2-sasm-readme-goals-drift-check-20260921 已回收 secs=41 model=opencode/big-pickle J=359

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-readme-goals-drift-check-20260921.md | simply-1 | no | evidence: item:14-18 | deviation: The proposed grep check of README for old asset names after renames points to no SPEC section or user ruling, and a "not checked" note could replace it.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 2026-10-28 /auto-project-run：前提已不成立

前提已不成立：專案 `README.md`「目標」節現況已正確；提議的「改名後 grep 舊名」機械檢查沒有 SPEC 章節或使用者原話出處（simply-check 2026-10-28：no）。
