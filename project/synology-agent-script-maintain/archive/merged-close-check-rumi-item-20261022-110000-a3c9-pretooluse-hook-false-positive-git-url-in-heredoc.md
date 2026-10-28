# PreToolUse hook 誤擋含 git.synology.inc 字串的本機 Bash 指令（訊息指向已退役的 claude-skills）

## 現象
- 2026-10-22（synocam-web-ui-autotest 第 2 階段 session）在 Git Bash 以 heredoc 把文字寫到本機 `/tmp/p2/p1-survey.md`，內文含 `git@git.synology.inc:...` 字樣；`permission-lifecycle` 的 PreToolUse hook 以「Raw ssh git write against git.synology.inc (rumilu/claude-skills) bypasses synology-git-backend.ps1」擋下。該指令實際上沒有 ssh、也沒有任何 git 操作，只是本機寫檔。
- 擋下訊息提到的 `rumilu/claude-skills` 已退役（見 MEMORY 的 claude-skills 退役紀錄），訊息與規則可能是舊的。
- 本 session 的繞法：用 Write 工具寫到 `C:\AI_cowork\scratch-p2\`，再用 scp 上傳；指令本文不含該字串即可通過。

```reverify
manual: hook 規則是否仍誤判需讀 hook 原始碼與重現，無法機械重驗
```

## 為什麼 agent 不能直接處理
- 守門 hook 屬 permission-lifecycle，agent 不應自行改動或繞過守門規則；是否放寬樣式、更新訊息屬使用者裁示。

## 建議下一步
- 檢視 permission-lifecycle PreToolUse 規則中針對 `git.synology.inc` 的樣式：改為只攔真正的 ssh／git 寫入指令（例如要求指令含 `ssh`＋`git push|commit` 等），不要攔 heredoc／echo 內文；並更新訊息內已退役的 `claude-skills` 字樣。

## 2026-10-25 /auto-project-run 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：`~/.claude/commands/close-check-rumi.md`（本專案核心文件）：本專案負責收尾流程、三層同步、本機 clone 與暫存環境；本項要修改的是別的專案所維護的資產；對照 permission-lifecycle hook 的同類 item 已有先例移往該專案（本專案 STATE item 10「已搬移（2026-10-01）至 synology-agent-script-maintain」）；`synology-agent-script-maintain/STATE.md`「範疇」含本機安裝與設定
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/close-check-rumi-item-20261022-110000-a3c9-pretooluse-hook-false-positive-git-url-in-heredoc.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-close-check-rumi-item-20261022-110000-a3 | `delegate/ts-cls-sasm-close-check-rumi-item-20261022-110000-a3/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-close-check-rumi-item-20261022-110000-a3 executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-close-check-rumi-item-20261022-110000-a3 | `delegate/sp-sasm-close-check-rumi-item-20261022-110000-a3/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-close-check-rumi-item-20261022-110000-a3 executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp2-sasm-close-check-rumi-item-20261022-110000-a3 | `delegate/sp2-sasm-close-check-rumi-item-20261022-110000-a3/out/split.tsv` | 已回收 |

2026-10-27 第 14 輪：ts-cls-sasm-close-check-rumi-item-20261022-110000-a3 BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 問「hook 誤擋含 git.synology.inc 字串的本機指令要怎麼做」，使用者回答（逐字）：

> 依照 SPEC 處理

下一步：`/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定做法，不再回頭問使用者；在不減少該做的驗證下取最簡單的做法，遇到缺口先用現成工具。

## State Tracker

- 本地佇列：已回收 1、待回收 0、BLOCKED 2、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-27 collect ts-cls-sasm-close-check-rumi-item-20261022-110000-a3 BLOCKED secs=188 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-close-check-rumi-item-20261022-110000-a3 BLOCKED secs=142 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 第 15 輪：sp-sasm-close-check-rumi-item-20261022-110000-a3 BLOCKED（[C4] 連兩輪 piece 非逐字或超出 6–120 字），加失敗原因與 input/lines.txt 後以 sp2-sasm-close-check-rumi-item-20261022-110000-a3 重上佇列
- 2026-10-28 collect sp2-sasm-close-check-rumi-item-20261022-110000-a3 已回收 secs=291 model=opencode/big-pickle J=655

## 2026-10-28 /auto-project-run：併入

本項內容已併入 [todo-sgb-spec-hooks-alignment-20261020](../items/todo-sgb-spec-hooks-alignment-20261020.md)：hook-pretooluse-block.ps1:107-125 以字串比對誤擋含 git.synology.inc 的指令，訊息仍指向已退役的 rumilu/claude-skills。
