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

- 目前階段：開跑前，逐條確認目標 SPEC 條文。
- 2026-12-16：C1～C4 已逐條確認（AskUserQuestion 答「確認」）。
- 下一步：check-spec-map 轉 GREEN → commit → 轉 item 資料夾 → start 標記。

## Session Log

- 2026-12-16：建立 item；與使用者確認三個設計點（見上）。

Label: spec-map
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/User/.claude/skills/project-run/script/check-spec-map.ps1 -ItemPath C:/Users/User/.claude/agent-space-rumi/project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216.md
```text
GREEN: target SPEC map is complete (4 changed clauses, 9 correspondence rows)
```
exit=0
