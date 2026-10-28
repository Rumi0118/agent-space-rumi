---
status: todo
original_date: 2026-10-20
source: todo-sgb-publish-contract-spec-20261020 使用者裁示 (a)（2026-10-20）
---

# permission-lifecycle／version-check hooks 對齊 Synology Git Publish Contract

從 [[todo-sgb-publish-contract-spec-20261020]] 拆出（該 item 本輪只做 backend 本體＋測試＋gate）。內容即該 item D 節 Plan (13)，證據見 A2 #19～#23：

- permission-lifecycle `hook-pretooluse-block.ps1` 的 `-Force` 規則改為解析參數，不再整串文字比對（唯讀 grep 提到 `-Force` 被擋、`//home/...` 不吃豁免、第二個 `-Force` token 疑似誤擋；2026-10-20 寫 item 的 heredoc 也被擋）。
- `-Action remove` 納入檢查，或修正 `space-install.md:37` 的描述。
- version-check hook：決定註冊並修 fail-open，或退役。
- 不擴大 allow rule。

前置：先等 backend 依 SPEC 改完（呼叫形式定案）再做，避免對齊到舊形式。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-spec-hooks-alignment-20261020.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-sgb-spec-hooks-alignment | `delegate/ts-cls-sasm-sgb-spec-hooks-alignment/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-sgb-spec-hooks-alignment executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 1、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-28 collect ts-cls-sasm-sgb-spec-hooks-alignment BLOCKED secs=157 model=ollama/qwen3.5-9b-16k J=0
