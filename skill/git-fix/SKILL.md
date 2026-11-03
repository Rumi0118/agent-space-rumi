---
name: git-fix
description: Bring the four agent repos (agent-framework, agent-knowledge, agent-workspace, agent-space-rumi) to full three-layer sync (local clone / NAS working tree / upstream git.synology.inc), backing up other sessions' unpublished content to backup/pre-sync-* branches and then aligning (nothing lost, every layer ends clean), then repair the deploy layer via the /framework-install procedure and judge by re-running verify.
version: v0.4.4
metadata:
  asset_type: skill
  asset_class: skill
  asset_kind: functional
---

# git-fix

## Loading

Read `README.md` first to confirm the goal: four repos, three layers, fully synced. Deploy-layer method details belong to agent-framework's `framework-lifecycle` skill (`## Install flow`); this file records the order and the judgment calls.

NAS access: `ssh -p 23231 -i ~/.ssh/id_ed25519 root@rumi725p.synology.me`, repos at `/home/jenkins/<repo>`. Local clones live under `~/.claude/<repo>`.

## Part A. Three-layer sync (per repo)

1. **Look first**: on the NAS tree run `git fetch origin`, then `git status --porcelain`, `git rev-list --left-right --count HEAD...origin/<branch>`. On the local clone run `git status --porcelain` and `git fetch`.
2. **Uncommitted NAS files** (the goal is sync; no file may stop it, and no content may be lost):
   - Confirmed this session's own, or traceable through `git log` / STATE / items to an author session that has ended with complete content -> commit it to the main branch (step 3).
   - Everything else (others' or unclear) -> **backup, then align**. Snapshot it without touching the work tree: `GIT_INDEX_FILE=<tmp> git read-tree HEAD && git add -A`, `git write-tree`, `git commit-tree <tree> -p HEAD`, `git update-ref refs/heads/backup/pre-sync-<YYYYMMDD-HHMMSS>`, push that branch to upstream and confirm with `git ls-remote` (same branch naming as framework-lifecycle's `git-sync-upload-ahead`). Then copy the files to `/tmp/git-fix-<YYYYMMDD>/`, restore tracked ones with `git checkout HEAD -- <paths>`, remove untracked ones, and continue with step 3/4. Record an item (see Leftovers) with the branch name and the file list.
   - Never `stash` or `pull --rebase` (autostash hides content outside any branch).
3. **NAS commit and push**: native on the NAS, `git commit -m <msg> --only -- <confirmed paths>`, then `git push` upstream. Do not go through the `synology-git-backend.ps1` wrapper for this (git-bash calls have a false-success risk). Never `pull --rebase`; NAS behind upstream -> `git merge --ff-only origin/<branch>`; if push is rejected (non-fast-forward), use the temp-worktree route: `git worktree add --detach <tmp> origin/<branch>`, apply or cherry-pick only your commit there, `git push origin HEAD:<branch>`, remove the temp worktree, then confirm with `git ls-remote origin <branch>`.
4. **Local clone purely behind the NAS** (no local changes): `git fetch` then `git merge --ff-only`. If the NAS tree has not yet taken the upstream commit, fetch the NAS's remote ref (`git fetch origin refs/remotes/origin/<branch>:refs/remotes/nasup/<branch>`) and ff-merge that. Local uncommitted or untracked content in the clone is handled like step 2: runtime junk per step 6; anything else -> the same temp-index snapshot onto a `backup/pre-sync-<YYYYMMDD-HHMMSS>` branch, push it to the NAS (`git push origin <backup-branch>`), push it from the NAS tree to upstream and confirm with `git ls-remote` on upstream (a backup that exists only in one clone is lost to every other machine and session), then restore tracked files, remove untracked ones and fast-forward. Record the branch and file list in the item.
5. **Local clone has content the NAS lacks** (local-only commits, `DIVERGED`): apply step 2's ownership judgment to each local-only commit.
   - This session's own, or traceable through `git log` / `_audit.log` / STATE / items to an author session that has ended with complete content (for example an execute-item branch logged `COMPLETE`) -> publish it: rebase or cherry-pick it onto `origin/<branch>` and push with `synology-agent-script` `git-sync-upload-ahead`, then confirm with `git ls-remote`.
   - Everything else -> create `backup/pre-sync-<YYYYMMDD-HHMMSS>`, push it to upstream as in step 4, then `git checkout -B <branch> origin/<branch>` to align; record an item naming the backup branch and the commits.
   - No `merge --no-commit` trial. Dirty work tree -> snapshot it into the same backup branch first (step 4), then align.
6. **Untracked runtime junk** in a clone: for agent-framework run `clean-runtime.ps1 -ClonePath <clone>` (hook logs). Anything else (for example `__pycache__`, `delegate/` run output of the local queue): move it to `C:\ClaudeCode\tmp\.trash\<YYYYMMDD>\` (hooks block `rm -rf` and `find -delete`); do not delete.
7. **`restore-published.ps1 -ClonePath <clone>`** (framework-lifecycle script) for a `DIRTY` framework clone: exit 0 -> already upstream, restored, re-check; exit 1 -> `UNPUBLISHED` files, apply step 2's ownership judgment (own -> side branch `wip/<topic>-<yyyyMMdd>` with a pathspec commit; others' -> step 4 backup branch, then align); exit 2 -> refuse and report.
8. **Done** when all four repos show HEAD equal on every existing layer and a clean `git status`, with no exceptions. "A rule forbids it" is not a reason to stop short: find the backup-then-align route. Wording elsewhere (a caller command, an older item, a wiki note) that says to leave other sessions' WIP untouched is superseded by this goal: back it up, then align. "Left untouched, recorded as an item" is a failed run, not a finished one.
9. **Backup branches are synced too**: a `backup/pre-sync-*` branch that exists on fewer than three layers is itself an unsynced leftover. Before aligning a clone (step 4/5), confirm the same SHA from `git rev-parse <backup-branch>` in the clone and on the NAS tree and from `git ls-remote origin <backup-branch>` on upstream; any layer missing -> push it there first, never align. The same holds for every branch already present before this run, not only the ones it creates: in step 1 list `refs/heads` in the clone and on the NAS tree and `git ls-remote origin 'refs/heads/*'` on upstream; every branch on one layer but not another is pushed to the missing layer (clone -> NAS -> upstream) with the same SHA. Syncing a branch does not finish its content: a branch holding authored commits that the main branch lacks (any commit whose message does not start with `backup:` or `sync:`, i.e. not a snapshot) gets step 5's ownership judgment per commit, so finished work (for example an execute-item branch logged `COMPLETE`, or an item archived as `done-`) is published onto the main branch instead of staying on a backup branch. Measure first with `python script/branch-absorb.py <clone>` (read-only; per branch and commit, the share of added lines already present verbatim in the main branch): 100% -> already absorbed, nothing to publish; below 100% -> try the commit with `git merge-tree --write-tree <main> <branch>`, publish when it applies cleanly and the work is finished; when it conflicts with later main-branch edits of the same lines, merging it by hand could revert newer work, so leave the branch synced on all three layers and record one item per run listing each such branch, commit and missing-line count (Leftovers), with the script's output as evidence. A remote-tracking ref in the clone whose branch is gone from the NAS (`git remote prune --dry-run origin`) is pruned only after its commit is contained in a live branch (`git for-each-ref --contains`) or its patch is already there (`git cherry` shows `-`); otherwise push it to a branch first. An upstream push refused by the secret scanner (`GL-HOOK-ERR`) for text that is not a real secret: push the branch that holds the flagged commit with a later commit that removes the text, or a tree-identical commit (`git commit-tree <branch>^{tree} -p <merge-base>`) under `<branch>-squashed`; once the flagged commit is upstream, retry the original branch.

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
3. Final check, mechanical, before reporting: for each repo run `git status --porcelain` and `git rev-parse HEAD` on the local clone (if any) and on the NAS tree, and `git ls-remote origin <branch>` for upstream; quote the output. Quote the per-repo branch counts of the three layers and the number of branches missing from a layer (must be 0) and of SHA mismatches (must be 0) (Part A step 9). Any non-empty status, unequal HEAD or branch missing from a layer -> back to Part A for that repo; do not report done.
4. Report briefly in the user's language: per repo whether three layers match, which `backup/pre-sync-*` branches were created and where they are recorded.
