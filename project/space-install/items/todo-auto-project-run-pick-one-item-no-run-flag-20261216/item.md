# /auto-project-run 拿掉 --run 與 review 模式，改成「從專案挑一項 item 執行」

- 建立：2026-12-16（使用者指示，要求做成 space-install 的 ITEM 並用 /project-run 執行）
- 類型：一次性（改 `/auto-project-run` 指令行為）
- 對象：`commands/auto-project-run.md`、`skill/auto-project-run/`（README、SKILL、USER-PROMPT、script、hooks、tests）、`install/manifest/hooks-to-ensure.json`

## 使用者原話（2026-12-16，`/project-run` 的 $ARGUMENTS）

> 幫我修改 /home/jenkins/agent-space-rumi/commands/auto-project-run.md 的行為
> 原本是掃描全部
> 然後 --run 是跑全部
> 現在幫我改掉
> --run 就拿掉
> "/auto-project-run project" 就是從 project 裡面幫我挑一項 item 出來執行
>
> 把這件事情做成一個 ITEM
> /home/jenkins/agent-space-rumi/project/space-install
> 然後 /project-run 執行

## 開跑前的設計確認（2026-12-16，使用者回答 AskUserQuestion）

- 原本的 review 模式（掃描全部 item、封存、合併、機制化、寫執行指示、逐條問）：「整個拿掉（建議）」
- 候選範圍：「所有待辦 item（建議）」（todo-／contract-／plan-／execute-／qa- 開頭，不再要求先有執行指示）
- --run 的 Stop hook：「一併移除（建議）」

## 目標 SPEC 改寫

目標 SPEC：`/home/jenkins/agent-space-rumi/skill/auto-project-run/README.md`

| clause | 使用者確認原話 | 內容 |
|---|---|---|
| C1 | 確認 | `commands/auto-project-run.md` 沒有 `--run` 參數，也沒有 review／run 兩種模式的切分與 review-N、run-N 步驟；證據：對該檔 `grep -nE -- '--run|review-[0-9]|run-[0-9]'` 結束碼為 1。 |
| C2 | 確認 | `/auto-project-run <專案>` 只做一件事：從該專案所有待辦 item（`todo-`／`contract-`／`plan-`／`execute-`／`qa-` 開頭，不要求先有執行指示）依排序考量（基準線紅最前面、做了效果大、能快速完工；`contract-`／`plan-`／`execute-`／`qa-` 進行到一半的先接續）挑出一項，對它執行 `/project-run`，結果照 project-run 收尾，commit+push 只含這一項動過的檔案，然後結束；不迴圈到下一項，指令本身不另用 AskUserQuestion（開跑前那一次詢問由 `/project-run` 自己的規則處理）。證據：總檢查 agent 讀指令檔，確認有單一「挑一項」流程、有排序考量、結尾沒有回頭列下一項。 |
| C3 | 確認 | `skill/auto-project-run/` 與 hook 註冊只留現行行為需要的東西：`script/list_runnable.py`、`tests/list_runnable_test.py`、`hooks/hook-stop-auto-run-guard.ps1`、`tests/self/self-test-run-mode-stop-guard.ps1` 不再存在，`install/manifest/hooks-to-ensure.json` 沒有該 hook 的註冊；README、SKILL 只描述現存內容；使用者原話追加到 `USER-PROMPT.md`；`run-self-tests.ps1 -AssetPath skill/auto-project-run` 以 `SELF-TESTS-EXIT: 0` 結束，`tests/command_refs_test.py` 通過。證據：這些指令的輸出記在 item 的 Session Log。 |
| C4 | 確認 | 發布並 `/space-install` 之後成立：NAS 端 `/home/jenkins/agent-space-rumi/commands/auto-project-run.md` 與本機部署的副本都沒有 `--run`，已不存在的 hook 沒有留在本機 `~/.claude/settings.json`。證據：對兩處 `grep -- '--run'` 結束碼為 1；`ensure-hooks.ps1 -Check` 沒有回報缺漏或殘留。 |

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | 幫我修改 /home/jenkins/agent-space-rumi/commands/auto-project-run.md 的行為 | C1, C2 |
| 2 | 原本是掃描全部 | C1, C3 |
| 3 | 然後 --run 是跑全部 | C1, C3 |
| 4 | 現在幫我改掉 | C1, C2, C3, C4 |
| 5 | --run 就拿掉 | C1, C3 |
| 6 | "/auto-project-run project" 就是從 project 裡面幫我挑一項 item 出來執行 | C2 |
| 7 | 把這件事情做成一個 ITEM | 範圍外：本 item 在開跑前建立，位置符合下一句 |
| 8 | /home/jenkins/agent-space-rumi/project/space-install | 範圍外：item 所在專案，已建立在該專案 items/ |
| 9 | 然後 /project-run 執行 | 範圍外：這一次 run 本身 |

## State Tracker

- 目前階段：已 start（2026-12-16T18:36:42+08:00）；基準線已記錄；執行階段（execute-division）。
- Reuse 決定：沿用既有 `commands/auto-project-run.md` 與 `skill/auto-project-run/`，不新建資產。
- Plan／分支（execute-target：`~/.claude/execute-targets/target-20261216-auto-project-run-pick-one.json`；final check 的 BaseRef = `da7f743c`，baseline 倉庫 ref = `57cfbbe0`）：

| order | branch | 內容 | 狀態 |
|---|---|---|---|
| 1 | asset-docs | README／SKILL／USER-PROMPT 改寫 | COMPLETE（exec-20261216-apr-asset-docs，commit 4d8c4e82）|
| 2 | command-and-cleanup | 指令檔改寫、刪 list_runnable／Stop hook／舊自測／hook 註冊、新自測與 command_refs_test | COMPLETE（exec-20261216-apr-command-cleanup，commit 1b84fa93）|

- 下一步：逐路徑發布 → /space-install 與 ensure-hooks -Check（C4）→ check-references → run-self-tests → check-gate-ready → /spec-check → 收尾。
- 阻塞：無。

## Session Log

- 2026-12-16：建立 item；與使用者確認三個設計點（見上）。
- 2026-12-17：分支 asset-docs、command-and-cleanup 皆 COMPLETE（_audit.log 有兩行 COMPLETE）。分支發布延後為一次逐路徑合併發布（本機 master 夾有另一 session 的 commit，不能 upload-ahead）。10:06 另一 session 對本機 clone 做 reset --hard，分支 B 未提交的改動被清掉；已依 transcript 重建並以 commit 1b84fa93 提交，RED/GREEN 證據檔重跑後補齊。

Label: spec-map
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/User/.claude/skills/project-run/script/check-spec-map.ps1 -ItemPath C:/Users/User/.claude/agent-space-rumi/project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216.md
```text
GREEN: target SPEC map is complete (4 changed clauses, 9 correspondence rows)
```
exit=0
- PROJECT-RUN-MARK: start at=2026-12-16T18:36:42+08:00

Label: baseline-self-tests
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/User/.claude/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/User/.claude/agent-space-rumi/skill/auto-project-run
```text
RED self-test-item-scope-ownership.ps1: exit code 1: RED: commands/auto-project-run.md missing: known owner from core docs
GREEN self-test-no-ask-allow-violation.ps1
GREEN self-test-run-mode-stop-guard.ps1
GREEN self-test-simply-check-in-inventory.ps1
GREEN self-test-spec-change-asked-one-by-one.ps1
SELF-TESTS: run=5 green=4 red=1
SELF-TESTS-EXIT: 1
```
exit=1

Label: baseline-consistency
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/User/.claude/skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath C:/Users/User/.claude/agent-space-rumi/project/space-install
```text
(no output)
```
exit=0
