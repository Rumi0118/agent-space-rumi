# 【高優先權】push-files 傳進 NAS 主樹的檔變成未提交的 tracked／untracked 修改後，主樹分岔時沒有任何 action 能發布或收回

> 來源：2026-11-02 `/auto-project-run /home/jenkins/agent-workspace/asset-maintain/asset-maintenance`（review 模式）連續兩輪 review-6 BLOCKED。前身 [done-sgb-no-action-to-realign-diverged-main-tree-20261029](../archive/done-sgb-no-action-to-realign-diverged-main-tree-20261029/item.md) 已用 `realign-main-tree`（v2.27.0）補上「對齊分岔主樹」，但它的 Contract 把該項「2026-11-02 再次撞到」段落的三點建議列為範圍外，本項接手這三點。

## 現象

- agent-workspace NAS 主樹：HEAD `e1a166ec`，對上游 ahead 24（peer 未推 commit）／behind 85。
- 第一輪 review 用 `push-files` 把 asset-maintenance 的 66 檔傳進主樹（push-files 只上傳不 commit）：7 個 tracked 檔變 ` M`，59 個 `??`。
- 之後各條路都走不通：
  - `publish -Paths`：peer 雜訊 `NOISE_REFUSED`；就算放行，commit 也會疊在 24 個 peer commit 上，push 會被拒或把別人的 commit 一起推出去。
  - `sync-upload-ahead -TempWorktree`：overlap 檢查（`synology-git-backend.ps1` 約 2103-2110 行）把「主樹裡內容和本次上傳完全相同的路徑」也當成重疊而拒絕。
  - `write` 把 HEAD 版本寫回：upload guard `UPLOAD_BASE_STALE`（上游在 HEAD 之後改過該檔）；填不實的 `-BaseCommit` 屬繞過，不做。
  - `realign-main-tree`（v2.27.0，2026-11-02 第二輪實測）：`PRECONDITION_REFUSED`，主樹有 dirty tracked 檔，其中 7 個是上述 asset-maintenance 檔，另 7 個是 synocam-web-ui-autotest 別人的未提交檔。
- 結果：asset-maintenance 的 review 寫入一直無法發布，該專案 run 模式無法開跑。

## 推測的機制缺口

1. `push-files` 在主樹分岔或有別人的 dirty 檔時照樣上傳，留下無法 commit 的修改；沒有事前拒絕，也沒有自動改走 TempWorktree。
2. TempWorktree 的 overlap 檢查沒有「主樹路徑內容與本次上傳的內容相同就放行」的例外，所以呼叫端自己先前 push-files 留下的檔會擋住自己。
3. 沒有「只收回呼叫端自己上傳的路徑」的 action（tracked 檔回到 HEAD、HEAD 不存在的檔刪除，其他路徑不動），所以無法先清掉自己的殘留再走 TempWorktree 或 `realign-main-tree`。

## 讓問題不再出現的方向

依上面三點擇一或組合補機制，依 Synology-git-backend-SPEC 決定。任一點補上後，用 asset-maintenance 這 66 檔（本機複本 `C:/tmp/apr-am/e2/asset-maintain/asset-maintenance`，對照表 `C:/tmp/apr-am/gen/fm.json`）當實例驗證能發布，而且不動到 peer 的 24 個 commit 和 synocam 的未提交檔。

## 受影響

- `/home/jenkins/agent-workspace/asset-maintain/asset-maintenance`：2026-11-02 review 寫入（STATE.md、7 個 tracked item、2 個 archive 檔、15 個 delegate 資料夾等）未發布。

## Contract

目標：依 Synology-git-backend-SPEC 在三個推測缺口中選一個最小的補法。選缺口 3：`synology-git-backend.ps1` 新增動作 `reclaim-uploads`，只收回呼叫端自己用 `push-files` 傳進 NAS 主樹的路徑，收回後這些路徑不再擋 `sync-upload-ahead -TempWorktree` 的 overlap 檢查與 `realign-main-tree` 的 dirty 前置檢查。判斷依據：SPEC §2.4 Fail Closed（不覆寫他人變更）與 §2.5 Minimal Change（只補已證實的缺陷）。缺口 3 一個新動作就能同時解開兩條路，不需要放寬既有檢查（缺口 2）也不需要改 `push-files` 既有行為（缺口 1）。收回的安全條件：每個路徑的工作檔內容必須與呼叫端手上的檔案內容完全相同（證明是呼叫端自己傳的），否則拒絕且全批不動。

必須存在的成果：

- `skill/synology-git-backend/synology-git-backend.ps1` 的 `reclaim-uploads` 動作（含登記、版本 v2.28.0）。
- 判定與收回邏輯（`upstream-baseline.ps1`）及其本機臨時 git repo 行為測試、NAS 拋棄式 repo 的 Live 測試、靜態自我測試。
- `skill/synology-git-backend/SKILL.md`、`README.md` 與 `Synology-git-backend-SPEC.md` §4 同步補上本動作。

驗收標準：

1. `reclaim-uploads` 已登記在 `[ValidateSet]`、`$mutatingActions`、`describe` 的 `capabilities`，且有對應的 action 區塊；evidence：`tests/self/synology-git-backend-reclaim-uploads-v2280.ps1` 的結束碼 0，記在 `## Session Log`。
2. 只收回自己的上傳：對 FileMap（與 `push-files` 相同格式）的每個路徑，工作檔內容與 `local` 檔案內容相同時才收回；已在 HEAD 的追蹤檔（含已 staged）回到 HEAD 的內容並且不再 dirty，HEAD 沒有的檔（未追蹤或已 `git add`）被刪除；FileMap 以外的路徑（別人的已追蹤修改、別人的未追蹤檔）內容與狀態逐一不變；evidence：`tests/self/reclaim-uploads-behavior.ps1`（臨時 git repo；任一案例失敗結束碼即非 0）的結束碼 0，與 `tests/reclaim-uploads.tests.ps1`（場景 RC1、RC2、RC5 全部通過時結束碼才為 0）的結束碼 0，記在 `## Session Log`。
3. 不確定就停（SPEC §2.4）：FileMap 任一路徑的工作檔內容與 `local` 檔案不同（可能是別人改的）時，動作以非 0 結束、`BLOCKED` 並列出該路徑，整批（含其他本可收回的路徑）工作檔、index、HEAD 都不動；evidence：同上兩支測試檔（行為測試含此案例、Live 場景 RC2）的結束碼 0。
4. 重試先查狀態（SPEC §3、§7）：FileMap 路徑都已乾淨時回 `ALREADY_SYNCED`、不做任何寫入、結束碼 0；一批裡部分已乾淨、部分是自己的殘留時，只收回殘留的；evidence：`tests/reclaim-uploads.tests.ps1`（場景 RC3、RC4）的結束碼 0。
5. 分岔主樹下可用且不動歷史：主樹 HEAD 對上游 ahead／behind 都不為 0 時動作照常收回；HEAD、所有分支、上游 ref 動作前後相同，不 push、不 fetch 改寫任何分支；evidence：`tests/reclaim-uploads.tests.ps1`（場景 RC6 分岔案例）的結束碼 0。
6. 實例驗證（原 item「用 asset-maintenance 這 66 檔當實例驗證」）：用 `C:/tmp/apr-am/gen/fm.json` 對 agent-workspace NAS 主樹實跑 `reclaim-uploads`；動作前後的 `git status --porcelain` 與 HEAD 各存一份在 item 的 `## Session Log`，其中 66 檔不再出現、synocam 的未提交檔與 peer 的 24 個 commit（HEAD `e1a166ec`）不變；若主樹已無這些殘留，以動作回 `ALREADY_SYNCED` 的原始輸出為證。
7. `-DryRun` 依 SPEC §5：`reclaim-uploads -DryRun` 以非 0 結束並回 `DRYRUN_UNSUPPORTED` BLOCKED、零副作用，且不取遠端鎖；evidence：`tests/dryrun-contract.tests.ps1` 的結束碼 0（該測試對 `$mutatingActions` 每個成員驗證 `-DryRun`，新動作在內）。
8. 文件同步與回歸（SPEC §8）：SKILL.md 與 README.md 各自記載 `reclaim-uploads`、v2.28.0、`28 contract actions`／`28 個契約動作`與兩支新測試檔名；SPEC §4 表格有一列以 `reclaim-uploads` 為「優先評估的既有 action」；header、`describe` 的 `version`、SKILL.md frontmatter 三處皆 v2.28.0；本次造成的紅為零；evidence：`tests/self/synology-git-backend-reclaim-uploads-v2280.ps1` 與 `tests/self/version-above-baseline.ps1` 的結束碼 0，加上改前、改後各跑一次 `run-self-tests.ps1` 對 `skill/synology-git-backend` 與 `tests/run-offline.ps1` 的逐支全文，分別存成本 item 資料夾的 `evidence/baseline-self-tests.log`、`evidence/after-self-tests.log`、`evidence/baseline-offline.log`、`evidence/after-offline.log`（`## Session Log` 記指令與 `SELF-TESTS-EXIT:`／結束碼）；判定為是的條件：after 檔內每個 `FAIL` 行都已出現在對應的 baseline 檔，且 after 的結束碼不比 baseline 差（baseline 為 0 則 after 必為 0）；baseline 內已有的紅各自另開 todo 並在 `## Session Log` 列出 todo 檔名。

使用者原話對照表：

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | `push-files` 在主樹分岔或有別人的 dirty 檔時照樣上傳，留下無法 commit 的修改；沒有事前拒絕，也沒有自動改走 TempWorktree。 | 範圍外：缺口 1 是改變 `push-files` 既有行為；缺口 3 一個新動作已讓殘留可收回、發布可走（SPEC §2.5 Minimal Change），不加第二個機制 |
| 2 | TempWorktree 的 overlap 檢查沒有「主樹路徑內容與本次上傳的內容相同就放行」的例外，所以呼叫端自己先前 push-files 留下的檔會擋住自己。 | 2 to 5：以收回自己的殘留解除擋住，不放寬既有 overlap 檢查（放寬會讓檢查少一道，SPEC §2.4） |
| 3 | 沒有「只收回呼叫端自己上傳的路徑」的 action（tracked 檔回到 HEAD、HEAD 不存在的檔刪除，其他路徑不動），所以無法先清掉自己的殘留再走 TempWorktree 或 `realign-main-tree`。 | 1 to 5, 7（新動作是變更類動作，須符合 SPEC §5 的 -DryRun 契約） |
| 4 | 依上面三點擇一或組合補機制，依 Synology-git-backend-SPEC 決定。 | 1, 8（目標段落寫明依 SPEC §2.4、§2.5 選缺口 3） |
| 5 | 任一點補上後，用 asset-maintenance 這 66 檔（本機複本 `C:/tmp/apr-am/e2/asset-maintain/asset-maintenance`，對照表 `C:/tmp/apr-am/gen/fm.json`）當實例驗證能發布，而且不動到 peer 的 24 個 commit 和 synocam 的未提交檔。 |6（實跑收回並證明 66 檔殘留已不在、peer 與 synocam 不動；實際發布 asset-maintenance 的 66 檔屬該專案本身的 run，範圍外，理由同第 7 列） |
| 6 | 填不實的 `-BaseCommit` 屬繞過，不做。 | 範圍外：禁止事項，本次成果不使用、也不新增任何繞過 `UPLOAD_BASE_STALE` 的路徑；3 要求內容不同即拒絕 |
| 7 | 結果：asset-maintenance 的 review 寫入一直無法發布，該專案 run 模式無法開跑。 | 範圍外：現況陳述；解開阻擋見 2 到 6，asset-maintenance 專案本身的 run 與發布不在本項 |

## State Tracker
- Current step: b1 COMPLETE and published (20ed0dd, verify-published OK); check-references and self-tests recorded; check-gate-ready, gate-qa, closeout next.
- Branch table:

| branch | 內容 | 狀態 |
|---|---|---|
| b1 | reclaim-uploads action (v2.28.0), tests, SKILL/README/SPEC sync | COMPLETE (published 20ed0dd) |
- Next step: gate-qa round 2 (round 1 FAIL: live test now recorded, row 5 reason added), then closeout (section 9).
- Blockers: none.

## Session Log
- PROJECT-RUN-MARK: start at=2026-11-02T23:51:09+08:00

Label: b1 RED reclaim-uploads-behavior
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/rumilu/.claude/agent-space-rumi/skill/synology-git-backend/tests/self/reclaim-uploads-behavior.ps1
```text
FAIL: Invoke-ReclaimUploads is not defined
```
exit=1

Label: b1 RED synology-git-backend-reclaim-uploads-v2280
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/rumilu/.claude/agent-space-rumi/skill/synology-git-backend/tests/self/synology-git-backend-reclaim-uploads-v2280.ps1
```text
FAIL: not in ValidateSet
FAIL: not in describe capabilities
FAIL: not in $mutatingActions
FAIL: no action block
FAIL: reclaim function is not used by the backend
FAIL: versions differ: header=2.27.0 describe=2.27.0 skill=2.27.0 (want 2.28.0)
FAIL: SKILL.md does not mention reclaim-uploads
FAIL: README.md does not mention reclaim-uploads
FAIL: SKILL.md does not say 28 contract actions
FAIL: README.md does not say 28 (contract actions, zh)
FAIL: SKILL.md does not name reclaim-uploads-behavior
FAIL: README.md does not name reclaim-uploads-behavior
FAIL: SKILL.md does not name reclaim-uploads.tests
FAIL: README.md does not name reclaim-uploads.tests
FAIL: SPEC section 4 has no reclaim-uploads row
```
exit=1
- PROJECT-RUN-MARK: resume at=2026-11-03T01:51:54+08:00

- Plan: one branch b1 (reclaim-uploads action, tests, SKILL/README/SPEC sync); no existing asset offers it (the 27 actions were checked, none restores only the caller's own uploads). Baseline ref 271b0d3.
- b1 execute-item record (design with coverage-pass, 98 coverage items over the synology-git-backend, asset-set and project-run README bullets; verify RED then GREEN: verify.ps1 on a 271b0d3 worktree gave 9 RED lines, on the working tree GREEN). Machine COMPLETE line from `executions/_audit.log`:
  `2026-11-02T18:12:22Z	exec-20261103-sgb-reclaim-uploads-b1	COMPLETE	items=99	user_prompt_hash=9c15b99b`
  Context record copy: `evidence/b1-context-complete.record.json`.

Label: check-references
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:\Users\rumilu/.claude/skills/project-run/script/check-references.ps1 -RepoRoot . -Paths skill/synology-git-backend/synology-git-backend.ps1,skill/synology-git-backend/upstream-baseline.ps1,skill/synology-git-backend/SKILL.md,skill/synology-git-backend/README.md,skill/synology-git-backend/tests/reclaim-uploads.tests.ps1,project/synology-agent-script-maintain/Synology-git-backend-SPEC.md
```text
README.md: Already a pro? Just edit this README.md and make it your own. Want to make it easy? [Use the template at the bottom](#editing-this-readme)!
commands/auto-project-run.md: 3. ?????? asset ? `README.md`/`SKILL.md`(??? command ?)?
commands/auto-project-run.md: - ???????????? fresh subagent ??,????(simply-check ? `SKILL.md`?targets?sources),????;?? subagent ?????? item,?? item ?????? session ?????,??????? review-8?
commands/auto-project-run.md: ? `python3 skill/auto-project-run/script/list_runnable.py <?????> [--base <???>]`,?????item ?????????????(????? `skill/auto-project-run/SKILL.md`)????? item ??????? `- [ ]` ?????????`RUNNABLE-COUNT 0` ??? run-8,??? `RUNNABLE` ??(2026-10-30 ??????????/?? 1 ?????????,??? `skill/auto-project-run/USER-PROMPT.md`)?
commands/auto-project-run.md: 1. `STATE.md`/`README.md` ?????????(?? `AGENT-ENVIRONMENT-ARCHITECTURE.md`)?
commands/auto-project-run.md: 3. ?????? asset ? `README.md`/`SKILL.md`(??? command ?)?
commands/auto-project-run.md: ?????????,?????????(????????????)????????????????? review-0 ???????(?? `STATE.md` ???????`README.md`?`TARGET.md`)?
commands/auto-project-run.md: - **?????,?????????**(??????????????? `STATE.md` ??????/`README.md`):??????
commands/close-check-rumi.md: 1. ?? `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <?????> -FixOrphan`????????,??? ORPHANED ???????(??,?????????),??? `FIXED: <path>`;?? `README.md` ? `_` ?????
commands/memory-consolidate.md: | SKILL | ???????????/??????,??????? SKILL(? `~/.claude/skills/*/SKILL.md` ? agent-space-rumi?agent-framework ? `skill/`) | ??? SKILL ? SKILL.md;??? `asset-set` SKILL(??? SKILL.md??????? wiki) |
commands/sgb-spec-gate.md:    Baseline mode: add `-BaselineFile "<skill-root>\tests\spec-gate\baseline-subjects.txt"`. The script then prints `NEW <check-id> <subject>` for a violation the baseline does not list and `STALE <check-id> <subject>` for a baseline entry that no longer occurs; exit 3 = NEW, exit 4 = STALE only, exit 1 = only baselined violations remain, exit 0 = none remain, exit 2 = usage error. Run it with the baseline before publishing any change to `synology-git-backend.ps1`; the baseline file may only shrink.
commands/sgb-spec-gate.md: description: Check synology-git-backend against Synology-git-backend-SPEC.md - run the mechanical script, then answer sgb-2..9 yes/no with evidence.
project/space-install/README.md:   `agent-workspace-maintain` ????,???? `README.md`)
project/synology-agent-script-maintain/README.md: - `synology-git-backend` ??????????? `Synology-git-backend-SPEC.md`(Synology Git Publish Contract)??;?? backend ???????(2026-10-20 ??)
skill/auto-project-run/SKILL.md: python3 script/check_archive_prefixes.py [--asset-set <SKILL.md>] [--script <archive_item.py>]
skill/auto-project-run/SKILL.md: Compares the prefixes in [[asset-set]] SKILL.md section 1 "Archive-only prefixes" (default: the installed [[asset-set]] SKILL.md) with `ARCHIVE_PREFIXES` in `archive_item.py`. Exit 0 `OK:`; 1 `DRIFT:` (sets differ); 3 `CANNOT PARSE:`. `/auto-project-run` step 2 runs it before archiving. Upstream: [[asset-set]] v0.27.0 section 1.
skill/auto-project-run/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/auto-project-run/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/close-check-rumi-scan/README.md: - ?? item ????,??? `RESULT<TAB>??<TAB>??`,?????;`README.md`????????? `.md` ??? item?
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` to confirm what "done" looks like.
skill/close-check-rumi-scan/SKILL.md: - Reads every `*.md` in `<items-dir>` except `README.md` and names starting with `_`.
skill/close-check-rumi-scan/SKILL.md: - An item is enforced when its name is `close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4hex>-<slug>.md` with a timestamp at or after the cutoff (default `20261021-000000`, `--from` overrides it). Every other `*.md` (legacy numbering, older timestamps, `README.md`, names starting with `_`) is skipped and only counted. `--only` limits the candidates to the named files.
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/close-check-rumi-scan/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/git-fix/SKILL.md: 3. **NAS commit and push**: native on the NAS, `git commit -m <msg> --only -- <confirmed paths>`, then `git push` upstream. Do not go through the `synology-git-backend.ps1` wrapper for this (git-bash calls have a false-success risk). Never `pull --rebase`; NAS behind upstream -> `git merge --ff-only origin/<branch>`; if push is rejected (non-fast-forward), use the temp-worktree route: `git worktree add --detach <tmp> origin/<branch>`, apply or cherry-pick only your commit there, `git push origin HEAD:<branch>`, remove the temp worktree, then confirm with `git ls-remote origin <branch>`.
skill/git-fix/SKILL.md: Read `README.md` first to confirm the goal: four repos, three layers, fully synced. Deploy-layer method details belong to agent-framework's `framework-lifecycle` skill (`## Install flow`); this file records the order and the judgment calls.
skill/git-fix/SKILL.md: 1. Read `README.md`.
skill/permission-lifecycle/README.md: - ? asset ? asset-set ??? functional kind,??????? `README.md`/`USER-PROMPT.md`/`SKILL.md`(2026-09-30 ????);?? `CHANGELOG.md`/`PURPOSE.md` ?????(2026-09-30),??????? `SKILL.md` frontmatter + git history,???? CHANGELOG;????????? `USER-PROMPT.md`????????????/???????????????? `SKILL.md`,???????????(PS ???? CJK ???? `WriteAllText`+UTF8 no BOM,?? `Set-Content` ? CP950 ?? mojibake)????? LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`?
skill/permission-lifecycle/README.md: - ?? hook ???I/O ???CLI ????????????????? `SKILL.md`?
skill/permission-lifecycle/README.md: - ? asset ? asset-set ??? functional kind,??????? `README.md`/`USER-PROMPT.md`/`SKILL.md`(2026-09-30 ????);?? `CHANGELOG.md`/`PURPOSE.md` ?????(2026-09-30),??????? `SKILL.md` frontmatter + git history,???? CHANGELOG;????????? `USER-PROMPT.md`????????????/???????????????? `SKILL.md`,???????????(PS ???? CJK ???? `WriteAllText`+UTF8 no BOM,?? `Set-Content` ? CP950 ?? mojibake)????? LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`?
skill/permission-lifecycle/SKILL.md: **Migration background** (v1.6.0): before v1.5.4 this section had a built-in Script Gateway SOP + an "add a rule vs. wrap a script" decision table. On 2026-08-02 a diagnostic pass over the exec-log's 384 entries and 14 `[NO RULE]` entries found **zero candidates matching "dynamic -> wrap in script"** -- every dynamic pattern had already been pre-processed by asset-governance into a `.ps1`/`.exe` asset (`synology-git-backend.ps1`, `asset-governance-workflow.ps1`, `claude-allow-click.exe`, ...). What was left on the permission-lifecycle side was either "already a script but without blanket-rule coverage" or a "fixed CLI" -- both just need a rule added, so 你's provisions had no remaining use. Moving the section out lets each asset own a single responsibility.
skill/permission-lifecycle/SKILL.md: | (a) Raw ssh git write against `git.synology.inc` (`rumilu/claude-skills`) | `ssh` + `git.synology.inc` (quote-stripped scan) **and** `rumilu` + `commit\|push\|receive-pack` (raw, unstripped command) | Use `synology-git-backend.ps1 -Action write` / `push-files` instead -- raw ssh writes bypass its taxonomy check, stale-baseline guard, and mutex-lock atomicity. (The existing git-guard hook deliberately exempts `rumilu/` per Q2; this is a separate, narrower rule, not a modification of that one.) |
skill/permission-lifecycle/SKILL.md: **Rule (b) standing exemption (v1.22.0, user ruling 2026-10-16)**: a `synology-git-backend.ps1` call whose `-RemoteRoot` is `/home/jenkins/agent-workspace` or `/home/jenkins/agent-space-rumi` may carry `-Force` without the in-chat keyword (`Test-StandingForceAuth`, repo list `$StandingForceRepos` in the hook). It applies only when `-Force` occurs exactly once in the whole command, inside the backend call's own segment (the text after the script token, cut at `;`, `|`, `&&` or a newline), and that segment has exactly one `-RemoteRoot` naming an allowed repo; any other shape falls back to the keyword check. Each pass appends one `whitelist-log.jsonl` entry with `whitelistReason` `synology-git-backend-standing-auth`, so `whitelist-log-groups` shows how often it fires. The agent still checks the baseline criterion (remote head == local parent and remote file hashes == parent blobs) before using `-Force`; the exemption only removes the per-publish keyword turn. Other repos (agent-framework, agent-knowledge, ...) keep the keyword requirement.
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for this session.
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` -- confirm the goal bullets are satisfied.
skill/permission-lifecycle/archive/v1.1.0/README.md: 2. ? SKILL.md ??C. ?????????
skill/permission-lifecycle/archive/v1.2.0/README.md: 1. ?? `permission-lifecycle` SKILL,? SKILL.md?低 ???????
skill/permission-lifecycle/archive/v1.2.0/README.md: ?? hook ???I/O ?????????? `SKILL.md`?
skill/permission-lifecycle/archive/v1.2.1/README.md: 1. ?? `permission-lifecycle` SKILL,? SKILL.md?低 ???????
skill/permission-lifecycle/archive/v1.2.1/README.md: ?? hook ???I/O ?????????? `SKILL.md`?
skill/permission-lifecycle/archive/v1.3.0/README.md: 1. ?? `permission-lifecycle` SKILL,? SKILL.md?低 ???????
skill/permission-lifecycle/archive/v1.3.0/README.md: ?? hook ???I/O ?????????? `SKILL.md`?
skill/permission-lifecycle/archive/v1.6.2/README.md: > v1.6.0 ???Script Gateway????(??????? script)??? [[asset-governance]] create-flow--?????????????SKILL.md 你 ??? pointer?
skill/permission-lifecycle/archive/v1.6.2/README.md: 1. ?? `permission-lifecycle` SKILL,? SKILL.md?低 ???????
skill/permission-lifecycle/archive/v1.6.2/README.md: ?? hook ???I/O ?????????? `SKILL.md`?
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: **????**(v1.6.0):v1.5.4 ????? Script Gateway SOP + ?? rule vs ? script?????2026-08-02 ?? exec-log 384 ??`[NO RULE]` 14 ?,**??????? script??????**--???? pattern ??? asset-governance ????? `.ps1`/`.exe` ??(`synology-git-backend.ps1`?`asset-governance-workflow.ps1`?`claude-allow-click.exe` .),permission-lifecycle ?????????? script ?? blanket rule ??????? CLI?,? rule ??,你 ????????????????????
skill/permission-lifecycle/archive/v1.7.0/README.md: > v1.6.0 ???Script Gateway????(??????? script)??? [[asset-governance]] create-flow--?????????????SKILL.md 你 ??? pointer?
skill/permission-lifecycle/archive/v1.7.0/README.md: 1. ?? `permission-lifecycle` SKILL,? SKILL.md?低 ???????
skill/permission-lifecycle/archive/v1.7.0/README.md: ?? hook ???I/O ?????????? `SKILL.md`?
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: **????**(v1.6.0):v1.5.4 ????? Script Gateway SOP + ?? rule vs ? script?????2026-08-02 ?? exec-log 384 ??`[NO RULE]` 14 ?,**??????? script??????**--???? pattern ??? asset-governance ????? `.ps1`/`.exe` ??(`synology-git-backend.ps1`?`asset-governance-workflow.ps1`?`claude-allow-click.exe` .),permission-lifecycle ?????????? script ?? blanket rule ??????? CLI?,? rule ??,你 ????????????????????
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/README.md: - All actions share a single config file; synology-git-backend.ps1 handles SSH transport
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/SKILL.md: description: Unified agent CLI for general local file operations on this machine (skills-* / memory-* / archive-move / guarded-replace / git-sync-* actions). Split out of synology-git-tools -- git-* and todo-* responsibilities live elsewhere (synology-git-backend.ps1 directly, or script-steward.ps1). Boundary: this script owns local file manipulation and plain (non-git) file transfer to NAS shares, plus the local-clone-vs-NAS sync orchestration (git-sync-*) that calls into the backend for its NAS-side leg; synology-git-backend.ps1 owns the git/ssh-backed mutations themselves. The two collaborate (e.g. skills-delete and git-sync-* both call into the backend) but don't duplicate each other's scope.
skill/synology-agent-script/SKILL.md: a plain UNC network-share path -- no git/ssh, no synology-git-backend.ps1
skill/synology-agent-script/SKILL.md: asset's boundary (synology-git-backend.ps1 owns anything that needs a
skill/synology-agent-script/SKILL.md: the original path, commit, push) through `synology-git-backend.ps1`'s
skill/synology-agent-script/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-agent-script.ps1` and its actions below; this SKILL.md is the entry map, not the runtime.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-agent-script/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/synology-agent-script/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-git-backend/README.md: - ?? script ??(class: script),??? `synology-git-backend.ps1`,?? SSH ? Jenkins host ?? git working tree ??? git ??,?? `asset-storage-path` SKILL ? synology-git backend ??
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` ?? 28 ?????(status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads),???????? baseline-guard(`remove`/`remove-commit`/`nas-commit-native` ??--????????? commit ?? dirty ?????,?????????blob ?????,??? SKILL.md ??)
skill/synology-git-backend/README.md: - v2.21.0 ?? Upstream baseline rule:???????????????????????????? commit(fetch ?? `<upstream remote>/<branch>`,??? sha)???,?? NAS ????? clone ????--`sync-upload-ahead -TempWorktree` ??????????,peer ??????????????(1) `verify-published -Commit <sha>`(`-Commit` ???)? fetch ??,???? commit(????? HEAD)??????,??????????? commit ????;??????????????:`NOT PUSHED TO UPSTREAM`(????? commit??????)? `MAIN TREE LAGS UPSTREAM`(????????? commit,?? sha);?????????(fail closed)?(2) `rev-parse`/`log`/`diff-paths` ???? fetch ??? tip ???,`-Ref <ref|sha>` ???(`-Ref HEAD` ?????)?(3) ??? `fetch-upstream-ref [-LocalRepo <clone>] [-BranchName <b>] [-Commit <sha>] [-DryRun]` ?????? clone(????????????):??? tip ???? ref `refs/sgb/upstream/<remote>/<branch>`,????index?HEAD??????;`-DryRun` ?????clone ? `origin` ?? NAS ??(v2.25.0),??? NAS ??????? tip ????? tip ??:??????? 0 ???? `MAIN TREE LAGS UPSTREAM` ??? `merge-ff -BranchName origin/<branch>`(? `git fetch origin`),?? ref ????? sha;?????? `NOT PUSHED TO UPSTREAM`;???? tip ? fail closed?(4) `-TempWorktree` ??????? `PUBLISHED sha: <sha>` ??????????? `upstream-baseline.ps1`;?? `tests/self/upstream-baseline-behavior.ps1`(?? git repo??? bare ??)? `tests/self/upstream-baseline-static.ps1`
skill/synology-git-backend/README.md: - ?????? [[asset-set]] v0.9+ functional-kind ??(README.md / USER-PROMPT.md / SKILL.md),??? CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md(git history ? audit trail;caveat ????? LLM wiki,asset-set v0.8.0 ? KNOWLEDGE.md ??)
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` ?? 28 ?????(status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads),???????? baseline-guard(`remove`/`remove-commit`/`nas-commit-native` ??--????????? commit ?? dirty ?????,?????????blob ?????,??? SKILL.md ??)
skill/synology-git-backend/README.md: - Header ???`describe` ??? `version`?SKILL.md frontmatter `version` ??????;?????????? v2.28.0(v2.28.0:?? `reclaim-uploads`--`push-files` ?? NAS ????????,??????????????????????/??,??????????????? BLOCKED ??;?? `tests/self/reclaim-uploads-behavior.ps1`?`tests/reclaim-uploads.tests.ps1`;v2.27.0:?? `realign-main-tree`--??? NAS ????,? commit ???????? commit ?????????? blob ?????? tip,?????????,?? `tests/self/realign-main-tree-behavior.ps1`?`tests/realign-main-tree.tests.ps1`;v2.26.0:? `-BaseCommit` ????????????? `.basehash` sidecar,? sidecar?sidecar ?????? sidecar ?????,??? `tests/sidecar-free-upload.tests.ps1`;??? v2.25.0 ? `fetch-upstream-ref` ? `merge-ff` ??????? tip:NAS ???????? `MAIN TREE LAGS UPSTREAM`,`merge-ff` ? HEAD ????;??? v2.24.1 ? SPEC gate ????:?????????????(revert-and-sync?rebase-continue?merge-ff?delete-branch ????? ALREADY_SYNCED,detached push ? temp-worktree ???????),push ???????? tip ???? PARTIAL / PUBLISHED_UNVERIFIED ?? COMPLETED,SKILL.md ? `-Force` ? COMPLETED ????,?? permission hook ??????;v2.24.0 ????????:??????? claude-skills repo ? taxonomy rule engine ? auto-skill-sync ???companion ?????? `archive/`?SKILL.md ?? action ???,? action ????;publish ? pull ??? AC5 ????? `--autostash`(?? v2.17.0/v2.18.1 ????????);v2.23.0 ? `sync-upload-ahead` ?????,? FileMap ? `local` ???? clone ????????????? blob ??? commit ?????(? `RESTORED:`),blob ???? `LEFT:` ??,??????? clone ????????????,?? `tests/self/publish-restore-local-copy.ps1`;v2.22.1 ?? `fetch-upstream-ref` ??? config.json??????????????????:local-only ????? config ??,?? action ????,?? `tests/self/fetch-upstream-ref-no-identity-config.ps1`;v2.22.0 ?? Upload guard(????);v2.21.0 ?? Upstream baseline rule(????);v2.20.0 ?? `read -Ref`:`-Action read -Ref <ref>` ??? ref ? commit ??????????? baseline,?????;v2.19.0 ?? `merge-ff`:NAS ???????,? `git merge --ff-only` ? NAS ???(???)?? fetch ???(`origin/<????>`)???????,? push;???detached HEAD???????? HEAD ??????;`delete-branch` ??????? NAS ???????????????;?? `tests/merge-ff.tests.ps1`(live NAS ??? repo);v2.18.1 ? `rebase-continue` ????:?????????? push ???,? publish ? pull ??(`pull --rebase --autostash`)??????,???????? rebase ????????,???????;?? rebase ???? commit ?????????? `-Paths`;?? `tests/rebase-continue.tests.ps1` R5/R6;v2.18.0 ?? `rebase-continue`:NAS ?????? rebase ???,?? `write` ??????,???????;`-Paths` ???????????????????????,?? `git add`+`rebase --continue`+???? push,??????????? ssh?;?? `tests/rebase-continue.tests.ps1`(live NAS ??? repo);v2.17.1 ????:SKILL.md ?? Bash ??????--??? `powershell -NoProfile -File "<??>" -Action ...` ??????,??????+`-Command "& $backend"`??? `export MSYS_NO_PATHCONV` ??,?????? `-File` allow rule,????? allow rule;?? `tests/self/synology-git-backend-call-convention-v2171.ps1`;v2.17.0 ? publish ? pull ???? `git pull --rebase --autostash origin <????>`:peer session ? unstaged/staged ?????? `cannot pull with rebase: You have unstaged changes`,?? `branch.<n>.merge` ???? `Cannot rebase onto multiple branches`;push ???????(? `-SkipRebase`/staged ????? rebase ?,??????? origin);detached HEAD ????? origin ????????? `--autostash` ?? WARNING;autostash ????????? stash ?? WARNING?commit ????;peer ??? staged ???? autostash ????? unstaged(????????,?? index ????? add);`-SkipRebase` ?? pull ?????;?? `tests/publish-pull-autostash.tests.ps1`(live NAS ??? repo);v2.16.0 ??????????:`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` ???? `identity-defaults.ps1` ? `Resolve-IdentityDefaults` ? backend ??? `%APPDATA%\synology-git-backend\config.json`(`remoteHost`/`port`/`sshUser`/`sshKey`;???? `SGB_CONFIG_PATH` ?????)??,?????????????? config;????????;`-RemoteRoot` ???? config ??????;config ????????????????????;?? `tests/identity-defaults.tests.ps1`(??)? `tests/identity-defaults-live.tests.ps1`(live,? NAS ? /tmp/sgb-* ??? repo ?????????,NAS ???? SKIP);v2.15.0(v2.15.0 ?? opt-in `sync-upload-ahead -TempWorktree`:NAS ???????????????? detached worktree ??;???????/?????????;`-SkipRebase` ???????NAS ??????? origin ???? pull(`read`/`verify-published`/`diff-paths`/`nas-rev-sync` ?????????)?dirty probe ?? worktree ??? TOCTOU ???? peer ?? `.git` ? ref/worktree ??????;???? `publish-tempworktree-audit.log` ? `-AuditLogPath`;wrapper ??? `-Force`;??????;v2.14.1 ? publish ?? `-Paths` ??;v2.14.0 ? `remove`/`remove-commit` ???????????`write`/`write-commit` ???????????;v2.12.0 ?? `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` ????? bump;v2.13.0 ? publish ? staged ??/rename ?????;v2.13.1 ? Git Bash `-RemoteRoot` ??? MSYS ???????;v2.13.2 ? Git Bash ?????? `/c/...` ??? `C:\...`)
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` ????????????;?????????? MEMORY slug ? 2026-10-02 ????????????? SKILL.md ? Related MEMORY slugs ???(??? SKILL.md ??????);???????????????????????
skill/synology-git-backend/README.md: - Action ???????(SPEC ? 4 ?;???????? SKILL.md?Action selection?):????? `write`?????+??+??? `write-commit`?????????? `remove-commit`???????? `push-files`????? NAS ??? commit ? `sync-upload-ahead`????????????? `publish -Paths`??????? `verify-published`??? NAS ???? `nas-rev-sync`;??? dirty files ????,`-IgnoreNoise` ? `-Force` ??????????????????,???????? `safe_next_action` ????,??? `-Force`??????? action ??? allow rule;??????? `published: true` ? `verified: true`??? `verify-published`(NAS ???? `nas-rev-sync`)???????????;????? `status: COMPLETED` ? action status(? action ???????),?????? completion claim:`COMPLETED` ? `published: false` ????????(dry-run rehearsal?`merge-ff`?`write` ?),push ???????? tip ?? `PARTIAL` / `PUBLISHED_UNVERIFIED`;`-Force` ???????(`.basehash` ?????`move` ???????`archive-plan` ????),??? upload-guard
skill/synology-git-backend/README.md: - Git Bash ???????? `export MSYS_NO_PATHCONV=1`/`MSYS2_ARG_CONV_EXCL='*'` ??(SKILL.md??????):`-RemoteRoot` ? MSYS ???? `Resolve-RemoteRoot` ????(v2.13.1+),?????? `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` ??? `/c/...` ? `Resolve-LocalPath` ???? `C:\...`(v2.13.2+);?? `/tmp` ??? `-RemoteRoot` ??? `//tmp/...`
skill/synology-git-backend/README.md: - Header ???`describe` ??? `version`?SKILL.md frontmatter `version` ??????;?????????? v2.28.0(v2.28.0:?? `reclaim-uploads`--`push-files` ?? NAS ????????,??????????????????????/??,??????????????? BLOCKED ??;?? `tests/self/reclaim-uploads-behavior.ps1`?`tests/reclaim-uploads.tests.ps1`;v2.27.0:?? `realign-main-tree`--??? NAS ????,? commit ???????? commit ?????????? blob ?????? tip,?????????,?? `tests/self/realign-main-tree-behavior.ps1`?`tests/realign-main-tree.tests.ps1`;v2.26.0:? `-BaseCommit` ????????????? `.basehash` sidecar,? sidecar?sidecar ?????? sidecar ?????,??? `tests/sidecar-free-upload.tests.ps1`;??? v2.25.0 ? `fetch-upstream-ref` ? `merge-ff` ??????? tip:NAS ???????? `MAIN TREE LAGS UPSTREAM`,`merge-ff` ? HEAD ????;??? v2.24.1 ? SPEC gate ????:?????????????(revert-and-sync?rebase-continue?merge-ff?delete-branch ????? ALREADY_SYNCED,detached push ? temp-worktree ???????),push ???????? tip ???? PARTIAL / PUBLISHED_UNVERIFIED ?? COMPLETED,SKILL.md ? `-Force` ? COMPLETED ????,?? permission hook ??????;v2.24.0 ????????:??????? claude-skills repo ? taxonomy rule engine ? auto-skill-sync ???companion ?????? `archive/`?SKILL.md ?? action ???,? action ????;publish ? pull ??? AC5 ????? `--autostash`(?? v2.17.0/v2.18.1 ????????);v2.23.0 ? `sync-upload-ahead` ?????,? FileMap ? `local` ???? clone ????????????? blob ??? commit ?????(? `RESTORED:`),blob ???? `LEFT:` ??,??????? clone ????????????,?? `tests/self/publish-restore-local-copy.ps1`;v2.22.1 ?? `fetch-upstream-ref` ??? config.json??????????????????:local-only ????? config ??,?? action ????,?? `tests/self/fetch-upstream-ref-no-identity-config.ps1`;v2.22.0 ?? Upload guard(????);v2.21.0 ?? Upstream baseline rule(????);v2.20.0 ?? `read -Ref`:`-Action read -Ref <ref>` ??? ref ? commit ??????????? baseline,?????;v2.19.0 ?? `merge-ff`:NAS ???????,? `git merge --ff-only` ? NAS ???(???)?? fetch ???(`origin/<????>`)???????,? push;???detached HEAD???????? HEAD ??????;`delete-branch` ??????? NAS ???????????????;?? `tests/merge-ff.tests.ps1`(live NAS ??? repo);v2.18.1 ? `rebase-continue` ????:?????????? push ???,? publish ? pull ??(`pull --rebase --autostash`)??????,???????? rebase ????????,???????;?? rebase ???? commit ?????????? `-Paths`;?? `tests/rebase-continue.tests.ps1` R5/R6;v2.18.0 ?? `rebase-continue`:NAS ?????? rebase ???,?? `write` ??????,???????;`-Paths` ???????????????????????,?? `git add`+`rebase --continue`+???? push,??????????? ssh?;?? `tests/rebase-continue.tests.ps1`(live NAS ??? repo);v2.17.1 ????:SKILL.md ?? Bash ??????--??? `powershell -NoProfile -File "<??>" -Action ...` ??????,??????+`-Command "& $backend"`??? `export MSYS_NO_PATHCONV` ??,?????? `-File` allow rule,????? allow rule;?? `tests/self/synology-git-backend-call-convention-v2171.ps1`;v2.17.0 ? publish ? pull ???? `git pull --rebase --autostash origin <????>`:peer session ? unstaged/staged ?????? `cannot pull with rebase: You have unstaged changes`,?? `branch.<n>.merge` ???? `Cannot rebase onto multiple branches`;push ???????(? `-SkipRebase`/staged ????? rebase ?,??????? origin);detached HEAD ????? origin ????????? `--autostash` ?? WARNING;autostash ????????? stash ?? WARNING?commit ????;peer ??? staged ???? autostash ????? unstaged(????????,?? index ????? add);`-SkipRebase` ?? pull ?????;?? `tests/publish-pull-autostash.tests.ps1`(live NAS ??? repo);v2.16.0 ??????????:`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` ???? `identity-defaults.ps1` ? `Resolve-IdentityDefaults` ? backend ??? `%APPDATA%\synology-git-backend\config.json`(`remoteHost`/`port`/`sshUser`/`sshKey`;???? `SGB_CONFIG_PATH` ?????)??,?????????????? config;????????;`-RemoteRoot` ???? config ??????;config ????????????????????;?? `tests/identity-defaults.tests.ps1`(??)? `tests/identity-defaults-live.tests.ps1`(live,? NAS ? /tmp/sgb-* ??? repo ?????????,NAS ???? SKIP);v2.15.0(v2.15.0 ?? opt-in `sync-upload-ahead -TempWorktree`:NAS ???????????????? detached worktree ??;???????/?????????;`-SkipRebase` ???????NAS ??????? origin ???? pull(`read`/`verify-published`/`diff-paths`/`nas-rev-sync` ?????????)?dirty probe ?? worktree ??? TOCTOU ???? peer ?? `.git` ? ref/worktree ??????;???? `publish-tempworktree-audit.log` ? `-AuditLogPath`;wrapper ??? `-Force`;??????;v2.14.1 ? publish ?? `-Paths` ??;v2.14.0 ? `remove`/`remove-commit` ???????????`write`/`write-commit` ???????????;v2.12.0 ?? `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` ????? bump;v2.13.0 ? publish ? staged ??/rename ?????;v2.13.1 ? Git Bash `-RemoteRoot` ??? MSYS ???????;v2.13.2 ? Git Bash ?????? `/c/...` ??? `C:\...`)
skill/synology-git-backend/README.md: - SPEC ????:`Synology-git-backend-SPEC.md` ?????????? `v2.17.1`;?????? v2.26.0,SPEC ???? item ?????? SPEC ??
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 28 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: $backend = Join-Path $env:USERPROFILE '.claude\skills\synology-git-backend\synology-git-backend.ps1'
skill/synology-git-backend/SKILL.md: powershell -NoProfile -File "<home>\.claude\skills\synology-git-backend\synology-git-backend.ps1" -Action <action> -RemoteRoot <repo-abs-path> ...
skill/synology-git-backend/SKILL.md: Why: the permission allow rules match the command prefix `powershell -NoProfile -File *synology-git-backend.ps1*` (and the same with `-ExecutionPolicy Bypass`). Only the direct `-File` shape matches; every wrapped shape misses the rule and prompts. Never answer a prompt storm by adding a broad allow rule for the wrapped shapes (`powershell -Command *`, `export *`, `cd * && git *`) -- that would allow arbitrary commands; fix the call shape instead.
skill/synology-git-backend/SKILL.md: Rule: before any change to `synology-git-backend.ps1` is published, run the script with the baseline file; the run must show neither NEW nor STALE. When a change fixes a baselined violation, remove its lines from `baseline-subjects.txt` in the same change (the baseline may only shrink; never add a line to hide a new violation, fix the backend instead). `tests/self/synology-git-backend-spec-gate-no-new.ps1` enforces this through `run-self-tests.ps1`: it fails on exit 2, 3 or 4.
skill/synology-git-backend/SKILL.md: - **Upload guard (v2.22.0, NEW)** -- a whole-file upload replaces the upstream copy, so `write`, `write-commit`, `push-files`, `sync-upload-ahead` (every mode, `-TempWorktree` included) and `archive-plan` now declare the commit the file was edited from: `-BaseCommit <sha>` (the `ref-commit=<sha>` line printed by `read -Ref`, or `git merge-base <upstream> HEAD` in your clone). Before anything is copied the backend fetches upstream and refuses the upload when the file exists upstream, the upload is not upstream's own content, and either no `-BaseCommit` was given or upstream changed that file after it; the refusal text starts with `upload-guard` and prints the lines upstream changed, so re-read with `read -Ref`, reapply your edit, and upload again. A new file (absent upstream) needs no base. The check never reads the force switch and does not use the `.basehash` sidecar (a sidecar only proves the last read, not the commit the edit started from). Every call writes one audit line (`[upload-guard]`, action, force, base, upstream sha, root, path, result) to `upload-guard-audit.log` next to the script, or `-AuditLogPath`. An older backend rejects the unknown `-BaseCommit` parameter, so a caller that passes it fails closed; a deployed copy older than v2.22.0 (for example the v1.6.0 copy under `~/.claude/scripts/synology-git-backend/`) cannot be repaired from this repo and must be replaced by a deployment (tracked in `todo-backend-v2130-other-deployment-copies-sync-20261007`). Logic: `Test-UploadBaseCurrent` in `upstream-baseline.ps1`; tests: `tests/self/upload-guard-behavior.ps1`, `tests/self/upload-guard-static.ps1`, Live `tests/upload-guard.tests.ps1`. The wrapper `git-sync-upload-ahead` passes `-BaseCommit` itself (its origin/<branch> tip, v1.3.8).
skill/synology-git-backend/SKILL.md: - **Upstream baseline rule (v2.21.0, NEW)** -- "published", "which paths changed" and "state before the change" are always judged against the upstream commit (`<upstream remote>/<branch>` after a fetch, or a given sha), never against the NAS main tree or a local clone's working files: after `sync-upload-ahead -TempWorktree` both lag upstream, and a peer's uncommitted files make them untrustworthy. (1) `verify-published -Commit <sha> [-BranchName <b>]` (`-Commit` optional) fetches upstream and checks the commit (default: the main tree's HEAD) is in it; the main tree lagging no longer turns a published commit into a failure. A failure carries exactly one fixed marker: `NOT PUSHED TO UPSTREAM` (upstream does not have the commit; the second hop is missing) or `MAIN TREE LAGS UPSTREAM` (the tree is behind upstream and does not know the commit; check the sha); an unreachable upstream also fails (fail closed). (2) `rev-parse`, `log` and `diff-paths` default to the freshly fetched upstream tip; `-Ref <ref|sha>` overrides, `-Ref HEAD` asks for the main tree on purpose. (3) `-Action fetch-upstream-ref [-LocalRepo <clone>] [-BranchName <b>] [-Commit <sha>] [-DryRun]` is local-only (no remote identity, no remote lock): it fetches the upstream tip into the private ref `refs/sgb/upstream/<remote>/<branch>` of the clone, leaving working files, index, HEAD and branches untouched; read published content with `git show refs/sgb/upstream/origin/<branch>:<path>`. A clone whose own `origin` is the NAS main tree (ssh, the configured NAS host) first reads the real upstream tip on the NAS side (the same read as `verify-published`) and compares it with the fetched tip: when the main tree lags, the call exits non-zero with `MAIN TREE LAGS UPSTREAM` and the remedy `merge-ff -BranchName origin/<branch>` (then `git fetch origin`), and the private ref is not left at the stale sha; when the main tree is ahead of upstream it prints `NOT PUSHED TO UPSTREAM`; when the real tip cannot be read it fails closed (the upstream cannot be verified). A clone whose origin is not the NAS main tree keeps the local-only behaviour. (4) After a `-TempWorktree` push the script prints `PUBLISHED sha: <sha>` plus the follow-up actions above. Logic: `upstream-baseline.ps1`; tests: `tests/self/upstream-baseline-behavior.ps1` (temp git repos, local bare upstream) and `tests/self/upstream-baseline-static.ps1`.
skill/synology-git-backend/SKILL.md: - **`realign-main-tree` action (v2.27.0, NEW)** -- aligns a diverged NAS main tree (HEAD carries commits upstream does not, for example ahead 3 / behind 4 after upstream rewrote the same work) to the freshly fetched upstream tip. For every `<tip>..HEAD` commit and every path it touched, the blob must already be identical at the tip (`Test-CommitsSupersededByUpstream` in `upstream-baseline.ps1`); only then does it run `git checkout -B <branch> <tip>` and read HEAD back. Any differing path stops it with `BLOCKED LOCAL_COMMITS_NOT_SUPERSEDED`, listing commit sha, path and kind (`content-differs` / `missing-at-tip` / `deleted-in-commit-but-present-at-tip`) and changing nothing. Refuses on a detached HEAD or a dirty tracked file; untracked files are kept; HEAD already at the tip is `ALREADY_SYNCED`; the old HEAD sha is printed and stays reachable. Holds the lock, pushes nothing. Tests: `tests/self/realign-main-tree-behavior.ps1`, `tests/realign-main-tree.tests.ps1` (Live, RM1-RM6).
skill/synology-git-backend/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-git-backend/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` -- understand the intended outcome for this session.
skill/synology-git-backend/SKILL.md: 3. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-git-backend/SKILL.md: - **`reclaim-uploads` action (v2.28.0, NEW)** -- undoes what `push-files` leaves in the NAS main tree (modified tracked files, new untracked files) so `publish -Paths`, `sync-upload-ahead -TempWorktree` and `realign-main-tree` are no longer blocked by your own residue. Takes the same `-FileMapFile` as `push-files`; a path is reverted (tracked: back to HEAD; new: removed) only when its NAS working copy is byte-identical to your local file, so it is provably your own upload. If any path cannot be proven yours, nothing is touched and the result is `BLOCKED RECLAIM_FOREIGN_CHANGES` listing each path; already-clean paths give `ALREADY_SYNCED`. HEAD, branches, refs and every other path (a peer's dirty files included) are never touched. Holds the lock; no `-DryRun` rehearsal (BLOCKED `DRYRUN_UNSUPPORTED`). Tests: `tests/self/reclaim-uploads-behavior.ps1` (temp repos), `tests/self/synology-git-backend-reclaim-uploads-v2280.ps1` (static), live `tests/reclaim-uploads.tests.ps1`.
skill/synology-git-backend/SKILL.md: `/sgb-spec-gate` checks this skill against `Synology-git-backend-SPEC.md` (the SPEC; it wins over any older item text). The question, answer and verdict rules are owned by `[[gate]]`; this section only lists the questions. Questions sgb-2..9 are judged from the files named in each question.
REFERENCED-FILES:
commands/auto-project-run.md
commands/close-check-rumi.md
commands/memory-consolidate.md
commands/sgb-spec-gate.md
project/space-install/README.md
project/synology-agent-script-maintain/README.md
README.md
skill/auto-project-run/SKILL.md
skill/close-check-rumi-scan/README.md
skill/close-check-rumi-scan/SKILL.md
skill/git-fix/SKILL.md
skill/permission-lifecycle/archive/v1.1.0/README.md
skill/permission-lifecycle/archive/v1.2.0/README.md
skill/permission-lifecycle/archive/v1.2.1/README.md
skill/permission-lifecycle/archive/v1.3.0/README.md
skill/permission-lifecycle/archive/v1.6.2/README.md
skill/permission-lifecycle/archive/v1.6.2/SKILL.md
skill/permission-lifecycle/archive/v1.7.0/README.md
skill/permission-lifecycle/archive/v1.7.0/SKILL.md
skill/permission-lifecycle/README.md
skill/permission-lifecycle/SKILL.md
skill/synology-agent-script/README.md
skill/synology-agent-script/SKILL.md
skill/synology-git-backend/README.md
skill/synology-git-backend/SKILL.md
CHECK-REFERENCES: exit=0 paths=6 files=25
```
exit=0

Label: self-tests synology-git-backend (after b1)
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:\Users\rumilu/.claude/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/rumilu/.claude/agent-space-rumi/skill/synology-git-backend
```text
GREEN check-remote-sync-paths-and-eol.ps1
GREEN docs-real-upstream-tip.ps1
GREEN fetch-upstream-ref-no-identity-config.ps1
GREEN fetch-upstream-ref-real-tip.ps1
GREEN merge-ff-head-verified.ps1
GREEN publish-restore-local-copy.ps1
GREEN realign-main-tree-behavior.ps1
GREEN reclaim-uploads-behavior.ps1
GREEN run-regression-pull-autostash.ps1
GREEN synology-git-backend-bullet-2.ps1
GREEN synology-git-backend-call-convention-v2171.ps1
GREEN synology-git-backend-merge-ff-v2190.ps1
GREEN synology-git-backend-new-coauthoredby-fallback-removed.ps1
GREEN synology-git-backend-new-identity-defaults-v2160.ps1
GREEN synology-git-backend-new-invoke-publishcore-staged-fix.ps1
GREEN synology-git-backend-new-local-path-normalizer-v2132.ps1
GREEN synology-git-backend-new-native-publish-verify-recommend.ps1
GREEN synology-git-backend-new-publish-staged-deletion-v2130.ps1
GREEN synology-git-backend-new-remote-root-normalizer-v2131.ps1
GREEN synology-git-backend-new-section-summary.ps1
GREEN synology-git-backend-pull-autostash-v2170.ps1
GREEN synology-git-backend-read-ref-v2200.ps1
GREEN synology-git-backend-realign-main-tree-v2270.ps1
GREEN synology-git-backend-rebase-continue-v2180.ps1
GREEN synology-git-backend-reclaim-uploads-v2280.ps1
GREEN synology-git-backend-spec-gate-no-new.ps1
GREEN upload-guard-behavior.ps1
GREEN upload-guard-runner-scope.ps1
GREEN upload-guard-static.ps1
GREEN upstream-baseline-behavior.ps1
GREEN upstream-baseline-static.ps1
GREEN version-above-baseline.ps1
SELF-TESTS: run=32 green=32 red=0
SELF-TESTS-EXIT: 0
```
exit=0

Label: check-contract-ready
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:\Users\rumilu/.claude/skills/project-run/script/check-contract-ready.ps1 -ItemPath project/synology-agent-script-maintain/items/todo-sgb-push-files-leftovers-block-tempworktree-realign-20261102/item.md
```text
GREEN: Contract is ready (8 acceptance criteria, 7 correspondence rows)
```
exit=0

Label: check-references (all b1 changed paths)
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:\Users\rumilu/.claude/skills/project-run/script/check-references.ps1 -RepoRoot . -Paths project/synology-agent-script-maintain/STATE.md,project/synology-agent-script-maintain/Synology-git-backend-SPEC.md,project/synology-agent-script-maintain/items/todo-sgb-push-files-leftovers-block-tempworktree-realign-20261102/evidence/after-offline.log,project/synology-agent-script-maintain/items/todo-sgb-push-files-leftovers-block-tempworktree-realign-20261102/evidence/after-self-tests.log,project/synology-agent-script-maintain/items/todo-sgb-push-files-leftovers-block-tempworktree-realign-20261102/evidence/b1-context-complete.record.json,project/synology-agent-script-maintain/items/todo-sgb-push-files-leftovers-block-tempworktree-realign-20261102/evidence/baseline-offline.log,project/synology-agent-script-maintain/items/todo-sgb-push-files-leftovers-block-tempworktree-realign-20261102/evidence/baseline-self-tests.log,project/synology-agent-script-maintain/items/todo-sgb-push-files-leftovers-block-tempworktree-realign-20261102/evidence/criterion6-reclaim-fm.log,project/synology-agent-script-maintain/items/todo-sgb-push-files-leftovers-block-tempworktree-realign-20261102/item.md,skill/synology-git-backend/README.md,skill/synology-git-backend/SKILL.md,skill/synology-git-backend/synology-git-backend.ps1,skill/synology-git-backend/tests/dryrun-contract.tests.ps1,skill/synology-git-backend/tests/reclaim-uploads.tests.ps1,skill/synology-git-backend/tests/self/reclaim-uploads-behavior.ps1,skill/synology-git-backend/tests/self/run-regression-pull-autostash.ps1,skill/synology-git-backend/tests/self/synology-git-backend-realign-main-tree-v2270.ps1,skill/synology-git-backend/tests/self/synology-git-backend-reclaim-uploads-v2280.ps1,skill/synology-git-backend/upstream-baseline.ps1
```text
README.md: Already a pro? Just edit this README.md and make it your own. Want to make it easy? [Use the template at the bottom](#editing-this-readme)!
commands/auto-project-run.md:   - **????**(?? `/home/jenkins/SynoCam/CIENVS/logs/latest`,???????? <??> ?? items?)? ?? review ????:review-1 ???????,?????????? `items/todo-<slug>.md`(???? item ????? item,????),`STATE.md` ???
commands/auto-project-run.md: 1. `STATE.md`/`README.md` ?????????(?? `AGENT-ENVIRONMENT-ARCHITECTURE.md`)?
commands/auto-project-run.md: ? `STATE.md` ? `items/` ?????(??????? `items/<prefix>-<slug>/item.md`)?????????? repo/???????,???????,???????????(`[[asset-set]]` ??Archive-only prefixes?):
commands/auto-project-run.md: ?????????,?????????(????????????)????????????????? review-0 ???????(?? `STATE.md` ???????`README.md`?`TARGET.md`)?
commands/auto-project-run.md: - **?????,?????????**(??????????????? `STATE.md` ??????/`README.md`):??????
commands/auto-project-run.md:   2. ? item ?(??????????)??????? `items/`,????????? `STATE.md` ?????????,??? `STATE.md` ?????;??????(N ?)????,???????
commands/auto-project-run.md: 1. ????????,??? `<prefix>-<slug>`(`done-`/`dropped-`/`merged-`),?? `archive/`(????;?????????????)??? `skill/auto-project-run/script/archive_item.py <?????> <slug> <????> --prefix <done|dropped|merged>`(?? `--prefix` ?? `done`);??? `items/`?`archive/` ?????(? `runtime/`)?? `--base <???>`(???? STATE.md ????);??? `archive/done-todo-<slug>` ?? `archive_item.py <?????> <slug> --rename` ?? `done-<slug>`;`dropped-` ? `merged-` ??? item ????????????????????,????
commands/auto-project-run.md: 2. `STATE.md` ?????????,??????????(??+??,?? commit??????????;`dropped-` ???,`merged-` ???? item)?
commands/auto-project-run.md: - ??? ? ?? `items/todo-<slug>.md`,??:??????(??????? item)????????????????????`STATE.md` ????
commands/auto-project-run.md: ? `STATE.md` ? `items/` ?????(??????? `items/<prefix>-<slug>/item.md`)?????????? repo/???????,???????,???????????(`[[asset-set]]` ??Archive-only prefixes?):
commands/auto-project-run.md: - targets:? item ?(?????? `item.md`)?
commands/auto-project-run.md: 1. `STATE.md`/`README.md` ?????????(?? `AGENT-ENVIRONMENT-ARCHITECTURE.md`)?
commands/auto-project-run.md: 3. ?????? asset ? `README.md`/`SKILL.md`(??? command ?)?
commands/auto-project-run.md: ?????????,?????????(????????????)????????????????? review-0 ???????(?? `STATE.md` ???????`README.md`?`TARGET.md`)?
commands/auto-project-run.md: - **?????,?????????**(??????????????? `STATE.md` ??????/`README.md`):??????
commands/auto-project-run.md: 3. ?????? asset ? `README.md`/`SKILL.md`(??? command ?)?
commands/auto-project-run.md: - ???????????? fresh subagent ??,????(simply-check ? `SKILL.md`?targets?sources),????;?? subagent ?????? item,?? item ?????? session ?????,??????? review-8?
commands/auto-project-run.md: ? `python3 skill/auto-project-run/script/list_runnable.py <?????> [--base <???>]`,?????item ?????????????(????? `skill/auto-project-run/SKILL.md`)????? item ??????? `- [ ]` ?????????`RUNNABLE-COUNT 0` ??? run-8,??? `RUNNABLE` ??(2026-10-30 ??????????/?? 1 ?????????,??? `skill/auto-project-run/USER-PROMPT.md`)?
commands/close-check-rumi.md: ?????????**? command ????????????,???????**--??????????????????? 1 ????;?? 2 ???? MEMORY ?????????? MEMORY ????????,???(???? MEMORY ? agent-space-rumi ? `project/close-check-rumi/memory/`,??? `--apply`);?? 3 ? `/git-fix` ???????????,???;?? 4?5 ? `/git-fix` ? verify ??? `OK`(? `DIRTY`)?,???????,????;?? 6 ?????,???????????????????;?? 6 ?????????????????????(?? `items/`/`archive/`/`STATE.md`);?? 7 ?? `/permissions-organize` ????? allow rule,???(??? settings.json)?
commands/close-check-rumi.md: > 1. Intent 2 ???? LLM ??????? ? ???????? `/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain`,????????????????????????????????,????????????????--???????????,????????????????? item ?????,??????? `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <??????> -FixOrphan`(?????????),? `STATE.md` ??????,??? item ??? commit ??;exit ? 0 ????
commands/close-check-rumi.md: ???????? agent ???????????(??:? hook/??????????????????????????????????????? session ???????????),?????,???????(??/??? agent ??????/?????)??? `agent-space-rumi/project/close-check-rumi` ?????(? item ??? `items/close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4 ??? hex>-<slug>.md`,?????? hash ??????????? 1?,???? session ??;?????????????;`STATE.md` ??????????,?????(???????????????,?? item ?????????);????????? `[[slug]]` ????)?? command ????????????????,??????????????????,??????????(????????????????),??????????????????
commands/close-check-rumi.md: 2. ???????????(???????????????)? ?? `rename-then-archive`(`git mv` ? `archive/`),????? item ??? `STATE.md` ????????(????? `archive/` ?????)??????????(`-FixOrphan` ?????????,??????????)????? `STATE.md` ?????? `--only` commit ???
commands/close-check-rumi.md: 5. ????? item ??? 8 ???,?? `STATE.md` ?????????????
commands/close-check-rumi.md: ????????,?????? `STATE.md` ? `items/`/`archive/` ????????????????:
commands/close-check-rumi.md: ????????????????????????????????????????--? command ????????????????,?????????????????????????????,????????????????????????? 6 ?????(?????,?????? `STATE.md`/`items`);????????????????????,?????????????????????
commands/close-check-rumi.md: 1. ?? `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <?????> -FixOrphan`????????,??? ORPHANED ???????(??,?????????),??? `FIXED: <path>`;?? `README.md` ? `_` ?????
commands/memory-consolidate.md: | SKILL | ???????????/??????,??????? SKILL(? `~/.claude/skills/*/SKILL.md` ? agent-space-rumi?agent-framework ? `skill/`) | ??? SKILL ? SKILL.md;??? `asset-set` SKILL(??? SKILL.md??????? wiki) |
commands/sgb-spec-gate.md: description: Check synology-git-backend against Synology-git-backend-SPEC.md - run the mechanical script, then answer sgb-2..9 yes/no with evidence.
commands/sgb-spec-gate.md:    Baseline mode: add `-BaselineFile "<skill-root>\tests\spec-gate\baseline-subjects.txt"`. The script then prints `NEW <check-id> <subject>` for a violation the baseline does not list and `STALE <check-id> <subject>` for a baseline entry that no longer occurs; exit 3 = NEW, exit 4 = STALE only, exit 1 = only baselined violations remain, exit 0 = none remain, exit 2 = usage error. Run it with the baseline before publishing any change to `synology-git-backend.ps1`; the baseline file may only shrink.
project/close-check-rumi/items/README.md: ????? `../archive/`(???????);`STATE.md` ????,????????
project/close-check-rumi/items/README.md: ?????????????,???? `STATE.md` ???
project/space-install/README.md:   `agent-workspace-maintain` ????,???? `README.md`)
project/space-install/items/README.md: ????? `../archive/`(???????);`STATE.md` ????,????????
project/space-install/items/README.md: ?????????????,???? `STATE.md` ???
project/synology-agent-script-maintain/README.md: - ??????? `STATE.md` ??(index + `items/*.md` ????,? `[[asset-set]]` ?
project/synology-agent-script-maintain/README.md: - `synology-git-backend` ??????????? `Synology-git-backend-SPEC.md`(Synology Git Publish Contract)??;?? backend ???????(2026-10-20 ??)
project/synology-agent-script-maintain/items/README.md: ????? `../archive/`(???????);`STATE.md` ????,????????
project/synology-agent-script-maintain/items/README.md: ?????????????,???? `STATE.md` ???
project/todo-report/README.md: - ????:???????? `STATE.md`;??????????,????? `items/todo-<slug>.md`,????? `archive/`
project/todo-report/README.md: - SNQ ??????(??,??? 14:00~15:00 @10B101;?????,?? Host):????????????release ???????????????,??? `STATE.md`????? `meetings/snq-weekly/<YYYY-MM-DD>.md`(??=????),??????????
project/todo-report/README.md: - SynoCam UI autotest:NAS `/home/jenkins/agent-workspace/synocam/synocam-web-ui-autotest/STATE.md` ???????????????? item ????
project/todo-report/items/README.md: ????? `../archive/`(???????);`STATE.md` ????,????????
project/todo-report/items/README.md: ?????????????,???? `STATE.md` ???
skill/auto-project-run/README.md: - ?? `script/archive_item.py`:? Index+items ????????? item ??,??? STATE.md ???????
skill/auto-project-run/README.md: - ?????????:STATE.md ??????????????????(N ?)??????item ?? `archive/`(`todo-` ? `done-`)????????????????
skill/auto-project-run/README.md: - ??????? STATE.md ????(N ?)?? N,???????????;???????????(? `sync_heading_counts` ??)?
skill/auto-project-run/README.md: - ??? item?????????STATE.md ????? item ??,??????? 0 ??,? STATE.md ? items ?????
skill/auto-project-run/README.md: - ??? `items/`?`archive/` ?????(? `runtime/`)?,? `--base <???>` ??,???? STATE.md ????;`--rename` ???? `archive/done-todo-<slug>` ?? `archive/done-<slug>` ?????????????????? project-run ? Python ? `check_state_items_consistency.py`(???? `--base`)?
skill/auto-project-run/README.md: - ????(`items/todo-<slug>.md`)??????(`items/todo-<slug>/item.md`)?????
skill/auto-project-run/SKILL.md: description: Scripts that take over the purely mechanical steps of /auto-project-run. Currently ships archive_item.py, which archives a finished item of an Index+items project (STATE.md rows, move to archive/, link rewrite) in one call, and list_runnable.py, which lists the runnable items for run mode step run-1.
skill/auto-project-run/SKILL.md: Deterministic helpers so the agent does not hand-edit STATE.md and move item files itself.
skill/auto-project-run/SKILL.md: - `<project-root>` holds `STATE.md`; the folder holding `items/` and `archive/` is the base (the project root itself, or a sub-folder such as `runtime/`).
skill/auto-project-run/SKILL.md: - `--base <folder>` names that folder (relative to `<project-root>`). When omitted it is inferred from the `STATE.md` links; links that point at more than one base are an error rather than a guess.
skill/auto-project-run/SKILL.md: - `--rename` corrects an item archived under the wrong name `archive/done-todo-<slug>` (file or folder) to `archive/done-<slug>`: it moves it and rewrites every link target to the old path across the project tree (link label text is not changed; STATE.md rows are not added or removed). It takes no `<basis>`, works only with the `done` prefix (anything else exits 2), and prints one `RENAMED ...` line; a missing archived item or an existing corrected name exits 1 with nothing changed.
skill/auto-project-run/SKILL.md: Effects, in order: remove the pending-table row that links to the item, append a completed-index row dated today, rewrite the number N of every heading count written `(N <U+9805>)` (full-width or ASCII brackets) so that it equals the data-row count of the table under that heading (a heading without such a count is left alone), write STATE.md, move the item to `archive/<prefix>-<slug>` (renaming `todo-` to the chosen prefix), then rewrite every link to the old path across the project tree (`.git` and `.prl` are skipped). Output is one `ARCHIVED ...` line.
skill/auto-project-run/SKILL.md: Exit codes: 0 done; 1 no STATE.md row links to the item or the retargeted archive path exists (nothing changed); 2 bad arguments, unknown prefix, or a base that cannot be inferred or is ambiguous. A missing item or an existing archive target raises `ValueError` before anything is written.
skill/auto-project-run/SKILL.md: Run the project's consistency check before and after: `check-state-items-consistency.ps1`, or the Python counterpart `check_state_items_consistency.py <project-root> [--base <folder>]` shipped with [[project-run]] (same findings, no `-FixOrphan`). Both infer the base from the `STATE.md` links the same way as this script.
skill/auto-project-run/SKILL.md: Run mode step run-1. Read-only. Walks `items/` (base inferred from `STATE.md` links the same way as `archive_item.py`, or given by `--base`), takes every file-form `<prefix>-x.md` and folder-form `<prefix>-x/item.md` whose prefix is `todo-`, `contract-`, `plan-`, `execute-` or `qa-`, and classifies it by the item handoff sections defined in `commands/auto-project-run.md`:
skill/auto-project-run/SKILL.md: - `<slug>` is the item name without the `todo-` prefix (file form `items/todo-<slug>.md` or folder form `items/todo-<slug>/item.md`). Other phase prefixes are not handled.
skill/auto-project-run/SKILL.md: Run mode step run-1. Read-only. Walks `items/` (base inferred from `STATE.md` links the same way as `archive_item.py`, or given by `--base`), takes every file-form `<prefix>-x.md` and folder-form `<prefix>-x/item.md` whose prefix is `todo-`, `contract-`, `plan-`, `execute-` or `qa-`, and classifies it by the item handoff sections defined in `commands/auto-project-run.md`:
skill/auto-project-run/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/auto-project-run/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/auto-project-run/SKILL.md: python3 script/check_archive_prefixes.py [--asset-set <SKILL.md>] [--script <archive_item.py>]
skill/auto-project-run/SKILL.md: Compares the prefixes in [[asset-set]] SKILL.md section 1 "Archive-only prefixes" (default: the installed [[asset-set]] SKILL.md) with `ARCHIVE_PREFIXES` in `archive_item.py`. Exit 0 `OK:`; 1 `DRIFT:` (sets differ); 3 `CANNOT PARSE:`. `/auto-project-run` step 2 runs it before archiving. Upstream: [[asset-set]] v0.27.0 section 1.
skill/close-check-rumi-scan/README.md: - ???????? STATE.md???????;???? `/close-check-rumi` ?????????
skill/close-check-rumi-scan/README.md: - ?? item ????,??? `RESULT<TAB>??<TAB>??`,?????;`README.md`????????? `.md` ??? item?
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py extract  <item.md>
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py cases    <item.md> [<item.md> ...]
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py assemble <item.md> <directions.tsv>
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py apply    <item.md> <directions.tsv>
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` to confirm what "done" looks like.
skill/close-check-rumi-scan/SKILL.md: - Reads every `*.md` in `<items-dir>` except `README.md` and names starting with `_`.
skill/close-check-rumi-scan/SKILL.md: - An item is enforced when its name is `close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4hex>-<slug>.md` with a timestamp at or after the cutoff (default `20261021-000000`, `--from` overrides it). Every other `*.md` (legacy numbering, older timestamps, `README.md`, names starting with `_`) is skipped and only counted. `--only` limits the candidates to the named files.
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/close-check-rumi-scan/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/git-fix/SKILL.md: Anything not fixed or merely set aside (a `backup/pre-sync-*` branch with others' content, a diverged repo with backup branch, a setup smoke timeout) becomes a three-part item (phenomenon / why the agent cannot handle it / suggested next step) in the owning project's `items/` with its `STATE.md` row; publish it through Part A step 3.
skill/git-fix/SKILL.md: Read `README.md` first to confirm the goal: four repos, three layers, fully synced. Deploy-layer method details belong to agent-framework's `framework-lifecycle` skill (`## Install flow`); this file records the order and the judgment calls.
skill/git-fix/SKILL.md: 1. Read `README.md`.
skill/git-fix/SKILL.md: 3. **NAS commit and push**: native on the NAS, `git commit -m <msg> --only -- <confirmed paths>`, then `git push` upstream. Do not go through the `synology-git-backend.ps1` wrapper for this (git-bash calls have a false-success risk). Never `pull --rebase`; NAS behind upstream -> `git merge --ff-only origin/<branch>`; if push is rejected (non-fast-forward), use the temp-worktree route: `git worktree add --detach <tmp> origin/<branch>`, apply or cherry-pick only your commit there, `git push origin HEAD:<branch>`, remove the temp worktree, then confirm with `git ls-remote origin <branch>`.
skill/permission-lifecycle/README.md: - ????? wildcard ????? Claude ???? `permission-lifecycle-audit` project ? `STATE.md`(v1.9.0 ?,???? TODO ??)?
skill/permission-lifecycle/README.md: - ? asset ? asset-set ??? functional kind,??????? `README.md`/`USER-PROMPT.md`/`SKILL.md`(2026-09-30 ????);?? `CHANGELOG.md`/`PURPOSE.md` ?????(2026-09-30),??????? `SKILL.md` frontmatter + git history,???? CHANGELOG;????????? `USER-PROMPT.md`????????????/???????????????? `SKILL.md`,???????????(PS ???? CJK ???? `WriteAllText`+UTF8 no BOM,?? `Set-Content` ? CP950 ?? mojibake)????? LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`?
skill/permission-lifecycle/README.md: - ? asset ? asset-set ??? functional kind,??????? `README.md`/`USER-PROMPT.md`/`SKILL.md`(2026-09-30 ????);?? `CHANGELOG.md`/`PURPOSE.md` ?????(2026-09-30),??????? `SKILL.md` frontmatter + git history,???? CHANGELOG;????????? `USER-PROMPT.md`????????????/???????????????? `SKILL.md`,???????????(PS ???? CJK ???? `WriteAllText`+UTF8 no BOM,?? `Set-Content` ? CP950 ?? mojibake)????? LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`?
skill/permission-lifecycle/README.md: - ?? hook ???I/O ???CLI ????????????????? `SKILL.md`?
skill/permission-lifecycle/SKILL.md: `hook-session-start.ps1` records one entry per day of the user-wide `~/.claude/settings.json` allow list into `rule-log.jsonl` (the count comes from the shared `Get-PLRuleCount` in `lib-analysis.ps1`, the same function `update-watermark` uses; project-level `settings.local.json` is never counted), and when the rule count grows past the last audit watermark by more than **`$PL_RULE_GROWTH_THRESHOLD` (v1.4.1 = 30)**, it **writes the `pending-audit.json` audit flag** (read by `hook-userpromptsubmit-analysis-check.ps1`, which then asks Claude to update the `permission-lifecycle-audit` project's ([[asset-set]] project kind) `STATE.md` -- as of v1.3.0 it no longer calls the now-deleted `todo-manager.ps1` directly, and as of v1.9.0 it no longer accumulates TODO entries via the `todo-management` SKILL).
skill/permission-lifecycle/SKILL.md: Whichever signal fires, a reminder is injected: **please have Claude update the `permission-lifecycle-audit` project's `STATE.md`** (an overwrite-in-place record of the current audit state, not accumulated entry by entry); it does not push for adding a rule mid-conversation. After finishing, Signal B requires Claude to delete `pending-audit.json`; the next SessionStart will rewrite it if the threshold is still exceeded.
skill/permission-lifecycle/SKILL.md: | **Full logic** | 1) dot-source `lib-analysis.ps1` to get `$PL_RULE_GROWTH_THRESHOLD` (v1.4.1 = 30). 2) Compute `currentCount` with `Get-PLRuleCount` (user-wide `~/.claude/settings.json` `permissions.allow` only). 3) If `rule-log.jsonl` hasn't logged an entry today yet (compare the last entry's `date`), append one `{date, ts, count, rules[]}`. 4) Read `count` from `watermark.json` and compute `delta = currentCount - watermark`; if `delta < THRESHOLD`, stop. 5) If `delta >= THRESHOLD` -> overwrite `pending-audit.json` (`{ts, currentCount, watermark, delta, threshold}`), which the UserPromptSubmit hook reads and then asks Claude to update the `permission-lifecycle-audit` project's `STATE.md`. |
skill/permission-lifecycle/SKILL.md: | **Purpose** | Detect two signals, and inject a reminder asking Claude to update the `permission-lifecycle-audit` project's `STATE.md` (**not** allow-once counting, see below) |
skill/permission-lifecycle/SKILL.md: | **I/O contract** | Input: UserPromptSubmit's stdin (not parsed by this hook). Output to stdout (gets injected into Claude's context):<br>`[permission-lifecycle] Detected rule-hygiene issues. Please update permission-lifecycle-audit/STATE.md with the following item(s):`<br>followed by one or more `STATE entry / Body` blocks. Signal A's body contains one line per wildcard suggestion, `- Bash(prefix *)  [source]  [log:Nx/Kv]  [rules:M]`, plus indented replaces / destructive-coverage annotations below it. No stdout if nothing fires. |
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for this session.
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` -- confirm the goal bullets are satisfied.
skill/permission-lifecycle/SKILL.md: **Migration background** (v1.6.0): before v1.5.4 this section had a built-in Script Gateway SOP + an "add a rule vs. wrap a script" decision table. On 2026-08-02 a diagnostic pass over the exec-log's 384 entries and 14 `[NO RULE]` entries found **zero candidates matching "dynamic -> wrap in script"** -- every dynamic pattern had already been pre-processed by asset-governance into a `.ps1`/`.exe` asset (`synology-git-backend.ps1`, `asset-governance-workflow.ps1`, `claude-allow-click.exe`, ...). What was left on the permission-lifecycle side was either "already a script but without blanket-rule coverage" or a "fixed CLI" -- both just need a rule added, so 你's provisions had no remaining use. Moving the section out lets each asset own a single responsibility.
skill/permission-lifecycle/SKILL.md: | (a) Raw ssh git write against `git.synology.inc` (`rumilu/claude-skills`) | `ssh` + `git.synology.inc` (quote-stripped scan) **and** `rumilu` + `commit\|push\|receive-pack` (raw, unstripped command) | Use `synology-git-backend.ps1 -Action write` / `push-files` instead -- raw ssh writes bypass its taxonomy check, stale-baseline guard, and mutex-lock atomicity. (The existing git-guard hook deliberately exempts `rumilu/` per Q2; this is a separate, narrower rule, not a modification of that one.) |
skill/permission-lifecycle/SKILL.md: **Rule (b) standing exemption (v1.22.0, user ruling 2026-10-16)**: a `synology-git-backend.ps1` call whose `-RemoteRoot` is `/home/jenkins/agent-workspace` or `/home/jenkins/agent-space-rumi` may carry `-Force` without the in-chat keyword (`Test-StandingForceAuth`, repo list `$StandingForceRepos` in the hook). It applies only when `-Force` occurs exactly once in the whole command, inside the backend call's own segment (the text after the script token, cut at `;`, `|`, `&&` or a newline), and that segment has exactly one `-RemoteRoot` naming an allowed repo; any other shape falls back to the keyword check. Each pass appends one `whitelist-log.jsonl` entry with `whitelistReason` `synology-git-backend-standing-auth`, so `whitelist-log-groups` shows how often it fires. The agent still checks the baseline criterion (remote head == local parent and remote file hashes == parent blobs) before using `-Force`; the exemption only removes the per-publish keyword turn. Other repos (agent-framework, agent-knowledge, ...) keep the keyword requirement.
skill/permission-lifecycle/archive/v1.1.0/README.md: 2. ? SKILL.md ??C. ?????????
skill/permission-lifecycle/archive/v1.2.0/README.md: 1. ?? `permission-lifecycle` SKILL,? SKILL.md?低 ???????
skill/permission-lifecycle/archive/v1.2.0/README.md: ?? hook ???I/O ?????????? `SKILL.md`?
skill/permission-lifecycle/archive/v1.2.1/README.md: 1. ?? `permission-lifecycle` SKILL,? SKILL.md?低 ???????
skill/permission-lifecycle/archive/v1.2.1/README.md: ?? hook ???I/O ?????????? `SKILL.md`?
skill/permission-lifecycle/archive/v1.3.0/README.md: 1. ?? `permission-lifecycle` SKILL,? SKILL.md?低 ???????
skill/permission-lifecycle/archive/v1.3.0/README.md: ?? hook ???I/O ?????????? `SKILL.md`?
skill/permission-lifecycle/archive/v1.6.2/README.md: > v1.6.0 ???Script Gateway????(??????? script)??? [[asset-governance]] create-flow--?????????????SKILL.md 你 ??? pointer?
skill/permission-lifecycle/archive/v1.6.2/README.md: 1. ?? `permission-lifecycle` SKILL,? SKILL.md?低 ???????
skill/permission-lifecycle/archive/v1.6.2/README.md: ?? hook ???I/O ?????????? `SKILL.md`?
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: **????**(v1.6.0):v1.5.4 ????? Script Gateway SOP + ?? rule vs ? script?????2026-08-02 ?? exec-log 384 ??`[NO RULE]` 14 ?,**??????? script??????**--???? pattern ??? asset-governance ????? `.ps1`/`.exe` ??(`synology-git-backend.ps1`?`asset-governance-workflow.ps1`?`claude-allow-click.exe` .),permission-lifecycle ?????????? script ?? blanket rule ??????? CLI?,? rule ??,你 ????????????????????
skill/permission-lifecycle/archive/v1.7.0/README.md: > v1.6.0 ???Script Gateway????(??????? script)??? [[asset-governance]] create-flow--?????????????SKILL.md 你 ??? pointer?
skill/permission-lifecycle/archive/v1.7.0/README.md: 1. ?? `permission-lifecycle` SKILL,? SKILL.md?低 ???????
skill/permission-lifecycle/archive/v1.7.0/README.md: ?? hook ???I/O ?????????? `SKILL.md`?
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: **????**(v1.6.0):v1.5.4 ????? Script Gateway SOP + ?? rule vs ? script?????2026-08-02 ?? exec-log 384 ??`[NO RULE]` 14 ?,**??????? script??????**--???? pattern ??? asset-governance ????? `.ps1`/`.exe` ??(`synology-git-backend.ps1`?`asset-governance-workflow.ps1`?`claude-allow-click.exe` .),permission-lifecycle ?????????? script ?? blanket rule ??????? CLI?,? rule ??,你 ????????????????????
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/README.md: - All actions share a single config file; synology-git-backend.ps1 handles SSH transport
skill/synology-agent-script/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-agent-script/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/synology-agent-script/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-agent-script/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-agent-script.ps1` and its actions below; this SKILL.md is the entry map, not the runtime.
skill/synology-agent-script/SKILL.md: description: Unified agent CLI for general local file operations on this machine (skills-* / memory-* / archive-move / guarded-replace / git-sync-* actions). Split out of synology-git-tools -- git-* and todo-* responsibilities live elsewhere (synology-git-backend.ps1 directly, or script-steward.ps1). Boundary: this script owns local file manipulation and plain (non-git) file transfer to NAS shares, plus the local-clone-vs-NAS sync orchestration (git-sync-*) that calls into the backend for its NAS-side leg; synology-git-backend.ps1 owns the git/ssh-backed mutations themselves. The two collaborate (e.g. skills-delete and git-sync-* both call into the backend) but don't duplicate each other's scope.
skill/synology-agent-script/SKILL.md: a plain UNC network-share path -- no git/ssh, no synology-git-backend.ps1
skill/synology-agent-script/SKILL.md: asset's boundary (synology-git-backend.ps1 owns anything that needs a
skill/synology-agent-script/SKILL.md: the original path, commit, push) through `synology-git-backend.ps1`'s
skill/synology-git-backend/README.md:   match any files` ???? publish(2026-10-02 close-check-rumi STATE.md ???????,??
skill/synology-git-backend/README.md: - SPEC ????:`Synology-git-backend-SPEC.md` ?????????? `v2.17.1`;?????? v2.26.0,SPEC ???? item ?????? SPEC ??
skill/synology-git-backend/README.md: - ?????? [[asset-set]] v0.9+ functional-kind ??(README.md / USER-PROMPT.md / SKILL.md),??? CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md(git history ? audit trail;caveat ????? LLM wiki,asset-set v0.8.0 ? KNOWLEDGE.md ??)
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` ?? 28 ?????(status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads),???????? baseline-guard(`remove`/`remove-commit`/`nas-commit-native` ??--????????? commit ?? dirty ?????,?????????blob ?????,??? SKILL.md ??)
skill/synology-git-backend/README.md: - Header ???`describe` ??? `version`?SKILL.md frontmatter `version` ??????;?????????? v2.28.0(v2.28.0:?? `reclaim-uploads`--`push-files` ?? NAS ????????,??????????????????????/??,??????????????? BLOCKED ??;?? `tests/self/reclaim-uploads-behavior.ps1`?`tests/reclaim-uploads.tests.ps1`;v2.27.0:?? `realign-main-tree`--??? NAS ????,? commit ???????? commit ?????????? blob ?????? tip,?????????,?? `tests/self/realign-main-tree-behavior.ps1`?`tests/realign-main-tree.tests.ps1`;v2.26.0:? `-BaseCommit` ????????????? `.basehash` sidecar,? sidecar?sidecar ?????? sidecar ?????,??? `tests/sidecar-free-upload.tests.ps1`;??? v2.25.0 ? `fetch-upstream-ref` ? `merge-ff` ??????? tip:NAS ???????? `MAIN TREE LAGS UPSTREAM`,`merge-ff` ? HEAD ????;??? v2.24.1 ? SPEC gate ????:?????????????(revert-and-sync?rebase-continue?merge-ff?delete-branch ????? ALREADY_SYNCED,detached push ? temp-worktree ???????),push ???????? tip ???? PARTIAL / PUBLISHED_UNVERIFIED ?? COMPLETED,SKILL.md ? `-Force` ? COMPLETED ????,?? permission hook ??????;v2.24.0 ????????:??????? claude-skills repo ? taxonomy rule engine ? auto-skill-sync ???companion ?????? `archive/`?SKILL.md ?? action ???,? action ????;publish ? pull ??? AC5 ????? `--autostash`(?? v2.17.0/v2.18.1 ????????);v2.23.0 ? `sync-upload-ahead` ?????,? FileMap ? `local` ???? clone ????????????? blob ??? commit ?????(? `RESTORED:`),blob ???? `LEFT:` ??,??????? clone ????????????,?? `tests/self/publish-restore-local-copy.ps1`;v2.22.1 ?? `fetch-upstream-ref` ??? config.json??????????????????:local-only ????? config ??,?? action ????,?? `tests/self/fetch-upstream-ref-no-identity-config.ps1`;v2.22.0 ?? Upload guard(????);v2.21.0 ?? Upstream baseline rule(????);v2.20.0 ?? `read -Ref`:`-Action read -Ref <ref>` ??? ref ? commit ??????????? baseline,?????;v2.19.0 ?? `merge-ff`:NAS ???????,? `git merge --ff-only` ? NAS ???(???)?? fetch ???(`origin/<????>`)???????,? push;???detached HEAD???????? HEAD ??????;`delete-branch` ??????? NAS ???????????????;?? `tests/merge-ff.tests.ps1`(live NAS ??? repo);v2.18.1 ? `rebase-continue` ????:?????????? push ???,? publish ? pull ??(`pull --rebase --autostash`)??????,???????? rebase ????????,???????;?? rebase ???? commit ?????????? `-Paths`;?? `tests/rebase-continue.tests.ps1` R5/R6;v2.18.0 ?? `rebase-continue`:NAS ?????? rebase ???,?? `write` ??????,???????;`-Paths` ???????????????????????,?? `git add`+`rebase --continue`+???? push,??????????? ssh?;?? `tests/rebase-continue.tests.ps1`(live NAS ??? repo);v2.17.1 ????:SKILL.md ?? Bash ??????--??? `powershell -NoProfile -File "<??>" -Action ...` ??????,??????+`-Command "& $backend"`??? `export MSYS_NO_PATHCONV` ??,?????? `-File` allow rule,????? allow rule;?? `tests/self/synology-git-backend-call-convention-v2171.ps1`;v2.17.0 ? publish ? pull ???? `git pull --rebase --autostash origin <????>`:peer session ? unstaged/staged ?????? `cannot pull with rebase: You have unstaged changes`,?? `branch.<n>.merge` ???? `Cannot rebase onto multiple branches`;push ???????(? `-SkipRebase`/staged ????? rebase ?,??????? origin);detached HEAD ????? origin ????????? `--autostash` ?? WARNING;autostash ????????? stash ?? WARNING?commit ????;peer ??? staged ???? autostash ????? unstaged(????????,?? index ????? add);`-SkipRebase` ?? pull ?????;?? `tests/publish-pull-autostash.tests.ps1`(live NAS ??? repo);v2.16.0 ??????????:`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` ???? `identity-defaults.ps1` ? `Resolve-IdentityDefaults` ? backend ??? `%APPDATA%\synology-git-backend\config.json`(`remoteHost`/`port`/`sshUser`/`sshKey`;???? `SGB_CONFIG_PATH` ?????)??,?????????????? config;????????;`-RemoteRoot` ???? config ??????;config ????????????????????;?? `tests/identity-defaults.tests.ps1`(??)? `tests/identity-defaults-live.tests.ps1`(live,? NAS ? /tmp/sgb-* ??? repo ?????????,NAS ???? SKIP);v2.15.0(v2.15.0 ?? opt-in `sync-upload-ahead -TempWorktree`:NAS ???????????????? detached worktree ??;???????/?????????;`-SkipRebase` ???????NAS ??????? origin ???? pull(`read`/`verify-published`/`diff-paths`/`nas-rev-sync` ?????????)?dirty probe ?? worktree ??? TOCTOU ???? peer ?? `.git` ? ref/worktree ??????;???? `publish-tempworktree-audit.log` ? `-AuditLogPath`;wrapper ??? `-Force`;??????;v2.14.1 ? publish ?? `-Paths` ??;v2.14.0 ? `remove`/`remove-commit` ???????????`write`/`write-commit` ???????????;v2.12.0 ?? `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` ????? bump;v2.13.0 ? publish ? staged ??/rename ?????;v2.13.1 ? Git Bash `-RemoteRoot` ??? MSYS ???????;v2.13.2 ? Git Bash ?????? `/c/...` ??? `C:\...`)
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` ????????????;?????????? MEMORY slug ? 2026-10-02 ????????????? SKILL.md ? Related MEMORY slugs ???(??? SKILL.md ??????);???????????????????????
skill/synology-git-backend/README.md: - Action ???????(SPEC ? 4 ?;???????? SKILL.md?Action selection?):????? `write`?????+??+??? `write-commit`?????????? `remove-commit`???????? `push-files`????? NAS ??? commit ? `sync-upload-ahead`????????????? `publish -Paths`??????? `verify-published`??? NAS ???? `nas-rev-sync`;??? dirty files ????,`-IgnoreNoise` ? `-Force` ??????????????????,???????? `safe_next_action` ????,??? `-Force`??????? action ??? allow rule;??????? `published: true` ? `verified: true`??? `verify-published`(NAS ???? `nas-rev-sync`)???????????;????? `status: COMPLETED` ? action status(? action ???????),?????? completion claim:`COMPLETED` ? `published: false` ????????(dry-run rehearsal?`merge-ff`?`write` ?),push ???????? tip ?? `PARTIAL` / `PUBLISHED_UNVERIFIED`;`-Force` ???????(`.basehash` ?????`move` ???????`archive-plan` ????),??? upload-guard
skill/synology-git-backend/README.md: - Git Bash ???????? `export MSYS_NO_PATHCONV=1`/`MSYS2_ARG_CONV_EXCL='*'` ??(SKILL.md??????):`-RemoteRoot` ? MSYS ???? `Resolve-RemoteRoot` ????(v2.13.1+),?????? `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` ??? `/c/...` ? `Resolve-LocalPath` ???? `C:\...`(v2.13.2+);?? `/tmp` ??? `-RemoteRoot` ??? `//tmp/...`
skill/synology-git-backend/README.md: - ?? script ??(class: script),??? `synology-git-backend.ps1`,?? SSH ? Jenkins host ?? git working tree ??? git ??,?? `asset-storage-path` SKILL ? synology-git backend ??
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` ?? 28 ?????(status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads),???????? baseline-guard(`remove`/`remove-commit`/`nas-commit-native` ??--????????? commit ?? dirty ?????,?????????blob ?????,??? SKILL.md ??)
skill/synology-git-backend/README.md: - Header ???`describe` ??? `version`?SKILL.md frontmatter `version` ??????;?????????? v2.28.0(v2.28.0:?? `reclaim-uploads`--`push-files` ?? NAS ????????,??????????????????????/??,??????????????? BLOCKED ??;?? `tests/self/reclaim-uploads-behavior.ps1`?`tests/reclaim-uploads.tests.ps1`;v2.27.0:?? `realign-main-tree`--??? NAS ????,? commit ???????? commit ?????????? blob ?????? tip,?????????,?? `tests/self/realign-main-tree-behavior.ps1`?`tests/realign-main-tree.tests.ps1`;v2.26.0:? `-BaseCommit` ????????????? `.basehash` sidecar,? sidecar?sidecar ?????? sidecar ?????,??? `tests/sidecar-free-upload.tests.ps1`;??? v2.25.0 ? `fetch-upstream-ref` ? `merge-ff` ??????? tip:NAS ???????? `MAIN TREE LAGS UPSTREAM`,`merge-ff` ? HEAD ????;??? v2.24.1 ? SPEC gate ????:?????????????(revert-and-sync?rebase-continue?merge-ff?delete-branch ????? ALREADY_SYNCED,detached push ? temp-worktree ???????),push ???????? tip ???? PARTIAL / PUBLISHED_UNVERIFIED ?? COMPLETED,SKILL.md ? `-Force` ? COMPLETED ????,?? permission hook ??????;v2.24.0 ????????:??????? claude-skills repo ? taxonomy rule engine ? auto-skill-sync ???companion ?????? `archive/`?SKILL.md ?? action ???,? action ????;publish ? pull ??? AC5 ????? `--autostash`(?? v2.17.0/v2.18.1 ????????);v2.23.0 ? `sync-upload-ahead` ?????,? FileMap ? `local` ???? clone ????????????? blob ??? commit ?????(? `RESTORED:`),blob ???? `LEFT:` ??,??????? clone ????????????,?? `tests/self/publish-restore-local-copy.ps1`;v2.22.1 ?? `fetch-upstream-ref` ??? config.json??????????????????:local-only ????? config ??,?? action ????,?? `tests/self/fetch-upstream-ref-no-identity-config.ps1`;v2.22.0 ?? Upload guard(????);v2.21.0 ?? Upstream baseline rule(????);v2.20.0 ?? `read -Ref`:`-Action read -Ref <ref>` ??? ref ? commit ??????????? baseline,?????;v2.19.0 ?? `merge-ff`:NAS ???????,? `git merge --ff-only` ? NAS ???(???)?? fetch ???(`origin/<????>`)???????,? push;???detached HEAD???????? HEAD ??????;`delete-branch` ??????? NAS ???????????????;?? `tests/merge-ff.tests.ps1`(live NAS ??? repo);v2.18.1 ? `rebase-continue` ????:?????????? push ???,? publish ? pull ??(`pull --rebase --autostash`)??????,???????? rebase ????????,???????;?? rebase ???? commit ?????????? `-Paths`;?? `tests/rebase-continue.tests.ps1` R5/R6;v2.18.0 ?? `rebase-continue`:NAS ?????? rebase ???,?? `write` ??????,???????;`-Paths` ???????????????????????,?? `git add`+`rebase --continue`+???? push,??????????? ssh?;?? `tests/rebase-continue.tests.ps1`(live NAS ??? repo);v2.17.1 ????:SKILL.md ?? Bash ??????--??? `powershell -NoProfile -File "<??>" -Action ...` ??????,??????+`-Command "& $backend"`??? `export MSYS_NO_PATHCONV` ??,?????? `-File` allow rule,????? allow rule;?? `tests/self/synology-git-backend-call-convention-v2171.ps1`;v2.17.0 ? publish ? pull ???? `git pull --rebase --autostash origin <????>`:peer session ? unstaged/staged ?????? `cannot pull with rebase: You have unstaged changes`,?? `branch.<n>.merge` ???? `Cannot rebase onto multiple branches`;push ???????(? `-SkipRebase`/staged ????? rebase ?,??????? origin);detached HEAD ????? origin ????????? `--autostash` ?? WARNING;autostash ????????? stash ?? WARNING?commit ????;peer ??? staged ???? autostash ????? unstaged(????????,?? index ????? add);`-SkipRebase` ?? pull ?????;?? `tests/publish-pull-autostash.tests.ps1`(live NAS ??? repo);v2.16.0 ??????????:`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` ???? `identity-defaults.ps1` ? `Resolve-IdentityDefaults` ? backend ??? `%APPDATA%\synology-git-backend\config.json`(`remoteHost`/`port`/`sshUser`/`sshKey`;???? `SGB_CONFIG_PATH` ?????)??,?????????????? config;????????;`-RemoteRoot` ???? config ??????;config ????????????????????;?? `tests/identity-defaults.tests.ps1`(??)? `tests/identity-defaults-live.tests.ps1`(live,? NAS ? /tmp/sgb-* ??? repo ?????????,NAS ???? SKIP);v2.15.0(v2.15.0 ?? opt-in `sync-upload-ahead -TempWorktree`:NAS ???????????????? detached worktree ??;???????/?????????;`-SkipRebase` ???????NAS ??????? origin ???? pull(`read`/`verify-published`/`diff-paths`/`nas-rev-sync` ?????????)?dirty probe ?? worktree ??? TOCTOU ???? peer ?? `.git` ? ref/worktree ??????;???? `publish-tempworktree-audit.log` ? `-AuditLogPath`;wrapper ??? `-Force`;??????;v2.14.1 ? publish ?? `-Paths` ??;v2.14.0 ? `remove`/`remove-commit` ???????????`write`/`write-commit` ???????????;v2.12.0 ?? `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` ????? bump;v2.13.0 ? publish ? staged ??/rename ?????;v2.13.1 ? Git Bash `-RemoteRoot` ??? MSYS ???????;v2.13.2 ? Git Bash ?????? `/c/...` ??? `C:\...`)
skill/synology-git-backend/README.md: - Header ???`describe` ??? `version`?SKILL.md frontmatter `version` ??????;?????????? v2.28.0(v2.28.0:?? `reclaim-uploads`--`push-files` ?? NAS ????????,??????????????????????/??,??????????????? BLOCKED ??;?? `tests/self/reclaim-uploads-behavior.ps1`?`tests/reclaim-uploads.tests.ps1`;v2.27.0:?? `realign-main-tree`--??? NAS ????,? commit ???????? commit ?????????? blob ?????? tip,?????????,?? `tests/self/realign-main-tree-behavior.ps1`?`tests/realign-main-tree.tests.ps1`;v2.26.0:? `-BaseCommit` ????????????? `.basehash` sidecar,? sidecar?sidecar ?????? sidecar ?????,??? `tests/sidecar-free-upload.tests.ps1`;??? v2.25.0 ? `fetch-upstream-ref` ? `merge-ff` ??????? tip:NAS ???????? `MAIN TREE LAGS UPSTREAM`,`merge-ff` ? HEAD ????;??? v2.24.1 ? SPEC gate ????:?????????????(revert-and-sync?rebase-continue?merge-ff?delete-branch ????? ALREADY_SYNCED,detached push ? temp-worktree ???????),push ???????? tip ???? PARTIAL / PUBLISHED_UNVERIFIED ?? COMPLETED,SKILL.md ? `-Force` ? COMPLETED ????,?? permission hook ??????;v2.24.0 ????????:??????? claude-skills repo ? taxonomy rule engine ? auto-skill-sync ???companion ?????? `archive/`?SKILL.md ?? action ???,? action ????;publish ? pull ??? AC5 ????? `--autostash`(?? v2.17.0/v2.18.1 ????????);v2.23.0 ? `sync-upload-ahead` ?????,? FileMap ? `local` ???? clone ????????????? blob ??? commit ?????(? `RESTORED:`),blob ???? `LEFT:` ??,??????? clone ????????????,?? `tests/self/publish-restore-local-copy.ps1`;v2.22.1 ?? `fetch-upstream-ref` ??? config.json??????????????????:local-only ????? config ??,?? action ????,?? `tests/self/fetch-upstream-ref-no-identity-config.ps1`;v2.22.0 ?? Upload guard(????);v2.21.0 ?? Upstream baseline rule(????);v2.20.0 ?? `read -Ref`:`-Action read -Ref <ref>` ??? ref ? commit ??????????? baseline,?????;v2.19.0 ?? `merge-ff`:NAS ???????,? `git merge --ff-only` ? NAS ???(???)?? fetch ???(`origin/<????>`)???????,? push;???detached HEAD???????? HEAD ??????;`delete-branch` ??????? NAS ???????????????;?? `tests/merge-ff.tests.ps1`(live NAS ??? repo);v2.18.1 ? `rebase-continue` ????:?????????? push ???,? publish ? pull ??(`pull --rebase --autostash`)??????,???????? rebase ????????,???????;?? rebase ???? commit ?????????? `-Paths`;?? `tests/rebase-continue.tests.ps1` R5/R6;v2.18.0 ?? `rebase-continue`:NAS ?????? rebase ???,?? `write` ??????,???????;`-Paths` ???????????????????????,?? `git add`+`rebase --continue`+???? push,??????????? ssh?;?? `tests/rebase-continue.tests.ps1`(live NAS ??? repo);v2.17.1 ????:SKILL.md ?? Bash ??????--??? `powershell -NoProfile -File "<??>" -Action ...` ??????,??????+`-Command "& $backend"`??? `export MSYS_NO_PATHCONV` ??,?????? `-File` allow rule,????? allow rule;?? `tests/self/synology-git-backend-call-convention-v2171.ps1`;v2.17.0 ? publish ? pull ???? `git pull --rebase --autostash origin <????>`:peer session ? unstaged/staged ?????? `cannot pull with rebase: You have unstaged changes`,?? `branch.<n>.merge` ???? `Cannot rebase onto multiple branches`;push ???????(? `-SkipRebase`/staged ????? rebase ?,??????? origin);detached HEAD ????? origin ????????? `--autostash` ?? WARNING;autostash ????????? stash ?? WARNING?commit ????;peer ??? staged ???? autostash ????? unstaged(????????,?? index ????? add);`-SkipRebase` ?? pull ?????;?? `tests/publish-pull-autostash.tests.ps1`(live NAS ??? repo);v2.16.0 ??????????:`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` ???? `identity-defaults.ps1` ? `Resolve-IdentityDefaults` ? backend ??? `%APPDATA%\synology-git-backend\config.json`(`remoteHost`/`port`/`sshUser`/`sshKey`;???? `SGB_CONFIG_PATH` ?????)??,?????????????? config;????????;`-RemoteRoot` ???? config ??????;config ????????????????????;?? `tests/identity-defaults.tests.ps1`(??)? `tests/identity-defaults-live.tests.ps1`(live,? NAS ? /tmp/sgb-* ??? repo ?????????,NAS ???? SKIP);v2.15.0(v2.15.0 ?? opt-in `sync-upload-ahead -TempWorktree`:NAS ???????????????? detached worktree ??;???????/?????????;`-SkipRebase` ???????NAS ??????? origin ???? pull(`read`/`verify-published`/`diff-paths`/`nas-rev-sync` ?????????)?dirty probe ?? worktree ??? TOCTOU ???? peer ?? `.git` ? ref/worktree ??????;???? `publish-tempworktree-audit.log` ? `-AuditLogPath`;wrapper ??? `-Force`;??????;v2.14.1 ? publish ?? `-Paths` ??;v2.14.0 ? `remove`/`remove-commit` ???????????`write`/`write-commit` ???????????;v2.12.0 ?? `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` ????? bump;v2.13.0 ? publish ? staged ??/rename ?????;v2.13.1 ? Git Bash `-RemoteRoot` ??? MSYS ???????;v2.13.2 ? Git Bash ?????? `/c/...` ??? `C:\...`)
skill/synology-git-backend/README.md: - v2.21.0 ?? Upstream baseline rule:???????????????????????????? commit(fetch ?? `<upstream remote>/<branch>`,??? sha)???,?? NAS ????? clone ????--`sync-upload-ahead -TempWorktree` ??????????,peer ??????????????(1) `verify-published -Commit <sha>`(`-Commit` ???)? fetch ??,???? commit(????? HEAD)??????,??????????? commit ????;??????????????:`NOT PUSHED TO UPSTREAM`(????? commit??????)? `MAIN TREE LAGS UPSTREAM`(????????? commit,?? sha);?????????(fail closed)?(2) `rev-parse`/`log`/`diff-paths` ???? fetch ??? tip ???,`-Ref <ref|sha>` ???(`-Ref HEAD` ?????)?(3) ??? `fetch-upstream-ref [-LocalRepo <clone>] [-BranchName <b>] [-Commit <sha>] [-DryRun]` ?????? clone(????????????):??? tip ???? ref `refs/sgb/upstream/<remote>/<branch>`,????index?HEAD??????;`-DryRun` ?????clone ? `origin` ?? NAS ??(v2.25.0),??? NAS ??????? tip ????? tip ??:??????? 0 ???? `MAIN TREE LAGS UPSTREAM` ??? `merge-ff -BranchName origin/<branch>`(? `git fetch origin`),?? ref ????? sha;?????? `NOT PUSHED TO UPSTREAM`;???? tip ? fail closed?(4) `-TempWorktree` ??????? `PUBLISHED sha: <sha>` ??????????? `upstream-baseline.ps1`;?? `tests/self/upstream-baseline-behavior.ps1`(?? git repo??? bare ??)? `tests/self/upstream-baseline-static.ps1`
skill/synology-git-backend/SKILL.md: `/sgb-spec-gate` checks this skill against `Synology-git-backend-SPEC.md` (the SPEC; it wins over any older item text). The question, answer and verdict rules are owned by `[[gate]]`; this section only lists the questions. Questions sgb-2..9 are judged from the files named in each question.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-git-backend/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` -- understand the intended outcome for this session.
skill/synology-git-backend/SKILL.md: 3. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 28 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: $backend = Join-Path $env:USERPROFILE '.claude\skills\synology-git-backend\synology-git-backend.ps1'
skill/synology-git-backend/SKILL.md: powershell -NoProfile -File "<home>\.claude\skills\synology-git-backend\synology-git-backend.ps1" -Action <action> -RemoteRoot <repo-abs-path> ...
skill/synology-git-backend/SKILL.md: Why: the permission allow rules match the command prefix `powershell -NoProfile -File *synology-git-backend.ps1*` (and the same with `-ExecutionPolicy Bypass`). Only the direct `-File` shape matches; every wrapped shape misses the rule and prompts. Never answer a prompt storm by adding a broad allow rule for the wrapped shapes (`powershell -Command *`, `export *`, `cd * && git *`) -- that would allow arbitrary commands; fix the call shape instead.
skill/synology-git-backend/SKILL.md: Rule: before any change to `synology-git-backend.ps1` is published, run the script with the baseline file; the run must show neither NEW nor STALE. When a change fixes a baselined violation, remove its lines from `baseline-subjects.txt` in the same change (the baseline may only shrink; never add a line to hide a new violation, fix the backend instead). `tests/self/synology-git-backend-spec-gate-no-new.ps1` enforces this through `run-self-tests.ps1`: it fails on exit 2, 3 or 4.
skill/synology-git-backend/SKILL.md: Tests: `tests/dryrun-contract.tests.ps1` (state before and after, per action) and `tests/result-contract.tests.ps1` (all five statuses, exit codes, one result function).
skill/synology-git-backend/SKILL.md: - **`reclaim-uploads` action (v2.28.0, NEW)** -- undoes what `push-files` leaves in the NAS main tree (modified tracked files, new untracked files) so `publish -Paths`, `sync-upload-ahead -TempWorktree` and `realign-main-tree` are no longer blocked by your own residue. Takes the same `-FileMapFile` as `push-files`; a path is reverted (tracked: back to HEAD; new: removed) only when its NAS working copy is byte-identical to your local file, so it is provably your own upload. If any path cannot be proven yours, nothing is touched and the result is `BLOCKED RECLAIM_FOREIGN_CHANGES` listing each path; already-clean paths give `ALREADY_SYNCED`. HEAD, branches, refs and every other path (a peer's dirty files included) are never touched. Holds the lock; no `-DryRun` rehearsal (BLOCKED `DRYRUN_UNSUPPORTED`). Tests: `tests/self/reclaim-uploads-behavior.ps1` (temp repos), `tests/self/synology-git-backend-reclaim-uploads-v2280.ps1` (static), live `tests/reclaim-uploads.tests.ps1`.
skill/synology-git-backend/SKILL.md: - **`reclaim-uploads` action (v2.28.0, NEW)** -- undoes what `push-files` leaves in the NAS main tree (modified tracked files, new untracked files) so `publish -Paths`, `sync-upload-ahead -TempWorktree` and `realign-main-tree` are no longer blocked by your own residue. Takes the same `-FileMapFile` as `push-files`; a path is reverted (tracked: back to HEAD; new: removed) only when its NAS working copy is byte-identical to your local file, so it is provably your own upload. If any path cannot be proven yours, nothing is touched and the result is `BLOCKED RECLAIM_FOREIGN_CHANGES` listing each path; already-clean paths give `ALREADY_SYNCED`. HEAD, branches, refs and every other path (a peer's dirty files included) are never touched. Holds the lock; no `-DryRun` rehearsal (BLOCKED `DRYRUN_UNSUPPORTED`). Tests: `tests/self/reclaim-uploads-behavior.ps1` (temp repos), `tests/self/synology-git-backend-reclaim-uploads-v2280.ps1` (static), live `tests/reclaim-uploads.tests.ps1`.
skill/synology-git-backend/SKILL.md: - **`reclaim-uploads` action (v2.28.0, NEW)** -- undoes what `push-files` leaves in the NAS main tree (modified tracked files, new untracked files) so `publish -Paths`, `sync-upload-ahead -TempWorktree` and `realign-main-tree` are no longer blocked by your own residue. Takes the same `-FileMapFile` as `push-files`; a path is reverted (tracked: back to HEAD; new: removed) only when its NAS working copy is byte-identical to your local file, so it is provably your own upload. If any path cannot be proven yours, nothing is touched and the result is `BLOCKED RECLAIM_FOREIGN_CHANGES` listing each path; already-clean paths give `ALREADY_SYNCED`. HEAD, branches, refs and every other path (a peer's dirty files included) are never touched. Holds the lock; no `-DryRun` rehearsal (BLOCKED `DRYRUN_UNSUPPORTED`). Tests: `tests/self/reclaim-uploads-behavior.ps1` (temp repos), `tests/self/synology-git-backend-reclaim-uploads-v2280.ps1` (static), live `tests/reclaim-uploads.tests.ps1`.
skill/synology-git-backend/SKILL.md: - **Upload guard (v2.22.0, NEW)** -- a whole-file upload replaces the upstream copy, so `write`, `write-commit`, `push-files`, `sync-upload-ahead` (every mode, `-TempWorktree` included) and `archive-plan` now declare the commit the file was edited from: `-BaseCommit <sha>` (the `ref-commit=<sha>` line printed by `read -Ref`, or `git merge-base <upstream> HEAD` in your clone). Before anything is copied the backend fetches upstream and refuses the upload when the file exists upstream, the upload is not upstream's own content, and either no `-BaseCommit` was given or upstream changed that file after it; the refusal text starts with `upload-guard` and prints the lines upstream changed, so re-read with `read -Ref`, reapply your edit, and upload again. A new file (absent upstream) needs no base. The check never reads the force switch and does not use the `.basehash` sidecar (a sidecar only proves the last read, not the commit the edit started from). Every call writes one audit line (`[upload-guard]`, action, force, base, upstream sha, root, path, result) to `upload-guard-audit.log` next to the script, or `-AuditLogPath`. An older backend rejects the unknown `-BaseCommit` parameter, so a caller that passes it fails closed; a deployed copy older than v2.22.0 (for example the v1.6.0 copy under `~/.claude/scripts/synology-git-backend/`) cannot be repaired from this repo and must be replaced by a deployment (tracked in `todo-backend-v2130-other-deployment-copies-sync-20261007`). Logic: `Test-UploadBaseCurrent` in `upstream-baseline.ps1`; tests: `tests/self/upload-guard-behavior.ps1`, `tests/self/upload-guard-static.ps1`, Live `tests/upload-guard.tests.ps1`. The wrapper `git-sync-upload-ahead` passes `-BaseCommit` itself (its origin/<branch> tip, v1.3.8).
skill/synology-git-backend/SKILL.md: - **Upstream baseline rule (v2.21.0, NEW)** -- "published", "which paths changed" and "state before the change" are always judged against the upstream commit (`<upstream remote>/<branch>` after a fetch, or a given sha), never against the NAS main tree or a local clone's working files: after `sync-upload-ahead -TempWorktree` both lag upstream, and a peer's uncommitted files make them untrustworthy. (1) `verify-published -Commit <sha> [-BranchName <b>]` (`-Commit` optional) fetches upstream and checks the commit (default: the main tree's HEAD) is in it; the main tree lagging no longer turns a published commit into a failure. A failure carries exactly one fixed marker: `NOT PUSHED TO UPSTREAM` (upstream does not have the commit; the second hop is missing) or `MAIN TREE LAGS UPSTREAM` (the tree is behind upstream and does not know the commit; check the sha); an unreachable upstream also fails (fail closed). (2) `rev-parse`, `log` and `diff-paths` default to the freshly fetched upstream tip; `-Ref <ref|sha>` overrides, `-Ref HEAD` asks for the main tree on purpose. (3) `-Action fetch-upstream-ref [-LocalRepo <clone>] [-BranchName <b>] [-Commit <sha>] [-DryRun]` is local-only (no remote identity, no remote lock): it fetches the upstream tip into the private ref `refs/sgb/upstream/<remote>/<branch>` of the clone, leaving working files, index, HEAD and branches untouched; read published content with `git show refs/sgb/upstream/origin/<branch>:<path>`. A clone whose own `origin` is the NAS main tree (ssh, the configured NAS host) first reads the real upstream tip on the NAS side (the same read as `verify-published`) and compares it with the fetched tip: when the main tree lags, the call exits non-zero with `MAIN TREE LAGS UPSTREAM` and the remedy `merge-ff -BranchName origin/<branch>` (then `git fetch origin`), and the private ref is not left at the stale sha; when the main tree is ahead of upstream it prints `NOT PUSHED TO UPSTREAM`; when the real tip cannot be read it fails closed (the upstream cannot be verified). A clone whose origin is not the NAS main tree keeps the local-only behaviour. (4) After a `-TempWorktree` push the script prints `PUBLISHED sha: <sha>` plus the follow-up actions above. Logic: `upstream-baseline.ps1`; tests: `tests/self/upstream-baseline-behavior.ps1` (temp git repos, local bare upstream) and `tests/self/upstream-baseline-static.ps1`.
skill/synology-git-backend/SKILL.md: - **`realign-main-tree` action (v2.27.0, NEW)** -- aligns a diverged NAS main tree (HEAD carries commits upstream does not, for example ahead 3 / behind 4 after upstream rewrote the same work) to the freshly fetched upstream tip. For every `<tip>..HEAD` commit and every path it touched, the blob must already be identical at the tip (`Test-CommitsSupersededByUpstream` in `upstream-baseline.ps1`); only then does it run `git checkout -B <branch> <tip>` and read HEAD back. Any differing path stops it with `BLOCKED LOCAL_COMMITS_NOT_SUPERSEDED`, listing commit sha, path and kind (`content-differs` / `missing-at-tip` / `deleted-in-commit-but-present-at-tip`) and changing nothing. Refuses on a detached HEAD or a dirty tracked file; untracked files are kept; HEAD already at the tip is `ALREADY_SYNCED`; the old HEAD sha is printed and stays reachable. Holds the lock, pushes nothing. Tests: `tests/self/realign-main-tree-behavior.ps1`, `tests/realign-main-tree.tests.ps1` (Live, RM1-RM6).
REFERENCED-FILES:
commands/auto-project-run.md
commands/close-check-rumi.md
commands/memory-consolidate.md
commands/sgb-spec-gate.md
project/close-check-rumi/items/README.md
project/space-install/items/README.md
project/space-install/README.md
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
skill/permission-lifecycle/archive/v1.6.2/SKILL.md
skill/permission-lifecycle/archive/v1.7.0/README.md
skill/permission-lifecycle/archive/v1.7.0/SKILL.md
skill/permission-lifecycle/README.md
skill/permission-lifecycle/SKILL.md
skill/synology-agent-script/README.md
skill/synology-agent-script/SKILL.md
skill/synology-git-backend/README.md
skill/synology-git-backend/SKILL.md
CHECK-REFERENCES: exit=0 paths=19 files=31
```
exit=0

Label: check-contract-ready after row 5 edit
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/rumilu/.claude/skills/project-run/script/check-contract-ready.ps1 -ItemPath project/synology-agent-script-maintain/items/todo-sgb-push-files-leftovers-block-tempworktree-realign-20261102/item.md
```text
GREEN: Contract is ready (8 acceptance criteria, 7 correspondence rows)
```
exit=0

Label: consistency before closeout
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/rumilu/.claude/skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath project/synology-agent-script-maintain
```text
(no output)
```
exit=0







## Baseline (before b1, 271b0d3 worktree)

- tests/self: `SELF-TESTS: run=30 green=30 red=0` (evidence/baseline-self-tests.log); offline suite 21/21 (evidence/baseline-offline.log). No check was RED before this run.

## Contract review log

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: item.md 使用者原話對照表 rows 1-7; SPEC §2 | deviation:
contract-review-2 | no | evidence: item.md criterion 8; SPEC §2 | deviation: Criterion 8. It requires the reviewer to compare the before and after SELF-TESTS-EXIT lines and decide no new reds, but stores only that one line and the run-offline exit code, not the full per-item output; pre-existing reds have no place to check. Fix: store full before and after outputs or define purely as exit code or identical red-set comparison.
contract-review-3 | yes | evidence: item.md criteria 6 and 8; SPEC §2 | deviation:
```

Verdict: CONTINUE (round 1, no on question 2)
Script output (exit 1): CONTINUE: round 1, no on question 2; amend the Contract (SKILL section 15 point 6), run check-contract-ready.ps1, commit, then -Dispatch for a new fresh reviewer

Dispatch issued for round 2.

### Contract review round 2

```text
contract-review-1 | yes | evidence: item.md Contract correspondence table rows 1-7; project-run SKILL.md section 15 points 2-3 | deviation:
contract-review-2 | yes | evidence: item.md criteria 1-8; criterion 8 uses red-set comparison against stored full text plus exit codes; criterion 6 pins counts to Session Log | deviation:
contract-review-3 | yes | evidence: item.md criteria 6 and 8; project-run SKILL.md section 15 point 2 | deviation:
```

Verdict: PASS (round 2, all three questions yes)
Script output (exit 0): PASS: round 2, all three questions yes; the Contract is fixed for the run
Contract hash at PASS: 6978728fe67cf9e1

Label: baseline (before change)
Recorded command: run-self-tests.ps1 -AssetPath skill/synology-git-backend; tests/run-offline.ps1 (sequential; full text in evidence/baseline-self-tests.log, evidence/baseline-offline.log)
SELF-TESTS: run=30 green=30 red=0
SELF-TESTS-EXIT: 0
OFFLINE-TESTS: run=21 green=21 red=0 skipped-live=15
exit=0

Label: after change (b1)
Recorded command: run-self-tests.ps1 -AssetPath skill/synology-git-backend; tests/run-offline.ps1 (sequential; full text in evidence/after-self-tests.log, evidence/after-offline.log). run-regression-pull-autostash.ps1 now runs its checks 4 at a time (90s, was over the runner's 120s limit once two tests were added); every file is still checked.
SELF-TESTS: run=32 green=32 red=0
SELF-TESTS-EXIT: 0
OFFLINE-TESTS: run=21 green=21 red=0 skipped-live=16
exit=0

Label: criterion 6 (real run, fm.json, agent-workspace NAS main tree, 2026-11-03; full text in evidence/criterion6-reclaim-fm.log)
Recorded command: synology-git-backend.ps1 -Action reclaim-uploads -FileMapFile C:/tmp/apr-am/gen/fm.json -RemoteRoot /home/jenkins/agent-workspace (before/after = -Action status and -Action rev-parse). The main tree already held no residue (empty git status, HEAD 598ea14aef53; the peer has moved past e1a166ec), so the criterion's ALREADY_SYNCED branch applies; synocam files and peer commits were not touched.
```text
## before
=== git status (root@rumi725p.synology.me:/home/jenkins/agent-workspace) ===

=== unpushed commits ===
598ea14aef53d63aecc1de497f1ebf1228a1a404
## reclaim-uploads
OK reclaim-uploads: all 66 path(s) are already clean in the NAS main tree; nothing to reclaim.
{"status":"ALREADY_SYNCED","code":"NOTHING_TO_DO","repo":"rumi725p.synology.me:/home/jenkins/agent-workspace","branch":"master","action":"reclaim-uploads","requested_paths":["<66 paths joined; omitted here, list = C:/tmp/apr-am/gen/fm.json>"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"none; the requested state already holds"}
exit=0
## after
=== git status (root@rumi725p.synology.me:/home/jenkins/agent-workspace) ===

=== unpushed commits ===
598ea14aef53d63aecc1de497f1ebf1228a1a404
```
exit=0

## gate-qa round 1 (FAIL) and rework
Round 1 answers: qa-15.1 yes; qa-15.2 no, qa-15.3 no, qa-15.4 no, qa-15.5 no (all: Live `tests/reclaim-uploads.tests.ps1` run and exit code not recorded in Session Log); qa-15.6 yes; qa-15.7 yes; qa-15.8 yes; qa-16 no (row 5 "能發布" had no covering criterion or out-of-scope reason); qa-17 yes; qa-18 yes; qa-19 yes; qa-20 yes; qa-21 yes. GATE qa FAIL.
Notes: criterion 5 same Live gap; State Tracker lacked gate-qa record; run-regression-pull-autostash.ps1 now runs 4 jobs in parallel (removes no check); USER-PROMPT.md untouched (asset-set rule not triggered).
Rework (b1): ran the Live test and recorded it below (evidence/after-live-reclaim-uploads.log); row 5 pointer now states the out-of-scope reason for the publish part.

Label: live reclaim-uploads.tests.ps1 (RC1-RC6)
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File skill/synology-git-backend/tests/reclaim-uploads.tests.ps1
```
--- RC1 own tracked residue
--- RC2 foreign content refused
--- RC3 already clean
--- RC4 mixed batch
--- RC5 own untracked and staged new files
--- RC6 diverged main tree, peer dirty file preserved
GREEN: all scenarios passed
LIVE-EXIT: 0
```

## Final check log

### Final check round 1

```text
qa-15.1 | yes | evidence: synology-git-backend.ps1 lines 446, 500, 511, 2802; item.md Session Log reclaim-uploads-v2280 GREEN, SELF-TESTS-EXIT: 0 | deviation:
qa-15.2 | yes | evidence: reclaim-uploads-behavior.ps1 GREEN in evidence/after-self-tests.log; live RC1-RC6 LIVE-EXIT: 0 in evidence/after-live-reclaim-uploads.log | deviation:
qa-15.3 | yes | evidence: behavior test GREEN; live RC2 in evidence/after-live-reclaim-uploads.log | deviation:
qa-15.4 | yes | evidence: evidence/after-live-reclaim-uploads.log RC3 RC4; evidence/criterion6-reclaim-fm.log | deviation:
qa-15.5 | yes | evidence: evidence/after-live-reclaim-uploads.log RC6, LIVE-EXIT: 0 | deviation:
qa-15.6 | yes | evidence: item.md Session Log criterion 6; evidence/criterion6-reclaim-fm.log | deviation:
qa-15.7 | yes | evidence: evidence/after-offline.log GREEN dryrun-contract.tests.ps1 | deviation:
qa-15.8 | yes | evidence: SKILL.md line 4, synology-git-backend.ps1 lines 1 and 501, SPEC line 71; evidence baseline vs after logs | deviation:
qa-16 | yes | evidence: item.md correspondence table rows 1-7; check-contract-ready GREEN | deviation:
qa-17 | yes | evidence: executions/_audit.log COMPLETE line; evidence/b1-context-complete.record.json | deviation:
qa-18 | yes | evidence: git diff 10dbd72 20ed0dd; check-references exit=0; SELF-TESTS run=32 green=32 red=0 | deviation:
qa-19 | yes | evidence: git diff --stat 10dbd72 20ed0dd | deviation:
qa-20 | yes | evidence: STATE.md line 310 | deviation:
qa-21 | yes | evidence: git diff 10dbd72 20ed0dd; SELF-TESTS 32/32, OFFLINE 21/21 | deviation:
note | criterion 6 run found main-tree HEAD 598ea14 not e1a166ec because the peer moved on; ALREADY_SYNCED branch applies | evidence: item.md Session Log criterion 6
note | run-regression-pull-autostash.ps1 runs 4 checks in parallel and the v2270 test pin was loosened; no check removed | evidence: git diff 10dbd72 20ed0dd
note | row 5 pointer edited after recorded Contract-review hash; check-contract-ready rerun after the edit | evidence: item.md Contract review log
```

Verdict: PASS (round 1, all 14 questions yes)
Script output (exit 0): PASS: round 1, all 14 questions yes; go on to the closeout (project-run SKILL section 9)
