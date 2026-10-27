# todo：盤點時擱置的 item 需逐項裁示

來源：2026-10-07 `/project-run` 開頭盤點時不確定能否直接歸檔或處理的項目。

## 現象

擱置項目：2 個與核心文件有衝突的 item、3 個大致完成的 item、`stop-manual-identity-params`、`readme-goals-drift-check`。另需確認 `hook-pretooluse-block.ps1` 是否已註冊（關聯 `todo-execute-item-pretooluse-guard-unregistered-20261003`，避免重複）。

## 為什麼 agent 不能直接處理

與核心運作文件有落差，依使用者指示「有落差請先和我確認」，要使用者逐項裁示。

## 建議下一步

重讀各 item 對照核心文件，一次只提一項請使用者裁示：歸檔、改寫或保留。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-held-back-items-decisions-20261007.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-held-back-items-decisions | `delegate/ts-cls-sasm-held-back-items-decisions/out/classify.tsv` | 待回收 |

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。
