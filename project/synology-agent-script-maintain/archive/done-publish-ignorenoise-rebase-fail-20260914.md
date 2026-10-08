---
source: STATE.md
source_heading: "2026-09-14 新增待辦：`publish -Paths <scope> -IgnoreNoise` 遇到 peer noise 檔仍會讓 `git pull --rebase origin` 失敗，需固化成 wrapper"
original_date: 2026-09-14
status: todo
---

## 2026-09-14 新增待辦：`publish -Paths <scope> -IgnoreNoise` 遇到 peer noise 檔仍會讓 `git pull --rebase origin` 失敗，需固化成 wrapper

**來源**：`C--ClaudeCode` session，`/close-session-check` 收尾檢查（Intent 2：token-saving opportunities），使用者明確指示記錄到本專案待辦。

**現象**：`synology-git-backend.ps1 -Action publish -Paths <scope> -IgnoreNoise` 只保護 commit 步驟不誤 add 到 scope 外的 dirty 檔案；但緊接著的 `git pull --rebase origin` 仍會因同一個 out-of-scope 的 peer noise 檔失敗（rebase 卡在別人未 commit 的變更上）。此時本地 commit 其實已經成功落地，只是沒推上去；正確修法是直接對 remote host 跑 `ssh ... "cd <repo> && git push origin master"`，不必重跑整個 publish、也不能碰別人的 dirty 檔（見 [[feedback_dont_force_push_others_dirty_tree]]）。這個模式已在近期 session 裡重複出現至少 3 次（`close-session-check` SKILL.md KNOWLEDGE INDEX 條目 `publish-ignorenoise-then-rebase-fails`、wiki inbox `session-20260914-103000-close-session-check-ignorenoise-rebase.md` 各記錄過至少一次），每次都要重新判斷「是不是又是這個已知現象」再手動繞。

**待辦動作**：固化成 wrapper（例如 `C:\ClaudeCode\work-script\` 或 `synology-git-backend.ps1` 本體內），讓 `publish` 偵測到「commit 成功、但 `pull --rebase` 因 out-of-scope 噪音檔失敗」時，自動改走「直接 SSH push」路徑並回報，不必每次由呼叫端手動判斷、手動下 SSH 指令。是否要走 Six Dimensions 稽核（`delegation-enhance`）評估後再固化，或直接在 script 端小幅修正（比照上方 2026-09-14 `-LocalFile`/`-Paths` 參數修正、`saferm.sh` 的「重複三次直接動手固化」模式），待後續評估。

**disposition**：待評估／待固化（尚未動手）。

**Priority**：Low-Medium（不阻斷任務，但重複發生會浪費多次手動判斷與繞行的 token）。

**2026-10-05 第四次復發佐證**：`C--ClaudeCode` session 對 `agent-workspace` 執行 `publish -Paths <scope> -IgnoreNoise`（新增 `project-running-maintain` 一筆待辦），commit 步驟成功但 `pull --rebase origin` 因另一 session 在 `asset-maintain/asset-maintenance/items/` 下的 4 個未提交刪除（staged `D`）而失敗；比照既有修法，不重跑 publish、不碰對方 dirty 檔，直接原生 `ssh ... "cd <repo> && git push origin master"` 推送成功（`eaf55eb..c323acf`）。再次確認此現象固定可用同一套手動繞法處理，固化成自動 fallback 的價值隨復發次數累加（目前累計至少 4 次）。

**2026-10-05 第五次復發佐證（`C:\Users\Synology` 機器，本輪 `/permissions-organize` + `/close-check-rumi`）**：
同一 session 內對 `agent-space-rumi` 連續執行 `write-commit -IgnoreNoise` 達 8 次（`permissions-organize`
待辦 Contract/Plan/Execute/QA 各一次、command 檔／manifest／STATE.md 收尾各一次、`close-check-rumi`
item 60/61 與其 STATE.md 索引各一次），其中 6 次都因同一時段另一個併發 session 持續寫入
`project/close-check-rumi/STATE.md`／新 item 檔而使 `pull --rebase origin` 失敗，每次都是「commit 已
成功落地、只差 push」，改用原生 `ssh ... git push origin HEAD` 全數成功，0 次例外。這次復發量是單一
session 內最密集的一次（6 次／同一 session），進一步佐證這不是偶發，而是「任何 scoped write-commit
若目標 repo 同時有其他 session 在寫」就幾乎必然觸發的固定模式，固化價值持續上升，建議提高評估優先序。


## Contract

**Path**: heavy (changes the governed asset `synology-git-backend`: script + SKILL.md/README.md + version bump). Decided 2026-10-08.

**Baseline / ruling (2026-10-08, user)**: the old todo text says "on failure, fall back to direct SSH push". Per user ruling, instead fix the root cause: publish's pull step becomes `git pull --rebase --autostash origin <current branch>` (branch from `git rev-parse --abbrev-ref HEAD` on the remote). This also absorbs `todo-pull-rebase-multiple-branches-20260908` (same line, bare `origin` without branch name).

**Scope**: `skill/synology-git-backend/synology-git-backend.ps1` publish/write-commit/remove-commit pull step (the `=== git pull --rebase origin ===` block, ~line 1310); matching SKILL.md/README.md text; version bump; regression test under `tests/`.

- **Acceptance criteria**:
   1. The publish pull step passes an explicit branch name (no bare `origin`), so `Cannot rebase onto multiple branches` cannot occur.
   2. The pull step uses `--autostash`, so an out-of-scope peer dirty file (unstaged M or staged D) no longer fails the pull; the peer's change is still present in the working tree afterwards.
   3. A regression test `publish-pull-autostash.tests.ps1` (RED before the change, GREEN after) reproduces both a peer dirty tracked file and a multi-branch-tracking remote, and asserts the publish ends with commit pushed and the dirty file intact.
   4. Existing publish tests (publish-dir-prefix-nested, publish-staged-deletion, publish-many-paths, publish-temp-worktree) still pass; `-SkipRebase` and `-DetachedPushBranch` behaviour unchanged.
   5. `SKILL.md` frontmatter version bumped, `README.md`/`SKILL.md` pitfall text updated (replaces the manual "ssh git push" workaround note), scripts stay pure ASCII.
   6. Both todo items are closed out (renamed done-, moved to archive/, STATE.md rows moved) and `check-state-items-consistency.ps1` exits 0.

**Known risk (accepted by user's choice)**: autostash pop can conflict if a peer file overlaps incoming upstream changes; git then keeps the stash and reports it -- the test must cover that this does not turn a pushed commit into a failure silently (warn, still push).

## State Tracker

- Current goal: publish pull step uses `git pull --rebase --autostash origin <branch>` (Contract above).
- Current phase / progress: QA done, closed out (archived).
- Completed: archive of noise-guard item; Contract; Plan + QA gate; backend v2.17.0 (pull + push by branch name), tests/publish-pull-autostash.tests.ps1 (P1-P6), v2170 self test, regression runner, SKILL/README docs.
- Blockers: none. Regression runner: check-remote-sync.tests.ps1 fails because /home/jenkins/claude-skills no longer exists on the NAS (pre-existing, unrelated to this change).
- Next step: QA (per-criterion PASS/FAIL, check-references, qa-coverage-verifier, consistency check), then closeout of both todos.
- Key working files: skill/synology-git-backend/{synology-git-backend.ps1,SKILL.md,README.md,tests/}.
- Pending decisions: none.

## Session Log

- 2026-10-08: Contract written after user chose autostash + explicit branch over fallback-push.
- 2026-10-08: Execute done. RED->GREEN for P1-P6 live test, v2170 self test, v2160 self test relaxed to >=2.16.0, runner 30/31 (see Blockers). Push is also by branch name (needed for the multi-merge case P3). Next: QA.

## Plan

**Reuse decision**: extend existing asset `synology-git-backend` (no new asset). Existing tests `publish-dir-prefix-nested.tests.ps1` / `publish-staged-deletion.tests.ps1` supply the local-bare-remote fixture pattern to copy.

**Single branch `pull-rebase-autostash-explicit-branch`** (skills: `synology-git-backend`, `asset-set`, `execute-item`), files touched:
- `skill/synology-git-backend/tests/publish-pull-autostash.tests.ps1` (new, RED first): fixture = bare origin with two branches tracked + a clone with a peer dirty tracked file (unstaged M) and a staged `D`; run publish scoped to another path; assert commit pushed to origin/master, `Cannot rebase onto multiple branches` absent, dirty file contents intact, plus a case that `-SkipRebase` and `-DetachedPushBranch` still skip the pull.
- `skill/synology-git-backend/synology-git-backend.ps1`: replace `git pull --rebase origin` (~line 1311) with `git pull --rebase --autostash origin "$(git rev-parse --abbrev-ref HEAD)"`; if the pull still fails because the autostash pop conflicts, emit a WARNING and still run the push (commit already landed); update header version note and the comment block.
- `skill/synology-git-backend/SKILL.md` + `README.md`: version bump (v2.16.0 -> v2.17.0), replace the manual "ssh git push" workaround pitfall text with the new behaviour; keep SKILL.md English, scripts pure ASCII.
- Closeout (after QA): rename the two todo items to done-, `git mv` into `archive/`, move both STATE.md rows (`todo-pull-rebase-multiple-branches-20260908`, `todo-publish-ignorenoise-rebase-fail-20260914`), update counts, rerun `check-state-items-consistency.ps1` to exit 0, upload to NAS.

**Criteria mapping**: 1 -> script change + test; 2 -> `--autostash` + test dirty-file-intact; 3 -> new tests file; 4 -> rerun the four existing publish tests; 5 -> SKILL.md/README.md bump + ASCII scan; 6 -> closeout step.

### Plan revision 1 (after Plan QA gate, 2026-10-08)

User ruling on the detached/no-remote-branch gap: fall back to the old bare form with a WARNING. Other QA findings folded in as plan details:
- Command construction: do NOT embed `$(...)` in the double-quoted PowerShell string (it would expand locally). Resolve the branch with a separate `Invoke-SSH` `git rev-parse --abbrev-ref HEAD`, then probe `git ls-remote --exit-code --heads origin <branch>`; branch literal `HEAD` or no remote ref -> run `git pull --rebase --autostash origin` (no branch) plus WARNING; else `git pull --rebase --autostash origin <Get-ShQuote branch>`.
- Autostash pop conflict: git exits 0 and keeps the stash, so detect it after the pull (`git stash list` count increase / `git diff --name-only --diff-filter=U`) and print a WARNING naming the stash; a genuine rebase failure still hard-fails (existing no-downgrade comment preserved).
- Keep the existing `$doRebase` staged-leftover skip (autostash is only used when the pull actually runs); document that.
- Tests in `publish-pull-autostash.tests.ps1`: (a) multi-merge repro via `git config --add branch.master.merge refs/heads/other`, confirmed RED on old code first; (b) peer unstaged M and staged D: `git status --porcelain` for those paths identical before/after (record whatever git really does; assert contents intact); (c) pop-conflict case warns and still pushes; (d) detached HEAD and no-remote-branch fall back; (e) `write-commit` and `remove-commit` each run once; (f) `-SkipRebase` and `-DetachedPushBranch` skip the pull.
- Regression set: also run `check-version-and-publish-scope`, `check-asset-shape`, `hook-version-check`, `nas-sync-actions`, `remove-prune-and-write-verify` and `tests/self/*`; update `tests/self/synology-git-backend-new-identity-defaults-v2160.ps1` version assertions for the bump.
- `revert-and-sync` and `sync-upload-ahead` do not go through this pull step (verified) -- unchanged. Docs: edit the exact pitfall lines in `SKILL.md` and `README.md` and rerun `check-asset-shape`.

## QA (2026-10-08)

- Criterion 1 PASS -- pull is `git pull --rebase --autostash origin <branch>`; P3 (multi-merge) and P7 (-SkipRebase + multi-merge) GREEN, no "multiple branches".
- Criterion 2 PASS -- P1 (unstaged M intact), P2 (peer staged D: deletion kept; measured: comes back unstaged ' D', documented), P4 (autostash conflict: WARNING, commit still pushed).
- Criterion 3 PASS -- tests/publish-pull-autostash.tests.ps1 P1-P7; RED against the old script before the change, GREEN after.
- Criterion 4 PASS -- publish-dir-prefix-nested, publish-staged-deletion, publish-many-paths, publish-temp-worktree all exit 0 after the QA rework; -SkipRebase/-DetachedPushBranch paths untouched (P6/P7, temp-worktree test).
- Criterion 5 PASS -- v2.17.0 in ps1 header, describe, SKILL.md, README; tests/self/synology-git-backend-pull-autostash-v2170.ps1 PASS; ASCII scan clean.
- Criterion 6 PASS -- both todos renamed done- and moved to archive/, STATE.md rows moved (112 done / 38 pending), check-state-items-consistency.ps1 exit 0.
- qa-coverage-verifier post-execution review: no Blocker/Major. Minor findings handled: push-by-name now also under -SkipRebase/staged-leftover (user ruling: implement; P7); ls-remote probe uses the full ref and branch via symbolic-ref; autostash index-state loss documented (user ruling after measurement); P6 discrimination covered by P7.
- check-references: associated files (close-check-rumi.md etc.) still hold.
- Known unrelated: tests/check-remote-sync.tests.ps1 fails because /home/jenkins/claude-skills no longer exists on the NAS.
