# 2026-10-25 write-commit：本機檔旁殘留舊 `.basehash` sidecar 時，寫入遠端新路徑被拒

## 現象
- `synology-git-backend.ps1 write-commit` 把本機檔 `item.md` 寫到遠端「不存在的新路徑」時，若本機檔旁留有先前讀同名檔產生的 `item.md.basehash`，會以 `sidecar exists but remote file is gone` 拒絕。刪掉 sidecar 後同一指令成功。
- 另：`verify-published` 在 detached HEAD 的 clone 上失敗（`cannot determine the branch`），需額外帶 `-BranchName master`；錯誤訊息沒提示這是 detached HEAD 造成。
- 本輪（`/project-run` rc56 結案）兩者都踩到，靠手動刪 sidecar、補參數繞過。

```reverify
manual: needs ssh — 需實際對遠端執行 write-commit 才能重現
```

## 為什麼 agent 不能直接處理
修的是共用 backend（`synology-git-backend` 腳本）的行為：是「新路徑時忽略舊 sidecar」還是「維持 fail-closed 但訊息教人刪 sidecar」，是設計取捨，需要維護者裁示；本輪不在 Contract 範圍。

## 建議下一步
- 在 `write-commit` 對「遠端檔不存在」的情況，改成警告並忽略 sidecar（新檔本來就不需基底），或把錯誤訊息改成明列「刪除 `<file>.basehash` 後重試」。
- `verify-published` 無法取得分支名時，訊息加上「detached HEAD，請帶 -BranchName」。
- 補 `tests/self` 案例各一。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-write-commit-stale-basehash-sidecar-blocks-new-remote-path-20261025.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-write-commit-stale-basehash-sidecar-bloc | `delegate/ts-cls-sasm-write-commit-stale-basehash-sidecar-bloc/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-write-commit-stale-basehash-sidecar-bloc executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 1、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-28 collect ts-cls-sasm-write-commit-stale-basehash-sidecar-bloc BLOCKED secs=166 model=ollama/qwen3.5-9b-16k J=0

## 2026-10-28 /auto-project-run：併入

本項內容已併入 [todo-sgb-sync-upload-ahead-auto-read-baseline-20261021](../items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md)：殘留舊 .basehash sidecar 時寫入遠端新路徑被拒（synology-git-backend.ps1:840）。
