---
name: synology-git-backend
description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
version: v2.30.0
metadata:
  asset_type: script
  asset_class: script
  asset_kind: functional
---

# synology-git-backend

## Loading

When this asset is loaded, before doing any work:

1. Read `README.md` to confirm what "done" looks like for the current session.
2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.

This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 32 contract actions; this SKILL.md is the entry map, not the runtime.

## Capabilities

- **32 contract actions** -- status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch. Every write action goes through baseline-guard (`.basehash` sidecar, `remove`/`remove-commit`/`nas-commit-native` excepted -- deletion, and committing whatever is already dirty, have no single new content blob to hash). `archive-plan` uses a same-day / same-basename collision guard; `revert-and-sync` uses a merge-commit / history-depth guard.
- **Git Bash `-RemoteRoot` auto-restore (v2.13.1+)** -- at script entry `Resolve-RemoteRoot` (`remote-root-normalizer.ps1`) restores a `-RemoteRoot` that MSYS rewrote (`C:/Program Files/Git/home/x` -> `/home/x`; Git/msys64/cygwin prefixes; `//home/x` is equivalent) and fails closed, before any SSH call, on anything it cannot restore (mangled `/tmp/x` -> user Temp dir, other drive paths, relative, UNC, `~`, bare `/`); use `//tmp/...` or `MSYS2_ARG_CONV_EXCL='*'` for `/tmp`. `MSYS_NO_PATHCONV` is no longer needed for `-RemoteRoot`. Unit tests: `tests/remote-root-normalizer.tests.ps1`.
- **identity defaults from own config (v2.16.0+)** -- `-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` may be omitted; `identity-defaults.ps1` (`Resolve-IdentityDefaults`) fills them from `%APPDATA%\synology-git-backend\config.json` (`remoteHost`/`port`/`sshUser`/`sshKey`; env `SGB_CONFIG_PATH` overrides). Explicit params always win; `-RemoteRoot` is never defaulted; a missing/incomplete config errors with the field and path. Only this backend-own file is read.
- **`sync-upload-ahead -TempWorktree` (v2.15.0+, opt-in)** -- when the NAS main working tree is dirty with unrelated changes (default mode refuses), add `-TempWorktree`: the backend probes `git status --porcelain --untracked-files=all`, REFUSES (before any scp) only if a dirty path overlaps the upload/delete scope (rename old half and directory prefixes included), otherwise creates a detached worktree `/tmp/sgb-wt-<id>` on `origin/<branch>`, does baseline/scp/`git rm`/commit there, pushes `HEAD:<branch>` (one fetch+rebase retry on rejection, second failure throws) and always removes the worktree (`finally`, plus `git worktree prune` for orphans). The remote lock and its heartbeat stay on the MAIN `-RemoteRoot`. Audit line `[temp-worktree]` goes to `-AuditLogPath` or `publish-tempworktree-audit.log` beside the script (gitignored). Caveats: `-SkipRebase` has no effect; the NAS local branch lags origin afterwards, so `read` / `verify-published` / `diff-paths` / `nas-rev-sync` on the main tree see stale content until its next pull; a TOCTOU window exists between the dirty probe and worktree creation, and shared `.git` ref/worktree locks can still conflict with peers. The `synology-agent-script` wrapper always passes `-Force`. Default behavior (no switch) is unchanged.
- **large -Paths lists are chunked (v2.14.1+)** -- publish classify/add run in chunks (kept well under ssh's ~8K command limit) and a long commit pathspec uses `--pathspec-from-file`, avoiding the Windows command-line length limit.
- **remove prunes empty parents; write verifies upload (v2.14.0+)** -- `remove`/`remove-commit` rmdir the now-empty parent chain after deleting (never above `-RemoteRoot`); `write`/`write-commit` check the remote file size after scp and fail instead of printing a false `OK write`.
- **Git Bash local-path auto-convert (v2.13.2+)** -- at script entry `Resolve-LocalPath` (`local-path-normalizer.ps1`) converts `/c/...` and `/cygdrive/c/...` in `-LocalFile`, `-MessageFile`, `-SshKey`, `-FileMapFile`, `-AuditLogPath` (and each FileMap entry's `local`) to `C:\...` so callers need no `cygpath -w` when MSYS did not convert (e.g. `MSYS2_ARG_CONV_EXCL='*'`). A single-letter first segment is always treated as a drive (behavior change: `/c/x` no longer means current-drive `\c\x`); each conversion prints `[local-path] converted ...` to stderr. Windows, relative, UNC and other POSIX paths pass through unchanged. Unit tests: `tests/local-path-normalizer.tests.ps1`.
- **publish pull step (v2.17.0+)** -- the pull/rebase inside `publish` / `write-commit` / `remove-commit` / `push-files` runs `git pull --rebase origin <current branch>` (branch read from the remote working tree; the push is by branch name too, also under `-SkipRebase`, whenever the branch exists on origin), so a multi-value `branch.<n>.merge` no longer fails with "Cannot rebase onto multiple branches". It never stashes (v2.2x, SPEC section 2 item 4): when tracked files outside the call's scope are modified on the NAS tree (another session's work, kept by `-IgnoreNoise`) the rebase is skipped with a NOTE, those files are left exactly as they are, and the push runs as it is; a push the upstream rejects ends as `PARTIAL` with the commit kept. Detached HEAD or a branch that does not exist on origin falls back to the bare `git pull --rebase origin` with a WARNING. Do not work around a failed pull with a manual ssh `git push`.
- **publish staged-deletion handling (v2.13.0+)** -- `publish` / `write-commit` accept `-Paths` that include already-staged deletions or the old half of a `git mv` rename: only paths present in the worktree or index are staged (scoped `git add -- <paths>`), staged deletions stay in the scoped commit only, noise-guard is directory-prefix aware and auto-pairs a rename's old path, and `-IgnoreNoise` is no longer needed for renames. After the commit, if staged leftovers tied to `-Paths` remain, a WARNING is printed and `pull --rebase` is skipped before the push (defensive, statically verified only); unrelated staged paths are untouched. A `-Paths` entry unknown to the worktree, index and HEAD fails before anything is staged (`did not match any files`); `sync-upload-ahead` passes `-AllowUnknownPaths`, so an already-absent `-DeletePaths` entry is skipped with a NOTE (idempotent). Non-ASCII paths are matched with `core.quotepath=false`. `remove-commit` keeps both rename halves; `sync-upload-ahead` escapes quotes in `git rm`. The manual workarounds (`git reset -q -- <old path>`, hand-run `nas-commit-native`) are no longer needed and can be removed from procedures.
- **`write-commit` action (v2.10.0+)** -- single-file atomic "baseline freshness check -> scp -> scoped commit -> push", holding one remote-mutex for the whole sequence. Eliminates the race window where two sessions interleave a separate `write` + `publish` on the same file and clobber each other. On a stale baseline, downloads the current remote content to `<LocalFile>.remote-latest` for the caller to read (no auto-merge, no auto-retry). A push failure (not a rebase failure) only warns; the local commit already stands.
- **`remove-commit` action (v2.11.0+)** -- single-path atomic "confirm existence (idempotent success if already gone) -> git rm (optionally folding in already-written `-Paths` from the same batch) -> scoped commit -> push", holding one remote-mutex for the whole sequence. Eliminates the "deleted but not committed" intermediate state a separate `remove` + `publish` can leave mid-interruption. No-op with no pending changes reports idempotent success (no empty commit); a push failure only warns, no rollback.
- **`move` action (v2.8.0+)** -- `git mv` wrapper (mkdir -p the destination's parent first so a not-yet-existing parent dir doesn't fail the move). Refuses a destination that already exists unless `-Force`. Stages the move but does not auto-publish.
- **`log` action** -- read-only git log inspection, no remote-lock: `-BaseRef` alone shows that single commit's full message + stat; otherwise the last `-Count` (default 10) commits, oneline, optionally scoped to `-Paths`.
- **publish -Paths scoped commit (v2.1.0+)** -- `git commit -F msg -- <paths>` guarantees commit range equals the `-Paths` set.
- **PreToolUse version-check hook (v2.2.0+, optional, not registered)** -- `hooks/hook-pretooluse-version-check.ps1` denies Edit / Write / MultiEdit / NotebookEdit on governed files when the sidecar shows no local edits and the remote HEAD has moved since the last sync, reading `auto-sync-cache.json`. It is NOT registered in any settings.json on this machine, so nothing calls it; it stays in the folder only with its own test (`tests/hook-version-check.tests.ps1`).
- **`archive-plan` action (v2.4.0+)** -- one-shot archive: tar.gz a local plan file or evidence dir, upload to `08-archive/plans/<basename>-archived-<YYYYMMDD>.tar.gz`, delete local source + sidecar. Refuses same-day / same-basename collision unless `-Force`. Does NOT auto-publish. Uses `tar --force-local` (v2.11.2+) so a Windows drive-letter local path (e.g. `C:\...`) is not misparsed by GNU tar as a remote `host:path` spec.
- **`revert-and-sync` action (v2.5.0+)** -- one-shot revert: `git revert HEAD~N..HEAD --no-edit` (linear only) -> forward-only push -> prints touched-path list for caller to re-read manually. Refuses `-Count <= 0`, merge commits in the top N, or shallow history.
- **`publish-noise-guard` (v2.5.0+, publish behavior)** -- when `-Paths` is scoped, publish refuses if the remote working tree has any status entry outside that scope. Prevents accidentally sweeping another session's in-progress changes. Fail-closed; no auto-stash.
- **`push-files` action (v2.7.0+)** -- multi-file batch upload in a single mutex-held operation; `-FileMapFile` points to a local JSON array of `{local, remote}` pairs. One zero-side-effect baseline precheck round across all entries before any scp begins.
- **remote mutex lock (v2.6.0+)** -- every mutating action (`write`, `remove`, `move`, `publish`, `archive-plan`, `revert-and-sync`, `push-files`, `delete-branch`, `write-commit`, `remove-commit`, `nas-commit-native`, `sync-upload-ahead`, `rebase-continue`, `merge-ff`, `push-branch`, `snapshot-backup`, `archive-branch`) acquires an exclusive remote lock before mutating, serializing concurrent sessions against the same repo. `fetch-upstream-ref` is local-only and takes no lock; read-only actions take none.
- **`publish -IgnoreNoise` partial-force (v2.9.0+, NEW)** -- explicit opt-in switch: when publish-noise-guard would otherwise refuse due to out-of-scope working-tree noise, `-IgnoreNoise` commits only the `-Paths` files and leaves the noise untouched (no stash, no delete). Every use appends one line to an audit log (`publish-ignorenoise-audit.log` next to the script by default, or `-AuditLogPath`) recording caller, committed paths, and timestamp. Without the switch, behavior is unchanged (hard refuse). This is the first audit-log mechanism this asset ships -- git commit history remains the audit trail for what WAS committed, but noise deliberately left behind needed its own record.
- **`verify-published` action (v2.9.0+, reworked v2.21.0)** -- this repo is a two-hop mirror (dev machine -> jenkins host -> true upstream `git.synology.inc`). This action independently confirms the SECOND hop: it fetches the upstream and checks that the commit (default: the main tree's HEAD, or `-Commit <sha>`) is in it (`merge-base --is-ancestor`), and fails (non-zero exit) with `NOT PUSHED TO UPSTREAM` or `MAIN TREE LAGS UPSTREAM`, or on an unreadable upstream. Closes the gap where `publish`'s own exit code, or a caller-side `git ls-remote origin`, only ever proved the first hop.
- **`delete-branch` action (v2.9.0+, NEW)** -- does both hops of branch deletion in one call: `git push -UpstreamRemote --delete <branch>` (second hop) then `git branch -d <branch>` (first hop, refuses unmerged), and reminds the caller their own dev machine still needs `git fetch --prune` to clear its remote-tracking ref.
- **`nas-rev-sync` action (v2.12.0+, NEW)** -- read-only, single SSH round trip: reports the NAS-side working tree's dirty status, current HEAD, and ahead/behind counts versus a given upstream remote/branch, via `ConvertTo-RevSyncResult` (parsed in its own file, `nas-rev-sync-parser.ps1`, so the parsing logic is unit-testable without a live SSH call). Since v2.23.0 it reads the upstream tip with `git ls-remote` and runs no fetch, so it changes no ref and no FETCH_HEAD; the counts are exact only when the tip commit is already an object of the NAS repo, otherwise `counts_known` is false (not provably current). `upstream_sha` is the bare 40-hex tip sha (the `ls-remote` ref name is split off); when the tip equals the NAS HEAD the result is `ahead` 0, `behind` 0, `counts_known` true, and `behind` 1 with `counts_known` false is reported only when the tip object is truly unknown on the NAS. The remote command carries no double quote (Windows PowerShell 5.1 strips them before ssh.exe sees the argument). Takes no remote-mutex -- it mutates nothing.
- **`nas-commit-native` action (v2.12.0+, NEW)** -- commits whatever is already dirty directly on the NAS-side working tree, skipping the scp step entirely; `-Paths` is required and only those paths are staged (scoped add through `Invoke-PublishCore`; there is no commit-everything fallback). No baseline-guard (same rationale as `remove-commit`: there is no single new local content blob to hash-compare against). Idempotent no-op when nothing is pending. Mirrors `write-commit`'s remote-mutex/heartbeat holding for the whole sequence.
- **`sync-upload-ahead` action (v2.12.0+, NEW)** -- multi-file single-commit NAS-side upload: `-FileMapFile` points to a local JSON array of `{local, remote}` pairs to scp up, with an optional `-DeletePaths` list folded into the same commit (`git rm --ignore-unmatch`, idempotent-safe). One zero-side-effect baseline precheck round across every entry before any scp begins, same convention as `push-files`, all inside one `Enter-RemoteLock` hold. After a successful publish (v2.23.0), a FileMap `local` that is the local clone's own working copy of the published path (same path under the work tree top level as `remote`) is reverted when its blob equals the published commit's blob (`Restore-PublishedLocalCopies`, prints `RESTORED: <path>`); a copy whose blob differs is only printed as `LEFT: <path>` and not touched, so the publish no longer leaves an uncommitted copy of the published file in the clone.
- **`rebase-continue` action (v2.18.0+, NEW)** -- finishes a rebase left in progress on the NAS tree (for example a publish `pull --rebase` that stopped on a conflict). Resolve each conflicted file with `read` + `write` first, then call `-Action rebase-continue -BranchName <branch> -Paths '<unmerged paths>'`. Refuses when no rebase is in progress, when `-Paths` is not exactly the unmerged set, or when a conflict marker line remains; otherwise `git add` + `rebase --continue` + push by branch name, holding the remote lock. A new conflict stops with the new unmerged list. v2.18.1: if the push is rejected because upstream moved, it integrates once with the publish pull step (`pull --rebase`, never a stash) and pushes again; if that stops on a conflict, resolve with `write` and rerun. Rerunning with no rebase in progress but unpushed commits (a previous push failed) skips straight to the push step and needs no `-Paths`. Use this instead of asking the user to allow native ssh. Live test: `tests/rebase-continue.tests.ps1`.
- **Upload guard (v2.22.0, NEW)** -- a whole-file upload replaces the upstream copy, so `write`, `write-commit`, `push-files`, `sync-upload-ahead` (every mode, `-TempWorktree` included) and `archive-plan` now declare the commit the file was edited from: `-BaseCommit <sha>` (the `ref-commit=<sha>` line printed by `read -Ref`, or `git merge-base <upstream> HEAD` in your clone). Before anything is copied the backend fetches upstream and refuses the upload when the file exists upstream, the upload is not upstream's own content, and either no `-BaseCommit` was given or upstream changed that file after it; the refusal text starts with `upload-guard` and prints the lines upstream changed, so re-read with `read -Ref`, reapply your edit, and upload again. A new file (absent upstream) needs no base. The check never reads the force switch and does not use the `.basehash` sidecar (a sidecar only proves the last read, not the commit the edit started from). Every call writes one audit line (`[upload-guard]`, action, force, base, upstream sha, root, path, result) to `upload-guard-audit.log` next to the script, or `-AuditLogPath`. An older backend rejects the unknown `-BaseCommit` parameter, so a caller that passes it fails closed; a deployed copy older than v2.22.0 (for example the v1.6.0 copy under `~/.claude/scripts/synology-git-backend/`) cannot be repaired from this repo and must be replaced by a deployment (tracked in `todo-backend-v2130-other-deployment-copies-sync-20261007`). Logic: `Test-UploadBaseCurrent` in `upstream-baseline.ps1`; tests: `tests/self/upload-guard-behavior.ps1`, `tests/self/upload-guard-static.ps1`, Live `tests/upload-guard.tests.ps1`. The wrapper `git-sync-upload-ahead` passes `-BaseCommit` itself (its origin/<branch> tip, v1.3.8).
- **Sidecar-free upload (v2.26.0, NEW)** -- when `-BaseCommit` is given, `write`, `write-commit`, `push-files` and `sync-upload-ahead` (every mode, `-TempWorktree` included) judge the upload by the upload guard above only and never consult the `.basehash` sidecar: a missing sidecar, a stale sidecar (its hash differs from the remote content) or a leftover sidecar for a remote path that does not exist yet no longer refuses the upload, and a batch needs no hand-made sidecars. A file the upstream changed after the base is still refused with the `upload-guard` message and the changed lines, whatever the sidecar holds. Without `-BaseCommit` the sidecar check is unchanged (the force switch still bypasses it, and only it; the upload guard still refuses an existing upstream file with no base). The `.basehash` file that `read` writes is only a convenience for callers that do not pass a base. Live test: `tests/sidecar-free-upload.tests.ps1`.
- **Upstream baseline rule (v2.21.0, NEW)** -- "published", "which paths changed" and "state before the change" are always judged against the upstream commit (`<upstream remote>/<branch>` after a fetch, or a given sha), never against the NAS main tree or a local clone's working files: after `sync-upload-ahead -TempWorktree` both lag upstream, and a peer's uncommitted files make them untrustworthy. (1) `verify-published -Commit <sha> [-BranchName <b>]` (`-Commit` optional) fetches upstream and checks the commit (default: the main tree's HEAD) is in it; the main tree lagging no longer turns a published commit into a failure. A failure carries exactly one fixed marker: `NOT PUSHED TO UPSTREAM` (upstream does not have the commit; the second hop is missing) or `MAIN TREE LAGS UPSTREAM` (the tree is behind upstream and does not know the commit; check the sha); an unreachable upstream also fails (fail closed). (2) `rev-parse`, `log` and `diff-paths` default to the freshly fetched upstream tip; `-Ref <ref|sha>` overrides, `-Ref HEAD` asks for the main tree on purpose. (3) `-Action fetch-upstream-ref [-LocalRepo <clone>] [-BranchName <b>] [-Commit <sha>] [-DryRun]` is local-only (no remote identity, no remote lock): it fetches the upstream tip into the private ref `refs/sgb/upstream/<remote>/<branch>` of the clone, leaving working files, index, HEAD and branches untouched; read published content with `git show refs/sgb/upstream/origin/<branch>:<path>`. A clone whose own `origin` is the NAS main tree (ssh, the configured NAS host) first reads the real upstream tip on the NAS side (the same read as `verify-published`) and compares it with the fetched tip: when the main tree lags, the call exits non-zero with `MAIN TREE LAGS UPSTREAM` and the remedy `merge-ff -BranchName origin/<branch>` (then `git fetch origin`), and the private ref is not left at the stale sha; when the main tree is ahead of upstream it prints `NOT PUSHED TO UPSTREAM`; when the real tip cannot be read it fails closed (the upstream cannot be verified). A clone whose origin is not the NAS main tree keeps the local-only behaviour. (4) After a `-TempWorktree` push the script prints `PUBLISHED sha: <sha>` plus the follow-up actions above. Logic: `upstream-baseline.ps1`; tests: `tests/self/upstream-baseline-behavior.ps1` (temp git repos, local bare upstream) and `tests/self/upstream-baseline-static.ps1`.
- **`branch-heads` / `push-branch` actions (v2.29.0, NEW)** -- `branch-heads` (read-only, no lock) prints one JSON line `{nas_current, upstream_remote, nas:{branch:sha}, upstream:{branch:sha}}` from the NAS tree's `refs/heads` and `git ls-remote <upstream> 'refs/heads/*'`. `push-branch -BranchName <a,b,...>` makes each listed branch equal on the NAS tree and upstream without force: NAS has it -> `git push <upstream> refs/heads/b:refs/heads/b`; upstream only or upstream ahead -> `git fetch <upstream> refs/heads/b:refs/heads/b`; then re-reads both and prints `BRANCH <b> <STATE> nas=.. upstream=..` (`PUSHED` / `FETCHED` / `SAME` / `SKIPPED_CHECKED_OUT` for the NAS tree's checked-out branch, which `merge-ff` handles). Fails (`BRANCH_NOT_SYNCED`, exit 1) on `DIVERGED`, `MISSING`, `PUSH_REJECTED`, `SECRET_SCANNER_REJECTED` (`GL-HOOK-ERR`) or `VERIFY_MISMATCH`, leaving both tips as they were; all already equal is `ALREADY_SYNCED`. Holds the lock; no `-DryRun` rehearsal. The wrapper's `git-sync-branches` adds the clone layer. Live test: `tests/branch-sync.tests.ps1`.
- **`snapshot-backup` / `archive-branch` actions (v2.30.0, NEW)** -- `snapshot-backup [-Align]` backs up the NAS tree's uncommitted state (tracked changes plus untracked, non-ignored files) as one commit on a new branch `backup/pre-sync-<UTC yyyyMMdd-HHmmss>` whose parent is HEAD, built with a temporary index (the real index and working tree are untouched), prints `FILE <status> <path>` per file and `SNAPSHOT branch= sha= head= files= upstream=`, pushes the branch upstream and verifies it with `ls-remote`. `-Align` then copies the backed-up files to `/tmp/git-fix-<date>/<repo>-<ts>.tar`, runs `reset --hard HEAD` and `clean -fd` (ignored files stay) and prints `ALIGNED tree=clean`; it never aligns when the push was not verified (`PARTIAL`, `PUSH_NOT_VERIFIED` / `SECRET_SCANNER_REJECTED`). A clean tree is `ALREADY_SYNCED`; a merge or rebase in progress fails. `archive-branch -BranchName <a,b,...>` is the closing route for a branch that will not be merged: each branch equal on the NAS and upstream gets `archive/<b>` at the same sha on both, verified, and only then `<b>` is deleted on both (`BRANCH <b> ARCHIVED archive=archive/<b> sha=`); an already moved branch is `ALREADY`. Fails (`BRANCH_NOT_ARCHIVED`) on `NOT_SYNCED` (run `push-branch` first), `MISSING`, `CHECKED_OUT`, `ARCHIVE_EXISTS_DIFFERENT`, `ARCHIVE_NOT_VERIFIED`, `DELETE_NOT_VERIFIED`; `archive/*` input is refused. Both hold the lock; no `-DryRun` rehearsal. Live test: `tests/snapshot-archive.tests.ps1`.
- **`reclaim-uploads` action (v2.28.0, NEW)** -- undoes what `push-files` leaves in the NAS main tree (modified tracked files, new untracked files) so `publish -Paths`, `sync-upload-ahead -TempWorktree` and `realign-main-tree` are no longer blocked by your own residue. Takes the same `-FileMapFile` as `push-files`; a path is reverted (tracked: back to HEAD; new: removed) only when its NAS working copy is byte-identical to your local file, so it is provably your own upload. If any path cannot be proven yours, nothing is touched and the result is `BLOCKED RECLAIM_FOREIGN_CHANGES` listing each path; already-clean paths give `ALREADY_SYNCED`. HEAD, branches, refs and every other path (a peer's dirty files included) are never touched. Holds the lock; no `-DryRun` rehearsal (BLOCKED `DRYRUN_UNSUPPORTED`). Tests: `tests/self/reclaim-uploads-behavior.ps1` (temp repos), `tests/self/synology-git-backend-reclaim-uploads-v2280.ps1` (static), live `tests/reclaim-uploads.tests.ps1`.
- **`realign-main-tree` action (v2.27.0, NEW)** -- aligns a diverged NAS main tree (HEAD carries commits upstream does not, for example ahead 3 / behind 4 after upstream rewrote the same work) to the freshly fetched upstream tip. For every `<tip>..HEAD` commit and every path it touched, the blob must already be identical at the tip (`Test-CommitsSupersededByUpstream` in `upstream-baseline.ps1`); only then does it run `git checkout -B <branch> <tip>` and read HEAD back. Any differing path stops it with `BLOCKED LOCAL_COMMITS_NOT_SUPERSEDED`, listing commit sha, path and kind (`content-differs` / `missing-at-tip` / `deleted-in-commit-but-present-at-tip`) and changing nothing. Refuses on a detached HEAD or a dirty tracked file; untracked files are kept; HEAD already at the tip is `ALREADY_SYNCED`; the old HEAD sha is printed and stays reachable. Holds the lock, pushes nothing. Tests: `tests/self/realign-main-tree-behavior.ps1`, `tests/realign-main-tree.tests.ps1` (Live, RM1-RM6).
- **`merge-ff` action (v2.19.0, NEW)** -- fast-forwards the NAS main tree's current branch with `git merge --ff-only`, no push. `-Action merge-ff -BranchName <bare local side branch>` lands a side branch (for example one left by a publish to a non-checked-out branch); `-BranchName <upstream remote>/<current branch>` (for example `origin/master`) fetches upstream first and fast-forwards, which fixes the NAS main tree left behind by `sync-upload-ahead -TempWorktree`. Refuses a detached HEAD, a dirty tracked tree, a branch that does not exist, the current branch itself, and any target that is not a descendant of HEAD; holds the remote lock and prints the new HEAD (confirm with `verify-published`). `delete-branch` now skips the second hop when the branch does not exist upstream, so a merged NAS-only side branch can be removed. Use these instead of asking the user to allow native ssh. Live test: `tests/merge-ff.tests.ps1`.
- **`read -Ref` (v2.20.0, NEW)** -- `-Action read -Ref <ref> -RemotePath <p> -LocalFile <f>` returns `<p>` as committed at `<ref>` (for example `origin/master`; the upstream is fetched first when `<ref>` starts with `<upstream remote>/`) instead of the NAS main-tree working file, and records the sha256 `.basehash` of those bytes. It is the baseline `sync-upload-ahead -TempWorktree` compares against, so it fixes the case where the main tree lags upstream, `merge-ff` is refused because a peer left uncommitted tracked files, and a plain `read` would record the stale main-tree copy (the following write is then refused as "remote changed since you last read it"). The main tree is only read, never touched; peers' files stay as they are. Fails closed: `-LocalFile` is required, `<ref>` and `-RemotePath` are character-checked, and any failure (unknown ref, path missing at the ref, scp error) leaves no downloaded file and no `.basehash`. Plain `read` is unchanged. When a `-TempWorktree` write is refused on a baseline, the message now names `read -Ref`. Live test: `tests/read-ref.tests.ps1`; static test: `tests/self/synology-git-backend-read-ref-v2200.ps1`.

## Action selection (SPEC section 4)

Pick the one action that matches the situation, from the code and tests (SPEC section 4: this is a selection guide; the contract is the implementation and its tests).

| Situation | Action to evaluate first |
|---|---|
| Update one file, no commit required in the same call | `write` |
| Upload, commit and publish one file | `write-commit` |
| Delete one path and publish | `remove-commit` |
| Upload many files and publish | `push-files` |
| Upload many files to the NAS as one commit | `sync-upload-ahead` |
| Commit changes already present on the remote for named paths | `publish -Paths` |
| Out-of-scope changes block a scoped publish | first check whether `-IgnoreNoise` applies (see the rules below) |
| Verify the second hop | `verify-published` |
| Check the NAS working tree and sync state | `nas-rev-sync` |
| List branches on the NAS tree and upstream | `branch-heads` |
| Make non-checked-out branches equal on the NAS tree and upstream | `push-branch` |
| Back up the NAS tree's uncommitted state to a branch upstream (and clean the tree) | `snapshot-backup [-Align]` |
| Close a branch that will not be merged without losing it | `archive-branch` |

Rules:

- Out-of-scope dirty files: the default is to stop. Never clean them up and never fold them into the commit.
- `-IgnoreNoise` and `-Force` are different switches, not synonyms. `-IgnoreNoise` commits only the `-Paths` files and leaves the noise untouched (audit line written); `-Force`, used only after a manual reconciliation, skips exactly three refusals: the `.basehash` stale-baseline guard, the `move` destination-exists refusal and the `archive-plan` same-day-collision refusal. It does NOT waive the upload-guard (`UPLOAD_BASE_STALE`). Neither is a general fix for a failure.
- A failed call is diagnosed from its result: `safe_next_action` is the only next step to take. Do not answer a failure with `-Force`, a blind retry, switching to another action, or a wider allow rule.
- Before any retry, query the current state (the `ALREADY_SYNCED` check and `nas-rev-sync` / `verify-published` do this); a lost response may mean the commit already exists.
- Retry behaviour of the actions (v2.24.1): every action that can be retried asks the repository first. `revert-and-sync -Count N` treats the top N commits being revert commits as its own earlier work: nothing to push = `ALREADY_SYNCED`, otherwise it only pushes (so it refuses to revert commits that are themselves reverts; to re-apply reverted work, republish the content); a rejected push after the revert is `PARTIAL`, not `FAILED`. `rebase-continue` with no rebase in progress and nothing unpushed, `merge-ff` when HEAD already is the target, and `delete-branch` for a branch already gone on both hops are `ALREADY_SYNCED`. A push whose response was lost is detected (HEAD already an ancestor of the upstream branch) in the detached push and in the `sync-upload-ahead -TempWorktree` push, and is not pushed a second time; the temp-worktree create retry first probes whether the worktree already exists. Tests: `tests/retry-paths-state-first.tests.ps1`.
- The backend's `status: COMPLETED` is an action status, not your completion claim. It says the action's own steps finished. Report your task done only when the result shows `published: true` AND `verified: true` AND `verify-published` (or `nas-rev-sync` for the NAS tree) has passed for the topology involved. `COMPLETED` with `published: false` means the action finished and nothing was published (a dry-run rehearsal, `merge-ff`, `write`, `archive-plan`, `push-files` without `-Message`, ...). A push whose post-push probe could not confirm the upstream tip is never `COMPLETED`: it is `PARTIAL` with code `PUBLISHED_UNVERIFIED`, and `safe_next_action` is `-Action verify-published`.
- SPEC baseline version: `v2.17.1` (the SPEC states this as the current baseline; this skill is newer and the SPEC wins over older text).

## Upstream baseline rule

Three judgements are always made against the upstream commit (`origin/<branch>` after a fetch, or a given sha), and never against the NAS main tree or a local clone's working files:

- **published**: whether a commit is published (`verify-published [-Commit <sha>]` fetches upstream and checks the commit is in it).
- **which paths changed**: which paths changed between two points (`diff-paths`, `log` and `rev-parse` default to the fetched upstream tip; `-Ref <ref|sha>` overrides, `-Ref HEAD` asks for the main tree on purpose).
- **state before the change**: the baseline a change is compared with (read it with `read -Ref origin/<branch>`, or fetch it into a clone with `fetch-upstream-ref`, which only writes the private ref `refs/sgb/upstream/<remote>/<branch>` and leaves working files, index, HEAD and branches untouched).

Why: after `sync-upload-ahead -TempWorktree` the NAS main tree and local clones lag upstream, and another session's uncommitted files may sit in their working files, so neither can say what is published. When the NAS main tree lags upstream, run `merge-ff -BranchName origin/<branch>` first, then `git fetch origin`; `fetch-upstream-ref` and the wrapper's `git-sync-upload-ahead` refuse with `MAIN TREE LAGS UPSTREAM` until that is done. The details and the two fixed failure markers (`NOT PUSHED TO UPSTREAM`, `MAIN TREE LAGS UPSTREAM`) are in the "Upstream baseline rule (v2.21.0, NEW)" bullet under Capabilities.

## How to invoke

This script always lives alongside this SKILL.md under `.claude\skills\synology-git-backend\`; resolve it relative to `$env:USERPROFILE` rather than hand-typing an absolute path -- that way it keeps working across machines and accounts, and across future relocations.

```powershell
$backend = Join-Path $env:USERPROFILE '.claude\skills\synology-git-backend\synology-git-backend.ps1'
& $backend -Action describe
& $backend -Action read `
    -RemoteHost <host> -Port <port> -SshUser root `
    -SshKey <ssh-key-path> -RemoteRoot <repo-abs-path> `
    -RemotePath <remote-relative> -LocalFile <local-abs>
```

Inside a PowerShell session use the absolute path or a single `$backend` variable. Do NOT invent alternate wrap names (`$sgb` / `$tool` / `$be` etc.) -- those miss the allow rule and prompt-storm. From a Bash-tool session follow the calling convention below instead.

### Calling convention from a Bash-tool session (v2.17.1+)

Call the entry directly, one command per call, with the entry path written out literally:

```
powershell -NoProfile -File "<home>\.claude\skills\synology-git-backend\synology-git-backend.ps1" -Action <action> -RemoteRoot <repo-abs-path> ...
```

Do NOT use any of these shapes:

- a variable prefix (`backend="..."` / `BACKEND=...`) followed by `powershell -Command "& $backend ..."`;
- `powershell -Command "& '<path>' ..."` or `powershell.exe -NoProfile -Command '& "<path>" ...'`;
- an `export MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*'` prefix -- since v2.13.1 `Resolve-RemoteRoot` restores an MSYS-mangled `-RemoteRoot` by itself, and since v2.13.2 local `/c/...` path parameters are converted too;
- chaining the call behind `cd ... &&`.

Why: the permission allow rules match the command prefix `powershell -NoProfile -File *synology-git-backend.ps1*` (and the same with `-ExecutionPolicy Bypass`). Only the direct `-File` shape matches; every wrapped shape misses the rule and prompts. Never answer a prompt storm by adding a broad allow rule for the wrapped shapes (`powershell -Command *`, `export *`, `cd * && git *`) -- that would allow arbitrary commands; fix the call shape instead.

`-Paths` is a comma-separated string (`"a,b,c"`), never a PowerShell array. `-Message` is raw string; `-MessageFile` reads a file.

## Result contract and -DryRun (SPEC sections 5 and 6)

Every mutating action (the members of `$mutatingActions` in the script) answers through ONE function, `Write-SgbResult`. Its last stdout line is a single JSON object with 12 fields: `status`, `code`, `repo`, `branch`, `action`, `requested_paths`, `commit`, `published`, `verified`, `side_effects`, `requires_user_authorization`, `safe_next_action`. The process exit code follows `status` one-to-one:

- `COMPLETED` exit 0; `ALREADY_SYNCED` exit 0 (the requested state already held, nothing was changed).
- `FAILED` exit 1 (the action started and a step broke, for example ssh or scp).
- `BLOCKED` exit 2 (a refusal before anything ran: bad argument, noise, lock timeout, guard).
- `PARTIAL` exit 3 (a commit exists on the NAS tree but did not reach upstream). `-WarnOnPushFailure` keeps the WARNING lines but no longer turns this into exit 0.

`published` is true only after the push succeeded. `verified` is a post-push probe (upstream branch tip equals the local HEAD); the full two-hop check is `verify-published` / `nas-rev-sync`. `COMPLETED` is an action status: with `published: false` nothing was published, and a push with `verified: false` is reported as `PARTIAL` / `PUBLISHED_UNVERIFIED` (see the Rules above for when a caller may report its task done). `requires_user_authorization` is true only when proceeding needs an explicit opt-in from the caller. `safe_next_action` is the only next step to take.

`-DryRun` of a mutating action is, per action, either a rehearsal (the same validations plus read-only probes, a printed plan, no lock, no write, no scp, no commit or push; result `COMPLETED` / `DRYRUN_OK` with empty `side_effects` and `published: false`: nothing was published) or BLOCKED (exit 2, code `DRYRUN_UNSUPPORTED`, because no rehearsal exists). Kind per action:

- `write`: BLOCKED
- `remove`: rehearsal
- `move`: rehearsal
- `publish`: rehearsal
- `archive-plan`: BLOCKED
- `revert-and-sync`: rehearsal
- `push-files`: BLOCKED
- `delete-branch`: BLOCKED
- `write-commit`: BLOCKED
- `remove-commit`: rehearsal
- `nas-commit-native`: rehearsal
- `sync-upload-ahead`: BLOCKED
- `rebase-continue`: BLOCKED
- `merge-ff`: BLOCKED
- `realign-main-tree`: BLOCKED
- `reclaim-uploads`: BLOCKED
- `push-branch`: BLOCKED
- `snapshot-backup`: BLOCKED
- `archive-branch`: BLOCKED
- `fetch-upstream-ref`: rehearsal

Tests: `tests/dryrun-contract.tests.ps1` (state before and after, per action) and `tests/result-contract.tests.ps1` (all five statuses, exit codes, one result function).

## SPEC gate (/sgb-spec-gate)

`/sgb-spec-gate` checks this skill against `Synology-git-backend-SPEC.md` (the SPEC; it wins over any older item text). The question, answer and verdict rules are owned by `[[gate]]`; this section only lists the questions. Questions sgb-2..9 are judged from the files named in each question.

- sgb-1: Does `tests/spec-gate/check-sgb-spec.ps1 -SpecPath <SPEC> -BaseRef <ref> -DeployRoot <claude-home>` exit 0 (no MISMATCH line)?
- sgb-2: Does every change since BaseRef come with a test that failed before the change (SPEC section 9 step 3)?
- sgb-3: Do the action-selection rules in this SKILL match the SPEC section 4 table and its stop-on-out-of-scope-dirty-files and `-IgnoreNoise` versus `-Force` rules?
- sgb-4: Does every action documented as dry-run have a test that compares state before and after and shows zero side effects (SPEC section 5)?
- sgb-5: Does every document in this skill directory avoid offering `-Force`, a plain retry, action-switching or a wider allow rule as a general fix, leaving `safe_next_action` as the only next step (SPEC sections 2, 3, 6 and 7)?
- sgb-6: Does every retry path in the backend query the current state before it commits again (SPEC sections 3 and 7)?
- sgb-7: Does the permission hook test cover the call form this SKILL prescribes (SPEC section 8 item 6)?
- sgb-8: Do the documents report COMPLETED only after the required verification passed, using `verify-published` / `nas-rev-sync` where confirmed applicable (SPEC section 3)?
- sgb-9: Is no change reported as done unless its actual behavior was verified by running it (SPEC section 9, last line)?

Run the script first (sgb-1 is its exit code), then answer sgb-2..9 from the evidence. The script is offline and read-only.

Baseline mode. The backend still carries known violations, so the script has `-BaselineFile <subjects.txt>` (committed as `tests/spec-gate/baseline-subjects.txt`). Every MISMATCH line is followed by `SUBJECT <check-id> <subject>` lines; a subject is a stable content key (action name, field name, file name, or the trimmed text of a code line, never a line number). With `-BaselineFile` the script compares the current subjects with the baseline and prints `NEW <check-id> <subject>` (a violation the baseline does not list) and `STALE <check-id> <subject>` (a baseline entry that has stopped occurring). Exit codes: exit 3 when any NEW exists; exit 4 when STALE exists and NEW does not; exit 1 when MISMATCH lines remain but every one is baselined; exit 0 when zero MISMATCH lines remain and nothing is STALE; exit 2 for a usage error such as a missing baseline file. Without `-BaselineFile` the exit codes are the old ones (1 on any MISMATCH, 0 otherwise).

Rule: before any change to `synology-git-backend.ps1` is published, run the script with the baseline file; the run must show neither NEW nor STALE. When a change fixes a baselined violation, remove its lines from `baseline-subjects.txt` in the same change (the baseline may only shrink; never add a line to hide a new violation, fix the backend instead). `tests/self/synology-git-backend-spec-gate-no-new.ps1` enforces this through `run-self-tests.ps1`: it fails on exit 2, 3 or 4.

## Related MEMORY slugs

Update these MEMORY entries whenever this asset changes:

| Slug | What to update |
|---|---|
| `reference-asset-storage-path-synology-git-backend-script` | local install path if it moves |

(2026-10-02: two previously-listed rows, `reference-synology-git-backend-tool` and `reference-sync-tool`, were removed -- an exhaustive search of every `~/.claude/projects/*/memory/*.md` file found no memory entry with either slug as its frontmatter `name`, and no successor slug covering the same content (version/capabilities/refresh-SOP/call-convention, or the "preferred tool" version note). If a replacement memory entry is created later, re-add a row for it here.)

## Related assets

- `asset-storage-path` SKILL -- defines the backend contract this script implements
- `synology-agent-script` SKILL -- calls this script's `remove-commit` for its `skills-delete` action
- `script-steward.ps1` (local, non-git, `C:\ClaudeCode\work-script\`) -- a separate physical copy this asset does not govern; kept in sync manually for the two new v2.9.0 actions per its own Contract-recorded decision to stay on a minimal action set otherwise

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `README.md` -- understand the intended outcome for this session.
2. Use the capabilities listed here to reach the outcome.
3. Self-review against `README.md`'s goal bullets before declaring done.
4. If a new caveat surfaces, record it via `/wiki-save` to the personal LLM wiki (asset-set v0.9+: this asset has no `KNOWLEDGE.md`, caveats do not live in an asset-local file).
5. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
6. Deliver only when the goal bullets are satisfied.
