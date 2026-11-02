---
name: git-fix
description: Bring the four agent repos (agent-framework, agent-knowledge, agent-workspace, agent-space-rumi) to full three-layer sync (local clone / NAS working tree / upstream git.synology.inc), never touching other sessions' WIP, then repair the deploy layer via the /framework-install procedure and judge by re-running verify.
version: v0.2.0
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
   - Only exception: files modified within the last few minutes or with a related process still running, *and* not on a path the upstream changed -> leave them in place this run (they do not block `merge --ff-only`) and record them. Once they stop changing, the next run backs them up as above.
   - Never `stash` or `pull --rebase` (autostash hides content outside any branch).
3. **NAS commit and push**: native on the NAS, `git commit -m <msg> --only -- <confirmed paths>`, then `git push` upstream. Do not go through the `synology-git-backend.ps1` wrapper for this (git-bash calls have a false-success risk). With in-place files left by step 2's exception, never `pull --rebase`; NAS behind upstream -> `git merge --ff-only origin/<branch>`; if push is rejected (non-fast-forward), use the temp-worktree route: `git worktree add --detach <tmp> origin/<branch>`, apply or cherry-pick only your commit there, `git push origin HEAD:<branch>`, remove the temp worktree, then confirm with `git ls-remote origin <branch>`.
4. **Local clone purely behind the NAS** (no local changes): `git fetch` then `git merge --ff-only`. If the NAS tree has not yet taken the upstream commit, fetch the NAS's remote ref (`git fetch origin refs/remotes/origin/<branch>:refs/remotes/nasup/<branch>`) and ff-merge that. Local uncommitted or untracked content in the clone is handled like step 2: runtime junk per step 6; anything else not already identical on upstream -> copy to `C:\ClaudeCode\tmp\.trash\<YYYYMMDD>\<repo>\` (backup), then restore / move it out and fast-forward; files modified within the last few minutes that do not block the fast-forward stay in place and are recorded.
5. **Local clone has content the NAS lacks** (local-only commits, `DIVERGED`) is an anomaly: when the work tree is clean, first create `backup/pre-sync-<YYYYMMDD-HHMMSS>`, then `git checkout -B <branch> origin/<branch>` to align. No `merge --no-commit` trial, never publish the local-only content to the NAS by yourself; record an item naming the backup branch and the commits. Dirty work tree -> do not overwrite, list files, report.
6. **Untracked runtime junk** in a clone: for agent-framework run `clean-runtime.ps1 -ClonePath <clone>` (hook logs). Anything else (for example `__pycache__`, `delegate/` run output of the local queue): move it to `C:\ClaudeCode\tmp\.trash\<YYYYMMDD>\` (hooks block `rm -rf` and `find -delete`); do not delete.
7. **`restore-published.ps1 -ClonePath <clone>`** (framework-lifecycle script) for a `DIRTY` framework clone: exit 0 -> already upstream, restored, re-check; exit 1 -> `UNPUBLISHED` files, apply step 2's ownership judgment (own -> side branch `wip/<topic>-<yyyyMMdd>` with a pathspec commit; others' -> untouched); exit 2 -> refuse.
8. **Done** when all four repos show HEAD equal on every existing layer and a clean `git status`; the only allowed leftovers are step 2's minutes-old in-place files, recorded. "A rule forbids it" is not a reason to stop short: find the backup-then-align route.

## Part B. Deploy layer (agent-framework and agent-space-rumi)

After Part A, per `/framework-install` (framework) or `/space-install` (space):

1. `sync-status.ps1` should be `OK` (`OUT_OF_DATE` -> `pull --ff-only`; `LOCAL_AHEAD` -> `synology-agent-script` `git-sync-upload-ahead`; `DIVERGED` -> only when every extra remote file already exists locally, `git merge -s ours origin/<branch>`, else refuse and list files; `UNREACHABLE` -> refuse and report).
2. For each manifest item whose `deploy-item.ps1 -Op check -ItemId <id>` is not `OK`, run `-Op create -ItemId <id>` (space: add `-ManifestPath` and `-ClonePath` of agent-space-rumi). Never force-overwrite; `CONFLICT` needs the user's explicit consent.
3. `type: skill-setup` (`SETUP_NEEDED` / `SETUP_STALE`): same `-Op create`; the smoke test can take 180s+, use a long timeout. `REFUSED: UNREACHABLE` / `NEEDS_AUTH` is a per-item refusal: quote the output, continue.
4. Rerun `/framework-verify` / `/space-verify`. That result decides success, not steps 1-3.

## Leftovers

Anything not fixed or merely set aside (a `backup/pre-sync-*` branch with others' content, minutes-old in-place files, a diverged repo with backup branch, a setup smoke timeout) becomes a three-part item (phenomenon / why the agent cannot handle it / suggested next step) in the owning project's `items/` with its `STATE.md` row; publish it through Part A step 3.

## Completion

1. Read `README.md`.
2. Run Part A for all four repos, then Part B.
3. Report briefly in the user's language: per repo whether three layers match, what is still not and why, where it is recorded.
