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

使用者確認原話（開跑前，AskUserQuestion 對 C1、C2、C3、C4 每條各一題，使用者逐條選的答案，原字）：C1「確認」、C2「確認」、C3「確認」、C4「確認」。第 2 輪總檢查指出 README 第 4 條曾有一句「tests/self/ 的自測個數等於 README 的目標 bullet 個數」，不在 C1-C4 內、無使用者原話；該句已在 commit 78934989 從 README 與 self-test-b7.ps1 拿掉。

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

| branch | order | 內容 | 狀態 |
|---|---|---|---|
| asset-docs | 1 | README／SKILL／USER-PROMPT 改寫 | COMPLETE（exec-20261216-apr-asset-docs，commit 4d8c4e82）|
| command-cleanup | 2 | 指令檔改寫、刪 list_runnable／Stop hook／舊自測／hook 註冊、新自測與 command_refs_test | COMPLETE（exec-20261216-apr-command-cleanup，commit 1b84fa93）|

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

Label: check-references
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/User/.claude/skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/User/.claude/agent-space-rumi -Paths skill/auto-project-run/script/list_runnable.py,skill/auto-project-run/tests/list_runnable_test.py,skill/auto-project-run/hooks/hook-stop-auto-run-guard.ps1,skill/auto-project-run/tests/self/self-test-run-mode-stop-guard.ps1,skill/auto-project-run/tests/self/self-test-item-scope-ownership.ps1,skill/auto-project-run/tests/self/self-test-no-ask-allow-violation.ps1,skill/auto-project-run/tests/self/self-test-simply-check-in-inventory.ps1,skill/auto-project-run/tests/self/self-test-spec-change-asked-one-by-one.ps1,commands/auto-project-run.md,skill/auto-project-run/README.md,skill/auto-project-run/SKILL.md,skill/auto-project-run/USER-PROMPT.md,skill/auto-project-run/tests/command_refs_test.py,install/manifest/hooks-to-ensure.json,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216.md
```text
DELETED: skill/auto-project-run/script/list_runnable.py
DELETED: skill/auto-project-run/tests/list_runnable_test.py
DELETED: skill/auto-project-run/hooks/hook-stop-auto-run-guard.ps1
DELETED: skill/auto-project-run/tests/self/self-test-run-mode-stop-guard.ps1
DELETED: skill/auto-project-run/tests/self/self-test-item-scope-ownership.ps1
DELETED: skill/auto-project-run/tests/self/self-test-no-ask-allow-violation.ps1
DELETED: skill/auto-project-run/tests/self/self-test-simply-check-in-inventory.ps1
DELETED: skill/auto-project-run/tests/self/self-test-spec-change-asked-one-by-one.ps1
README.md: Already a pro? Just edit this README.md and make it your own. Want to make it easy? [Use the template at the bottom](#editing-this-readme)!
commands/auto-project-run.md: Read these files with the Read tool: this command file, the `SKILL.md` and `README.md` of each skill it delegates to (`[[auto-project-run]]`, `[[project-run]]`). Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
commands/auto-project-run.md: Read these files with the Read tool: this command file, the `SKILL.md` and `README.md` of each skill it delegates to (`[[auto-project-run]]`, `[[project-run]]`). Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
commands/auto-project-run.md: 對 `$ARGUMENTS` 指定的專案，從待辦 item 裡挑一項，用 `/project-run` 執行，做完就結束，不接著做下一項（2026-12-16 使用者指示，原話見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/close-check-rumi.md: Read these files with the Read tool: this command file, the `SKILL.md` and `README.md` of each skill it delegates to (`[[close-session-check]]`, `[[git-fix]]`, `[[close-check-rumi-scan]]`). Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
commands/close-check-rumi.md: 2. 對留下的新 item 跑 `/simply-check`（誰回答、no 怎麼修見 `simply-check` SKILL），target = 這些新 item，sources = 本步驟與各 item 負責專案的 `README.md`／`USER-PROMPT.md`；`SIMPLY FAIL` 就修正後重跑，`SIMPLY PASS` 才發布。回答行與判定逐字納入步驟 7 回報。
commands/close-check-rumi.md: Read these files with the Read tool: this command file, the `SKILL.md` and `README.md` of each skill it delegates to (`[[close-session-check]]`, `[[git-fix]]`, `[[close-check-rumi-scan]]`). Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
commands/close-check-rumi.md: **審核閘門：本 command 任何步驟新建的 item（含步驟 1 收尾要求 1 的 item），寫完檔後、發布前都要通過 `/initiative` 與 `/simply-check`**（使用者裁示 2026-12-01，見 `project/close-check-rumi/USER-PROMPT.md`）：
commands/close-check-rumi.md: 2. 對留下的新 item 跑 `/simply-check`（誰回答、no 怎麼修見 `simply-check` SKILL），target = 這些新 item，sources = 本步驟與各 item 負責專案的 `README.md`／`USER-PROMPT.md`；`SIMPLY FAIL` 就修正後重跑，`SIMPLY PASS` 才發布。回答行與判定逐字納入步驟 7 回報。
commands/close-check-rumi.md: 本步驟只處理本輪新建的 item；本輪之前就存在的待辦不重驗、不封存、不改其索引列（使用者裁示 2026-12-11，見 `project/close-check-rumi/USER-PROMPT.md`）。
commands/git-fix.md: Read these files with the Read tool: this command file, the `[[git-fix]]` skill's `SKILL.md` and its `README.md`. Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
commands/git-fix.md: Read these files with the Read tool: this command file, the `[[git-fix]]` skill's `SKILL.md` and its `README.md`. Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
commands/memory-consolidate.md: Read these files with the Read tool: this command file, the `[[asset-set]]` skill's `SKILL.md` and its `README.md`. Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
commands/memory-consolidate.md: Read these files with the Read tool: this command file, the `[[asset-set]]` skill's `SKILL.md` and its `README.md`. Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
commands/memory-consolidate.md: | SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` 與 agent-space-rumi、agent-framework 的 `skill/`） | 併入該 SKILL 的 SKILL.md；慣例見 `asset-set` SKILL（規則放 SKILL.md、累積的踩雷放 wiki） |
commands/permissions-organize.md: Read these files with the Read tool: this command file, the `[[permission-lifecycle]]` skill's `SKILL.md` and its `README.md`. Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
commands/permissions-organize.md: Read these files with the Read tool: this command file, the `[[permission-lifecycle]]` skill's `SKILL.md` and its `README.md`. Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
commands/permissions-organize.md: 2. **Review gate: every handling decision passes `/initiative` and `/simply-check` before any real write** (user ruling 2026-12-01, see `skill/permission-lifecycle/USER-PROMPT.md`). In step 1, run every writing action that has `-DryRun` as DryRun only and make no other write, and write each decision as one line of a decision-list file: the item, its outcome, the SKILL 低-3 table row or step it relies on, and the exact rule text (or rewrite) it would write. Then:
commands/permissions-organize.md:    2. Run `/simply-check` (the `simply-check` SKILL defines who answers and how a no is fixed) with target = the decision list and sources = `permission-lifecycle` SKILL 低-3 and `skill/permission-lifecycle/USER-PROMPT.md`; on `SIMPLY FAIL`, fix and rerun. Only on `SIMPLY PASS` run the same actions for real, then the closing actions.
project/space-install/README.md: - `commands/auto-project-run.md`（`/auto-project-run` 指令檔）及其機械步驟腳本 `skill/auto-project-run/`（2026-10-28 使用者裁示納入）
project/space-install/README.md:   `agent-workspace-maintain` 專案負責，見該專案 `README.md`）
skill/auto-project-run/README.md: - 本資產不放腳本，也不放 hook；個人指令 `commands/auto-project-run.md` 只路由到公用機制（`/project-run` 與 `[[project-run]]` 的 `skills/project-run/script/`）。
skill/auto-project-run/README.md: - 自測 `tests/command_refs_test.py` 與 `tests/self/` 檢查 `commands/auto-project-run.md` 沒有 `--run`、review-N、run-N，只挑一項並路由到 `/project-run`，且本資產沒有 `script/` 與 `hooks/`；`tests/self/` 的自測個數等於本 README 的目標 bullet 個數。
skill/auto-project-run/README.md: - `/auto-project-run <專案>` 從該專案所有待辦 item（前綴 `todo-`、`contract-`、`plan-`、`execute-`、`qa-`，不需要有執行指示）依排序考量挑一項，用 `/project-run` 執行，只 commit 與 push 該 item 的檔案，然後結束，不迴圈；沒有 `--run` 參數，也沒有 review 模式（2026-12-16 使用者：`--run` 就拿掉，`/auto-project-run project` 就是從 project 裡面挑一項 item 出來執行；原話見 `USER-PROMPT.md`）。
skill/auto-project-run/README.md: - 封存機制（`archive_item.py`，含 `--base`，以及 `check_archive_prefixes.py`）屬公用機制，放在 agent-framework 的 `project-run`（`skills/project-run/script/`，SKILL 第 9 節），本資產不放（2026-11-02 使用者：機制類的應該要在 agent-framework，auto-project-run 只是個人習慣；原話見 `USER-PROMPT.md`）。
skill/auto-project-run/README.md: - 自測 `tests/command_refs_test.py` 與 `tests/self/` 檢查 `commands/auto-project-run.md` 沒有 `--run`、review-N、run-N，只挑一項並路由到 `/project-run`，且本資產沒有 `script/` 與 `hooks/`；`tests/self/` 的自測個數等於本 README 的目標 bullet 個數。
skill/auto-project-run/SKILL.md: Companion of the personal command `commands/auto-project-run.md`; shared mechanisms live in [[project-run]].
skill/auto-project-run/SKILL.md: `python3 tests/command_refs_test.py` checks that `commands/auto-project-run.md` has no `--run`, review-N or run-N and routes to `/project-run`, and that this asset has no `script/` or `hooks/`. `tests/self/` holds one self-test per README goal bullet.
skill/auto-project-run/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/auto-project-run/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/auto-project-run/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/auto-project-run/SKILL.md: `python3 tests/command_refs_test.py` checks that `commands/auto-project-run.md` has no `--run`, review-N or run-N and routes to `/project-run`, and that this asset has no `script/` or `hooks/`. `tests/self/` holds one self-test per README goal bullet.
skill/close-check-rumi-scan/README.md: - 每個 item 剛好一列，格式為 `RESULT<TAB>檔名<TAB>說明`，依檔名排序；`README.md`、底線開頭的檔、非 `.md` 檔不算 item。
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` to confirm what "done" looks like.
skill/close-check-rumi-scan/SKILL.md: - Reads every `*.md` in `<items-dir>` except `README.md` and names starting with `_`.
skill/close-check-rumi-scan/SKILL.md: - An item is enforced when its name is `close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4hex>-<slug>.md` with a timestamp at or after the cutoff (default `20261021-000000`, `--from` overrides it). Every other `*.md` (legacy numbering, older timestamps, `README.md`, names starting with `_`) is skipped and only counted. `--only` limits the candidates to the named files.
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/close-check-rumi-scan/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/close-check-rumi-scan/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/git-fix/SKILL.md: Read `README.md` first to confirm the goal: four repos, three layers, fully synced. Deploy-layer method details belong to agent-framework's `framework-lifecycle` skill (`## Install flow`); this file records the order and the judgment calls.
skill/git-fix/SKILL.md: 1. Read `README.md`.
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for this session.
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` -- confirm the goal bullets are satisfied.
skill/permission-lifecycle/SKILL.md: 5. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/permission-lifecycle/archive/v1.1.0/README.md: 2. 依 SKILL.md 的「C. 稽核流程」步驟執行
skill/permission-lifecycle/archive/v1.2.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.2.1/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.1/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.3.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.3.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.6.2/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.6.2/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.6.2/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.7.0/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.7.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.7.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-agent-script/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/synology-agent-script/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-agent-script/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-agent-script.ps1` and its actions below; this SKILL.md is the entry map, not the runtime.
skill/synology-agent-script/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 45 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop / delete-bundle / outbox-submit / outbox-drain），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.42.0（v2.42.0：持鎖 heartbeat——持鎖者每做完一步就更新 NAS 鎖的 owner 檔；owner 檔超過 600 秒沒更新（持鎖者死掉）時，下一個登記或消化要求接手鎖並消化 pending 列，剛更新過的持鎖者不被接手；卡住後鎖已被接手的持鎖者在下一個改動 NAS 的步驟前檢查鎖仍是自己的，不是就立刻停手、回 `FAILED` `LOCK_LOST`、不開始新步驟、不放別人的鎖；檢查結束到該步驟結束之間不保證與新持鎖者不重疊（單一步驟限制），測試 `tests/lock-holder-heartbeat.tests.ps1`；v2.41.0：持鎖者消化（lock holder drains），不再有專職 drainer：`outbox-submit` 登記後只試一次 NAS 鎖、不等待，拿到鎖就消化（含自己的列），他人持鎖就立即結束、不報 LOCK_TIMEOUT、列留 pending；`outbox-drain` 在持鎖期間消化到沒有 pending 才放鎖，放鎖後再查一次、仍有 pending 就再試鎖一次，測試 `tests/outbox-lock-holder-drains.tests.ps1`、`tests/outbox-submit-drains.tests.ps1`；v2.40.0：非同步發布 outbox，`outbox-submit` 登記需求立即結束、`outbox-drain` 由單一 drainer 依序消化並把結果寫回各自那一列；v2.39.0：呼叫端錯誤的訊息帶範例與下一步、不新增封堵；`-LocalFile` 路徑含 `${...}` 或 `$(...)` 時，訊息加 unexpanded shell variable 提示與 `Example:`，`sync-local-clone` 缺 `-LocalRepo`／`-Commit` 與 `bundle-branch` 的 `-BranchName` 缺 `@sha` 也附 `Example:`，失敗碼與 exit code 不變；測試 `tests\guided-messages.tests.ps1`；）v2.38.0（v2.38.0：新增 `delete-bundle`，刪除 NAS `git-bundles` 下單一 .bundle 檔，需 `-ConfirmDelete`；）v2.37.0（v2.37.0：新增 `init-identity-config`，本機建立 backend 自己的身分設定檔，已存在不覆蓋；）v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-git-backend/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` -- understand the intended outcome for this session.
skill/synology-git-backend/SKILL.md: 3. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 45 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: This script always lives alongside this SKILL.md under `.claude\skills\synology-git-backend\`; resolve it relative to `$env:USERPROFILE` rather than hand-typing an absolute path -- that way it keeps working across machines and accounts, and across future relocations.
skill/synology-git-backend/SKILL.md: 5. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
REFERENCED-FILES:
commands/auto-project-run.md
commands/close-check-rumi.md
commands/git-fix.md
commands/memory-consolidate.md
commands/permissions-organize.md
project/space-install/README.md
README.md
skill/auto-project-run/README.md
skill/auto-project-run/SKILL.md
skill/close-check-rumi-scan/README.md
skill/close-check-rumi-scan/SKILL.md
skill/git-fix/SKILL.md
skill/permission-lifecycle/archive/v1.1.0/README.md
skill/permission-lifecycle/archive/v1.2.0/README.md
skill/permission-lifecycle/archive/v1.2.1/README.md
skill/permission-lifecycle/archive/v1.3.0/README.md
skill/permission-lifecycle/archive/v1.6.2/README.md
skill/permission-lifecycle/archive/v1.7.0/README.md
skill/permission-lifecycle/README.md
skill/permission-lifecycle/SKILL.md
skill/synology-agent-script/README.md
skill/synology-agent-script/SKILL.md
skill/synology-git-backend/README.md
skill/synology-git-backend/SKILL.md
CHECK-REFERENCES: exit=0 paths=15 files=24
```
exit=0

Label: self-tests
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/User/.claude/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/User/.claude/agent-space-rumi/skill/auto-project-run
```text
GREEN self-test-b4.ps1
GREEN self-test-b5.ps1
GREEN self-test-b6.ps1
GREEN self-test-b7.ps1
SELF-TESTS: run=4 green=4 red=0
SELF-TESTS-EXIT: 0
```
exit=0

Label: deploy-check
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/User/.claude/skills/framework-lifecycle/script/deploy-item.ps1 -Op check -ItemId auto-project-run-command -ManifestPath C:/Users/User/.claude/agent-space-rumi/install/manifest/install-items.json -ClonePath C:/Users/User/.claude/agent-space-rumi
```text
OK
```
exit=0

Label: ensure-hooks-check
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/User/.claude/agent-space-rumi/install/script/ensure-hooks.ps1 -Check
```text
permission-lifecycle-sessionstart: REGISTERED
permission-lifecycle-pretooluse-block: REGISTERED
permission-lifecycle-userpromptsubmit-analysis-check: REGISTERED
```
exit=0

基準線結果（baseline）：SELF-TESTS: run=5 green=4 red=1（red 為 self-test-item-scope-ownership.ps1，本 run 移除該檔）；check-state-items-consistency 無輸出（乾淨）。

分支 COMPLETE 記錄（來自 _audit.log）：
2026-12-16T11:04:19Z	exec-20261216-apr-asset-docs	COMPLETE	items=4	user_prompt_hash=92d8327f
2026-12-17T02:06:26Z	exec-20261216-apr-command-cleanup	COMPLETE	items=7	user_prompt_hash=92d8327f

Label: check-references-all
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/User/.claude/skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/User/.claude/agent-space-rumi -Paths commands/auto-project-run.md,install/manifest/hooks-to-ensure.json,project/space-install/STATE.md,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216.md,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/_audit.log,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/check-a1.ps1,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/check-a2.ps1,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/check-a3.ps1,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/check-a4.ps1,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/check-b1.ps1,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/check-b2.ps1,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/check-b3.ps1,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/evidence-a.json,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/green-a1.txt,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/green-a2.txt,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/green-a3.txt,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/green-a4.txt,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/green-b1.txt,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/green-b2.txt,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/green-b3.txt,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/green-b4.txt,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/green-b5.txt,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/green-b6.txt,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/green-b7.txt,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/red-a1.txt,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/red-a2.txt,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/red-a3.txt,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/red-a4.txt,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/red-b1.txt,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/red-b2.txt,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/red-b3.txt,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/red-b4.txt,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/red-b5.txt,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/red-b6.txt,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/red-b7.txt,project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/item.md,skill/auto-project-run/README.md,skill/auto-project-run/SKILL.md,skill/auto-project-run/USER-PROMPT.md,skill/auto-project-run/hooks/hook-stop-auto-run-guard.ps1,skill/auto-project-run/script/list_runnable.py,skill/auto-project-run/tests/command_refs_test.py,skill/auto-project-run/tests/list_runnable_test.py,skill/auto-project-run/tests/self/self-test-b4.ps1,skill/auto-project-run/tests/self/self-test-b5.ps1,skill/auto-project-run/tests/self/self-test-b6.ps1,skill/auto-project-run/tests/self/self-test-b7.ps1,skill/auto-project-run/tests/self/self-test-item-scope-ownership.ps1,skill/auto-project-run/tests/self/self-test-no-ask-allow-violation.ps1,skill/auto-project-run/tests/self/self-test-run-mode-stop-guard.ps1,skill/auto-project-run/tests/self/self-test-simply-check-in-inventory.ps1,skill/auto-project-run/tests/self/self-test-spec-change-asked-one-by-one.ps1
```text
DELETED: skill/auto-project-run/hooks/hook-stop-auto-run-guard.ps1
DELETED: skill/auto-project-run/script/list_runnable.py
DELETED: skill/auto-project-run/tests/list_runnable_test.py
DELETED: skill/auto-project-run/tests/self/self-test-item-scope-ownership.ps1
DELETED: skill/auto-project-run/tests/self/self-test-no-ask-allow-violation.ps1
DELETED: skill/auto-project-run/tests/self/self-test-run-mode-stop-guard.ps1
DELETED: skill/auto-project-run/tests/self/self-test-simply-check-in-inventory.ps1
DELETED: skill/auto-project-run/tests/self/self-test-spec-change-asked-one-by-one.ps1
README.md: Already a pro? Just edit this README.md and make it your own. Want to make it easy? [Use the template at the bottom](#editing-this-readme)!
commands/auto-project-run.md: 候選是專案 `items/` 裡所有仍待辦的 item：檔名（或資料夾名）前綴是 `todo-`、`contract-`、`plan-`、`execute-` 或 `qa-`，item 內不需要有任何額外的指示段。專案 `STATE.md` 的待辦表與 `items/` 對照後列出候選；沒有候選就跳到步驟 4，輸出「沒有待辦 item」。
commands/auto-project-run.md: Read these files with the Read tool: this command file, the `SKILL.md` and `README.md` of each skill it delegates to (`[[auto-project-run]]`, `[[project-run]]`). Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
commands/auto-project-run.md: Read these files with the Read tool: this command file, the `SKILL.md` and `README.md` of each skill it delegates to (`[[auto-project-run]]`, `[[project-run]]`). Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
commands/auto-project-run.md: 對 `$ARGUMENTS` 指定的專案，從待辦 item 裡挑一項，用 `/project-run` 執行，做完就結束，不接著做下一項（2026-12-16 使用者指示，原話見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/close-check-rumi.md: **先判定歸屬再寫檔**：歸屬、內容格式、索引列與發布前核對一律依 `[[project-item-classify]]`。候選專案為 `agent-space-rumi/project/*` 與 `agent-workspace/` 下含 `STATE.md` 的專案目錄。
commands/close-check-rumi.md: 回報不得以「待使用者裁示」「待使用者決定」等需要使用者即時回覆才能續行的語氣收尾。開始彙整本步驟的報告前，先確認本次執行所有需要日後人工判斷的事實都已依步驟 5 落地到檔案（三段式待辦，或對應專案的 `STATE.md`／`items`）；報告只能引用這些已落地檔案的路徑作為佐證，不能把尚未落地的事實直接當作回報內容本身。
commands/close-check-rumi.md: Read these files with the Read tool: this command file, the `SKILL.md` and `README.md` of each skill it delegates to (`[[close-session-check]]`, `[[git-fix]]`, `[[close-check-rumi-scan]]`). Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
commands/close-check-rumi.md: 2. 對留下的新 item 跑 `/simply-check`（誰回答、no 怎麼修見 `simply-check` SKILL），target = 這些新 item，sources = 本步驟與各 item 負責專案的 `README.md`／`USER-PROMPT.md`；`SIMPLY FAIL` 就修正後重跑，`SIMPLY PASS` 才發布。回答行與判定逐字納入步驟 7 回報。
commands/close-check-rumi.md: Read these files with the Read tool: this command file, the `SKILL.md` and `README.md` of each skill it delegates to (`[[close-session-check]]`, `[[git-fix]]`, `[[close-check-rumi-scan]]`). Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
commands/close-check-rumi.md: **審核閘門：本 command 任何步驟新建的 item（含步驟 1 收尾要求 1 的 item），寫完檔後、發布前都要通過 `/initiative` 與 `/simply-check`**（使用者裁示 2026-12-01，見 `project/close-check-rumi/USER-PROMPT.md`）：
commands/close-check-rumi.md: 2. 對留下的新 item 跑 `/simply-check`（誰回答、no 怎麼修見 `simply-check` SKILL），target = 這些新 item，sources = 本步驟與各 item 負責專案的 `README.md`／`USER-PROMPT.md`；`SIMPLY FAIL` 就修正後重跑，`SIMPLY PASS` 才發布。回答行與判定逐字納入步驟 7 回報。
commands/close-check-rumi.md: 本步驟只處理本輪新建的 item；本輪之前就存在的待辦不重驗、不封存、不改其索引列（使用者裁示 2026-12-11，見 `project/close-check-rumi/USER-PROMPT.md`）。
commands/git-fix.md: Read these files with the Read tool: this command file, the `[[git-fix]]` skill's `SKILL.md` and its `README.md`. Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
commands/git-fix.md: Read these files with the Read tool: this command file, the `[[git-fix]]` skill's `SKILL.md` and its `README.md`. Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
commands/memory-consolidate.md: Read these files with the Read tool: this command file, the `[[asset-set]]` skill's `SKILL.md` and its `README.md`. Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
commands/memory-consolidate.md: Read these files with the Read tool: this command file, the `[[asset-set]]` skill's `SKILL.md` and its `README.md`. Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
commands/memory-consolidate.md: | SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` 與 agent-space-rumi、agent-framework 的 `skill/`） | 併入該 SKILL 的 SKILL.md；慣例見 `asset-set` SKILL（規則放 SKILL.md、累積的踩雷放 wiki） |
commands/permissions-organize.md: Read these files with the Read tool: this command file, the `[[permission-lifecycle]]` skill's `SKILL.md` and its `README.md`. Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
commands/permissions-organize.md: Read these files with the Read tool: this command file, the `[[permission-lifecycle]]` skill's `SKILL.md` and its `README.md`. Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
commands/permissions-organize.md: 2. **Review gate: every handling decision passes `/initiative` and `/simply-check` before any real write** (user ruling 2026-12-01, see `skill/permission-lifecycle/USER-PROMPT.md`). In step 1, run every writing action that has `-DryRun` as DryRun only and make no other write, and write each decision as one line of a decision-list file: the item, its outcome, the SKILL 低-3 table row or step it relies on, and the exact rule text (or rewrite) it would write. Then:
commands/permissions-organize.md:    2. Run `/simply-check` (the `simply-check` SKILL defines who answers and how a no is fixed) with target = the decision list and sources = `permission-lifecycle` SKILL 低-3 and `skill/permission-lifecycle/USER-PROMPT.md`; on `SIMPLY FAIL`, fix and rerun. Only on `SIMPLY PASS` run the same actions for real, then the closing actions.
project/close-check-rumi/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/close-check-rumi/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/space-install/README.md: - `commands/auto-project-run.md`（`/auto-project-run` 指令檔）及其機械步驟腳本 `skill/auto-project-run/`（2026-10-28 使用者裁示納入）
project/space-install/README.md:   `agent-workspace-maintain` 專案負責，見該專案 `README.md`）
project/space-install/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/space-install/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-1/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-1/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-1/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-3/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-4/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/todo-report/README.md: - 待辦事項：項目少時直接寫在 `STATE.md`；變多或單件內容變長時，一件一檔放 `items/todo-<slug>.md`，完成後搬到 `archive/`
project/todo-report/README.md: - SNQ 整組每周報告（週會，每週一 14:00～15:00 @10B101；我是參與者，不是 Host）：從中蒐集指派給我的任務、release 時程與跟我主持的會議有關的提醒，整理進 `STATE.md`。每週一檔 `meetings/snq-weekly/<YYYY-MM-DD>.md`（日期＝週會當天），存該週段落、拿掉截圖
project/todo-report/README.md: - SynoCam UI autotest：NAS `/home/jenkins/agent-workspace/synocam/synocam-web-ui-autotest/STATE.md` 的「主要運作順序」四階段與「階段 item 索引」。
project/todo-report/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/todo-report/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
skill/auto-project-run/README.md: - 本資產不放腳本，也不放 hook；個人指令 `commands/auto-project-run.md` 只路由到公用機制（`/project-run` 與 `[[project-run]]` 的 `skills/project-run/script/`）。
skill/auto-project-run/README.md: - 自測 `tests/command_refs_test.py` 與 `tests/self/` 檢查 `commands/auto-project-run.md` 沒有 `--run`、review-N、run-N，只挑一項並路由到 `/project-run`，且本資產沒有 `script/` 與 `hooks/`；`tests/self/` 的自測個數等於本 README 的目標 bullet 個數。
skill/auto-project-run/README.md: - `/auto-project-run <專案>` 從該專案所有待辦 item（前綴 `todo-`、`contract-`、`plan-`、`execute-`、`qa-`，不需要有執行指示）依排序考量挑一項，用 `/project-run` 執行，只 commit 與 push 該 item 的檔案，然後結束，不迴圈；沒有 `--run` 參數，也沒有 review 模式（2026-12-16 使用者：`--run` 就拿掉，`/auto-project-run project` 就是從 project 裡面挑一項 item 出來執行；原話見 `USER-PROMPT.md`）。
skill/auto-project-run/README.md: - 封存機制（`archive_item.py`，含 `--base`，以及 `check_archive_prefixes.py`）屬公用機制，放在 agent-framework 的 `project-run`（`skills/project-run/script/`，SKILL 第 9 節），本資產不放（2026-11-02 使用者：機制類的應該要在 agent-framework，auto-project-run 只是個人習慣；原話見 `USER-PROMPT.md`）。
skill/auto-project-run/README.md: - 自測 `tests/command_refs_test.py` 與 `tests/self/` 檢查 `commands/auto-project-run.md` 沒有 `--run`、review-N、run-N，只挑一項並路由到 `/project-run`，且本資產沒有 `script/` 與 `hooks/`；`tests/self/` 的自測個數等於本 README 的目標 bullet 個數。
skill/auto-project-run/SKILL.md: Companion of the personal command `commands/auto-project-run.md`; shared mechanisms live in [[project-run]].
skill/auto-project-run/SKILL.md: `python3 tests/command_refs_test.py` checks that `commands/auto-project-run.md` has no `--run`, review-N or run-N and routes to `/project-run`, and that this asset has no `script/` or `hooks/`. `tests/self/` holds one self-test per README goal bullet.
skill/auto-project-run/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/auto-project-run/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/auto-project-run/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/auto-project-run/SKILL.md: `python3 tests/command_refs_test.py` checks that `commands/auto-project-run.md` has no `--run`, review-N or run-N and routes to `/project-run`, and that this asset has no `script/` or `hooks/`. `tests/self/` holds one self-test per README goal bullet.
skill/close-check-rumi-scan/README.md: - 腳本不封存、不改 STATE.md、不寫任何檔案；封存仍由 `/close-check-rumi` 依自己的規則處理。
skill/close-check-rumi-scan/README.md: - 每個 item 剛好一列，格式為 `RESULT<TAB>檔名<TAB>說明`，依檔名排序；`README.md`、底線開頭的檔、非 `.md` 檔不算 item。
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py extract  <item.md>
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py cases    <item.md> [<item.md> ...]
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py assemble <item.md> <directions.tsv>
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py apply    <item.md> <directions.tsv>
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` to confirm what "done" looks like.
skill/close-check-rumi-scan/SKILL.md: - Reads every `*.md` in `<items-dir>` except `README.md` and names starting with `_`.
skill/close-check-rumi-scan/SKILL.md: - An item is enforced when its name is `close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4hex>-<slug>.md` with a timestamp at or after the cutoff (default `20261021-000000`, `--from` overrides it). Every other `*.md` (legacy numbering, older timestamps, `README.md`, names starting with `_`) is skipped and only counted. `--only` limits the candidates to the named files.
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/close-check-rumi-scan/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/close-check-rumi-scan/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/git-fix/SKILL.md: Anything not fixed or merely set aside (a `backup/pre-sync-*` branch with others' content, a diverged repo with backup branch, a setup smoke timeout) becomes a three-part item (phenomenon / why the agent cannot handle it / suggested next step) in the owning project's `items/` with its `STATE.md` row; publish it through Part A step 3. The owning project is the one whose item or session produced the backed-up content (find it through the commit message, `_audit.log` or the item that names the touched files), not the project of the command that called git-fix; when no owner can be found, say so in the report. The suggested next step names the merge: which commits to rebase or cherry-pick onto which branch. Items that depend on that content get a `## 待裁決` entry pointing at it. An item records what was backed up or what failed; it never replaces the alignment itself.
skill/git-fix/SKILL.md:    - This session's own, or traceable through `git log` / `_audit.log` / STATE / items to an author session that has ended with complete content (for example an execute-item branch logged `COMPLETE`) -> publish it with wrapper `git-sync-upload-ahead` (it rebases a clean diverged clone onto `origin/<branch>` and checks the result with `verify-published`).
skill/git-fix/SKILL.md: Anything not fixed or merely set aside (a `backup/pre-sync-*` branch with others' content, a diverged repo with backup branch, a setup smoke timeout) becomes a three-part item (phenomenon / why the agent cannot handle it / suggested next step) in the owning project's `items/` with its `STATE.md` row; publish it through Part A step 3. The owning project is the one whose item or session produced the backed-up content (find it through the commit message, `_audit.log` or the item that names the touched files), not the project of the command that called git-fix; when no owner can be found, say so in the report. The suggested next step names the merge: which commits to rebase or cherry-pick onto which branch. Items that depend on that content get a `## 待裁決` entry pointing at it. An item records what was backed up or what failed; it never replaces the alignment itself.
skill/git-fix/SKILL.md: Read `README.md` first to confirm the goal: four repos, three layers, fully synced. Deploy-layer method details belong to agent-framework's `framework-lifecycle` skill (`## Install flow`); this file records the order and the judgment calls.
skill/git-fix/SKILL.md: 1. Read `README.md`.
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/SKILL.md: `hook-session-start.ps1` records one entry per day of the user-wide `~/.claude/settings.json` allow list into `rule-log.jsonl` (the count comes from the shared `Get-PLRuleCount` in `lib-analysis.ps1`, the same function `update-watermark` uses; project-level `settings.local.json` is never counted), and when the rule count grows past the last audit watermark by more than **`$PL_RULE_GROWTH_THRESHOLD` (v1.4.1 = 30)**, it **writes the `pending-audit.json` audit flag** (read by `hook-userpromptsubmit-analysis-check.ps1`, which then asks Claude to update the `permission-lifecycle-audit` project's ([[asset-set]] project kind) `STATE.md` -- as of v1.3.0 it no longer calls the now-deleted `todo-manager.ps1` directly, and as of v1.9.0 it no longer accumulates TODO entries via the `todo-management` SKILL).
skill/permission-lifecycle/SKILL.md: | **Full logic** | 1) dot-source `lib-analysis.ps1` to get `$PL_RULE_GROWTH_THRESHOLD` (v1.4.1 = 30). 2) Compute `currentCount` with `Get-PLRuleCount` (user-wide `~/.claude/settings.json` `permissions.allow` only). 3) If `rule-log.jsonl` hasn't logged an entry today yet (compare the last entry's `date`), append one `{date, ts, count, rules[]}`. 4) Read `count` from `watermark.json` and compute `delta = currentCount - watermark`; if `delta < THRESHOLD`, stop. 5) If `delta >= THRESHOLD` -> overwrite `pending-audit.json` (`{ts, currentCount, watermark, delta, threshold}`), which the UserPromptSubmit hook reads and then asks Claude to update the `permission-lifecycle-audit` project's `STATE.md`. |
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for this session.
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` -- confirm the goal bullets are satisfied.
skill/permission-lifecycle/SKILL.md: 5. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/permission-lifecycle/archive/v1.1.0/README.md: 2. 依 SKILL.md 的「C. 稽核流程」步驟執行
skill/permission-lifecycle/archive/v1.2.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.2.1/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.1/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.3.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.3.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.6.2/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.6.2/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.6.2/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.7.0/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.7.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.7.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/synology-agent-script/README.md: - executions-audit 依 `_audit.log` 的 COMPLETE 紀錄列出 executions 目錄下可清理的 execution_id 目錄（預設只列出不改動）；加 `-Archive` 時每個候選只走 archive-move（壓縮、SHA256 驗證後才移除原件），目的 zip 已存在則 SKIP-EXISTS 不覆蓋，缺目錄或缺 `_audit.log` 時失敗關閉，動作本身不直接刪除
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/SKILL.md: whose name equals the `execution_id` of a COMPLETE record in `_audit.log`
skill/synology-agent-script/SKILL.md: - Fail-closed: a missing `-ExecutionsDir` or a missing `_audit.log` exits
skill/synology-agent-script/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-agent-script/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/synology-agent-script/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-agent-script/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-agent-script.ps1` and its actions below; this SKILL.md is the entry map, not the runtime.
skill/synology-agent-script/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/synology-git-backend/README.md:   match any files` 中止整個 publish（2026-10-02 close-check-rumi STATE.md 發布時實際踩到，當下
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 45 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop / delete-bundle / outbox-submit / outbox-drain），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.43.0（v2.43.0：取得排隊表與 NAS 鎖的階段，逾時後 30 秒內結束並印 FAIL、回 LOCK_TIMEOUT JSON；v2.42.0：持鎖 heartbeat——持鎖者每做完一步就更新 NAS 鎖的 owner 檔；owner 檔超過 600 秒沒更新（持鎖者死掉）時，下一個登記或消化要求接手鎖並消化 pending 列，剛更新過的持鎖者不被接手；卡住後鎖已被接手的持鎖者在下一個改動 NAS 的步驟前檢查鎖仍是自己的，不是就立刻停手、回 `FAILED` `LOCK_LOST`、不開始新步驟、不放別人的鎖；檢查結束到該步驟結束之間不保證與新持鎖者不重疊（單一步驟限制），測試 `tests/lock-holder-heartbeat.tests.ps1`；v2.41.0：持鎖者消化（lock holder drains），不再有專職 drainer：`outbox-submit` 登記後只試一次 NAS 鎖、不等待，拿到鎖就消化（含自己的列），他人持鎖就立即結束、不報 LOCK_TIMEOUT、列留 pending；`outbox-drain` 在持鎖期間消化到沒有 pending 才放鎖，放鎖後再查一次、仍有 pending 就再試鎖一次，測試 `tests/outbox-lock-holder-drains.tests.ps1`、`tests/outbox-submit-drains.tests.ps1`；v2.40.0：非同步發布 outbox，`outbox-submit` 登記需求立即結束、`outbox-drain` 由單一 drainer 依序消化並把結果寫回各自那一列；v2.39.0：呼叫端錯誤的訊息帶範例與下一步、不新增封堵；`-LocalFile` 路徑含 `${...}` 或 `$(...)` 時，訊息加 unexpanded shell variable 提示與 `Example:`，`sync-local-clone` 缺 `-LocalRepo`／`-Commit` 與 `bundle-branch` 的 `-BranchName` 缺 `@sha` 也附 `Example:`，失敗碼與 exit code 不變；測試 `tests\guided-messages.tests.ps1`；）v2.38.0（v2.38.0：新增 `delete-bundle`，刪除 NAS `git-bundles` 下單一 .bundle 檔，需 `-ConfirmDelete`；）v2.37.0（v2.37.0：新增 `init-identity-config`，本機建立 backend 自己的身分設定檔，已存在不覆蓋；）v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-git-backend/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` -- understand the intended outcome for this session.
skill/synology-git-backend/SKILL.md: 3. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 45 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: This script always lives alongside this SKILL.md under `.claude\skills\synology-git-backend\`; resolve it relative to `$env:USERPROFILE` rather than hand-typing an absolute path -- that way it keeps working across machines and accounts, and across future relocations.
skill/synology-git-backend/SKILL.md: 5. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
REFERENCED-FILES:
commands/auto-project-run.md
commands/close-check-rumi.md
commands/git-fix.md
commands/memory-consolidate.md
commands/permissions-organize.md
project/close-check-rumi/items/README.md
project/space-install/items/README.md
project/space-install/README.md
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-1/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-2/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-1/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-2/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-1/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-2/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-3/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-4/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/README.md
project/synology-agent-script-maintain/items/README.md
project/synology-agent-script-maintain/README.md
project/todo-report/items/README.md
project/todo-report/README.md
README.md
skill/auto-project-run/README.md
skill/auto-project-run/SKILL.md
skill/close-check-rumi-scan/README.md
skill/close-check-rumi-scan/SKILL.md
skill/git-fix/SKILL.md
skill/permission-lifecycle/archive/v1.1.0/README.md
skill/permission-lifecycle/archive/v1.2.0/README.md
skill/permission-lifecycle/archive/v1.2.1/README.md
skill/permission-lifecycle/archive/v1.3.0/README.md
skill/permission-lifecycle/archive/v1.6.2/README.md
skill/permission-lifecycle/archive/v1.7.0/README.md
skill/permission-lifecycle/README.md
skill/permission-lifecycle/SKILL.md
skill/synology-agent-script/README.md
skill/synology-agent-script/SKILL.md
skill/synology-git-backend/README.md
skill/synology-git-backend/SKILL.md
CHECK-REFERENCES: exit=0 paths=52 files=58
```
exit=0

Label: self-tests-round2-ascii
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/User/.claude/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/User/.claude/agent-space-rumi/skill/auto-project-run
```text
GREEN self-test-b4.ps1
GREEN self-test-b5.ps1
GREEN self-test-b6.ps1
GREEN self-test-b7.ps1
SELF-TESTS: run=4 green=4 red=0
SELF-TESTS-EXIT: 0
```
exit=0

Label: ascii-scan-and-refs-test
Recorded command: python.exe -I -c import glob,sys;p=glob.glob(r'C:/Users/User/.claude/agent-space-rumi/skill/auto-project-run/tests/**/*',recursive=True);bad=[f for f in p if f.endswith(('.ps1','.py')) and any(b>127 for b in open(f,'rb').read())];print('NON-ASCII FILES:',bad);sys.exit(1 if bad else 0)
```text
NON-ASCII FILES: []
```
exit=0

Label: self-tests-round2-readme-trim
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/User/.claude/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/User/.claude/agent-space-rumi/skill/auto-project-run
```text
GREEN self-test-b4.ps1
GREEN self-test-b5.ps1
GREEN self-test-b6.ps1
GREEN self-test-b7.ps1
SELF-TESTS: run=4 green=4 red=0
SELF-TESTS-EXIT: 0
```
exit=0




## Final check log

### Final check round 1

```text
qa-1 | yes | evidence: item.md 使用者原話段與對應表 9 列（item.md 37-47 行，每句都對到 C1–C4 或標為範圍外並寫了理由）；README bullet 1（README.md:7）涵蓋 C1/C2，bullet 2 涵蓋 C3；使用者原話已追加到 skill/auto-project-run/USER-PROMPT.md（2026-12-16 段）；C1–C4 逐條確認記在對應表「使用者確認原話」欄（item.md 30-35 行「確認」）和舊版 item 檔的 State Tracker（items/todo-auto-project-run-pick-one-item-no-run-flag-20261216.md 51-52 行）。 | deviation:
qa-2 | yes | evidence: item.md 57-58 行 branch 表（asset-docs、command-cleanup 皆 COMPLETE）；item 的 _audit.log 有 exec-20261216-apr-asset-docs COMPLETE 與 exec-20261216-apr-command-cleanup COMPLETE 兩行；C:/Users/User/.claude/executions/_audit.log 有逐字相同的兩行（2026-12-16T11:04:19Z、2026-12-17T02:06:26Z）。 | deviation:
qa-3 | no | evidence: skill/auto-project-run/tests/self/self-test-b4.ps1:1, self-test-b5.ps1, self-test-b6.ps1 and self-test-b7.ps1 start with a UTF-8 BOM and contain CJK literals; asset-set SKILL.md:239 requires every script under script/, hooks/ and tests/ to be pure ASCII | deviation: the asset-set rule at SKILL.md:239 no longer holds for the four new self-tests; not a baseline RED
qa-4 | yes | evidence: git diff da7f743c..HEAD over the paths in changed.txt; all product changes fall inside C1-C4 | deviation:
qa-5 | no | evidence: project/space-install/STATE.md:37 linked to the old single file items/todo-auto-project-run-pick-one-item-no-run-flag-20261216.md while the item is the folder items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/ | deviation: the STATE row link was stale (fixed afterwards in commit 1c67b5e0)
qa-6 | yes | evidence: git diff --stat da7f743c HEAD: 877 lines deleted, only tests/self/self-test-b4..b7.ps1 added, each matching one README bullet (README.md:7-10); item Session Log SELF-TESTS: run=4 green=4 red=0. | deviation:
qa-7 | yes | evidence: commands/auto-project-run.md:8,:10,:25,:29-:34,:49,:53; grep for --run, review-N, run-N exit 1; USER-PROMPT.md:346-357. | deviation:
qa-8 | yes | evidence: find skill/auto-project-run -type f lists no script/ or hooks/; hooks-to-ensure.json has only permission-lifecycle hooks; commands/auto-project-run.md:38,:40 route to /project-run; item Session Log ensure-hooks-check exit=0. | deviation:
qa-9 | yes | evidence: no archive_item.py / check_archive_prefixes.py in the asset; both are in skills/project-run/script/; project-run SKILL.md:102,:107; USER-PROMPT.md 2026-11-02 quote; self-test-b6.ps1. | deviation:
qa-10 | yes | evidence: tests/command_refs_test.py (6 tests), 4 self-tests = 4 README bullets, self-test-b7.ps1 checks the equality; item Session Log self-tests SELF-TESTS: run=4 green=4 red=0, SELF-TESTS-EXIT: 0. | deviation:
```

Verdict: CONTINUE (round 1, no on qa-3,qa-5)
Script output (exit 1): CONTINUE: round 1, no on qa-3,qa-5; redo only the branches owning the no questions, then a new fresh agent reruns the whole final check and its lines are recorded here

### Final check round 2

```text
qa-1 | no | evidence: item.md:20-24 (開跑前確認只記三個設計點), item.md:30-35 (C1-C4 的「使用者確認原話」欄每列只寫「確認」), item.md:65, README.md:10 at HEAD | deviation: record-gap: 沒有逐條確認 C1-C4 的使用者開跑前原話，欄位只有手寫的「確認」。README.md:10 的「tests/self/ 的自測個數等於本 README 的目標 bullet 個數」是這次新增或改寫的條文，不在 C1-C4 任何一條內容中，也沒有對應的使用者原話。
qa-2 | yes | evidence: item.md:57-58 branch 表 asset-docs 與 command-cleanup 都是 COMPLETE；_audit.log 有 2026-12-16T11:04:19Z exec-20261216-apr-asset-docs COMPLETE 與 2026-12-17T02:06:26Z exec-20261216-apr-command-cleanup COMPLETE；C:/Users/User/.claude/executions/_audit.log:409-410 逐字相同 | deviation:
qa-3 | yes | evidence: self-test-b4..b7.ps1 and tests/command_refs_test.py each have 0 non-ASCII bytes (commit 2e44408e); item.md Session Log self-tests-round2-ascii SELF-TESTS: run=4 green=4 red=0, SELF-TESTS-EXIT: 0; check-references exit=0; README.md:7-10 4 bullets and tests/self/ 4 self-tests | deviation:
qa-4 | yes | evidence: git diff da7f743c HEAD over changed.txt; commands/auto-project-run.md C1/C2; README/SKILL/USER-PROMPT, deleted script/hook/tests, new self-test-b4..b7 are C3 (item.md:34); hooks-to-ensure.json removes only the auto-project-run-stop-guard entry (C3) | deviation:
qa-5 | yes | evidence: git show HEAD:project/space-install/STATE.md line 37 links items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/item.md then pending; folder and item.md exist at HEAD; old single file gone at HEAD; commit 1c67b5e0 | deviation:
qa-6 | yes | evidence: git diff --stat da7f743c HEAD over changed.txt: 880 deletions and 616 insertions; the only added mechanisms are self-test-b4..b7.ps1, each locking one README bullet (README.md:7-10); item.md:481-488 SELF-TESTS: run=4 green=4 red=0, SELF-TESTS-EXIT: 0; item.md:491-496 NON-ASCII FILES: [] | deviation:
qa-7 | yes | evidence: commands/auto-project-run.md:25, :29-34, :38, :49, :53; grep -nE -- '--run|review|run-[0-9]' exit=1 | deviation:
qa-8 | yes | evidence: git ls-files skill/auto-project-run lists no script/ or hooks/; hooks-to-ensure.json holds only the three permission-lifecycle hooks; commands/auto-project-run.md:38,:40,:46; item.md:239-246 ensure-hooks.ps1 -Check exit=0; settings.json has 0 matches for auto-run-guard | deviation:
qa-9 | yes | evidence: git ls-files skill/auto-project-run has no archive_item.py or check_archive_prefixes.py; both in skills/project-run/script/; project-run SKILL.md:102,:107; USER-PROMPT.md:211-223 | deviation:
qa-10 | yes | evidence: python.exe -I tests/command_refs_test.py Ran 6 tests OK (command_refs_test.py:28-55); tests/self/ has 4 self-tests and README.md has 4 bullets; item.md:480-488 SELF-TESTS: run=4 green=4 red=0, SELF-TESTS-EXIT: 0 | deviation:
```

Verdict: CONTINUE (round 2, no on qa-1; record gaps (fill them in yourself): qa-1)
Script output (exit 1): CONTINUE: round 2, no on qa-1; record gaps (fill them in yourself): qa-1; redo only the branches owning the no questions, then a new fresh agent reruns the whole final check and its lines are recorded here

### Final check round 3

```text
qa-1 | yes | evidence: item.md:20-24 and :30-35 at HEAD plus pre-run commit b6476d8e; 9-row correspondence table item.md:39-49; b6476d8e State Tracker line 52 records C1-C4 confirmed (AskUserQuestion answer 確認); USER-PROMPT.md 2026-12-16 section; README.md:7-10 covers C1-C4; the unconfirmed test-count clause is gone (commit 78934989) | deviation:
qa-2 | yes | evidence: item.md:57-60 both branches COMPLETE; item _audit.log lines 1-2 asset-docs and command-cleanup COMPLETE; C:/Users/User/.claude/executions/_audit.log:409-410 identical | deviation:
qa-3 | no | evidence: HEAD was 61212f1c because the clone was reset to origin/master mid-review (git reflog HEAD@{2} branch: Reset to origin/master); at that HEAD tests/command_refs_test.py and self-test-b4..b7.ps1 have non-ASCII bytes; asset-set SKILL.md:238-239 requires pure ASCII under tests/ | deviation: the ASCII fix commit 2e44408e was not in HEAD (only on backup/pre-sync-20261217-104158-commits2); item.md at HEAD had no self-tests-round2-ascii record
qa-4 | no | evidence: git show HEAD:skill/auto-project-run/README.md line 10 still ends with the test-count clause that is in none of C1-C4; commit 78934989 removed it but was not in HEAD | deviation: the clause is a change outside the C1-C4 scope at that HEAD
qa-5 | yes | evidence: git show HEAD:project/space-install/STATE.md line 37 links items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/item.md with status pending; git ls-tree HEAD shows only the folder and the old single file is gone; commit 1c67b5e0 | deviation:
qa-6 | yes | evidence: git diff da7f743c..HEAD over changed.txt deletes 877 lines and adds 157; the only added mechanisms are tests/self/self-test-b4..b7.ps1 one per README bullet (asset-set SKILL.md:217); item.md Session Log SELF-TESTS: run=4 green=4 red=0, SELF-TESTS-EXIT: 0, CHECK-REFERENCES: exit=0 paths=15 files=24 | deviation:
qa-7 | yes | evidence: commands/auto-project-run.md at HEAD:8, :25, :27-:34, :49, :53; git grep -nE -- '--run|review-[0-9]|run-[0-9]' exit 1; USER-PROMPT.md:346-359 | deviation:
qa-8 | yes | evidence: git ls-tree -r --name-only HEAD skill/auto-project-run lists no script/ or hooks/; hooks-to-ensure.json at HEAD has three permission-lifecycle ids; commands/auto-project-run.md:38,:40,:46; item.md Session Log ensure-hooks-check exit=0 | deviation:
qa-9 | yes | evidence: HEAD file list has no archive_item.py or check_archive_prefixes.py; both exist in skills/project-run/script/; project-run SKILL.md:102,:107; USER-PROMPT.md:211-222; self-test-b6.ps1:11-13 | deviation:
qa-10 | yes | evidence: tests/command_refs_test.py:28-64 has 6 tests; self-test-b7.ps1:10-12 runs it; item.md Session Log self-tests-round2-readme-trim SELF-TESTS: run=4 green=4 red=0, SELF-TESTS-EXIT: 0 | deviation:
```

Verdict: CYCLE-END (round 3, no on qa-3,qa-4; (a) the no count (2) is not lower than the previous round's (0); (c) qa-3,qa-4 was yes and is now no)
Script output (exit 4): CYCLE-END: round 3, no on qa-3,qa-4; (a) the no count (2) is not lower than the previous round's (0); (c) qa-3,qa-4 was yes and is now no; this cycle has ended (SPEC section 5)
NEXT: write a non-empty '## Handoff record' section in the item (each round's result and reason, one 'Tried: <approach>' line per approach tried, the suggested next step); then a new agent runs record-gate-round.ps1 -Approach <an approach not tried yet>, redoes the branches owning the no questions and reruns the whole final check; do not judge this rule not applicable

Takeover cycle 1 started. Approach: publish first then reviewers read only the published commit hash through git show so a later clone reset cannot change what is reviewed

## Handoff record

- Round 1: no on qa-3 (non-ASCII in tests), qa-5 (STATE link to old single file); both fixed in commits 2e44408e and 1c67b5e0.
- Round 2: no on qa-1 (README test-count clause had no user confirmation); fixed by removing it (78934989) and recording the C1-C4 confirmation words (66433ec6).
- Round 3: no on qa-3, qa-4; cause: another session ran "Reset to origin/master" on the local clone during the review, so the reviewer read a HEAD (61212f1c) without my four unpublished commits. The product was restored by commit 3e7125ee (same content as 61e19a4a..66433ec6, from backup/pre-sync-20261217-104158-commits2) and published as bb063493. That publish also uploaded one staged file of the other session (project/synology-agent-script-maintain/items/todo-sgb-queue-sheet-write-hangs-no-timeout-20261215/item.md, 14 lines); it is theirs and was not edited by this run.
- Tried: reviewers read the local clone HEAD while unpublished commits sat only in the local clone
- Suggested next step: publish first, then give each reviewer the published commit hash and have it read files only through git show at that hash (git -C <clone> show <hash>:<path>), so a later reset of the clone cannot change what is reviewed; then rerun the whole final check.
