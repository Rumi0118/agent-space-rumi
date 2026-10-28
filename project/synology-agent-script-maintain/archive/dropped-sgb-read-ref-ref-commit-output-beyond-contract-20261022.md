---
source: done-sgb-upload-guard-upstream-baseline-20261022 /gate-qa note（2026-10-22）
original_date: 2026-10-22
status: todo
---

## read -Ref 印出 ref-commit 是 Contract 列出輸出以外的新增

gate-qa 第一輪 note：backend v2.22.0 讓 `read -Ref` 多印 `ref-commit=<sha>`（Live 測試發現文件寫「印出 sha」但程式沒印，補上）。這是 Contract 沒列的輸出面。請確認是否納入 SPEC 輸出契約，或維持為 SKILL 內說明；不影響本項結果。

Linked mechanism item: [done-sgb-upload-guard-upstream-baseline-20261022](../archive/done-sgb-upload-guard-upstream-baseline-20261022/item.md).

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-read-ref-ref-commit-output-beyond-contract-20261022.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-sgb-read-ref-ref-commit-output-beyond-co | `delegate/ts-cls-sasm-sgb-read-ref-ref-commit-output-beyond-co/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-sgb-read-ref-ref-commit-output-beyond-co executor=mac-mini reason=retry cap: 3 rounds ran but gave a wrong or failed result; this task has done-criteria=5 expected-output-lines=16; hint: one behavior per task; add the failure reason to task.md, rewrite or split the task ） |

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 1、取消 0；下一步：處理 BLOCKED

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-sgb-read-ref-ref-commit-output-beyond-contract-20261022.md | simply-1 | no | evidence: item:9; Synology-git-backend-SPEC.md:75 (§4) | deviation: The open question of whether to add the `read -Ref` sha output to the SPEC is already answered by SPEC §4, which names "`read -Ref` 印出的 sha" (the sha that `read -Ref` prints), so the item can be closed by deletion.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## Session Log

- 2026-10-28 collect ts-cls-sasm-sgb-read-ref-ref-commit-output-beyond-co BLOCKED secs=190 model=ollama/qwen3.5-9b-16k J=0

## 封存（2026-10-28，/auto-project-run 第 15 輪）

前提已不成立：前提不成立：Synology-git-backend-SPEC.md §4 已明列「read -Ref 印出的 sha」，不再需要補 SPEC
