---
status: todo
original_date: 2026-10-22
source: /project-run todo-sgb-fetch-upstream-ref-requires-identity-config-20261022 /gate-qa note
---

# 記錄 spec-gate 輸出時沒有把結束碼寫進輸出檔

## 觀察到的現象

fetch-upstream-ref 項的 `/gate-qa` note：修復後那次 `/sgb-spec-gate` 的輸出檔沒有 `exit` 行（基準檔有），結束碼只靠 item 內文的記載。

## 讓問題不再出現的方向

- 記錄用的步驟（或 `check-sgb-spec.ps1` 自己）固定在輸出末尾印結束碼，讓基準與修復後兩份記錄可逐行比對。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-record-exit-code-in-spec-gate-output-20261022.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-sgb-record-exit-code-in-spec-gate-output | `delegate/ts-cls-sasm-sgb-record-exit-code-in-spec-gate-output/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-sgb-record-exit-code-in-spec-gate-output executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp3-sasm-sgb-record-exit-code-in-spec-gate-output | `delegate/sp3-sasm-sgb-record-exit-code-in-spec-gate-output/out/split.tsv` | 待回收 |

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 1、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-28 collect ts-cls-sasm-sgb-record-exit-code-in-spec-gate-output BLOCKED secs=142 model=ollama/qwen3.5-9b-16k J=0

- 2026-10-28 /auto-project-run 機制化：本項是機制缺口的症狀，機制 item 為 [todo-sgb-spec-gate-regression-guard-20261021](todo-sgb-spec-gate-regression-guard-20261021/item.md)。
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-sgb-record-exit-code-in-spec-gate-output

## 合併（2026-11-27，/auto-project-run review-3）

- merged：併入 [todo-sgb-spec-gate-regression-guard-20261021](../items/todo-sgb-spec-gate-regression-guard-20261021/item.md)；理由：同一支 sgb spec gate 的輸出與回歸防護。
