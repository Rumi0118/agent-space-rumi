# history (superseded Contract text)

## 2026-10-22 v1 criteria

**Acceptance criteria**

1. `powershell -NoProfile -File skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath agent-space-rumi/project/synology-agent-script-maintain` exits 0.
2. `STATE.md` of this project has one row for each of the 5 slugs local-queue-no-output-fetch, prl-lint-reject-nonascii-task-when-ascii-product, publish-paths-dirty-tree-fallback, sgb-stale-rebase-merge-autostash-recover, sgb-sync-upload-ahead-auto-read-baseline, and no other row of STATE.md changed (git diff of STATE.md shows only added lines).
3. `commands/close-check-rumi.md` Session-closing rule 1 (Intent 2 fixed actions filed to synology-agent-script-maintain) says to run `check-state-items-consistency.ps1 -ProjectPath <target project> -FixOrphan` on the target project and publish its `STATE.md` in the same commit as the new item; the deployed copy `commands/close-check-rumi.md` equals the repo copy `agent-space-rumi/commands/close-check-rumi.md`.
4. This project's `STATE.md` section "新項目記錄方式" states the same step for any new item (from any flow), and `skills/project-run/SKILL.md` section 6 "Out-of-scope needs" states that a filed item gets its `STATE.md` row (via `-FixOrphan`) before the item is published.
5. `skills/project-run/tests/self/self-test-check-state-items-consistency-fixorphan.ps1` still passes (exit 0) and the SKILL.md and README.md rules of project-run and close-check-rumi still hold after the change (no existing sentence contradicted; the added text only adds a step).
6. No file other than the ones named in criteria 2 to 4 and this item is changed (git status of agent-space-rumi and agent-framework).


## 2026-10-22 v1.1 criterion 6

6. Beyond the baseline-dirty files (the two `items/` files shown modified by `git -C agent-space-rumi status --short` before this run), the only changed files are: in agent-space-rumi `commands/close-check-rumi.md`, `P/STATE.md`, this item and its `.history.md`; in agent-framework `skills/project-run/SKILL.md` (`git -C <repo> status --short`).



## Superseded criterion 6 (v1.2, replaced at final check round 1)

6. `git -C agent-space-rumi diff --name-only f3dcef5` plus `git -C agent-space-rumi ls-files --others --exclude-standard` (ignoring paths under `__pycache__/`), minus the baseline-dirty file `project/synology-agent-script-maintain/items/todo-sgb-verify-published-shquote-closure-20261021.md`, lists only: `commands/close-check-rumi.md`, `project/synology-agent-script-maintain/STATE.md`, `project/synology-agent-script-maintain/items/todo-item-created-without-state-row-20261021.md`, `project/synology-agent-script-maintain/items/todo-item-created-without-state-row-20261021.history.md`; and `git -C agent-framework status --short` lists only `skills/project-run/SKILL.md`.

Reason: the old text pinned f3dcef5 and the flat file names, but section 12 folder conversion, closeout archiving and the section 6 follow-up filing change other paths; the framework publish also happened after a peer's d8c4bd8.
