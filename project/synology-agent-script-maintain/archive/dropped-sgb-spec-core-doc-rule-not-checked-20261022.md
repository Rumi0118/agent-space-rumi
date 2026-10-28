---
status: todo
original_date: 2026-10-22
source: project-run todo-sgb-publish-recipe-leaves-local-clone-dirty-20261022 的 /gate-qa 第 1 輪 note
---

# item 對應表把「核心運作文件 SPEC.md」指向只檢查 SKILL／README diff 的標準，SPEC.md 規則本身沒有檢查條件

## 觀察到的現象

- 原話提到 Synology-git-backend-SPEC.md 與 SKILL.md 為核心運作文件；對應表第 4 列指向第 12 至 15 條，這些只檢查 SKILL／README 差異與變更集，SPEC.md 的規則本身沒有被檢查的條件。判為鬆散指向，不算漏掉原話。

## 讓問題不再出現的方向（待 Plan 決定）

- 評估是否要在後續 SPEC 修訂時把 sync-upload-ahead 還原規則寫進 SPEC.md 並加檢查。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-spec-core-doc-rule-not-checked-20261022.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-sgb-spec-core-doc-rule-not-checked | `delegate/ts-cls-sasm-sgb-spec-core-doc-rule-not-checked/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-sgb-spec-core-doc-rule-not-checked executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 1、取消 0；下一步：處理 BLOCKED

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-sgb-spec-core-doc-rule-not-checked-20261022.md | simply-1 | no | evidence: items/todo-sgb-spec-core-doc-rule-not-checked-20261022.md:11,15 | deviation: The gate note already says "不算漏掉原話", yet the item still proposes a new SPEC rule plus a check that no SPEC section or user ruling asks for, so deleting the proposal would cover it.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## Session Log

- 2026-10-28 collect ts-cls-sasm-sgb-spec-core-doc-rule-not-checked BLOCKED secs=186 model=ollama/qwen3.5-9b-16k J=0

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: items/todo-sgb-spec-core-doc-rule-not-checked-20261022.md:11, :15 | deviation: The gate note already says "不算漏掉原話", yet the item still proposes a new SPEC rule plus a check. No SPEC section or user ruling asks for them, so the proposal can be deleted.

## 2026-10-28 /auto-project-run：前提已不成立

前提已不成立：本輪 simply-check（見上方答案行）判定本項要求的限制或機制沒有 SPEC 章節或使用者原話出處，可由刪除或「未檢查」註記取代。使用者裁示（2026-10-28，AskUserQuestion 原文選項）：「全部封存 dropped（建議）」。
