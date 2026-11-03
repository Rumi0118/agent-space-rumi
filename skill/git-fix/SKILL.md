---
name: git-fix
description: Bring the four agent repos (agent-framework, agent-knowledge, agent-workspace, agent-space-rumi) to full three-layer sync (local clone / NAS working tree / upstream git.synology.inc), backing up other sessions' unpublished content to backup/pre-sync-* branches and then aligning (nothing lost, every layer ends clean), then repair the deploy layer via the /framework-install procedure and judge by re-running verify.
version: v0.5.1
metadata:
  asset_type: skill
  asset_class: skill
  asset_kind: functional
---

# git-fix

## Loading

Read `README.md` first to confirm the goal: four repos, three layers, fully synced. Deploy-layer method details belong to agent-framework's `framework-lifecycle` skill (`## Install flow`); this file records the order and the judgment calls.

NAS access goes only through `synology-git-backend.ps1` (`~/.claude/skills/synology-git-backend`, `-RemoteRoot /home/jenkins/<repo>`) and the `synology-agent-script` wrapper (Git Bash: `MSYS_NO_PATHCONV=1`); never native ssh on the NAS. When an action this procedure needs is missing, stop, record an item in synology-agent-script-maintain and add the action; do not work around it by hand. Local clones live under `~/.claude/<repo>`.

## Part A. Three-layer sync (per repo)

1. **Look first**: backend `nas-rev-sync` (NAS HEAD, upstream tip, ahead/behind, dirty count) and `status` (NAS porcelain); wrapper `git-sync-status` for the clone.
2. **Uncommitted NAS files** (the goal is sync; no file may stop it, and no content may be lost):
   - Confirmed this session's own, or traceable through `git log` / STATE / items to an author session that has ended with complete content -> commit it to the main branch (step 3).
   - Everything else (others' or unclear) -> **backup, then align**: backend `snapshot-backup -Align` builds `backup/pre-sync-<ts>` with a temporary index (parent HEAD), pushes it upstream, checks it on both hops, then keeps a tar copy of the files and resets and cleans the tree (ignored files kept). Without `-Align` it only backs up. Record an item (see Leftovers) with the branch name and the `FILE` lines it printed.
   - Never `stash` or `pull --rebase` (autostash hides content outside any branch).
3. **NAS commit and push**: backend `nas-commit-native -Paths <confirmed paths> -Message <msg>` (scoped commit of the already-dirty paths, then push). NAS behind upstream -> backend `merge-ff -BranchName origin/<branch>`; NAS diverged from upstream with commits already superseded upstream -> `realign-main-tree`. A clone commit goes through wrapper `git-sync-upload-ahead` (add `-TempWorktree` when the NAS tree is dirty with others' files), which also checks it with `verify-published`. Never `pull --rebase`.
4. **Local clone purely behind the NAS** (no local changes): wrapper `git-sync-ff`. Local uncommitted or untracked content in the clone is handled like step 2: runtime junk per step 6; anything else -> wrapper `git-snapshot-backup -Align` (snapshot on `backup/pre-sync-<ts>-clone`, pushed to the NAS and upstream and verified on both -- a backup that exists only in one clone is lost to every other machine and session; then a copy under `C:\ClaudeCode\tmp\.trash\` and a clean tree), then `git-sync-ff`. Record the branch and file list in the item.
5. **Local clone has content the NAS lacks** (local-only commits, `DIVERGED`): apply step 2's ownership judgment to each local-only commit.
   - This session's own, or traceable through `git log` / `_audit.log` / STATE / items to an author session that has ended with complete content (for example an execute-item branch logged `COMPLETE`) -> publish it with wrapper `git-sync-upload-ahead` (it rebases a clean diverged clone onto `origin/<branch>` and checks the result with `verify-published`).
   - Everything else -> `git branch backup/pre-sync-<YYYYMMDD-HHMMSS> HEAD` in the clone, sync it to the NAS and upstream with wrapper `git-sync-branches -Branches <backup-branch>` (state `SYNCED`), then `git checkout -B <branch> origin/<branch>` to align; record an item naming the backup branch and the commits.
   - No `merge --no-commit` trial. Dirty work tree -> `git-snapshot-backup -Align` first (step 4), then align.
6. **Untracked runtime junk** in a clone: for agent-framework run `clean-runtime.ps1 -ClonePath <clone>` (hook logs). Anything else (for example `__pycache__`, `delegate/` run output of the local queue): move it to `C:\ClaudeCode\tmp\.trash\<YYYYMMDD>\` (hooks block `rm -rf` and `find -delete`); do not delete.
7. **`restore-published.ps1 -ClonePath <clone>`** (framework-lifecycle script) for a `DIRTY` framework clone: exit 0 -> already upstream, restored, re-check; exit 1 -> `UNPUBLISHED` files, apply step 2's ownership judgment (own -> side branch `wip/<topic>-<yyyyMMdd>` with a pathspec commit; others' -> step 4 backup branch, then align); exit 2 -> refuse and report.
8. **Done** when all four repos show HEAD equal on every existing layer and a clean `git status`, with no exceptions. "A rule forbids it" is not a reason to stop short: find the backup-then-align route. Wording elsewhere (a caller command, an older item, a wiki note) that says to leave other sessions' WIP untouched is superseded by this goal: back it up, then align. "Left untouched, recorded as an item" is a failed run, not a finished one.
9. **Backup branches are synced too**: a `backup/pre-sync-*` branch that exists on fewer than three layers is itself an unsynced leftover; before aligning a clone (step 4/5) its row in `git-sync-branches` must be `SYNCED`, never align before that. The same holds for every branch already present before this run, not only the ones it creates: run `synology-agent-script` `git-sync-branches -RepoName <repo> -ClonePath ~/.claude/<repo> -RemoteRoot /home/jenkins/<repo> -PruneStale` (Git Bash: `MSYS_NO_PATHCONV=1`), which lists `refs/heads` on the three layers, pushes or fetches every branch to the missing or lagging layer without force, and reports per branch; `missing_count` and `mismatch_count` must both be 0. `-PruneStale` handles a remote-tracking ref whose branch is gone from the NAS: deleted when a local branch holds its tip or its patch is already on the main branch, otherwise restored as a local branch and synced in the same run. Branches it reports as diverged, checked out behind (`git-sync-ff` / `git-sync-upload-ahead`) or refused upstream are handled by the rules of this step, then it is run again. Syncing a branch does not finish its content: a branch holding authored commits that the main branch lacks (any commit whose message does not start with `backup:` or `sync:`, i.e. not a snapshot) gets step 5's ownership judgment per commit, so finished work (for example an execute-item branch logged `COMPLETE`, or an item archived as `done-`) is published onto the main branch instead of staying on a backup branch. Measure first with `python script/branch-absorb.py <clone>` (read-only; per branch and commit, the share of added lines already present verbatim in the main branch; `archive/*` is skipped): 100% -> already absorbed, nothing to publish; below 100% -> try the commit with `git merge-tree --write-tree <main> <branch>`, publish when it applies cleanly and the work is finished; when it conflicts with later main-branch edits of the same lines, merging it by hand could revert newer work, so close it with wrapper `git-archive-branches -Branches <b1,b2>` (each branch moves to `archive/<b>` on all three layers, content kept) and record one item per run listing each archived branch, commit and missing-line count (Leftovers), with the script's output as evidence. A branch it refuses (`clone-differs-from-nas`, `clone-only`, `clone-checked-out`) is synced or switched away from first, then archived again. An upstream push refused by the secret scanner (`GL-HOOK-ERR`) for text that is not a real secret: push the branch that holds the flagged commit with a later commit that removes the text, or a tree-identical commit (`git commit-tree <branch>^{tree} -p <merge-base>`) under `<branch>-squashed`; once the flagged commit is upstream, retry the original branch.

## Part B. Deploy layer (agent-framework and agent-space-rumi)

Start Part B only after Part A step 8 holds. If a verify in Part B reports the sync layer as `DIRTY` / `OUT_OF_DATE`, that is a Part A failure: go back to Part A step 4 (backup then align) for that clone and rerun the verify. Do not work around a dirty clone by skipping the install's bootstrap steps (hook registration, allow rules) or patching items one by one; run the full `/framework-install` / `/space-install` once the clone is clean.

After Part A, per `/framework-install` (framework) or `/space-install` (space):

1. `sync-status.ps1` should be `OK` (`OUT_OF_DATE` -> `pull --ff-only`; `LOCAL_AHEAD` -> `synology-agent-script` `git-sync-upload-ahead`; `DIVERGED` -> only when every extra remote file already exists locally, `git merge -s ours origin/<branch>`, else refuse and list files; `UNREACHABLE` -> refuse and report).
2. For each manifest item whose `deploy-item.ps1 -Op check -ItemId <id>` is not `OK`, run `-Op create -ItemId <id>` (space: add `-ManifestPath` and `-ClonePath` of agent-space-rumi). Never force-overwrite; `CONFLICT` needs the user's explicit consent.
3. `type: skill-setup` (`SETUP_NEEDED` / `SETUP_STALE`): same `-Op create`; the smoke test can take 180s+, use a long timeout. `REFUSED: UNREACHABLE` / `NEEDS_AUTH` is a per-item refusal: quote the output, continue.
4. Rerun `/framework-verify` / `/space-verify`. That result decides success, not steps 1-3.

## Leftovers

Anything not fixed or merely set aside (a `backup/pre-sync-*` branch with others' content, a diverged repo with backup branch, a setup smoke timeout) becomes a three-part item (phenomenon / why the agent cannot handle it / suggested next step) in the owning project's `items/` with its `STATE.md` row; publish it through Part A step 3. The owning project is the one whose item or session produced the backed-up content (find it through the commit message, `_audit.log` or the item that names the touched files), not the project of the command that called git-fix; when no owner can be found, say so in the report. The suggested next step names the merge: which commits to rebase or cherry-pick onto which branch. Items that depend on that content get a `## 待裁決` entry pointing at it. An item records what was backed up or what failed; it never replaces the alignment itself.

## Completion

1. Read `README.md`.
2. Run Part A for all four repos, then Part B.
3. Final check, mechanical, before reporting: for each repo quote `git status --porcelain` and `git rev-parse HEAD` on the local clone (if any), and backend `nas-rev-sync` (NAS HEAD, upstream tip, dirty count) for the NAS tree and upstream. Quote the per-repo `git-sync-branches` result (`branch_count`, `missing_count` must be 0, `mismatch_count` must be 0) (Part A step 9). Any non-empty status, unequal HEAD or branch missing from a layer -> back to Part A for that repo; do not report done.
4. Report briefly in the user's language: per repo whether three layers match, which `backup/pre-sync-*` and `archive/*` branches were created and where they are recorded.
