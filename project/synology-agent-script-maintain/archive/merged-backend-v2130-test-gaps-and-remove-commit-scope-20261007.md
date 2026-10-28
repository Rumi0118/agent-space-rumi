# todo：`synology-git-backend` v2.13.0 遺留的測試缺口與 `remove-commit` 範圍問題

來源：2026-10-07 `qa-coverage-verifier` 審核，使用者尚未裁示。

## 現象

- F2：commit 後「相關 staged 殘留 → 警告並跳過 `pull --rebase`」分支難以在測試中觸發，只有靜態驗證。
- F7：`remove-commit -RemotePath dirA`，若 `dirA/x` 已 rename 成 `dirB/x`，`dirB/x` 會一併進同一個 commit（README 已註明、無測試）。
- rename 偵測失敗（內容改太多變成 `D` + `??`）時，只給新路徑無法自動配對舊路徑。
- 含 glob 字元（`[`、`*`）或 ` -> ` 的檔名未驗證。

## 為什麼 agent 不能直接處理

治理資產，須走 `/asset-set` + `/execute-division`。哪些要補測試、哪些接受現況，需使用者裁示。

## 建議下一步

逐項向使用者提出「補測試／接受現況／改行為」選項。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-backend-v2130-test-gaps-and-remove-commit-scope-20261007.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-backend-v2130-test-gaps-and-remove-commi | `delegate/ts-cls-sasm-backend-v2130-test-gaps-and-remove-commi/out/classify.tsv` | 已回收 |

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 問「v2.13.0 遺留四個測試缺口要怎麼處理」，使用者回答（逐字）：

> 不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩
> 遇到缺口先自己走現成的工具，不把工作轉給使用者

下一步：`/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定做法，不再回頭問使用者；在不減少該做的驗證下取最簡單的做法，遇到缺口先用現成工具。

## State Tracker

- 本地佇列：已回收 1、待回收 0、BLOCKED 0、取消 0；下一步：無

## Session Log

- 2026-10-27 collect ts-cls-sasm-backend-v2130-test-gaps-and-remove-commi 已回收 secs=129 model=ollama/qwen3.5-9b-16k J=661
- 2026-10-27 /auto-project-run 第 14 輪：ts-cls-sasm-backend-v2130-test-gaps-and-remove-commi 回收（PASS，操作端重跑 check.sh 通過）；review.tsv 接受 4 列（F2、F7、rename 偵測、glob 檔名，都歸 keep-claude，由 /project-run 處理）、退回 2 列（「需使用者裁示／逐項提問」已由 2026-10-27「依照 SPEC 處理」取代）；沒有本地列，不切新 task。

## 2026-10-28 /auto-project-run：併入

本項內容已併入 [todo-sgb-untested-probes-20261028](../items/todo-sgb-untested-probes-20261028.md)：F2 staged 殘留略過、改名偵測退回（D＋??）、含 glob／` -> ` 檔名未測（F7 已由 publish-staged-deletion.tests.ps1 S5 覆蓋）。
