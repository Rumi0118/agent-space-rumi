# permission-lifecycle test-layout 紅：skill 根目錄殘留 2026-09-30 的 jsonl 資料檔

## 觀察（2026-11-16）

- 這次修改 hook 提醒文字與 `ensure-hooks.ps1`（agent-space-rumi `badd4a2b`）後跑 `skill/permission-lifecycle/tests/self/run-all.ps1`，只有 `test-layout.ps1` 不過：
  - `FAIL: no data file execution-log.jsonl at skill root`
  - `FAIL: no data file deny-log.jsonl at skill root`
- 這兩個檔在本機 clone `agent-space-rumi/skill/permission-lifecycle/` 根目錄，時間都是 2026-09-30 15:05。已被 `.gitignore` 第 5 行忽略，所以 git status 看不到，只有這台電腦有。
- `execution-log.jsonl` 的內容是 `git reset --hard HEAD`、`git clean -f`、`git push --force origin master` 這類測試用的危險指令。推測是當時某個 self-test 或 hook 把 data dir 解析成 skill 目錄，寫錯了位置。執行資料應該寫在 `~/.claude/hooks/permission-lifecycle/`（test-layout 第 1 行的 criterion 2 [single-copy]）。
- 這次的改動之前就是紅的，不是本次造成。

## 待處理

1. 先把兩個檔搬到 data dir 的 archive（有疑慮就搬移，不刪除），讓 test-layout 轉綠。
2. 機制面：查出 9/30 是哪個 self-test 或 hook 把資料寫到 skill 根目錄。修正 data dir 的解析方式，讓測試一定寫到暫存目錄，避免再次發生。另外評估在 `ensure-hooks.ps1 -Check`／`/space-verify` 加上這類殘留檔的檢查，這樣其他電腦也能發現。
3. 其他電腦也可能有同樣的殘留，各自跑 test-layout 確認。

## Contract

目標：skill 根目錄 `skill/permission-lifecycle/`（agent-space-rumi 本機 clone）不再有殘留的 `execution-log.jsonl`、`deny-log.jsonl`，兩檔搬到 data dir 的 archive 不刪除，`test-layout` 轉綠；查明 9/30 寫錯位置的原因並確認現行程式碼已不會再發生；評估新增殘留檔檢查的必要性；其他電腦的確認另開 item 追蹤。

必須存在的成果：data dir archive 內的兩個搬移後檔案、item 內的 `## Root cause` 與 `## Evaluation` 兩段、另開的 todo item 與其 `STATE.md` 列。

驗收標準：

1. 檔案檢查：`skill/permission-lifecycle/execution-log.jsonl` 與 `skill/permission-lifecycle/deny-log.jsonl` 都不存在於 skill 根目錄（Test-Path 皆為 False）。
2. 檔案檢查：`~/.claude/hooks/permission-lifecycle/archive/` 內存在這兩個檔名的檔案（可含時間戳前綴），其 sha256 與 item 的 `## Stray file record` 段在搬移前記下的 sha256 相同，證明是搬移而非刪除或改寫。
3. `skill/permission-lifecycle/tests/self/test-layout.ps1` 結束碼為 0（結果為 GREEN）。
4. `skill/permission-lifecycle/tests/self/run-all.ps1` 結束碼為 0（結果為 GREEN）。
5. 判斷題：item 的 `## Root cause` 段指出是哪一段程式碼（含 commit hash）在 9/30 把資料寫到 skill 根目錄，並附證據；看 `## Root cause` 段，有指名程式碼與 commit 及證據即為是。
6. `skill/permission-lifecycle/tests/self/test-data-dir.ps1` 結束碼為 0（結果為 GREEN），證明現行 data dir 解析只認 `PL_DATA_DIR` 或 `USERPROFILE` 下的固定路徑、且跑完 CLI 後 skill 目錄無新增或變動檔案。
7. 判斷題：item 的 `## Evaluation` 段對「在 `ensure-hooks.ps1 -Check` 或 `/space-verify` 加殘留檔檢查」下了明確結論（加或不加）並寫出理由；看 `## Evaluation` 段，有結論且理由指向具體現有檢查或程式碼即為是。
8. 檔案檢查：同專案 `items/` 下存在另開的 todo item，內容為「其他電腦各自跑 test-layout 確認殘留」，且 `check-state-items-consistency.ps1 -ProjectPath <project-root>` 對它沒有 ORPHANED／DANGLING 輸出。

使用者原話對照表：

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | 先把兩個檔搬到 data dir 的 archive（有疑慮就搬移，不刪除），讓 test-layout 轉綠。 | 1 to 4 |
| 2 | 機制面：查出 9/30 是哪個 self-test 或 hook 把資料寫到 skill 根目錄。 | 5 |
| 3 | 修正 data dir 的解析方式，讓測試一定寫到暫存目錄，避免再次發生。 | 6 |
| 4 | 另外評估在 `ensure-hooks.ps1 -Check`／`/space-verify` 加上這類殘留檔的檢查，這樣其他電腦也能發現。 | 7 |
| 5 | 其他電腦也可能有同樣的殘留，各自跑 test-layout 確認。 | 8 |

## Stray file record

搬移前（2026-11-16）記下的 sha256，來源 `skill/permission-lifecycle/`（agent-space-rumi 本機 clone）：

| file | bytes | mtime | sha256 |
|---|---|---|---|
| execution-log.jsonl | 225 | 2026-09-30 15:05 | b9586dcf7650e04176254b8e94b7614c2147409af99c547e3782556f2e2d9eb9 |
| deny-log.jsonl | 484 | 2026-09-30 15:05 | e1e444910f72b4edde464c1985857189ce4be9034dd789bc05a2a06b5fc93566 |

搬移目的地：`~/.claude/hooks/permission-lifecycle/archive/stray-20260930-<原檔名>`。

## Root cause

- 寫錯位置的程式碼：2026-09-30 當時 `skill/permission-lifecycle/hook-pretooluse-block.ps1` 第 26 行 `$SCRIPT_DIR = $PSScriptRoot`，資料檔路徑由腳本所在目錄推得，腳本放在 skill 根目錄，所以 `execution-log.jsonl`、`deny-log.jsonl` 寫進 skill 根目錄（`git show 6075b6a^:skill/permission-lifecycle/hook-pretooluse-block.ps1`）。
- 時間證據：兩檔 mtime 都是 2026-09-30 15:05；commit `6075b6a`（2026-09-30 15:10:12）移除 `git reset --hard`／`git clean -f`／`git push --force` 的 hard-deny 規則，而 `execution-log.jsonl`、`deny-log.jsonl` 內容正是這幾類指令，是改規則前五分鐘測試這些指令時寫下的。
- 修正 commit：`673aa4a`（2026-10-08，item-96 Execute b1-b3）把資料目錄改成只認 `PL_DATA_DIR` 或 `%USERPROFILE%\.claude\hooks\permission-lifecycle`（現行 `hooks/hook-pretooluse-block.ps1` 第 28 行），並新增 `tests/self/test-data-dir.ps1`；該測試在 run-all 內 `RESULT: PASS`（含「skill dir has no new or changed files after CLI run」），b1 的 c4 也 GREEN。

## Evaluation

結論：不在 `ensure-hooks.ps1 -Check`、`/space-verify` 加殘留檔檢查。
- 殘留檔檢查已存在：`tests/self/test-layout.ps1` 第 5 行逐一檢查 skill 根目錄不得有 `watermark.json`、`rule-log.jsonl`、`execution-log.jsonl`、`deny-log.jsonl`、`whitelist-log.jsonl`、`pending-audit.json`、`analysis-check-state.json`，各機跑 `run-all.ps1` 就會紅；這次就是它發現的。
- `ensure-hooks.ps1 -Check` 的範圍是 hook 註冊與舊程式碼副本（`REGISTERED`／`UNREGISTERED`／`SCRIPT_MISSING`／`STALE_REGISTRATION`／`STALE_CODE_COPIES`，見 `install/space-verify.md` 步驟 2），加殘留檔檢查會和 test-layout 重複。
- 成因已由 `673aa4a` 與 `test-data-dir.ps1` 排除，不會再產生新的殘留；既有殘留由另開的 todo `todo-other-machines-run-test-layout-for-stray-jsonl-20261116` 讓各機自行確認。

## 其他電腦

另開 item：`items/todo-other-machines-run-test-layout-for-stray-jsonl-20261116.md`（STATE 待辦索引表已有列；`check-state-items-consistency.ps1 -ProjectPath` 對它無 ORPHANED／DANGLING，僅有收尾前就存在的 `LEFTOVER: items/README.md`）。

## State Tracker

- 目前步驟：b1、b2 皆 COMPLETE，待關聯檢查、check-gate-ready、/gate-qa、closeout
- Branch 表：

| branch | 內容 | 狀態 | commit |
|---|---|---|---|
| b1 | 兩檔搬到 data dir archive、test-layout 轉綠 | COMPLETE（exec-20261116-stray-jsonl-b1，6 items，close-context GREEN） | 見 Session Log |
| b2 | 寫 Root cause、Evaluation、另開 todo 3 | COMPLETE（exec-20261116-stray-jsonl-b2，7 items，close-context GREEN） | 見 Session Log |

- 下一步：finalize-execute-target → check-references → check-gate-ready → gate-qa → closeout
- 阻擋：無

## Session Log

- 2026-11-16 起草 Contract（agent）。
- PROJECT-RUN-MARK: start at=2026-11-16T11:05:53+08:00

Label: baseline-run-all
Recorded command: powershell -NoProfile -File C:\Users\User/.claude/agent-space-rumi/skill/permission-lifecycle/tests/self/run-all.ps1
```text
== test-add-rule.ps1
  PASS: add-rule succeeds on settings.json without permissions
  PASS: rule written to permissions.allow
  PASS: existing keys preserved
  PASS: second add is idempotent
RESULT: PASS
== test-ascii.ps1
  PASS: run-all.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-add-rule.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-ascii.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-audit-closure.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-autoallow.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-data-dir.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-deploy.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-docs.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-force-standing-auth.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-gitignore.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-layout.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-merge-content.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-project-rules.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-rule-count.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-scratch-filter.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-segments.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-uncheckable.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: _common.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: hook-pretooluse-block.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: hook-session-start.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: hook-userpromptsubmit-analysis-check.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: analyze-execution-log.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: lib-analysis.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: lib-autoallow.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: permission-lifecycle-clean.ps1: pure ASCII (0 non-ASCII bytes)
RESULT: PASS
== test-audit-closure.ps1
  PASS: leading cd segment is stripped: uncovered segment of "cd /abs/x && foo --y" is "foo --y"
  PASS: cd + covered rest has no uncovered segment
  PASS: covered command has no uncovered segment
  PASS: exact-literal export rule covers only its segment
  PASS: python -c segment open without acceptance
  PASS: accepted pattern closes the open segment
  PASS: fully covered -> ok
  PASS: window start read from watermark ts
  PASS: window start falls back to watermark date
  PASS: window keeps only the 12 post-audit entries
  PASS: no window start -> all 20 entries
  PASS: analyze exits 0
  PASS: header prints the audit window
  PASS: pre-audit batch absent from default report
  PASS: decision list section present
  PASS: rest after the leading cd counted by stem (6x, 6 variants)
  PASS: leading cd segment never reaches the decision list
  PASS: varying python -c segments aggregate by stem (6x, 6 variants)
  PASS: decision line shows an example segment
  PASS: analyze -All includes the pre-audit batch
  PASS: accept-pattern -DryRun writes nothing
  PASS: accept-pattern writes accepted-prompts.json
  PASS: accepting the same rule twice is a no-op
  PASS: exactly one accepted pattern stored
  PASS: malformed -Rule rejected
  PASS: list-accepted shows rule and reason
  PASS: four sequential accepts give four flat patterns
  PASS: accepted-prompts.json is not nested
  PASS: duplicate detected after several accepts
  PASS: list-accepted prints one line per pattern
  PASS: accept-pattern never touches settings.json
  PASS: accepted segment absent from decision list
  PASS: six entries classed [accepted]
  PASS: Get-RulelessPatterns excludes accepted entries
  PASS: Get-RulelessPatterns honours -Since
  PASS: update-watermark writes count, date and ts
  PASS: after update-watermark the old window is closed
RESULT: PASS
== test-autoallow.ps1
  PASS: allow: echo $(date)
  PASS: allow: echo `date`
  PASS: allow: S=$(cygpath C:/x); ls $S
  PASS: allow: for n in 1 2 3; do echo $n; done
  PASS: allow: while true; do ls /tmp; done
  PASS: allow: ls "$(echo /tmp)" | wc -l
  PASS: allow: echo "x $(echo y)" && ls $HOME
  PASS: allow: git status $(echo -s)
  PASS: allow: echo $(ls $(echo /tmp))
  PASS: allow: echo $((1 + 2)) $(date)
  PASS: allow: ls /tmp 2>&1 $(date)
  PASS: allow: ls $x > /dev/null
  PASS: allow: FOO=1 ls $x
  PASS: no-allow: echo $(curl http://x)
  PASS: no-allow: echo $(whoami)
  PASS: no-allow: $cmd args
  PASS: no-allow: ${cmd} args
  PASS: no-allow: ls; $(echo rm) x
  PASS: no-allow: eval "ls $x"
  PASS: no-allow: source ./x.sh
  PASS: no-allow: . ./x.sh
  PASS: no-allow: exec ls $x
  PASS: no-allow: bash -c "ls $x"
  PASS: no-allow: sh -c 'ls'
  PASS: no-allow: powershell -NoProfile -Command "ls $x"
  PASS: no-allow: for n in 1 2; do rm $n; done
  PASS: no-allow: ls $(echo a) | xargs rm
  PASS: no-allow: echo <(whoami)
  PASS: no-allow: echo $(rm -rf /tmp/x)
  PASS: no-allow: echo "$(git reset --hard)"
  PASS: no-allow: ls $x > out.txt
  PASS: no-allow: echo $(date) >> log.txt
  PASS: no-allow: PATH=/evil ls $x
  PASS: no-allow: ls $(echo a
  PASS: no-allow: cat <<EOF
  PASS: no-allow:

  PASS: no-allow: $(date)
  PASS: no-allow:

  PASS: no-allow: EOF
  PASS: no-allow: curl http://x $(date)
  PASS: no-allow: echo -Force $(date)
  PASS: hook: covered $(...) command -> allow
  PASS: hook: uncovered $(...) command -> no decision (prompt)
  PASS: hook: hard-deny unchanged
  PASS: hook: checkable command -> hook stays silent
  PASS: hook: PowerShell tool is never auto-allowed
  PASS: autoallow-log has exactly one entry per allow
  PASS: autoallow-log entry records the command
  PASS: execution-log marks the allowed entry auto=allow
  PASS: analyze reports the auto-allow count
  PASS: hook: unreadable settings -> no allow
  PASS: hook: log not writable -> no allow
RESULT: PASS
== test-data-dir.ps1
  PASS: Get-PLDataDir honours PL_DATA_DIR
  PASS: Get-PLDataDir default under USERPROFILE
  PASS: pretooluse hook defines DATA_DIR inline
  PASS: pretooluse inline default equals Get-PLDataDir
  PASS: pretooluse inline override equals Get-PLDataDir
  PASS: 7 scripts under hooks/ and script/ (found 7)
  PASS: hook-pretooluse-block.ps1: no PSScriptRoot-derived data path
  PASS: hook-session-start.ps1: no PSScriptRoot-derived data path
  PASS: hook-userpromptsubmit-analysis-check.ps1: no PSScriptRoot-derived data path
  PASS: analyze-execution-log.ps1: no PSScriptRoot-derived data path
  PASS: lib-analysis.ps1: no PSScriptRoot-derived data path
  PASS: lib-autoallow.ps1: no PSScriptRoot-derived data path
  PASS: permission-lifecycle-clean.ps1: no PSScriptRoot-derived data path
  PASS: watermark.json written under PL_DATA_DIR
  PASS: skill dir has no new or changed files after CLI run
RESULT: PASS
== test-deploy.ps1
  PASS: SessionStart hook uses skills hooks path
  PASS: UserPromptSubmit hook uses skills hooks path
  PASS: no hook command points into the data dir
  PASS: PreToolUse hook registered via skills hooks path (space-install hooks-to-ensure)
  PASS: no code files in data dir (found 0)
RESULT: PASS
== test-docs.ps1
  PASS: SKILL.md version v1.24.0
  PASS: report template has processed-this-run count
  PASS: report template has remaining-unprocessed count
  PASS: report template drops before->after rule counts
  PASS: report template drops the changes-in-total footer
  PASS: command defines what each count includes
  PASS: remaining line carries the unprocessed log entry count by class
  PASS: counting rules define unprocessed log entries as one-off + UNCHECKABLE
  PASS: log entry count is no longer prohibited
  PASS: SKILL.md C-3 has the closed decision table
  PASS: SKILL.md documents accepted prompts and their verbs
  PASS: SKILL.md documents the audit window and -All
  PASS: SKILL.md routes missing-script cases to one standing to-do
  PASS: SKILL.md verb count is 13
  PASS: no dual-copy limitation
  PASS: no union-count statement
  PASS: no parent-derived DATA_DIR statement
  PASS: no asset-storage-path lookup for the code dir
  PASS: SKILL.md documents PL_DATA_DIR
  PASS: SKILL.md documents Get-PLRuleCount
  PASS: SKILL.md notes PreToolUse registration fact
  PASS: SKILL.md has no control characters (corrupted escapes)
  PASS: README.md has no control characters (corrupted escapes)
RESULT: PASS
== test-force-standing-auth.ps1
  PASS: standing auth passes allowed case 1
  PASS: standing auth passes allowed case 2
  PASS: standing auth passes allowed case 3
  PASS: -Force still denied without keyword, case 1
  PASS: -Force still denied without keyword, case 2
  PASS: -Force still denied without keyword, case 3
  PASS: -Force still denied without keyword, case 4
  PASS: -Force still denied without keyword, case 5
  PASS: -Force still denied without keyword, case 6
  PASS: -Force still denied without keyword, case 7
  PASS: -Force still denied without keyword, case 8
  PASS: -Force still denied without keyword, case 9
  PASS: -Force still denied without keyword, case 10
  PASS: standing-auth passes are logged to whitelist-log
  PASS: one whitelist-log entry per allowed case (3)
  PASS: SKILL.md documents the standing-auth exemption
RESULT: PASS
== test-gitignore.ps1
  PASS: .gitignore lists watermark.json
  PASS: .gitignore lists rule-log.jsonl
  PASS: .gitignore lists execution-log.jsonl
  PASS: .gitignore lists deny-log.jsonl
  PASS: .gitignore lists whitelist-log.jsonl
  PASS: .gitignore lists pending-audit.json
  PASS: .gitignore lists analysis-check-state.json
  PASS: .gitignore lists analysis-reminded-x.flag
  PASS: git check-ignore watermark.json
  PASS: git check-ignore rule-log.jsonl
  PASS: git check-ignore execution-log.jsonl
  PASS: git check-ignore deny-log.jsonl
  PASS: git check-ignore whitelist-log.jsonl
  PASS: git check-ignore pending-audit.json
  PASS: git check-ignore analysis-check-state.json
  PASS: git check-ignore analysis-reminded-x.flag
  PASS: no runtime data file is tracked
RESULT: PASS
== test-layout.ps1
  PASS: no .ps1 at skill root (found 0)
  PASS: no data file watermark.json at skill root
  PASS: no data file rule-log.jsonl at skill root
  FAIL: no data file execution-log.jsonl at skill root
  FAIL: no data file deny-log.jsonl at skill root
  PASS: no data file whitelist-log.jsonl at skill root
  PASS: no data file pending-audit.json at skill root
  PASS: no data file analysis-check-state.json at skill root
  PASS: dir hooks exists
  PASS: dir script exists
  PASS: dir tests\self exists
  PASS: code file hooks\hook-pretooluse-block.ps1 exists
  PASS: code file hooks\hook-session-start.ps1 exists
  PASS: code file hooks\hook-userpromptsubmit-analysis-check.ps1 exists
  PASS: code file script\lib-analysis.ps1 exists
  PASS: code file script\permission-lifecycle-clean.ps1 exists
  PASS: code file script\analyze-execution-log.ps1 exists
RESULT: FAIL (2)
== test-merge-content.ps1
  PASS: git clean -X whitelist present in pretooluse hook
  PASS: Get-RuleConsolidation -Rules parameter present
  PASS: clean-project-rules action present
RESULT: PASS
== test-project-rules.ps1
  PASS: effective rules include project-level rule
  PASS: corrupt or missing project file contributes nothing and does not throw
  PASS: without project file: mytool reported as ruleless
  PASS: with project file: mytool no longer ruleless
  PASS: uncovered pattern still reported
  PASS: Get-PLProjectSettingsFiles honors PL_PROJECT_SETTINGS and drops missing files
  PASS: invalid wildcard rule is skipped, later rule still matches
  PASS: invalid wildcard rule alone does not throw
  PASS: Get-AllowRules stays user-wide only
  PASS: clean script still uses user-wide Get-AllowRules
RESULT: PASS
== test-rule-count.ps1
  PASS: Get-PLRuleCount = user-wide N (40)
  PASS: update-watermark count = N
  PASS: SessionStart snapshot count = N
  PASS: no audit flag when project-level rules exist but delta is 0
  PASS: audit flag currentCount = N (project-level not added)
RESULT: PASS
== test-scratch-filter.ps1
  PASS: Get-ExecEntries drops 18 scratch entries (kept 12 of 30)
  PASS: path clusters contain no scratch path
  PASS: non-scratch commands cluster still present
  PASS: no parent key inflated by scratch entries
  PASS: ruleless patterns contain no scratch Bash cmd
  PASS: non-scratch Bash pattern still reported
RESULT: PASS
== test-segments.ps1
  PASS: cd rule alone does not cover "cd /x; foo"
  PASS: both segments covered -> covered
  PASS: && and || split
  PASS: pipe tail uncovered -> not covered
  PASS: separator inside quotes does not split
  PASS: 2>&1 is not a separator
  PASS: heredoc body is not split
  PASS: single segment unchanged
  PASS: no rules -> not covered
  PASS: unterminated quote does not throw or split
  PASS: Split-CommandSegments returns 4 segments
RESULT: PASS
== test-uncheckable.ps1
  PASS: Bash uncheckable: cd /c/x/qa7; for n in 1 2 3; do echo $n; done
  PASS: PowerShell uncheckable: cd /c/x/qa7; for n in 1 2 3; do echo $n; done
  PASS: Bash uncheckable: grep -c $'\r' file
  PASS: PowerShell uncheckable: grep -c $'\r' file
  PASS: Bash uncheckable: echo $(date)
  PASS: PowerShell uncheckable: echo $(date)
  PASS: Bash uncheckable: echo `date`
  PASS: PowerShell uncheckable: echo `date`
  PASS: Bash uncheckable: echo "value is $foo"
  PASS: PowerShell uncheckable: echo "value is $foo"
  PASS: Bash uncheckable: while true; do sleep 1; done
  PASS: PowerShell uncheckable: while true; do sleep 1; done
  PASS: Bash uncheckable: cd /abs/path && git status
  PASS: PowerShell uncheckable: cd /abs/path && git status
  PASS: Bash uncheckable: cd /c/x; git log --oneline
  PASS: PowerShell uncheckable: cd /c/x; git log --oneline
  PASS: Bash uncheckable: echo $?
  PASS: PowerShell uncheckable: echo $?
  PASS: cd + git reason is cd-git
  PASS: Bash checkable: git status
  PASS: Bash checkable: grep -P '\r' file
  PASS: Bash checkable: grep '$foo' file
  PASS: Bash checkable: git -C /abs/path log
  PASS: Bash checkable: cd /c/some/dir; ls
  PASS: Bash checkable: cd /abs/path && mytool --run
  PASS: Bash checkable: ls; git status
  PASS: Bash checkable: cd /abs/path
  PASS: Bash checkable: powershell -NoProfile -File C:\x\y.ps1 arg
  PASS: strip "cd X;"
  PASS: strip quoted "cd X &&"
  PASS: bare cd unchanged
  PASS: non-leading cd unchanged
  PASS: PowerShell checkable: Get-ChildItem
  PASS: Edit entries are never uncheckable
  PASS: empty cmd is not uncheckable
  PASS: missing cmd is not uncheckable
  PASS: uncheckable entry count is 7 (expected 7)
  PASS: cd-git entries absent from Get-RulelessPatterns
  PASS: ordinary pattern still in Get-RulelessPatterns
  PASS: no Bash(cd ...) wildcard suggestion
  PASS: analyze exits 0
  PASS: class summary shows 7 uncheckable
  PASS: class counts sum to total (34 of 34)
  PASS: category cd-git listed
  PASS: no cd-prefix category any more
  PASS: cd-prefixed entries reach the decision list as their rest segment
  PASS: no cd segment in the decision list
  PASS: class counts unchanged with -TopN 1
  PASS: analyze exits 0 on empty log
  PASS: analyze exits 0 on missing log
RESULT: PASS
ALL: 1 test file(s) FAILED
```
exit=1


## Contract ready output

GREEN: Contract is ready (8 acceptance criteria, 5 correspondence rows)
exit=0

## Contract review log

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: C:\ClaudeCode\work-pr\item.md mapping table maps all user sentences to criteria 1-4, 5, 6, 7 and 8; sentence 3 backed by tests/self/test-data-dir.ps1 | deviation:
contract-review-2 | yes | evidence: item.md criteria 1-4, 6 and 8 are Test-Path, exit code or script result; criterion 2 compares sha256 against the item's Stray file record; criteria 5 and 7 are judgment criteria pointing to a named item section | deviation:
contract-review-3 | yes | evidence: item.md criterion 5 (Root cause section) and criterion 7 (Evaluation section) say where to look and what counts as yes | deviation:
```

Verdict: PASS (round 1, all three questions yes)
Script output (exit 0): PASS: round 1, all three questions yes; the Contract is fixed for the run
Contract hash at PASS: 861d2f5feed35a1a

- 2026-11-16 b1 COMPLETE：兩檔以 mv 搬到 `~/.claude/hooks/permission-lifecycle/archive/stray-20260930-execution-log.jsonl`、`stray-20260930-deny-log.jsonl`；c1-c6 各有 RED 再 GREEN（輸出在 `C:\ClaudeCode\work-pr\checks\out\*.red.txt` / `*.green.txt`），close-context 輸出：`GREEN: close-context: exec-20261116-stray-jsonl-b1 COMPLETE (6 items recorded)`；audit：`2026-11-16T03:18:58Z	exec-20261116-stray-jsonl-b1	COMPLETE	items=6	user_prompt_hash=586b0e18`。
- 2026-11-16 b2 COMPLETE：Root cause、Evaluation、其他電腦三段與另開 todo 已 publish；d5-d11 各有 RED（暫時破壞後還原，雜湊比對一致）再 GREEN，close-context 輸出：`GREEN: close-context: exec-20261116-stray-jsonl-b2 COMPLETE (7 items recorded)`；audit：`2026-11-16T03:30:26Z	exec-20261116-stray-jsonl-b2	COMPLETE	items=7	user_prompt_hash=586b0e18`。
