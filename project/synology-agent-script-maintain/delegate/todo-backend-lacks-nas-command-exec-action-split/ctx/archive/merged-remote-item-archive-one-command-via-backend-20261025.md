# 2026-10-25 遠端 project 的 item 結案封存沒有一指令做法，要手動搬＋重寫連結＋補 STATE

## 現象
- `auto-project-run/script/archive_item.py <project-root> <slug> <basis>` 只能對「本機有完整 project 目錄」的樹運作。agent-workspace 這類專案沒有可寫的本機 clone（本機 clone 是唯讀鏡像），本輪 `/project-run` 結案時只能手動：先把 STATE.md 與被連結的 todo 逐檔 `read` 到暫存樹、對暫存樹跑 `archive_item.py`、再用 backend `move` 搬資料夾、逐檔 `write` 回被重連結的檔與 STATE.md、最後 `publish`。一次結案約 20 個 backend 呼叫。
- 步驟固定、不需 LLM 判斷，每次 item 結案都會重複。

```reverify
manual: needs ssh — 需對遠端實際跑 backend move／write／publish 才能重現，無本機可機械判定
```

## 為什麼 agent 不能直接處理
修法是在 `synology-git-backend`（共用 backend 腳本）新增一個複合 action，或在 `auto-project-run` 加遠端模式；兩者都屬治理資產／共用腳本，改動須走 `/asset-set` + `/execute-division`，且「放在 backend 還是 auto-project-run」是設計取捨，需維護者裁示。

## 建議下一步
- 做一個 `archive-item` 複合 action（或 `archive_item.py --remote <RemoteRoot>`）：自動 read 該專案 STATE.md 與引用該 item 的檔、執行既有 archive 規則、`move` 資料夾、寫回重連結檔、`publish`，並以 `verify-published` 結尾。
- 補 `tests/self` 案例：搬移後 STATE 列、連結重寫、`check-state-items-consistency.ps1` exit 0。
- 參照：agent-workspace `asset-maintain/token-saving/archive/done-local-acceptance-mechanism/item.md` 為本輪手動結案的實例。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-remote-item-archive-one-command-via-backend-20261025.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-remote-item-archive-one-command-via-back | `delegate/ts-cls-sasm-remote-item-archive-one-command-via-back/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-remote-item-archive-one-command-via-back executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-remote-item-archive-one-command-via-back | `delegate/sp-sasm-remote-item-archive-one-command-via-back/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-remote-item-archive-one-command-via-back executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp2-sasm-remote-item-archive-one-command-via-back | `delegate/sp2-sasm-remote-item-archive-one-command-via-back/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp2-sasm-remote-item-archive-one-command-via-back executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |

2026-10-27 第 14 輪：ts-cls-sasm-remote-item-archive-one-command-via-back BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 3、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-27 collect ts-cls-sasm-remote-item-archive-one-command-via-back BLOCKED secs=204 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-remote-item-archive-one-command-via-back BLOCKED secs=148 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 第 15 輪：sp-sasm-remote-item-archive-one-command-via-back BLOCKED（[C4] 連兩輪 piece 非逐字或超出 6–120 字），加失敗原因與 input/lines.txt 後以 sp2-sasm-remote-item-archive-one-command-via-back 重上佇列
- 2026-10-28 collect sp2-sasm-remote-item-archive-one-command-via-back BLOCKED secs=163 model=ollama/qwen3.5-9b-16k J=0

## 合併（2026-10-28，/auto-project-run 第 15 輪）

以下 item 與本項為同一機制缺口，修好本項就一起解決，併入本項處理：

- [merged-close-check-step5-archive-resolved-item-publish-wrapper-20261022](../archive/merged-close-check-step5-archive-resolved-item-publish-wrapper-20261022.md)：close-check 第 5 步封存已解決 item 的發布：用同一條「遠端 item 一次封存」動作完成，不另寫 wrapper

## 2026-10-28 /auto-project-run：併入

本項內容已併入 [todo-backend-lacks-nas-command-exec-action](../items/todo-backend-lacks-nas-command-exec-action.md)：遠端專案 item 封存一指令（拉樹→跑 archive_item.py→寫回）。
