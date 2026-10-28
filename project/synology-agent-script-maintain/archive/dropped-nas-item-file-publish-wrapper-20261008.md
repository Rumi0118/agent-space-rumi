# 待辦：NAS 上 item 檔「scp 覆蓋 + pathspec commit」固定動作包成 wrapper action

## 現象

2026-10-08 `/project-run` 處理 `todo-cross-machine-audit-log-aggregation` 期間，同一個固定動作重複約 8 次：本機改 `item.md` → `scp` 覆蓋 NAS 上同路徑 → NAS 端 `git commit -m ... -- <item 資料夾>`（pathspec 限定，避免夾帶他人未提交檔案）→ `git log --oneline -1`。每次都是純機械步驟，不需要 LLM 判斷。

## 為什麼不能直接處理

這是新增 `synology-git-backend`／`synology-agent-script` 的 action（共享腳本資產），需使用者裁示是否值得做，並需遵守 wrapper 的 baseline 與 MSYS 路徑轉譯限制（見 MEMORY 既有觀察），不是本次收尾能順手做的事。

## 建議下一步

評估新增一個 `publish-item` 類 action：輸入本機檔、遠端路徑與 commit message，內部做 baseline 核對、覆蓋、pathspec commit，並回傳 commit hash；先查現有 `write` ＋ `publish` 是否已能涵蓋，不能再新增。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-nas-item-file-publish-wrapper-20261008.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-nas-item-file-publish-wrapper | `delegate/ts-cls-sasm-nas-item-file-publish-wrapper/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-nas-item-file-publish-wrapper executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-3/), rewrite or split the task and put it back on the queue） |
| sp-sasm-nas-item-file-publish-wrapper-20261008 | `delegate/sp-sasm-nas-item-file-publish-wrapper-20261008/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-nas-item-file-publish-wrapper-20261008 executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp2-sasm-nas-item-file-publish-wrapper-20261008 | `delegate/sp2-sasm-nas-item-file-publish-wrapper-20261008/out/split.tsv` | 已回收 |

2026-10-27 第 14 輪：ts-cls-sasm-nas-item-file-publish-wrapper BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。

## State Tracker

- 本地佇列：已回收 1、待回收 0、BLOCKED 2、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-27 collect ts-cls-sasm-nas-item-file-publish-wrapper BLOCKED secs=178 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-nas-item-file-publish-wrapper-20261008 BLOCKED secs=138 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 第 15 輪：sp-sasm-nas-item-file-publish-wrapper-20261008 BLOCKED（[C4] 連兩輪 piece 非逐字或超出 6–120 字），加失敗原因與 input/lines.txt 後以 sp2-sasm-nas-item-file-publish-wrapper-20261008 重上佇列
- 2026-10-28 collect sp2-sasm-nas-item-file-publish-wrapper-20261008 已回收 secs=40 model=opencode/big-pickle J=200

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-nas-item-file-publish-wrapper-20261008.md | simply-1 | no | evidence: items/todo-nas-item-file-publish-wrapper-20261008.md:9, :13; SPEC §2.1, §4 table | deviation: The existing `write-commit` (SPEC §4) can do what the proposed publish-item wrapper does, and the line 9 limit cites MEMORY, which is not a named source.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 2026-10-28 /auto-project-run：前提已不成立

前提已不成立：backend `write-commit` 已做到基準檢查→scp→限定範圍 commit→push（SKILL.md；SPEC §4 動作表），本項要包的固定動作已存在；另包 wrapper 違反 SPEC §2.1（simply-check 2026-10-28 同結論）。
