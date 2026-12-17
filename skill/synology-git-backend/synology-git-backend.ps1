# synology-git-backend.ps1  (v2.43.0)
#
# v2.43.0 (acquire-phase timeout): getting into the git queue sheet and the NAS lock ends within -LockTimeoutSec + 30 s, prints FAIL and returns BLOCKED/LOCK_TIMEOUT JSON (SPEC section 12, qs-1).
# v2.42.0 (lock holder heartbeat): a lock holder refreshes the owner file after every step (ob-4); a holder whose owner file is over 600 s old is taken over by the next register/drain request. A holder that stalled and was taken over checks, at its next heartbeat before a mutating step, that the lock is still its own; if not it stops, reports FAILED LOCK_LOST and starts no new step (ob-5). Limit: the span from the end of that check to the end of the step is not guaranteed free of overlap with the new holder.
# v2.41.0 (lock holder drains): there is no dedicated drainer; whoever holds the NAS lock is the drainer. outbox-submit now tries the NAS lock exactly once after registering (no wait; held by another = finish at once, no LOCK_TIMEOUT, the holder drains the row); outbox-drain works the pending rows until none is left before it releases the lock and, after the release, re-checks the sheet and tries the lock once more.
# v2.40.0 (async publish outbox): outbox-submit registers a publish request (thin bundle to a NAS temp dir + one pending row on the queue sheet, no NAS lock, no wait); outbox-drain applies pending rows oldest first (fast-forward or cherry-pick), pushes, verifies, and writes each result to its own row (done <sha> | FAIL:<CODE> <reason>).
#
# v2.39.0 (guided messages): caller-error messages carry an example and a next step, no new blocking. -LocalFile not found with an unexpanded shell variable
# in the path adds a hint plus "Example: -LocalFile ..."; sync-local-clone missing -LocalRepo / -Commit and a bundle-branch -BranchName without @sha name the fix. Codes and exit codes unchanged.
# v2.38.0 (delete-bundle): -Action delete-bundle -BundleName <file|repo/file> -ConfirmDelete removes ONE plain .bundle file from
# /home/jenkins/git-bundles/<repo>/. Without -ConfirmDelete: BLOCKED CONFIRM_REQUIRED (exit 2). Missing file: FAILED NOT_FOUND (exit 1).
# The name must be a bare file name or <repo>/<file> ending in .bundle and naming a regular file (no .., no leading /, one level at most).
# v2.36.0 (record-note result): record-note takes -Result FAIL:<CODE> so a failure the backend leaves no row for can be written as a
# FAIL row instead of NOTE; omitted = NOTE; any other value is ARGUMENT_INVALID. Tested by tests/sync-local-clone-record-note.tests.ps1.
#
# v2.35.0 (stash inspection): stash-list and stash-show (read-only) and stash-drop (protected, by full sha) compare every file change of a
# stash (stash^3 untracked files included) with the NAS work tree and the freshly fetched upstream tip; stash-drop drops only when all_present.
# Tested by tests/stash-actions.tests.ps1.
#
# v2.31.0 (branch convergence): bundle-branch <name@sha,...> writes a self-contained git bundle of each NAS branch to
# /home/jenkins/git-bundles/<repo>/ and proves it restores; retire-branch <name@sha,...> deletes each branch on upstream and the NAS
# tree without force (tip must equal the sha, not checked out, never master/main). Tested by tests/bundle-retire.tests.ps1.
#
# v2.30.0 (git-fix without native ssh): snapshot-backup [-Align] backs up the NAS tree's uncommitted state as a commit on
# backup/pre-sync-<UTC ts> (temporary index, parent HEAD), pushes it upstream and verifies it; -Align then copies the files to
# /tmp/git-fix-<date>/ and resets/cleans the tree. archive-branch moves NAS+upstream-equal branches to archive/<b> on both hops
# and deletes the old name (closing route for branches that will not be merged). Tested by tests/snapshot-archive.tests.ps1.
#
# v2.29.0 (branch sync): branch-heads (read-only) lists every refs/heads branch of the NAS repo and of the upstream with its sha;
# push-branch makes listed non-checked-out branches equal on both hops without force (push, or fetch when upstream is ahead),
# re-reads each one, and FAILS on DIVERGED / PUSH_REJECTED / SECRET_SCANNER_REJECTED. Tested by tests/branch-sync.tests.ps1.
#
# v2.26.0 (sidecar-free upload): with -BaseCommit, write, write-commit, push-files and sync-upload-ahead (every mode) are judged by the
# upload guard only (Assert-UploadBasedOnUpstream, SPEC section 4); the .basehash sidecar check (Assert-BaselineAllowsWrite) is skipped, so a
# missing, stale or leftover sidecar never refuses. Without -BaseCommit the sidecar check is unchanged. Tested by tests/sidecar-free-upload.tests.ps1.
#
# v2.23.0: after a successful sync-upload-ahead, Restore-PublishedLocalCopies (upstream-baseline.ps1) reverts each FileMap 'local' that is the
# local clone's own working copy of the published path when its blob equals the published commit's blob (RESTORED: <path>); a copy whose
# blob differs is only printed (LEFT: <path>). Tested by tests/self/publish-restore-local-copy.ps1.
#
# v2.22.0 (Upload guard): every whole-file upload (write, write-commit, push-files, sync-upload-ahead in every mode, archive-plan)
# is judged against the freshly fetched upstream tip before anything is copied. The caller declares the commit it edited from with
# -BaseCommit <sha>; the upload is refused when the file exists upstream, the upload is not upstream's own content, and either no
# base was declared or upstream changed that file since the base (the refusal prints the changed lines). The check does not read
# the force switch and does not use the .basehash sidecar (a sidecar proves only the last read, not the commit the edit started
# from). Every call writes one audit line (force, base, upstream sha, result) to upload-guard-audit.log or -AuditLogPath. An older
# backend rejects the unknown -BaseCommit parameter, so the caller fails closed. Logic: upstream-baseline.ps1 (Test-UploadBaseCurrent).
#
# v2.21.0 (Upstream baseline rule): "published", "which paths changed" and "state before the change" are judged against the
# UPSTREAM commit (<UpstreamRemote>/<branch> after a fetch, or a given sha), never against the NAS main tree or a local clone's
# working files, which lag upstream after a sync-upload-ahead -TempWorktree publish and may carry a peer's uncommitted files.
#   verify-published [-Commit <sha>]  fetches upstream and checks the commit is in it; two fixed failure strings tell the causes
#                                     apart: NOT PUSHED TO UPSTREAM (second hop missing) / MAIN TREE LAGS UPSTREAM (tree behind).
#   rev-parse / log / diff-paths      default to the freshly fetched upstream tip; -Ref <ref|sha> overrides (-Ref HEAD = main tree).
#   fetch-upstream-ref                NEW, local-only: fetches the upstream tip into the private ref refs/sgb/upstream/<remote>/<branch>
#                                     of -LocalRepo (default: current dir); working files, index, HEAD and branches stay untouched.
#   sync-upload-ahead -TempWorktree   prints the published sha and the follow-up actions after the push.
# Logic lives in upstream-baseline.ps1 (pure functions, unit-tested in tests/self/upstream-baseline-behavior.ps1).
#
# v2.20.0 (read -Ref): read -Ref <ref> -RemotePath <p> -LocalFile <f> returns <p> as committed at <ref> (e.g. origin/master) and records
# a sha256 baseline of those bytes, the same footing sync-upload-ahead -TempWorktree compares against. Use it when the NAS main tree
# lags upstream and merge-ff is refused by a peer's uncommitted files. Read-only on the main tree; fails closed (no file, no .basehash).
#
# v2.19.0 (merge-ff + delete-branch for NAS-only branches): new mutating action merge-ff -BranchName <name> fast-forwards the
# NAS main tree's current branch to a side branch (bare local name) or, when <name> is '<upstream remote>/<current branch>',
# to freshly fetched upstream (fixes the NAS main tree left behind by sync-upload-ahead -TempWorktree). Refuses unless the
# tree is clean and the target is a descendant of HEAD; git merge --ff-only; no push. delete-branch now skips the second hop
# when the branch does not exist upstream, so a NAS-only side branch can be removed.
# v2.18.1 (rebase-continue push recovery): push rejected because upstream moved while the tree was stuck ->
# integrate once with the publish pull step (pull --rebase --autostash) and push again; rerun with no rebase in
# progress but unpushed commits goes straight to the push step (-Paths not needed).
# v2.18.0 (rebase-continue): new mutating action that finishes a rebase left in progress on the NAS tree after the
# conflicted files were resolved with write; -Paths must equal the unmerged set, no conflict markers may remain,
# then add + rebase --continue + push by branch name. Replaces "ask the user to allow native ssh".
# ==============================================================================
# COMPLETE USAGE DOCS: README.md (next to this script)
# CHANGE HISTORY:      git log on this file (asset-set v0.8+: no local CHANGELOG.md;
#                       git history is the audit trail)
# Read README.md first if you are unsure about params, examples, or edge cases.
#
# v2.17.1: documentation only (SKILL.md Bash-tool calling convention); no behavior change.
# v2.17.0 (publish pull step): `git pull --rebase --autostash origin <current branch>` (branch resolved on the remote, must exist on origin; detached HEAD or branch absent on origin falls back to the bare form with a WARNING); push is by branch name too, so a peer's unstaged/staged changes or a multi-value branch.<n>.merge no longer break publish; an autostash that cannot re-apply leaves the stash and prints a WARNING.
# v2.16.0 (identity defaults): when -RemoteHost/-Port/-SshUser/-SshKey are omitted they are filled from the backend OWN config %APPDATA%\synology-git-backend\config.json (env SGB_CONFIG_PATH overrides) via identity-defaults.ps1; explicit params win; -RemoteRoot is never defaulted.
# v2.24.1 (final gate fixes, SPEC sections 3/4/7/8/9): every retry path queries the state first (revert-and-sync detects its own revert commits: ALREADY_SYNCED or push-only; rebase-continue / merge-ff / delete-branch with nothing left to do = ALREADY_SYNCED; the detached push and the temp-worktree create retries probe before the second attempt); a push whose post-push probe did not confirm the upstream tip is PARTIAL / PUBLISHED_UNVERIFIED, never COMPLETED.
# v2.24.0 (docs + dead code, SPEC section 4/10): removed the dead claude-skills-only code (taxonomy rule engine, auto-skill-sync); the parallel companion publish script is retired to archive/; SKILL.md carries the action-selection table. No change to any action's behaviour.
# v2.15.0 (sync-upload-ahead -TempWorktree): opt-in detached temp-worktree publish for a dirty NAS main tree; refuses only on scope overlap; the lock stays on the main root; push retries once after fetch+rebase; capability temp-worktree-fallback. Default unchanged.
# v2.14.1 (publish chunks large -Paths lists): classify/add run in chunks of ~6000 chars and a long commit pathspec goes through --pathspec-from-file, so ~70+ paths no longer overflow the Windows command-line limit.
# v2.14.0 (remove prunes empty parent dirs; write verifies upload): remove/remove-commit rmdir the now-empty parent chain
# (never above RemoteRoot); write/write-commit confirm the remote file size after scp and fail instead of reporting a false OK.
# v2.13.2 (Git Bash local-path fix): Resolve-LocalPath (local-path-normalizer.ps1) turns '/c/...' and '/cygdrive/c/...' in
# -LocalFile/-MessageFile/-SshKey/-FileMapFile/-AuditLogPath (and each FileMap 'local') into 'C:\...' at entry; a single-letter
# first segment is always a drive; a conversion line is printed to stderr.
# v2.13.1 (Git Bash -RemoteRoot path-mangling fix): Resolve-RemoteRoot (remote-root-normalizer.ps1) runs once at entry,
# restores a MSYS-rewritten '/home/x' (C:/Program Files/Git/home/x) and fails closed on anything unrecognized
# (incl. a mangled /tmp) before any SSH call; MSYS_NO_PATHCONV / MSYS2_ARG_CONV_EXCL are no longer required.
#
# v2.13.0 (publish staged-deletion / rename old-path fix): Invoke-PublishCore classifies each -Paths entry
# (worktree/index/HEAD), only `git add -A`s addable ones, keeps staged deletions in the commit pathspec only,
# noise-guard is directory-prefix aware and auto-pairs rename old paths, post-commit leftover check skips
# pull --rebase with a WARNING; remove-commit keeps both rename halves; sync-upload-ahead quotes `git rm`.
# v2.12.0 (git-sync-* NAS-side leg): new `nas-rev-sync` / `nas-commit-native` /
#   `sync-upload-ahead` actions are the backend counterpart that
#   synology-agent-script.ps1's git-sync-status/-ff/-test-merge/-upload-ahead
#   orchestration actions call into for their NAS-side leg (see that script's
#   SKILL.md for the full local-clone-vs-NAS classification/convergence design).
#   `nas-rev-sync` is read-only (dirty/head/ahead-behind in one SSH round trip,
#   not in $mutatingActions). `nas-commit-native` commits whatever is already
#   dirty in the remote working tree with no scp phase. `sync-upload-ahead`
#   uploads a local-ahead clone's unique commits (content read from the
#   git-committed blob, never the working tree) and layers an optional
#   -DeletePaths removal pass into the same single commit. New -DeletePaths
#   param. nas-rev-sync's SSH output parsing lives in its own dot-sourced
#   nas-rev-sync-parser.ps1 (next to this script) so it stays unit-testable
#   without a live SSH round trip -- see tests/nas-rev-sync.tests.ps1.
#
# v2.11.4 (publish bugfix): Invoke-PublishCore's scoped `git add -- <Paths>` used
#   to run unconditionally and throw 'fatal: pathspec ... did not match any files'
#   whenever every path in -Paths was already fully staged (e.g. the old half of
#   a rename already captured by a prior `git mv`, or a path staged for deletion
#   with nothing left in the working tree to add) -- that is not a caller error,
#   the content is already staged and the commit step below still picks it up
#   from the index by pathspec. Fixed by probing first with a scoped
#   `git status --porcelain` and only invoking `git add` when that probe finds
#   something still pending; found via real use (close-check-rumi STATE.md
#   publish, 2026-10-02) where the caller had to fall back to raw ssh commit+push
#   to get past this.
#
# v2.11.3 (publish bugfix): removed the hardcoded 'Co-Authored-By: Claude Opus 4.7'
#   auto-injection in the internal commit-message prep helper. It silently
#   overrode any correct trailer-less caller message with a stale, version-pinned
#   model name -- present since the very first bulk-import commit (78ae3d3,
#   2026-09-29), never updated since. The caller is now solely responsible for
#   including the correct Co-Authored-By trailer in -Message, per whatever
#   attribution convention is active for its own session.
#
# v2.11.1 (remove-commit bugfix, found by real skills-delete e2e testing, not
#   theoretical): v2.11.0's `remove-commit` had two bugs that together made it
#   fail on its one real call site (skills-delete removing a whole skill
#   directory):
#   1) it called Assert-TaxonomyAllowsWrite against the bare trimmed
#      RemotePath, but taxonomy's directory patterns are trailing-slash
#      anchored (same class of bug 'move' already works around by appending
#      '/' to its destination before checking) -- a directory RemotePath with
#      no trailing slash always failed the check. Fixed by dropping the
#      taxonomy check entirely (matching plain `remove`, which never had one;
#      unlike `move`, remove-commit's target can be a file OR a directory, so
#      there is no single safe normalization to append).
#   2) it added the bare directory RemotePath itself to Invoke-PublishCore's
#      -PathList, but publish-noise-guard compares PathList entries against
#      individual `git status` file lines with an exact string match -- a
#      directory string never equals any per-file line inside it, so every
#      legitimate directory removal was misreported as noise and refused.
#      Fixed by expanding RemotePath into the actual per-file path(s) `git
#      status --porcelain` reports for it (same parsing convention
#      publish-noise-guard itself uses), via Invoke-SSH (not
#      Invoke-SSH-Silent, whose blanket .Trim() was found to strip the
#      leading space off a single-line " D path"-style status entry,
#      corrupting the fixed-width status-code parsing all of this depends on).
#   See 07-plans/skills-delete-atomic-remove-commit/skills-delete-atomic-remove-commit.md
#   for the full trail (Contract, Decision Records, Evidence).
#
# v2.11.0 (single-path atomic remove+commit): new `remove-commit` action closes
#   the same lock-hold-gap risk that v2.10.0's `write-commit` closed, but for
#   deletions. The prior pattern -- an independent `remove` call followed later
#   by an independent `publish` call -- released the remote-lock in between, so
#   a process interrupted after `remove` but before `publish` left the remote
#   working tree with a path removed on disk but not committed, with no
#   rollback. `remove-commit` runs confirm-exists(idempotent-if-absent) ->
#   git rm -> optional merge of caller -Paths (same comma-split convention as
#   `publish`/`push-files`) -> scoped commit -> push as ONE call, added to
#   $mutatingActions so it holds the remote-lock for the whole sequence. No-op
#   (no commit) if there is nothing pending to commit, so idempotent repeat
#   calls never produce empty commits. Like `write-commit`, calls
#   `Invoke-PublishCore -WarnOnPushFailure`: the git rm + commit is already a
#   permanent local state change once it lands, so a push failure (not a
#   rebase failure) is reported as a warning rather than a hard failure --
#   a later successful push of any kind carries it along. Does not add a
#   baseline-guard (sha256 freshness check): plain `remove` never had one
#   either (no "content" to hash-compare for a deletion), and remove-commit
#   deliberately keeps the same protection surface. See
#   07-plans/skills-delete-atomic-remove-commit/skills-delete-atomic-remove-commit.md
#   for the full design Contract and Decision Record.
#
# v2.10.0 (single-file atomic write+commit): new `write-commit` action closes the
#   race window between separate `write` and `publish` calls -- two sessions
#   interleaving write(A) -> write(B) -> publish(B) -> publish(A) could silently
#   clobber each other because the baseline check and the commit happened in two
#   independent script invocations with the remote-lock released in between.
#   `write-commit` runs baseline-check -> scp -> scoped commit
#   -> push as ONE call, added to $mutatingActions so it holds the remote-lock
#   for the whole sequence. On a baseline mismatch it also downloads the current
#   remote content to `<LocalFile>.remote-latest` so the caller does not need a
#   separate `read` round-trip. Push failure (not rebase failure) is reported as
#   a WARNING, not a hard failure -- the local commit already succeeded and is
#   simply behind origin; a later successful push (of any kind) carries it
#   along. `Invoke-PublishCore` gained an internal `-WarnOnPushFailure` switch
#   for this; existing `publish`/`push-files` callers do not pass it and are
#   unaffected (rebase failures still hard-fail everywhere, unchanged).
#
# v2.9.0 (upload/push reliability pass): publish gains -IgnoreNoise (explicit
#   opt-in partial-force -- when set, publish-noise-guard downgrades from a
#   hard refuse to a warning and proceeds using only -Paths; every use appends
#   one line to an audit log so silent widening of scope is never invisible).
#   New verify-published action independently confirms the SECOND hop (this
#   repo is a two-hop mirror: dev machine -> jenkins host "origin" -> true
#   upstream git.synology.inc) by comparing jenkins host HEAD to
#   `git ls-remote $UpstreamRemote` on the jenkins host itself, not just
#   `git ls-remote origin` from the caller (which only proves the FIRST hop).
#   New delete-branch action does both hops of branch deletion in one call
#   (push --delete then local branch -d) and reminds the caller to
#   `git fetch --prune` on their own dev machine.
#
# INSTALLATION NOTE (Claude Code users):
#   This script has 45 Actions x N -RemotePath / -LocalFile / -SshKey variants.
#   Without a wildcard allow rule, every distinct invocation triggers a new
#   permission prompt and the allow list explodes.
#   See SKILL.md ("Call convention") for the PowerShell(& "...\synology-git-backend.ps1" *)
#   wildcard allow rule to add to .claude/settings.local.json before first use.
# ==============================================================================
# synology-git backend implementation of the asset-storage-path SKILL contract.
# All operations execute on the remote host via SSH to a Jenkins-hosted git
# working tree; no local clone required.
#
# Connection identity is passed via params (-RemoteHost -Port -SshUser -SshKey
# -RemoteRoot); no per-machine config file dependency. One script serves N
# remote records -- each caller supplies its own identity.
#
# Actions (asset-storage-path SKILL contract):
#   status / read / write / list / remove / publish / describe
# Actions (read-only extensions, v1.4.0+, for local-vs-git drift detection):
#   rev-parse / diff-paths
# Actions (read-only extensions, v1.6.0+, for remote repo search):
#   find / grep
#
# push-files -FileMapFile <path> [-Message] (v2.7.0+):
#   Multi-file batch upload in one mutex-held operation. -FileMapFile points to a
#   local JSON file: an array of { "local": "<local path>", "remote": "<remote
#   path relative to RemoteRoot>" }. Path values must be legal JSON strings --
#   use forward slashes or escaped backslashes (raw single backslashes are not
#   valid JSON escapes); parse failure is a fail-closed refusal, not a lenient
#   reinterpretation.
#   Batch semantics: a zero-side-effect precheck round runs over EVERY entry
#   before any scp happens -- the baseline-guard (same sidecar/hash comparison as
#   -Action write, pure SSH read via Get-RemoteFileHash). Any single entry failing
#   it refuses the WHOLE batch -- nothing is scp'd. Only once the precheck
#   passes for all entries does the actual scp phase run. A failure during
#   the scp phase itself (extremely rare given the prechecks; treated as a
#   race) aborts the remaining entries and is reported -- files already scp'd
#   in that phase are NOT rolled back.
#   -Message omitted: files are scp'd only (write semantics), no commit --
#   matches -Action write's behavior, not treated as an error.
#   -Message provided: after all files are scp'd, runs a single scoped
#   commit+push over exactly the -FileMapFile 'remote' paths (reuses the same
#   Invoke-PublishCore code path -Action publish uses -- this action never
#   recursively invokes this script itself, since Enter-RemoteLock has no
#   reentrancy protection).
#   push-files is a mutating action: it acquires the same remote mutex lock as
#   every other mutating action, once, for the whole batch.
#
# write-commit -RemotePath X -LocalFile Y -Message/-MessageFile Z (v2.10.0+):
#   Single-file atomic "check freshness -> write -> commit(+push)" action.
#   Same input contract as -Action write (-LocalFile holds the FULL new
#   content, not a diff/patch) plus the same required message args as
#   -Action publish. Sequence, all inside ONE Enter-RemoteLock hold:
#     baseline check (Assert-BaselineAllowsWrite; -Force bypasses it, and only it)
#     -> mkdir+scp upload -> Invoke-PublishCore scoped single-file commit+push.
#   This closes the race window that plain write+publish (two independent
#   script invocations, lock released in between) cannot: two sessions
#   interleaving write(A) -> write(B) -> publish(B) -> publish(A) could
#   silently clobber each other today; write-commit makes the whole
#   check-write-commit-push sequence indivisible under the same mutex.
#   On a baseline mismatch, in addition to the usual refusal, the current
#   remote content is downloaded to `<LocalFile>.remote-latest` so the caller
#   can inspect it without a separate -Action read round-trip. No auto-merge,
#   no auto-retry -- the caller must re-read, re-edit, and call again.
#   Push failure is a WARNING, not a hard failure: by this point the local
#   commit already succeeded (a real, permanent state), so a push failure
#   (e.g. upstream maintenance window) does not roll it back or need
#   retrying by hand -- any later successful push (of any kind, on any file)
#   carries every pending local commit along. A `git pull --rebase` failure
#   is NOT downgraded the same way -- that means the local branch history
#   itself needs manual resolution (e.g. blocked by another session's dirty
#   working tree) and stays a hard failure like -Action publish's existing
#   behavior.
#   Single file only -- not a batch verb like push-files. -SkipRebase and
#   -IgnoreNoise are accepted and forwarded to the same Invoke-PublishCore
#   path -Action publish uses.
#   write-commit is a mutating action: it acquires the same remote mutex
#   lock as every other mutating action.
#
# remove -RemotePath X:
#   Deletes X from the remote working tree (rm -rf). Does NOT commit/push --
#   call publish -Paths afterward (the scoped add stages the deletion). Refuses to
#   remove RemoteRoot itself or a path containing '..' (guard against wiping
#   the whole working tree via a bad -RemotePath).
#
# rev-parse:
#   Read-only. Returns the remote repo's current HEAD sha (plain text, one
#   line). No writes, no side effects.
#
# diff-paths -BaseRef <sha> -Paths <comma-separated, no spaces>:
#   Read-only. Returns "git diff --name-only <BaseRef> HEAD -- <paths>" --
#   one relative path per line, empty output if nothing changed under those
#   paths since BaseRef. -Paths follows the same single-comma-joined-string
#   convention as publish -Paths (see below) -- no CLI array-binding footgun.
#
# find -Pattern <glob> [-RemotePath <subdir>]:
#   Read-only. Case-insensitive filename search under RemoteRoot (or
#   RemoteRoot/-RemotePath if given). Wraps "find ... -iname '<glob>'",
#   excludes .git/, paths printed relative to RemoteRoot, capped at 500
#   results. Added v1.6.0 to replace raw ad-hoc `ssh ... find` calls.
#
# grep -Pattern <regex> [-RemotePath <subdir>]:
#   Read-only. Content search under RemoteRoot (or RemoteRoot/-RemotePath),
#   wraps "grep -rn --exclude-dir=.git '<pattern>' ...", paths printed
#   relative to RemoteRoot, capped at 200 matching lines. Pattern is a
#   plain grep -E-compatible string, not shell-interpreted. Added v1.6.0
#   to replace raw ad-hoc `ssh ... grep` calls.
#
#   find/grep are NOT a general git-command passthrough: only these two
#   fixed-semantic, read-only, output-capped verbs are exposed, deliberately,
#   to keep the SSH-exposed action surface auditable (same rationale as
#   rev-parse / diff-paths above).
#
# Space/special-char path quoting (v2.8.0, redo of the O3/O4 audit that
# previously under-counted this bug class):
#   Two DIFFERENT quoting domains exist in this script and must not be
#   confused with each other:
#   (1) Invoke-SSH(-Silent) -RemoteCmd "<...> $var <...>" -- $var is
#       interpolated by PowerShell into a string that is then executed
#       VERBATIM by the remote bash shell. An unquoted $var here WILL be
#       word-split by bash on spaces/parens/etc (reproduced directly:
#       `bash: test: .../1.: binary operator expected` on a space-containing
#       path). Fix: wrap the interpolated variable in bash single quotes at
#       the PowerShell string-authoring level, e.g. "cat '$fullPath'" --
#       same convention already used for `sha256sum '$RemoteFullPath'` and
#       `mkdir -p '$parentDir'`. v2.8.0 applied this to the remaining
#       category-(a) sites this class covers: read's ephemeral `cat`, list's
#       `ls -1 --file-type`, remove's `test -e` and `rm -rf`, and find/grep's
#       `$target` (the -Pattern portion was already quoted).
#   (2) & scp ... "${SshUser}@${RemoteHost}:${fullPath}" -- this is a scp
#       remote-spec, NOT a bash command string. It is parsed by the LOCAL
#       scp client, not by a remote shell. Whether spaces in $fullPath are a
#       problem here depends entirely on which wire protocol scp negotiates.
#       CAVEAT (found during a 2026-09-04 re-audit): a bare `scp` invocation
#       on this machine resolves via PATH, and there are TWO different
#       scp.exe builds installed with different behavior -- do not assume
#       "the host's scp version" without checking which one PATH actually
#       picks:
#         - `C:\Program Files\Git\usr\bin\scp.exe` (OpenSSH_10.3p1) -- Git's
#           bin directory precedes System32 in PATH on this machine, so THIS
#           is the binary a bare `& scp` call in this script actually
#           invokes.
#         - `C:\WINDOWS\System32\OpenSSH\scp.exe` (OpenSSH_for_Windows_9.5p1)
#           -- present on the system but NOT the one this script invokes
#           under current PATH ordering.
#       Empirically verified against a live remote path containing both a
#       space and parens (`.../sub dir/a b.md`, `.../paren(test)/f.md`):
#       - Unquoted (the code exactly as written below): round-trips
#         byte-for-byte via `read -LocalFile` / `write -LocalFile` on BOTH
#         scp.exe builds. Safe either way -- this is why the code is left
#         unquoted.
#       - Backslash-escaping the space: reproduces "No such file or
#         directory" on the System32 build (OpenSSH_for_Windows_9.5p1) --
#         but does NOT regress on the Git build (OpenSSH_10.3p1), i.e. the
#         build this script actually invokes. An earlier pass at this
#         comment claimed escaping was "a demonstrated regression under the
#         protocol this script actually uses" -- that claim tested the
#         wrong binary (System32's, not Git's) and has been corrected here.
#       Conclusion: the scp remote-spec lines are intentionally left
#       UNQUOTED as-is (`${fullPath}` etc, no escaping) because that is
#       verified safe on every scp build present on this host, not because
#       escaping was proven unsafe on the one actually in use -- it wasn't,
#       once tested against the right binary. Do NOT "fix" these to match
#       the bash-string convention in (1); it is a different domain and
#       unquoted is already correct here. If PATH ordering on this or any
#       other machine ever changes so a different scp build resolves first,
#       or if this script starts passing `-O` / targets a pre-9.0 OpenSSH
#       client, re-verify from scratch against whichever binary is actually
#       invoked -- do not assume this reasoning transfers by analogy.
#
# Stale-baseline guard (non-optional contract primitive):
#   read  -LocalFile Y  -> downloads Y, records Y.basehash (sha256)
#   write -LocalFile Y  -> compares Y.basehash vs current remote sha256; refuses
#                          to overwrite on mismatch or missing sidecar
#   -Force              -> skip the guard (use only after manual reconciliation)
#
# Caller-friendly params: -Message (raw string) OR -MessageFile (path).
# The raw-string path writes to a temp file inside this script and cleans up in
# a finally block, so Claude tool calls do NOT need Remove-Item and cannot trip
# the permission-lifecycle PreToolUse guard.
#
# publish -Paths <comma-separated string, no spaces>:
#   Scoped stage -- runs "git add -- <path1> <path2> ..." and nothing else.
#   -Paths is required: with no -Paths, publish refuses (fail-closed) and
#   stages and commits nothing; there is no "git add -A" fallback.
#
#   -Paths is a single STRING (comma-separated), not a PowerShell array. This
#   is deliberate: when this script is invoked via `-File ... -Paths a b c`
#   (the normal Claude Code / external-shell calling convention), PowerShell
#   only binds the first space-separated token to a [string[]] parameter and
#   silently drops the rest -- no error, no warning, just a smaller commit
#   than intended. A single comma-joined string sidesteps that CLI-binding
#   footgun entirely. Correct: -Paths 'a/one.md,b/two.md'. Wrong (silently
#   loses b/two.md pre-v1.3.0, now ends up as one literal path segment):
#   -Paths 'a/one.md' 'b/two.md'.
#
# Remote mutex lock (v2.6.0+, every mutating action except the local-only fetch-upstream-ref):
#   Every mutating action SSHes into the same remote working tree and does
#   scp/git add/commit/pull --rebase/push in place -- with multiple machines
#   or sessions hitting it concurrently, two SSH sessions can interleave
#   mid-sequence (one caller's scp landing between another's git add and git
#   commit, producing a commit whose message/authorship belongs to one caller
#   but whose content is another's -- observed directly during RED-baseline
#   testing, not theoretical). To prevent this, every mutating action first
#   acquires an exclusive lock at /tmp/.sgb-lock-<sanitized-RemoteRoot> on the
#   remote host -- deliberately outside the git working tree, so the lock
#   directory never shows up as untracked noise under publish-noise-guard.
#   Lock contract:
#     - Acquire is a single SSH round trip (atomic mkdir + owner-file write in
#       one remote shell invocation), so the winner cannot be interrupted
#       mid-acquire by a second caller's SSH session landing in between.
#     - A lock dir with no owner file yet (the winner is between its mkdir and
#       its owner-file write) is treated as BUSY:INITIALIZING and retried --
#       UNLESS the lock directory's own mtime is already >30s old, in which
#       case the presumed winner crashed mid-acquire and the lock is stolen
#       (STOLE_STALE:INITIALIZING_TIMEOUT). This 30s threshold is deliberately
#       separate from and much shorter than the held-lock staleness window
#       below -- a live winner writes its owner file within ~1s.
#     - Once an owner file exists, staleness is heartbeat-based, not raw
#       hold-time: every individual SSH/scp step inside a locked action
#       touches the owner file, so a legitimately slow multi-step operation
#       (large scp, flaky link) is never stolen from mid-operation. A held
#       lock is only stolen (STOLE_STALE:<old-owner-line>) once >600s have
#       elapsed since the *last* heartbeat, not since acquisition.
#       Accepted residual limit: heartbeat fires between steps, so if any
#       single step itself runs longer than 600s, the holder is genuinely
#       alive but stealable mid-step -- the original race reproduced, but
#       scoped to that one step's data. Not further mitigated in v2.6.0 since
#       no step on this link has ever been observed to approach that
#       duration; revisit if a future step could plausibly exceed it.
#     - Pathological-mkdir-stall edge case (accepted, not separately
#       mitigated): if the single acquire shell invocation itself stalls past
#       30s before writing its own owner file and gets stolen, its delayed
#       owner-write on resume corrupts the new holder's owner file, causing
#       that holder's later Exit-RemoteLock to silently no-op until the 600s
#       timeout. This requires a far more pathological stall than the
#       already-accepted single-step limit above.
#     - RemoteRoot-uniqueness assumption: the lock path is derived from
#       RemoteRoot alone (sanitized to [a-zA-Z0-9_]), so it only distinguishes
#       between different repos, not different callers of the same repo (by
#       design -- that IS the mutex). Checked against every current caller's
#       config today; if a second distinct RemoteRoot is ever onboarded,
#       re-verify the sanitization does not collide with an existing one.
#     - Version-skew across machines (accepted, out of scope for this change):
#       each machine keeps its own separate local canonical copy of this
#       script. Deploying this lock to the remote canonical copy does NOT
#       retroactively update any other machine's local copy -- those machines
#       continue running pre-lock behavior (no lock acquired, no protection)
#       until someone manually re-syncs them. This is a known, accepted gap,
#       not a defect of the lock logic itself; no fleet-wide sync/notify
#       mechanism is built as part of this change.
#     - No -Force bypass for lock contention -- heartbeat-based staleness is
#       the only escape hatch, by design. A caller that times out waiting for
#       the lock (-LockTimeoutSec, default 90s) gets a typed LOCK_TIMEOUT
#       error object (Owner, AgeSec) instead of a generic failure, so a
#       retry wrapper can branch on it without string-matching free text.
#     - Read-only actions (status/read/list/describe/rev-parse/diff-paths/
#       find/grep) never touch the lock -- they were never part of the race,
#       and can run freely even while a writer holds it.
#
# All internal messages in English (avoids PowerShell -File encoding pitfall).

param(
    [Parameter(Mandatory)]
    [ValidateSet('stash-list','stash-show','stash-drop','status','read','write','list','remove','move','publish','describe','rev-parse','diff-paths','find','grep','log','archive-plan','revert-and-sync','push-files','verify-published','delete-branch','write-commit','remove-commit','nas-rev-sync','nas-commit-native','sync-upload-ahead','rebase-continue','merge-ff','fetch-upstream-ref','realign-main-tree','reclaim-uploads','branch-heads','push-branch','snapshot-backup','archive-branch','bundle-branch','retire-branch','queue-hold','queue-release','record-note','sync-local-clone','init-identity-config','delete-bundle','outbox-submit','outbox-drain')]
    [string]$Action,

    # Connection identity (mandatory except when Action = describe)
    [string]$RemoteHost,
    [int]$Port,
    [string]$SshUser = 'root',
    [string]$SshKey,
    [string]$RemoteRoot,

    # Action-specific params
    [string]$RemotePath,
    [string]$To,
    [string]$LocalFile,
    [string]$Message,
    [string]$MessageFile,
    [string]$Paths,
    [string]$BaseRef,
    [string]$Pattern,
    [int]$Count,
    [switch]$SkipRebase,
    [switch]$DryRun,
    [switch]$Force,
    [switch]$IgnoreNoise,
    [switch]$TempWorktree,
    [switch]$Align,
    [int]$LockTimeoutSec = 90,
    [string]$FileMapFile,
    [string]$UpstreamRemote = 'origin',
    [string]$BranchName,
    [string]$BundleName,
    [switch]$ConfirmDelete,
    [string]$Ref,
    [string]$Commit,
    [string]$LocalRepo,
    [string]$DeletePaths,
    [string]$AuditLogPath,
    [string]$BaseCommit,
    [string]$QueueToken,
    [string]$Summary,
    [string]$Detail,
    [Alias('Result')][string]$RecordResult   # not named $Result: PowerShell variables are case-insensitive and other actions assign $result
)

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding           = [System.Text.Encoding]::UTF8

# nas-rev-sync's output parser lives in its own file so it stays unit-testable
# without a live SSH round trip (see tests/nas-rev-sync.tests.ps1).
. "$PSScriptRoot\nas-rev-sync-parser.ps1"
. "$PSScriptRoot\remote-root-normalizer.ps1"
. "$PSScriptRoot\local-path-normalizer.ps1"
. "$PSScriptRoot\identity-defaults.ps1"
. "$PSScriptRoot\upstream-baseline.ps1"
. "$PSScriptRoot\git-queue-sheet.ps1"

# describe returns backend metadata; needs no identity, no remote call.
if ($Action -eq 'describe') {
    $meta = [ordered]@{
        backend         = 'synology-git'
        identity_fields = @('RemoteHost','Port','SshUser','SshKey','RemoteRoot')
        capabilities    = @('stash-list','stash-show','stash-drop','status','read','write','list','remove','move','publish','describe','baseline-guard','caller-friendly-params','scoped-add','rev-parse','diff-paths','find','grep','log','archive-plan','revert-and-sync','publish-noise-guard','remote-lock','push-files','publish-partial-force','verify-published','delete-branch','write-commit','remove-commit','nas-rev-sync','nas-commit-native','sync-upload-ahead','temp-worktree-fallback','rebase-continue','merge-ff','realign-main-tree','reclaim-uploads','read-ref','fetch-upstream-ref','upstream-baseline','upload-guard','branch-heads','push-branch','snapshot-backup','archive-branch','bundle-branch','retire-branch','git-queue-sheet','queue-hold','queue-release','git-queue-fail-detail','record-note','sync-local-clone','init-identity-config','delete-bundle','outbox-submit','outbox-drain')
        actions         = @((Get-Command $PSCommandPath).Parameters['Action'].Attributes | Where-Object { $_ -is [System.Management.Automation.ValidateSetAttribute] } | ForEach-Object { $_.ValidValues })
        version         = '2.43.0'
    }
    $meta | ConvertTo-Json -Compress
    exit 0
}

# init-identity-config (v2.37.0): local only. Writes the backend own identity config.json; reads no existing config, needs no
# -RemoteRoot, touches no network, never overwrites an existing file. Handled before the identity resolution, like describe.
if ($Action -eq 'init-identity-config') {
    $cfgPath = Get-IdentityConfigPath
    if (Test-Path -LiteralPath $cfgPath) { throw "Identity config already exists: $cfgPath. It is never overwritten; edit or remove it yourself." }
    $bad = @()
    if (-not $RemoteHost) { $bad += '-RemoteHost' }
    if (-not $SshKey) { $bad += '-SshKey' }
    if ($Port -le 0) { $bad += '-Port (must be a positive integer)' }
    if ($bad.Count -gt 0) { throw "init-identity-config needs: $($bad -join ', '). Nothing was written." }
    $cfgDir = Split-Path -Parent $cfgPath
    if ($cfgDir -and -not (Test-Path -LiteralPath $cfgDir)) { New-Item -ItemType Directory -Path $cfgDir | Out-Null }
    $o = [ordered]@{ remoteHost = $RemoteHost; port = [int]$Port; sshUser = $SshUser; sshKey = $SshKey }
    [IO.File]::WriteAllText($cfgPath, ($o | ConvertTo-Json), (New-Object Text.UTF8Encoding($false)))
    ([ordered]@{ action = 'init-identity-config'; created = $cfgPath } | ConvertTo-Json -Compress)
    exit 0
}

# ---- Mutating actions + the ONE standard result function (SPEC section 6) -------------
# Every member of $mutatingActions ends in Write-SgbResult (success, no-op, partial, blocked, failed): its last
# stdout line is the 12-field JSON result and the process exit code follows the status one-to-one:
# COMPLETED 0, ALREADY_SYNCED 0, FAILED 1, BLOCKED 2, PARTIAL 3. There is no second result-output path.
$script:SgbObSeen = @{}; $script:SgbObDid = $false; $script:SgbObTry = $false
function Initialize-SgbObTryOnce {
    # ob-1 / ob-3: the next pass through the lock section tries the NAS lock exactly once (no wait) and starts from a clean queue state.
        $script:SgbObTry = $true
    $script:SgbQ.On = $false; $script:SgbQ.Token = ''; $script:SgbQ.External = $false; $script:SgbQ.Down = $false
    $script:SgbQ.LastBeat = [datetime]::MinValue; $script:SgbQ.Repo = ''; $script:SgbQ.Action = ''; $script:SgbQ.Status = ''
    $script:SgbQ.Finished = $false; $script:SgbQ.Enter = ''; $script:SgbQ.Held = ''; $script:SgbQ.DownWhy = ''
    $script:SgbQ.Codes.Clear()
}
function Invoke-SgbObQuietDrain {
    # ob-2/ob-3: hand pending rows to one quiet outbox-drain that tries the lock once; its output is discarded and it never recurses.
    param($Bound)
    if ($env:SGB_OB_TRY -eq '1') { return }
    try {
        if ((Test-SgbQueueOn) -and @(Get-SgbOutboxPending $RemoteRoot).Count -gt 0) {
            $obArgs = @{ Action = 'outbox-drain'; LockTimeoutSec = 0 }
            foreach ($k in 'RemoteHost', 'Port', 'SshUser', 'SshKey', 'RemoteRoot', 'UpstreamRemote', 'QueueToken') { if ($Bound.ContainsKey($k)) { $obArgs[$k] = $Bound[$k] } }
            $env:SGB_OB_TRY = '1'
            try { $null = & $PSCommandPath @obArgs *>&1 } finally { Remove-Item Env:\SGB_OB_TRY -ErrorAction SilentlyContinue }
        }
    } catch { }
}
# A quiet drain started by another lock holder (ob-2) only tries the lock once.
if ($env:SGB_OB_TRY -eq '1' -and $Action -eq 'outbox-drain') { Initialize-SgbObTryOnce }
$mutatingActions = @('outbox-drain', 'delete-bundle', 'stash-drop', 'write', 'remove', 'move', 'publish', 'archive-plan', 'revert-and-sync', 'push-files', 'delete-branch', 'write-commit', 'remove-commit', 'nas-commit-native', 'sync-upload-ahead', 'rebase-continue', 'merge-ff', 'fetch-upstream-ref', 'realign-main-tree', 'reclaim-uploads', 'push-branch', 'snapshot-backup', 'archive-branch', 'bundle-branch', 'retire-branch', 'sync-local-clone')
$script:SgbState = @{ Commit = $null; Published = $false; Verified = $false; Noop = $false; Partial = $false; Branch = $null; SideEffects = (New-Object System.Collections.ArrayList) }
$script:SgbExit = 0
$script:SgbExitCodes = @{ COMPLETED = 0; ALREADY_SYNCED = 0; FAILED = 1; BLOCKED = 2; PARTIAL = 3 }

function Add-SgbSideEffect {
    param([string]$Text)
    [void]$script:SgbState.SideEffects.Add($Text)
}

function Get-SgbRequestedPaths {
    $reqs = New-Object System.Collections.ArrayList
    foreach ($v in @($RemotePath, $To)) { if ($v) { [void]$reqs.Add([string]$v) } }
    foreach ($csv in @($Paths, $DeletePaths)) {
        if ($csv) { foreach ($p in ([string]$csv).Split(',')) { $t = $p.Trim(); if ($t) { [void]$reqs.Add($t) } } }
    }
    if ($FileMapFile -and (Test-Path -LiteralPath $FileMapFile)) {
        try { foreach ($e in @([System.IO.File]::ReadAllText($FileMapFile) | ConvertFrom-Json)) { if ($e.remote) { [void]$reqs.Add([string]$e.remote) } } } catch { }
    }
    return ,@($reqs | Select-Object -Unique)
}

function Write-SgbResult {
    # Prints an optional human line, then the result JSON as the LAST stdout line, and records the exit code
    # ($script:SgbExit, applied by the script's final `exit`). Status is derived from the recorded state when not given.
    param([string]$Status, [string]$Code, [string]$Message = '', [string]$SafeNext = '', [bool]$NeedsAuth = $false)
    $st = $script:SgbState
    if (-not $Status) {
        if ($st.Partial)    { $Status = 'PARTIAL';        if (-not $Code) { $Code = 'PUSH_FAILED_COMMIT_KEPT' } }
        elseif ($st.Noop)   { $Status = 'ALREADY_SYNCED'; if (-not $Code) { $Code = 'NOTHING_TO_DO' } }
        elseif ($st.Published -and -not $st.Verified) { $Status = 'PARTIAL'; if (-not $Code) { $Code = 'PUBLISHED_UNVERIFIED' } }   # v2.24.1: a push the post-push probe did not confirm is not COMPLETED
        else                { $Status = 'COMPLETED';      if (-not $Code) { $Code = 'OK' } }
    }
    if (-not $SafeNext) {
        $SafeNext = switch ($Status) {
            'COMPLETED'      { if ($st.Published) { 'confirm with -Action verify-published' } else { 'none required for this action; nothing was published, so do not report the change done. To publish a pending change run -Action publish -Paths <the changed paths>, then -Action verify-published' } }
            'ALREADY_SYNCED' { 'none; the requested state already holds' }
            'PARTIAL'        { if ($st.Published -and -not $st.Verified) { 'the push went out but the upstream tip could not be confirmed; run -Action verify-published (and -Action nas-rev-sync for the NAS tree) and report done only after it passes' } else { 'the commit is kept on the NAS tree but is not on upstream; re-run the push (-Action publish or nas-commit-native) once upstream accepts pushes, then -Action verify-published' } }
            'BLOCKED'        { 'fix the refused precondition named above, then re-run the same command' }
            default          { 'inspect the remote state with -Action status, then retry' }
        }
    }
    $script:SgbExit = [int]$script:SgbExitCodes[$Status]
    if ($Message) { $script:SgbLastMessage = $Message }   # v2.33.0: first line goes to column I of the git queue sheet
    $script:SgbLastStatus = $Status; $script:SgbLastCode = $Code   # v2.32.0: read by the git queue sheet result column
    if ($Message) { Write-Output "RESULT $Status ${Code}: $Message" }
    $branchOut = if ($st.Branch) { [string]$st.Branch } elseif ($BranchName) { [string]$BranchName } else { $null }
    $sideOut = @($st.SideEffects | ForEach-Object { [string]$_ })
    $result = [ordered]@{
        status                      = $Status
        code                        = $Code
        repo                        = "${RemoteHost}:${RemoteRoot}"
        branch                      = $branchOut
        action                      = $Action
        requested_paths             = (Get-SgbRequestedPaths)
        commit                      = $st.Commit
        published                   = [bool]$st.Published
        verified                    = [bool]$st.Verified
        side_effects                = $sideOut
        requires_user_authorization = $NeedsAuth
        safe_next_action            = $SafeNext
    }
    $result | ConvertTo-Json -Compress
}

function Write-SgbError {
    # Maps a caught error of a mutating action to BLOCKED (a refusal / bad input / lock timeout: nothing ran) or
    # FAILED (the action started and an ssh/scp/git step broke), then reports it through Write-SgbResult.
    param($ErrorRecord)
    # The local is NOT named $to: PowerShell variable names are case-insensitive, so `$to` would shadow the script's -To parameter and
    # Get-SgbRequestedPaths (reached through Write-SgbResult by dynamic scope) would report the error text as a requested path.
    $errTarget = $ErrorRecord.TargetObject
    $msg = if ($ErrorRecord.Exception) { [string]$ErrorRecord.Exception.Message } else { [string]$ErrorRecord }
    $script:SgbLastMessage = (($msg -split "`r?`n")[0])
    if ($errTarget -is [System.Management.Automation.PSCustomObject] -and $errTarget.Type -eq 'LOCK_TIMEOUT') {
        $script:SgbLastLockOwner = [string]$errTarget.Owner
        Write-Output "FAIL: lock timeout -- the remote mutex is held by $($errTarget.Owner) (age $($errTarget.AgeSec)s)."
        Write-SgbResult -Status 'BLOCKED' -Code 'LOCK_TIMEOUT' -SafeNext 'wait for the lock holder to finish (or for the lock to go stale), then re-run; raise -LockTimeoutSec if the holder is slow'
        return
    }
    if ($errTarget -is [System.Management.Automation.PSCustomObject] -and $errTarget.Type -eq 'LOCK_LOST') {
        Write-Output "FAIL: lock lost -- another session took over the NAS lock while this call was between steps; it started no further step."
        Write-SgbResult -Status 'FAILED' -Code 'LOCK_LOST' -SafeNext 'the step that was running when the lock was taken over may have finished; run -Action status to see the NAS tree, then re-run the command'
        return
    }
    $first = ($msg -split "`r?`n")[0]
    Write-Output "FAIL: $first"
    if ($first -ne $msg) { Write-Output $msg }
    $code = 'ACTION_FAILED'; $status = 'FAILED'; $auth = $false; $safe = ''
    if     ($msg -match '^SSH connection error')                              { $code = 'SSH_UNREACHABLE'; $safe = 'check connectivity (ssh key / host / network), then re-run the same command; the failed probe changed nothing' }
    elseif ($msg -match '^SSH step failed')                                   { $code = 'SSH_FAILED' }
    elseif ($msg -match '^SCP|Upload verification failed|Race detected')      { $code = 'SCP_FAILED' }
    elseif ($msg -match 'working tree has changes outside')                   { $status = 'BLOCKED'; $code = 'NOISE_REFUSED'; $auth = $true }
    elseif ($msg -match 'upload-guard')                                       { $status = 'BLOCKED'; $code = 'UPLOAD_BASE_STALE' }
    elseif ($msg -match 'Refusing to (write|overwrite)|upstream baseline')    { $status = 'BLOCKED'; $code = 'BASELINE_REFUSED'; $auth = $true }
    elseif ($msg -match 'required|must not|must be|invalid|illegal|not valid JSON|zero entries|missing') { $status = 'BLOCKED'; $code = 'ARGUMENT_INVALID' }
    elseif ($msg -match 'refus|not found|does not exist|did not match|already exists|nothing to|History too shallow|not allowed') { $status = 'BLOCKED'; $code = 'PRECONDITION_REFUSED' }
    if ($msg -match 'unexpanded shell variable') { $safe = 'build the full local path first (PowerShell does not expand bash variables), then re-run the same command with the literal path' }
    Write-SgbResult -Status $status -Code $code -NeedsAuth $auth -SafeNext $safe
}

function Set-SgbPushState {
    # Records the outcome of the push step in the result state. Pushed=$true -> published, with a read-only post-push
    # probe (upstream branch tip == local HEAD) for `verified`; Pushed=$false -> the commit is kept but not on upstream (PARTIAL).
    param([string]$TreeRoot, [string]$Branch, [bool]$Pushed)
    $st = $script:SgbState
    if ($Branch) { $st.Branch = $Branch }
    $head = ([string](Invoke-SSH-Silent -RemoteCmd "cd $TreeRoot && git rev-parse HEAD" -BestEffort)).Trim()
    if ($head) { $st.Commit = $head }
    if ($Pushed) {
        $st.Published = $true
        Add-SgbSideEffect "pushed to origin$(if ($Branch) { " ($Branch)" })"
        if ($Branch -and $head) {
            $q = Get-ShQuote $Branch
            $line = ([string](Invoke-SSH-Silent -RemoteCmd "cd $TreeRoot && git ls-remote origin refs/heads/$q" -BestEffort)).Trim()
            $tip = ($line -split '\s+')[0]
            $st.Verified = ($tip -eq $head)
        }
    } else {
        $st.Partial = $true
    }
}

# ---- Fill unbound connection params from the backend's own config (v2.16.0) ----
# Reads only %APPDATA%\synology-git-backend\config.json (or $env:SGB_CONFIG_PATH). Explicit params
# always win; -RemoteRoot is never filled from config.
# v2.22.1: a local-only action (fetch-upstream-ref, acts on a local clone, needs no remote identity) is recognised before the config is read,
# so it runs with no config.json and no identity parameter. Every other action still reads the config.
$localOnlyAction = ($Action -eq 'fetch-upstream-ref')
# v2.25.0: fetch-upstream-ref also runs NAS-capable when -RemoteRoot is given and the identity resolves (key file present); then it can read
# the real upstream tip when the clone's origin is the NAS main tree. Otherwise it stays local-only exactly as in v2.22.1.
$script:SgbNasCapable = $false
if ($localOnlyAction -and $RemoteRoot) {
    try {
        $nb = @{}
        foreach ($n in 'RemoteHost','Port','SshUser','SshKey') { if ($PSBoundParameters.ContainsKey($n)) { $nb[$n] = $true } }
        $nf = Resolve-IdentityDefaults -Bound $nb -ConfigPath (Get-IdentityConfigPath)
        $nh = if ($nf.ContainsKey('RemoteHost')) { $nf['RemoteHost'] } else { $RemoteHost }
        $np = if ($nf.ContainsKey('Port')) { [int]$nf['Port'] } else { $Port }
        $nu = if ($nf.ContainsKey('SshUser')) { $nf['SshUser'] } else { $SshUser }
        $nk = if ($nf.ContainsKey('SshKey')) { $nf['SshKey'] } else { $SshKey }
        if ($nh -and $np -and $nu -and $nk -and (Test-Path -LiteralPath ([Environment]::ExpandEnvironmentVariables((Resolve-LocalPath $nk))))) { $script:SgbNasCapable = $true }
    } catch { $script:SgbNasCapable = $false }
}
# A refusal in the identity / path normalisation below is a BLOCKED result for a mutating action (same exit code as any other BLOCKED).
try {
$idBound = @{}
foreach ($n in 'RemoteHost','Port','SshUser','SshKey') { if ($PSBoundParameters.ContainsKey($n)) { $idBound[$n] = $true } }
$idFill = if ($localOnlyAction -and -not $script:SgbNasCapable) { @{} } else { Resolve-IdentityDefaults -Bound $idBound -ConfigPath (Get-IdentityConfigPath) }
if ($idFill.ContainsKey('RemoteHost')) { $RemoteHost = $idFill['RemoteHost'] }
if ($idFill.ContainsKey('Port'))       { $Port       = [int]$idFill['Port'] }
if ($idFill.ContainsKey('SshUser'))    { $SshUser    = $idFill['SshUser'] }
if ($idFill.ContainsKey('SshKey'))     { $SshKey     = $idFill['SshKey'] }

# ---- Validate identity params (all remaining actions require them) -------------
$missing = @()
if ($localOnlyAction -and -not $script:SgbNasCapable) { $RemoteHost = 'local'; $Port = 1; $SshKey = $PSCommandPath; $RemoteRoot = '/local-only' }
if (-not $RemoteHost) { $missing += 'RemoteHost' }
if (-not $Port)       { $missing += 'Port' }
if (-not $SshKey)     { $missing += 'SshKey' }
if (-not $RemoteRoot) { $missing += 'RemoteRoot' }
if ($missing.Count -gt 0) {
    throw "Missing required identity params for action '$Action': $($missing -join ', '). -RemoteRoot must always be passed explicitly; an omitted RemoteHost/Port/SshKey/SshUser is read from $(Get-IdentityConfigPath), but an explicit empty/zero value is treated as missing."
}
$RemoteRoot = Resolve-RemoteRoot $RemoteRoot   # undo Git Bash (MSYS) path conversion; fail closed (v2.13.1)
$SshKey = Resolve-LocalPath $SshKey               # Git Bash '/c/...' -> 'C:\...' for local path params (v2.13.2)
$LocalFile = Resolve-LocalPath $LocalFile
$MessageFile = Resolve-LocalPath $MessageFile
$FileMapFile = Resolve-LocalPath $FileMapFile
$AuditLogPath = Resolve-LocalPath $AuditLogPath
$sshKeyPath = [Environment]::ExpandEnvironmentVariables($SshKey)
if (-not (Test-Path $sshKeyPath)) { throw "-SshKey path not found on this machine: $sshKeyPath" }
} catch {
    if ($Action -in $mutatingActions -or $Action -in @('queue-hold', 'queue-release')) { Write-SgbError -ErrorRecord $_; exit $script:SgbExit }
    throw
}

# ---- Helpers -------------------------------------------------------------------
function Invoke-SSH {
    param([string]$RemoteCmd, [string]$Desc)
    # PS 5.1 note: do NOT use 2>&1 on native commands -- wraps stderr as ErrorRecord
    # and sets $? to $false even when exit code is 0. Instead, temporarily flip
    # $EAP to 'Continue' around the native call so stderr chatter (e.g. ssh's
    # "Permanently added 'host' to the list of known hosts.") prints as-is
    # without being trapped as terminating error. Real ssh errors still surface
    # via non-zero $LASTEXITCODE.
    # `-o LogLevel=ERROR` filters most INFO/WARNING but does not cover the
    # accept-new host-key message, which is emitted outside the logging path.
    $prevEAP = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $out = & ssh -o LogLevel=ERROR -p $Port -i $sshKeyPath "${SshUser}@${RemoteHost}" $RemoteCmd
        $code = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $prevEAP
    }
    if ($code -ne 0) {
        Write-Output "FAIL step: $Desc"
        Write-Output "Remote command: $RemoteCmd"
        throw "SSH step failed (exit $code): $Desc"
    }
    return $out
}

function Remove-EmptyParentDirs {
    # git does not track empty dirs, so after removing a path the now-empty parent chain lingers on the remote
    # working tree (v2.14.0). Prune upward with rmdir (fails harmlessly on non-empty dirs), never above RemoteRoot.
    param([string]$RemoteRoot, [string]$FullPath)
    $cmd = 'r=''' + $RemoteRoot + '''; d=$(dirname ''' + $FullPath + '''); ' +
        'while [ "$d" != "$r" ] && [ "${d#$r/}" != "$d" ] && rmdir "$d" 2>/dev/null; do d=$(dirname "$d"); done; true'
    Invoke-SSH-Silent -RemoteCmd $cmd -BestEffort | Out-Null
}

function Test-RemoteUploadVerified {
    # After scp, confirm the file really exists on the remote with the same byte size (v2.14.0): a silent upload
    # failure used to be reported as 'OK write'.
    param([string]$LocalFile, [string]$FullPath)
    $want = (Get-Item -LiteralPath $LocalFile).Length
    $got = Invoke-SSH-Silent -RemoteCmd "stat -c %s '$FullPath' 2>/dev/null"
    if ($got -ne "$want") { throw "Upload verification failed: remote $FullPath size '$got', expected $want (local $LocalFile). The file was NOT written correctly; do not trust 'OK'. Check -RemoteRoot / MSYS path conversion." }
}

function Invoke-SSH-Silent {
    # Probe: runs a remote command and returns its trimmed stdout. Fail-closed (v2.23.0, SPEC 8.6 / 8.8): a probe whose ssh
    # itself failed (exit 255: connection / auth / network) is NOT the same as "the thing is absent", so it throws
    # "SSH connection error (exit N): ..." (Write-SgbError: FAILED SSH_UNREACHABLE) instead of returning an empty string.
    #   -ZeroExpected  the probe's remote command exits 0 on a healthy host (sha256 hash probe, existence yes/no probe, lock script,
    #                  git status / diff): ANY non-zero exit is a probe failure, not an answer, so it throws too.
    #   -BestEffort    cleanup / post-action / informational probe that must never throw (empty string on any failure).
    # Without a switch, a non-zero exit other than 255 is a legitimate "no result" answer of the remote command (grep no match,
    # `git symbolic-ref -q` on a detached HEAD) and returns an empty string.
    param([string]$RemoteCmd, [switch]$ZeroExpected, [switch]$BestEffort)
    $prevEAP = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $out = & ssh -o LogLevel=ERROR -p $Port -i $sshKeyPath "${SshUser}@${RemoteHost}" $RemoteCmd 2>$null
        $sshCode = $LASTEXITCODE
    } finally { $ErrorActionPreference = $prevEAP }
    $script:SgbLastSshExit = $sshCode
    if ($sshCode -ne 0) {
        if (-not $BestEffort -and ($sshCode -eq 255 -or $ZeroExpected)) {
            $what = (($RemoteCmd -split "`r?`n")[0]); if ($what.Length -gt 80) { $what = $what.Substring(0, 80) + '...' }
            throw "SSH connection error (exit ${sshCode}): the probe could not be completed, so its answer is unknown (not 'absent'). Probe: $what"
        }
        return ''
    }
    return ($out -join "`n").Trim()
}

function New-RemoteGitRunner {
    # No GetNewClosure: a closure runs in a module scope that cannot see Get-ShQuote when the backend is called in-process (tests/self/upload-guard-runner-scope.ps1). The runner reads $Port, $sshKeyPath, $SshUser, $RemoteHost, $RemoteRoot from the script scope at call time.
    # v2.21.0: scriptblock for upstream-baseline.ps1 -- runs `git <args>` in the NAS main tree and returns Code + Out.
    # Nothing is thrown here; the upstream-baseline functions decide what a non-zero Code means.
    return {
        param($a)
        $q = ($a | ForEach-Object { Get-ShQuote "$_" }) -join ' '
        $prevEAP = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try {
            $o = & ssh -o LogLevel=ERROR -p $Port -i $sshKeyPath "${SshUser}@${RemoteHost}" "cd $RemoteRoot && git $q 2>&1"
            $c = $LASTEXITCODE
        } finally { $ErrorActionPreference = $prevEAP }
        return [pscustomobject]@{ Code = $c; Out = (($o | ForEach-Object { "$_" }) -join "`n") }
    }
}

function Assert-UploadBasedOnUpstream {
    # v2.22.0: every whole-file upload is judged against the freshly fetched upstream tip. The caller declares the commit it
    # edited from (-BaseCommit). This is never waived by the force switch (it does not read it) and does not use the
    # .basehash sidecar. Writes one audit line per call, allowed or refused.
    param([string]$ActionName, [string]$RemotePath, [string]$LocalFile, [bool]$ForceGiven)
    $log = if ($AuditLogPath) { $AuditLogPath } else { Join-Path $PSScriptRoot 'upload-guard-audit.log' }
    $tip = $null; $res = $null
    try {
        $run = New-RemoteGitRunner
        $tip = Get-UpstreamTip -RunGit $run -Remote $UpstreamRemote -Branch $BranchName
        $blob = Get-GitBlobSha -Bytes ([System.IO.File]::ReadAllBytes($LocalFile))
        $res = Test-UploadBaseCurrent -RunGit $run -UpstreamRef $tip.Sha -BaseCommit $BaseCommit -Path $RemotePath -UploadBlob $blob
    } catch {
        $res = [pscustomobject]@{ Ok = $false; Message = "upload-guard: refusing to overwrite '$RemotePath': upstream could not be checked (fail-closed). $($_.Exception.Message)" }
    }
    $verdict = if ($res.Ok) { 'allow' } else { 'refuse' }
    $tipSha = if ($tip) { $tip.Sha } else { '-' }
    $baseTxt = if ($BaseCommit) { $BaseCommit } else { '-' }
    try {
        Add-Content -Path $log -Encoding UTF8 -Value "$((Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ'))`t[upload-guard]`t$env:USERNAME@$env:COMPUTERNAME`taction=$ActionName`tforce=$ForceGiven`tbase=$baseTxt`tupstream=$tipSha`troot=$RemoteRoot`tpath=$RemotePath`tresult=$verdict"
    } catch { }
    if (-not $res.Ok) { throw $res.Message }
}

function Get-LocalFileHash {
    param([string]$FullPath)
    if (-not (Test-Path $FullPath)) { return $null }
    $bytes = [System.IO.File]::ReadAllBytes($FullPath)
    $sha   = [System.Security.Cryptography.SHA256]::Create()
    return ($sha.ComputeHash($bytes) | ForEach-Object { $_.ToString('x2') }) -join ''
}

function Get-RemoteFileHash {
    # Returns sha256 hex string, or empty string if file does not exist on remote.
    param([string]$RemoteFullPath)
    $cmd = "sha256sum '$RemoteFullPath' 2>/dev/null | awk '{print `$1}'"
    # sha256sum on a missing file prints nothing and the pipeline still exits 0, so any ssh failure here (non-zero) is a probe
    # failure: -ZeroExpected makes it throw instead of reading as "the remote file does not exist" (fail-open overwrite).
    return (Invoke-SSH-Silent -RemoteCmd $cmd -ZeroExpected)
}

function Get-LocalFileNotFoundMessage([string]$Path) {
    # v2.39.0: a path that still holds bash syntax was never expanded by the caller; say so and show a literal example.
    $m = "-LocalFile not found: $Path"
    if ($Path -match '\$\{|\$\(|`') {
        $m += "`nHint: the path looks like an unexpanded shell variable (it still holds bash syntax). PowerShell does not expand it. Build the full path first and pass it literally. Example: -LocalFile C:/Users/User/.claude/agent-space-rumi/project/x/items/y.md"
    }
    return $m
}

function Get-CommitMessage {
    # Caller-friendly: -Message (raw string) OR -MessageFile (path). One required.
    if ($MessageFile) {
        if (-not (Test-Path $MessageFile)) { throw "-MessageFile not found: $MessageFile" }
        return (Get-Content -Path $MessageFile -Raw -Encoding UTF8).TrimEnd()
    }
    if ($Message) { return $Message }
    throw "Commit message required. Options: -Message '<short msg>' or -MessageFile <path> (preferred for multi-line / CJK)."
}

function Assert-BaselineAllowsWrite {
    # Extracted (v2.7.0) from the inline baseline-guard block that used to live
    # only in the 'write' action, so 'push-files' can run the identical
    # zero-side-effect precheck (pure SSH read via Get-RemoteFileHash, no scp)
    # over every entry in its batch before any file is uploaded. 'write' now
    # calls this too -- same logic, same error text, single source of truth.
    param(
        [string]$RemotePath,
        [string]$LocalFile,
        [string]$RemoteRoot
    )
    $fullPath     = "$RemoteRoot/$RemotePath"
    $baseHashFile = "$LocalFile.basehash"

    $currentRemoteHash = Get-RemoteFileHash -RemoteFullPath $fullPath
    $sidecarExists     = Test-Path $baseHashFile
    # v2.20.0: under -TempWorktree the compared copy is origin's, not the NAS main tree's; a plain read records the main tree's.
    $refHint = ''
    if ($RemoteRoot -like '/tmp/sgb-wt-*') {
        $refHint = "`n  (this write compares against the upstream copy; if the NAS main tree lags upstream, a plain read records the stale main-tree copy. Use: -Action read -Ref $UpstreamRemote/<branch> -RemotePath $RemotePath -LocalFile $LocalFile)"
    }

    if ($currentRemoteHash -eq '') {
        # Remote file does not exist
        if ($sidecarExists) {
            throw @"
Refusing to write $RemotePath : sidecar exists but remote file is gone.
  sidecar:      $baseHashFile
  remote path:  $fullPath (does not exist)
The remote may have been deleted after your last read. Re-read to confirm state:
  synology-git-backend.ps1 -Action read -RemotePath $RemotePath -LocalFile $LocalFile <identity params>
Or if you intentionally want to (re)create the file, pass -Force.
"@
        }
        # sidecar missing + remote missing = first upload, allowed
    } else {
        # Remote file exists
        if (-not $sidecarExists) {
            throw @"
Refusing to overwrite $RemotePath : no baseline recorded for $LocalFile.
  remote sha256: $currentRemoteHash
Fetch the current version first:
  synology-git-backend.ps1 -Action read -RemotePath $RemotePath -LocalFile $LocalFile <identity params>
$refHint
then re-apply your edits on top of the downloaded file, and write again.
(Only pass -Force if you have already confirmed your version supersedes the remote one.)
"@
        }
        $baseHash = (Get-Content -Path $baseHashFile -Raw).Trim()
        if ($baseHash -ne $currentRemoteHash) {
            throw @"
Refusing to overwrite $RemotePath : remote changed since you last read it.
  baseline hash: $baseHash
  current hash:  $currentRemoteHash
Someone else pushed newer content. Re-fetch with:
  synology-git-backend.ps1 -Action read -RemotePath $RemotePath -LocalFile $LocalFile <identity params>$refHint
merge your changes on top, then write again.
(Only pass -Force if you have already reconciled the two versions by hand.)
"@
        }
        # sidecar matches remote -- allowed
    }
}

function Show-PostCommitReminders {
    Write-Output ""
    Write-Output "=========================================="
    Write-Output "  [POST-COMMIT JUDGMENT REMINDERS]"
    Write-Output "  Script cannot judge these -- Claude must:"
    Write-Output "=========================================="
    Write-Output ""
    Write-Output "  1. TODO UPDATE"
    Write-Output "     Does this commit resolve or advance a TODO item?"
    Write-Output "     - YES -> update the TODO (see todo-management SKILL)"
    Write-Output "     - NO  -> proceed"
}

function Show-ProjectGovernanceReminder {
    # project-run-02project-write-gate (2026-09-07): advisory-only reminder,
    # printed at every real commit-producing entry point (Invoke-PublishCore's
    # callers -- publish/remove-commit/push-files/write-commit -- and
    # revert-and-sync, which bypasses Invoke-PublishCore entirely). Never
    # throws, never blocks the calling action's success/exit code -- purely
    # informational.
    param([string[]]$TouchedPaths)

    $hasProjectPath = $false
    foreach ($p in @($TouchedPaths)) {
        if ($p -and $p -like '02-project/*') { $hasProjectPath = $true; break }
    }
    if (-not $hasProjectPath) { return }

    Write-Output ""
    Write-Output "------------------------------------------"
    Write-Output "  [PROJECT GOVERNANCE REMINDER -- advisory, not blocking]"
    Write-Output "------------------------------------------"
    Write-Output "  This commit touches path(s) under 02-project/."
    Write-Output "  If this is a GOVERNANCE action (rename, adding a '(done)' marker,"
    Write-Output "  cross-project content merge, completion judgment, etc.), please"
    Write-Output "  confirm whether it should have gone through /project-run's"
    Write-Output "  Contract + QA review flow first."
    Write-Output "  If this is just routine, repeatable accumulation of a project's"
    Write-Output "  STATE.md TODO items, this reminder can be ignored."
}

function Enter-RemoteLock {
    # v2.6.0: acquires the exclusive remote mutex before any mutating action.
    # See header doc comment "Remote mutex lock" for the full contract.
    param(
        [string]$RemoteRoot,
        [int]$LockTimeoutSec
    )
    $sanitized = $RemoteRoot -replace '[^a-zA-Z0-9]', '_'
    $lockDir   = "/tmp/.sgb-lock-$sanitized"
    $ownerFile = "$lockDir/owner"
    $rand8     = -join ((48..57 + 97..122) | Get-Random -Count 8 | ForEach-Object { [char]$_ })
    $token     = "${env:COMPUTERNAME}:${PID}:$([DateTimeOffset]::UtcNow.ToUnixTimeSeconds()):$rand8"

    # Single remote bash invocation per attempt -- the mkdir-then-owner-write
    # decision is not split across two SSH round trips, so a second caller
    # cannot land in between our own acquire steps.
    $acquireCmd = @"
if mkdir '$lockDir' 2>/dev/null; then
  printf '%s' '$token' > '$ownerFile'
  echo ACQUIRED
else
  if [ ! -f '$ownerFile' ]; then
    dir_age=`$(( `$(date +%s) - `$(stat -c %Y '$lockDir') ))
    if [ "`$dir_age" -gt 30 ]; then
      rm -rf '$lockDir'
      mkdir -p '$lockDir'
      printf '%s' '$token' > '$ownerFile'
      echo STOLE_STALE:INITIALIZING_TIMEOUT
    else
      echo "BUSY:INITIALIZING:age=`$dir_age"
    fi
  else
    age=`$(( `$(date +%s) - `$(stat -c %Y '$ownerFile') ))
    if [ "`$age" -gt 600 ]; then
      old=`$(cat '$ownerFile')
      rm -rf '$lockDir'
      mkdir -p '$lockDir'
      printf '%s' '$token' > '$ownerFile'
      echo "STOLE_STALE:`$old"
    else
      owner=`$(cat '$ownerFile')
      echo "BUSY:`$owner:age=`$age"
    fi
  fi
fi
"@
    # CRLF-strip fix: this script is saved with CRLF line endings, so the @"..."@
    # here-string above literally embeds a `r before every `n between its
    # lines. That `r survives into the single ssh argv element and reaches
    # the remote host, where `bash -c` chokes on the embedded carriage
    # returns and misparses the script -- reproducibly "syntax error near
    # unexpected token 'fi'" on EVERY call (not stale-lock contention: no
    # lock dir exists before/during/after). Strip all `r before sending so
    # the remote shell sees clean `n-only line breaks, matching what a
    # LF-saved copy of this same script would send. Confirmed root cause by
    # direct repro: an identical captured command string sent verbatim
    # reproduces the bash syntax error every time; the same string with `r
    # removed acquires cleanly (exit 0, "ACQUIRED"). See CONTRACT amendment
    # for the full diagnosis writeup.
    $acquireCmd = $acquireCmd -replace "`r", ''

    $backoffs = @(2,4,8,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15)
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    $attempt = 0
    while ($true) {
        # ssh failure (exit 255 / any non-zero: the script exits 0 on a healthy host) is a connection error, not a held lock: throw it.
        $result = Invoke-SSH-Silent -RemoteCmd $acquireCmd -ZeroExpected
        if ($result -like 'ACQUIRED*' -or $result -like 'STOLE_STALE*') {
            return $token
        }
        # v2.32.0: remember who held the NAS lock while we (already first in the git queue) had to wait: CUT_IN:<owner>.
        if (-not $script:SgbLockBusyOwner -and $result -match '^BUSY:(.+):age=\d+$') { $script:SgbLockBusyOwner = $Matches[1] }
        if ($sw.Elapsed.TotalSeconds -ge $LockTimeoutSec) {
            $owner  = 'unknown'
            $ageSec = -1
            if ($result -match '^BUSY:(.+):age=(\d+)$') {
                $owner  = $Matches[1]
                $ageSec = [int]$Matches[2]
            }
            $lockErr = [PSCustomObject]@{
                Type   = 'LOCK_TIMEOUT'
                Owner  = $owner
                AgeSec = $ageSec
            }
            throw $lockErr
        }
        $delay = $backoffs[[Math]::Min($attempt, $backoffs.Count - 1)]
        Start-Sleep -Seconds $delay
        $attempt++
    }
}

function Update-RemoteLockHeartbeat {
    # Cheap remote touch of the owner file, only if it still holds our token.
    # Called after every individual SSH/scp step inside every locked action so
    # staleness tracks "since last observed step," not "since acquisition."
    param(
        [string]$RemoteRoot,
        [string]$Token
    )
    $sanitized = $RemoteRoot -replace '[^a-zA-Z0-9]', '_'
    $ownerFile = "/tmp/.sgb-lock-$sanitized/owner"
    # v2.42.0 (SPEC section 11 ob-5): the same round trip also tells whether the lock is still ours. It runs after every step, so it is
    # the check that comes before the next mutating step: the owner file is gone or holds another token (the lock was taken over after
    # this holder stalled) -> LOCK_LOST, the holder starts no further step. An unanswered probe (ssh failed) is not a lost lock.
    $cmd = "if [ -f '$ownerFile' ] && [ ""`$(cat '$ownerFile')"" = '$Token' ]; then touch '$ownerFile'; echo OURS; else echo LOST; fi"
    $own = Invoke-SSH-Silent -RemoteCmd $cmd -BestEffort
    if ($own -eq 'LOST') { throw ([PSCustomObject]@{ Type = 'LOCK_LOST'; Token = $Token }) }
    Update-SgbQueueBeat   # v2.32.0: git queue sheet heartbeat, throttled to one write per 60 s
}

function Exit-RemoteLock {
    # Removes the lock dir only if the owner file still matches our token --
    # otherwise no-ops silently (someone else already legitimately holds or
    # stole it after a heartbeat lapse).
    param(
        [string]$RemoteRoot,
        [string]$Token
    )
    $sanitized = $RemoteRoot -replace '[^a-zA-Z0-9]', '_'
    $lockDir   = "/tmp/.sgb-lock-$sanitized"
    $ownerFile = "$lockDir/owner"
    $cmd = "if [ -f '$ownerFile' ] && [ ""`$(cat '$ownerFile')"" = '$Token' ]; then rm -rf '$lockDir'; fi"
    Invoke-SSH-Silent -RemoteCmd $cmd -BestEffort | Out-Null
}

# v2.13.0 helpers shared by Invoke-PublishCore, remove-commit and sync-upload-ahead.
# ConvertFrom-PorcelainLine parses one `git status --short/--porcelain` row into
# the status code, the (new) path and -- for a rename/copy row -- the old path.
function ConvertFrom-PorcelainLine {
    param([string]$Line)
    $body = $Line.Substring(3).Trim()
    $old = $null
    if ($body -match '^(.+?)\s+->\s+(.+)$') { $old = $Matches[1].Trim().Trim('"'); $body = $Matches[2].Trim() }
    return [pscustomobject]@{ Status = $Line.Substring(0, 2); Path = $body.Trim('"'); OldPath = $old }
}

# Test-PathCovered: an entry is inside the caller's scope when it equals a
# PathList item or sits under a PathList item used as a directory prefix.
# v2.14.1: split a path list into chunks whose shell-quoted length stays under MaxChars.
function Split-PathChunks {
    param([string[]]$Paths, [int]$MaxChars = 6000)
    $chunks = New-Object System.Collections.ArrayList
    $cur = New-Object System.Collections.ArrayList; $len = 0
    foreach ($p in $Paths) {
        $l = (Get-ShQuote $p).Length + 220
        if ($cur.Count -gt 0 -and ($len + $l) -gt $MaxChars) { [void]$chunks.Add(@($cur.ToArray())); $cur = New-Object System.Collections.ArrayList; $len = 0 }
        [void]$cur.Add($p); $len += $l
    }
    if ($cur.Count -gt 0) { [void]$chunks.Add(@($cur.ToArray())) }
    return ,$chunks.ToArray()
}

function Test-PathCovered {
    param([string]$EntryPath, [string[]]$PathList)
    foreach ($p in $PathList) {
        $t = $p.TrimEnd('/')
        if ($EntryPath -eq $p -or $EntryPath -eq $t -or $EntryPath.StartsWith($t + '/')) { return $true }
    }
    return $false
}

# Get-ShQuote: single-quote one value for the remote sh (embedded ' becomes '\'').
function Get-ShQuote {
    param([string]$Value)
    return "'" + ($Value -replace "'", "'\''") + "'"
}

function Test-SgbPathsDiffer {
    # $true when the working tree differs from <Ref> for the given paths (all paths when -ScopeAll). Read-only; throws on a git error.
    param([string]$RemoteRoot, [string]$Ref, [string[]]$Paths, [bool]$ScopeAll)
    $rq = Get-ShQuote $Ref
    $specs = @()
    if ($ScopeAll) { $specs += '' } else { foreach ($chunk in (Split-PathChunks -Paths $Paths -MaxChars 6000)) { $specs += (' -- ' + (($chunk | ForEach-Object { Get-ShQuote $_ }) -join ' ')) } }
    foreach ($spec in $specs) {
        $out = @(Invoke-SSH -RemoteCmd "cd $RemoteRoot && git diff --quiet $rq$spec; echo sgb-rc=`$?" -Desc 'state probe (diff)') | ForEach-Object { "$_".Trim() } | Where-Object { $_ -like 'sgb-rc=*' } | Select-Object -Last 1
        if ($out -eq 'sgb-rc=1') { return $true }
        if ($out -ne 'sgb-rc=0') { throw "state probe: git diff against $Ref failed ($out)" }
    }
    return $false
}

function Get-SgbCommitScopeState {
    # v2.23.0 (SPEC section 4): what is the state of the requested content BEFORE a commit is attempted? Read-only
    # (except a fetch of origin/<branch>). NoChange = the working tree already equals HEAD for the scope (a commit would die
    # with "nothing to commit"). Unpushed = HEAD holds commits that are not on origin/<branch> and touch the scope, so the
    # right move is push-only. In a detached temp worktree HEAD is the upstream base: never unpushed.
    param([string]$RemoteRoot, [string[]]$CommitPaths, [bool]$ScopeAll, [string]$DetachedPushBranch)
    $r = @{ NoChange = $false; Unpushed = $false }
    if (Test-SgbPathsDiffer -RemoteRoot $RemoteRoot -Ref 'HEAD' -Paths $CommitPaths -ScopeAll $ScopeAll) { return $r }
    $r.NoChange = $true
    if ($DetachedPushBranch) { return $r }
    $br = (@(Invoke-SSH -RemoteCmd "cd $RemoteRoot && git symbolic-ref -q HEAD | sed 's#^refs/heads/##'" -Desc 'current branch') | ForEach-Object { "$_".Trim() } | Where-Object { $_ } | Select-Object -Last 1)
    if (-not $br) { return $r }
    $bq = Get-ShQuote $br
    $on = @(Invoke-SSH -RemoteCmd "cd $RemoteRoot && git ls-remote --heads origin refs/heads/$bq | wc -l" -Desc 'origin branch probe') | ForEach-Object { "$_".Trim() } | Where-Object { $_ } | Select-Object -Last 1
    if ($on -notmatch '^[1-9]') { $r.Unpushed = $true; return $r }   # branch never pushed: the content is not on upstream
    Invoke-SSH -RemoteCmd "cd $RemoteRoot && git fetch -q origin +refs/heads/${bq}:refs/remotes/origin/$bq" -Desc 'fetch origin (state probe)' | Out-Null
    $ahead = @(Invoke-SSH -RemoteCmd "cd $RemoteRoot && git rev-list --count refs/remotes/origin/$bq..HEAD" -Desc 'unpushed count') | ForEach-Object { "$_".Trim() } | Where-Object { $_ -match '^\d+$' } | Select-Object -Last 1
    if ([int]$ahead -le 0) { return $r }
    $r.Unpushed = $ScopeAll -or (Test-SgbPathsDiffer -RemoteRoot $RemoteRoot -Ref "refs/remotes/origin/$br" -Paths $CommitPaths -ScopeAll $false)
    return $r
}

function Invoke-PublishCore {
    # Extracted (v2.7.0) from the 'publish' action body so 'push-files' can
    # reuse the exact same commit+push code path after its own scp phase,
    # without recursively invoking this script (Enter-RemoteLock has no
    # reentrancy protection -- a self-recursive call would self-deadlock on
    # the mutex the outer action already holds). Behavior is byte-for-byte
    # identical to the pre-v2.7.0 inline 'publish' body; only the message/path
    # inputs and the lock token are now parameters instead of closed-over
    # script-scope variables that only 'publish' set.
    param(
        [string]$MessageText,
        [string[]]$PathList,
        [string]$RemoteRoot,
        [int]$Port,
        [string]$SshUser,
        [string]$RemoteHost,
        [string]$SshKeyPath,
        [switch]$SkipRebase,
        [string]$LockToken,
        [switch]$IgnoreNoise,
        [string]$AuditLogPath,
        [switch]$WarnOnPushFailure,
        # v2.23.0: the content is already committed in HEAD (retry of a PARTIAL): skip add/commit, only rebase + push.
        [switch]$PushOnly,
        [switch]$AllowUnknownPaths,
        # v2.15.0 temp-worktree mode: -LockRoot = the MAIN repo root that owns the remote lock (heartbeat path is
        # derived from it); -DetachedPushBranch = push HEAD:<branch> from a detached worktree (no pull --rebase).
        [string]$LockRoot,
        [string]$DetachedPushBranch
    )
    # sgb-publish-contract b4 (SPEC section 4, AC6): the publish family is scoped by -Paths and fails closed without it. There is no
    # "stage everything in the working tree" fallback: another session's dirty files must never ride into this commit.
    if (@($PathList | Where-Object { $_ -and "$_".Trim() }).Count -eq 0) {
        throw "-Paths required: name the file(s) this call commits (comma separated, relative to the repo root). Without -Paths nothing is staged or committed."
    }
    $hbRoot = if ($LockRoot) { $LockRoot } else { $RemoteRoot }
    # v2.11.3: no longer auto-injects a Co-Authored-By trailer here -- a hardcoded
    # model name (previously 'Claude Opus 4.7') goes stale the moment the active
    # model changes. The caller is responsible for including the correct trailer
    # in $MessageText per its own session's current attribution convention.

    $procId    = [System.Diagnostics.Process]::GetCurrentProcess().Id
    $tmpLocal  = "$env:TEMP\sgb-commit-msg-$procId.txt"
    $tmpRemote = "/tmp/sgb-commit-msg-$procId.txt"

    try {
        $skipCommit = [bool]$PushOnly   # -PushOnly: no status / classify / add / commit, straight to the rebase + push stages
        if (-not $PushOnly) {
        Write-Output "=== git status (pre-commit) ==="
        # v2.7.0: --untracked-files=all (not the default --short collapse) -- when
        # a scoped commit lands entirely new files inside a brand-new directory,
        # plain "git status --short" prints a single "?? dir/" line for the whole
        # directory instead of one line per file. The noise-guard below compares
        # status-line paths against PathList (individual file paths) verbatim, so
        # the collapsed directory line would never match and every legitimate
        # scoped write would be misreported as noise. -uall expands it to one
        # line per untracked file, which is what the comparison actually needs.
        $statusRaw = Invoke-SSH -RemoteCmd "cd $RemoteRoot && git -c core.quotepath=false status --short --untracked-files=all" -Desc 'pre-commit status'
        if ($LockToken) { Update-RemoteLockHeartbeat -RemoteRoot $hbRoot -Token $LockToken }

        Write-Output ""
        $quotedPaths = ''

        # project-run-02project-write-gate (2026-09-07): compute "the actual set
        # of paths this call is about to git-add" UNCONDITIONALLY (not only
        # inside the PathList-scoped noise-guard branch below), for
        # Show-ProjectGovernanceReminder to consume after this function
        # returns:
        #   - PathList scoped (Count > 0): the paths actually passed to
        #     `git add -- <PathList>` a few lines down ARE PathList itself --
        #     use it directly, not the raw git-status output (which may
        #     contain unrelated noise from other sessions that this commit
        #     never touches).
        # Stashed in a script-scope variable (never as a return value --
        # Invoke-PublishCore's Write-Output lines are the caller-visible
        # progress log; capturing a return value here would silently swallow
        # all of them).
        $script:SgbLastCommittedPaths = @($PathList)

        # v2.5.0 publish-noise-guard: if PathList is scoped, refuse any working-tree
        # entry outside that scope. Prevents accidental commit-adjacent behaviour
        # where another session's staged/modified file gets pulled in on rebase.
        # Fail-closed like baseline-guard: caller must explicitly resolve noise.
        if ($PathList.Count -gt 0) {
            $statusLines = @($statusRaw) | Where-Object { $_ -and $_.Trim() -ne '' }
            $noisePaths = @()
            $pairedOldPaths = @()
            foreach ($line in $statusLines) {
                $entry = ConvertFrom-PorcelainLine -Line $line
                # v2.13.0: directory-prefix aware (a folder `git mv` shows one R row per
                # file); a rename row whose new path is in scope drags its old-path half
                # into this commit (see $PathList extension below).
                if (Test-PathCovered -EntryPath $entry.Path -PathList $PathList) {
                    if ($entry.OldPath -and -not (Test-PathCovered -EntryPath $entry.OldPath -PathList $PathList)) { $pairedOldPaths += $entry.OldPath }
                } else { $noisePaths += $entry.Path }
            }
            if ($pairedOldPaths.Count -gt 0) {
                Write-Output "NOTE: rename old-path half auto-included in this commit: $($pairedOldPaths -join ', ')"
                $PathList = @($PathList) + @($pairedOldPaths | Select-Object -Unique)
                $script:SgbLastCommittedPaths = @($PathList)
            }
            if ($noisePaths.Count -gt 0 -and -not $IgnoreNoise) {
                throw @"
publish refused: working tree has changes outside -Paths scope.
noise paths:
  $($noisePaths -join "`n  ")
Options:
  (a) Extend -Paths to include them intentionally
  (b) Resolve them in a separate publish call
  (c) Pass -IgnoreNoise to commit ONLY the -Paths files and leave the noise
      untouched (every use is appended to an audit log; this does not move,
      delete, or otherwise touch the noise paths -- they are simply not
      included in this commit's 'git add')
"@
            }
            if ($noisePaths.Count -gt 0 -and $IgnoreNoise) {
                # v2.9.0 partial-force: explicit opt-in only, never silent. Every use
                # is appended to a local audit log (caller/paths/time) -- this is the
                # first audit-log mechanism this asset ships; no existing action
                # (remove/archive-plan/revert-and-sync) has one, git commit history is
                # this asset's usual audit trail, but that only records what WAS
                # committed, not the noise that was deliberately left behind, so a
                # separate record is needed here.
                Write-Output "WARNING: -IgnoreNoise set -- proceeding with ONLY the -Paths files; leaving $($noisePaths.Count) noise path(s) untouched:"
                foreach ($np in $noisePaths) { Write-Output "  $np" }
                $logPath = if ($AuditLogPath) { $AuditLogPath } else { Join-Path $PSScriptRoot 'publish-ignorenoise-audit.log' }
                $logLine = "$((Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ'))`t$env:USERNAME@$env:COMPUTERNAME`tpaths=$($PathList -join ';')`tnoise_left=$($noisePaths -join ';')"
                Add-Content -Path $logPath -Value $logLine -Encoding UTF8
            }
        }

        $commitPaths = @($PathList)
        if ($PathList.Count -gt 0) {
            $quotedPaths = ($PathList | ForEach-Object { Get-ShQuote $_ }) -join ' '
            # v2.13.0: classify every PathList entry instead of probing `git status`.
            # `git add -- <pathspec>` throws 'did not match any files' for a path that is
            # gone from the working tree AND from the index but still in HEAD -- exactly
            # the old half of a `git mv` or a `git rm`'d path (staged deletion). Such a
            # path needs no add (the index already records the deletion; the commit's
            # pathspec still picks it up from HEAD). Per path: W = exists in the working
            # tree, I = tracked in the index, H = present in HEAD.
            #   - addable (W or I): goes to `git add -A -- <addable>` (-A also stages a
            #     tracked file's deletion); v2.11.4 "nothing left to add" still skips
            #     the add when no entry is addable.
            #   - vanishing (!W, I, !H): added-then-deleted, nets to nothing -- add -A
            #     drops it from the index and it must not stay in the commit pathspec.
            #   - anything else (!W, !I): staged deletion, kept for commit only. A path
            #     unknown everywhere still fails at commit with a clear pathspec error.
            Write-Output "=== classify -Paths (worktree/index/HEAD) ==="
            # v2.14.1: one ssh command per chunk of paths (Windows CreateProcess caps a command
            # line near 32K chars; ~70 paths used to overflow it).
            $classOut = @()
            foreach ($chunk in (Split-PathChunks -Paths $PathList -MaxChars 3500)) {
                $classifyCmd = "cd $RemoteRoot && " + (($chunk | ForEach-Object {
                    $q = Get-ShQuote $_
                    "w=0; [ -e $q ] && w=1; i=`$(git ls-files -- $q | head -c1); h=`$(git ls-tree --name-only HEAD -- $q 2>/dev/null | head -c1); echo `${w}:`${i:+1}:`${h:+1}: $q"
                }) -join '; ')
                $classOut += @(Invoke-SSH -RemoteCmd $classifyCmd -Desc 'classify paths') | Where-Object { $_ -and $_.ToString().Trim() -ne '' }
            }
            if (@($classOut).Count -ne $PathList.Count) { throw "publish: path classification returned $(@($classOut).Count) rows for $($PathList.Count) -Paths entries (a path containing a newline?)" }
            $addable = @(); $commitPaths = @(); $unknownPaths = @()
            foreach ($cl in $classOut) {
                $f = $cl.ToString().Split(':', 4)
                if ($f.Count -lt 4) { continue }
                $pth = $f[3].TrimStart()
                $inW = ($f[0] -eq '1'); $inI = ($f[1] -eq '1'); $inH = ($f[2] -eq '1')
                if (-not ($inW -or $inI -or $inH)) { $unknownPaths += $pth; continue }
                if ($inW -or $inI) { $addable += $pth }
                if (-not (-not $inW -and $inI -and -not $inH)) { $commitPaths += $pth }
            }
            if ($unknownPaths.Count -gt 0) {
                # Fail before anything is staged so a bad entry leaves the index untouched
                # (a later commit-time pathspec failure would strand the earlier add).
                if (-not $AllowUnknownPaths) { throw "publish: pathspec '$($unknownPaths -join "', '")' did not match any files (not in the working tree, index or HEAD); nothing was staged" }
                foreach ($up in $unknownPaths) { Write-Output "NOTE: '$up' is not in the working tree, index or HEAD -- already gone, skipped" }
            }
            if ($addable.Count -gt 0) {
                $quotedAdd = ($addable | ForEach-Object { Get-ShQuote $_ }) -join ' '
                if ($addable.Count -le 20) { Write-Output "=== git add -A -- $quotedAdd ===" } else { Write-Output "=== git add -A -- ($($addable.Count) paths, chunked) ===" }
                foreach ($chunk in (Split-PathChunks -Paths $addable -MaxChars 6000)) {
                    $qa = ($chunk | ForEach-Object { Get-ShQuote $_ }) -join ' '
                    Invoke-SSH -RemoteCmd "cd $RemoteRoot && git add -A -- $qa" -Desc 'git add (scoped)' | Out-Null
                }
            } else {
                Write-Output "=== git add -- $quotedPaths (skipped: nothing left to add, already fully staged) ==="
            }
        }
        if ($LockToken) { Update-RemoteLockHeartbeat -RemoteRoot $hbRoot -Token $LockToken }

        Write-Output "=== git commit ==="
        [System.IO.File]::WriteAllText($tmpLocal, $MessageText, [System.Text.UTF8Encoding]::new($false))
        $prevEAP = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try {
            & scp -o LogLevel=ERROR -P $Port -i $SshKeyPath $tmpLocal "${SshUser}@${RemoteHost}:${tmpRemote}"
            $scpCode = $LASTEXITCODE
        } finally { $ErrorActionPreference = $prevEAP }
        if ($scpCode -ne 0) { throw "SCP commit-msg upload failed (exit $scpCode)" }
        if ($PathList.Count -gt 0 -and $commitPaths.Count -eq 0) {
            Write-Output "OK publish: nothing to commit (every -Paths entry was added and then removed again; no commit created)."
            $script:SgbState.Noop = $true
            return
        }
        # v2.23.0 (SPEC section 4): check the state BEFORE committing. A retry after a lost response finds the content already in
        # HEAD: `git commit` would exit 1 ("nothing to commit") and surface as a false FAILED, or a duplicate commit would be made.
        #   no difference to HEAD and nothing unpushed  -> ALREADY_SYNCED (no commit, no push)
        #   no difference to HEAD but unpushed commits  -> skip the commit, fall through to the push (completes an earlier PARTIAL)
        $skipCommit = $false
        $nc = Get-SgbCommitScopeState -RemoteRoot $RemoteRoot -CommitPaths $commitPaths -ScopeAll $false -DetachedPushBranch $DetachedPushBranch
        if ($nc.NoChange) {
            if ($nc.Unpushed) {
                Write-Output "NOTE publish: the content is already committed (HEAD) but not on upstream -- skipping the commit, pushing only (completes an earlier PARTIAL)."
                $skipCommit = $true
            } else {
                Write-Output "OK publish: nothing to commit (the content is already in HEAD and on upstream; no commit created, nothing pushed)."
                $script:SgbState.Noop = $true
                $script:SgbState.Commit = ([string](Invoke-SSH-Silent -RemoteCmd "cd $RemoteRoot && git rev-parse HEAD" -BestEffort)).Trim()
                return
            }
        }
        $commitPathsArg = if ($PathList.Count -gt 0) { " -- " + (($commitPaths | ForEach-Object { Get-ShQuote $_ }) -join ' ') } else { '' }
        if ($skipCommit) {
            $commitPathsArg = ''
        } elseif ($commitPathsArg.Length -gt 6000) {
            # v2.14.1: too long for one command line -> hand git the pathspecs through a file.
            $psLocal = "$tmpLocal.paths"; $psRemote = "$tmpRemote.paths"
            [System.IO.File]::WriteAllText($psLocal, (($commitPaths -join "`n") + "`n"), [System.Text.UTF8Encoding]::new($false))
            $prevEAP2 = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
            try { & scp -o LogLevel=ERROR -P $Port -i $SshKeyPath $psLocal "${SshUser}@${RemoteHost}:${psRemote}"; $psScp = $LASTEXITCODE } finally { $ErrorActionPreference = $prevEAP2; Remove-Item -LiteralPath $psLocal -ErrorAction SilentlyContinue }
            if ($psScp -ne 0) { throw "SCP pathspec file upload failed (exit $psScp)" }
            $commitPathsArg = " --pathspec-from-file=$psRemote"
        }
        if (-not $skipCommit) {
            Invoke-SSH -RemoteCmd "cd $RemoteRoot && git commit -F $tmpRemote$commitPathsArg" -Desc 'git commit'
            Add-SgbSideEffect "commit created in $(if ($DetachedPushBranch) { 'temp worktree' } else { 'NAS working tree' })"
        }
        }  # end of: if (-not $PushOnly)
        $script:SgbState.Commit = ([string](Invoke-SSH-Silent -RemoteCmd "cd $RemoteRoot && git rev-parse HEAD" -BestEffort)).Trim()
        if ($LockToken) { Update-RemoteLockHeartbeat -RemoteRoot $hbRoot -Token $LockToken }

        # v2.13.0: staged leftovers tied to this call's -Paths scope would make `git pull
        # --rebase` die with a raw "index contains uncommitted changes" error after the
        # commit already landed. Warn first and skip the rebase (push still happens).
        # Staged paths OUTSIDE the scope (e.g. noise kept by -IgnoreNoise) are not this
        # call's business and are neither reported nor change rebase behaviour.
        $doRebase = -not $SkipRebase -and -not $DetachedPushBranch
        if ($doRebase -and $PathList.Count -gt 0) {
            $leftover = @(Invoke-SSH -RemoteCmd "cd $RemoteRoot && git -c core.quotepath=false diff --cached --name-only" -Desc 'leftover staged probe') | Where-Object { $_ -and $_.ToString().Trim() -ne '' }
            $related = @($leftover | Where-Object { Test-PathCovered -EntryPath $_.ToString().Trim().Trim('"') -PathList $PathList })
            if ($related.Count -gt 0) {
                Write-Output ""
                Write-Output "WARNING: skipping pull --rebase -- staged changes tied to -Paths remain after the commit (a rebase would fail on the dirty index):"
                foreach ($lp in $related) { Write-Output "  $lp" }
                Write-Output "  Resolve them (git commit / git reset on the NAS), then run a plain pull --rebase. The push below still runs."
                $doRebase = $false
            }
        }

        $pushBranchArg = ''
        $pullBranch = ''
        $branchOnOrigin = $false
        if (-not $DetachedPushBranch) {
            # v2.17.0: resolve the current branch once. Used by the pull below AND by the push, so a branch
            # with several branch.<n>.merge values (bare `git push origin` refuses) is pushed by name even
            # when the rebase is skipped (-SkipRebase / staged leftover). symbolic-ref (not rev-parse
            # --abbrev-ref) so a same-named tag cannot turn the name into "heads/<name>"; detached HEAD -> empty.
            $pullBranch = (@(Invoke-SSH -RemoteCmd "cd $RemoteRoot && git symbolic-ref -q HEAD | sed 's#^refs/heads/##'" -Desc 'current branch') | ForEach-Object { "$_".Trim() } | Where-Object { $_ } | Select-Object -Last 1)
            if ($pullBranch) {
                $pq = Get-ShQuote $pullBranch
                # full ref: ls-remote patterns match trailing path segments, so a bare name would also hit x/<name>
                $probe = @(Invoke-SSH -RemoteCmd "cd $RemoteRoot && git ls-remote --heads origin refs/heads/$pq | wc -l" -Desc 'origin branch probe') | ForEach-Object { "$_".Trim() } | Where-Object { $_ } | Select-Object -Last 1
                $branchOnOrigin = ($probe -match '^[1-9]')
                if ($branchOnOrigin) { $pushBranchArg = " $pq" }
            }
        }
        if ($doRebase) {
            # AC5: a dirty tracked tree (another session's noise kept by -IgnoreNoise) is never touched: no --autostash,
            # no stash, no stash advice. `git pull --rebase` would refuse on it ("You have unstaged changes"), so the
            # rebase is skipped and the push runs as it is; a push the upstream rejects (it moved) ends as PARTIAL with
            # the commit kept, never as a rebase over (or a stash of) someone else's edits.
            $dirtyTracked = @(Invoke-SSH -RemoteCmd "cd $RemoteRoot && git status --porcelain --untracked-files=no" -Desc 'dirty tracked probe') | Where-Object { $_ -and "$_".Trim() -ne '' }
            if ($dirtyTracked.Count -gt 0) {
                Write-Output ""
                Write-Output "NOTE: skipping pull --rebase -- $($dirtyTracked.Count) tracked path(s) outside this call's scope are modified in the working tree and are left exactly as they are. The push below still runs; if upstream moved it is rejected (PARTIAL, the commit is kept) and the caller integrates later."
                $doRebase = $false
            }
        }
        if ($doRebase) {
            Write-Output ""
            # v2.17.0: `git pull --rebase origin <branch>`. The explicit branch removes the "Cannot rebase onto multiple
            # branches" failure (bare `origin` relies on branch.<n>.merge). Detached HEAD or a branch that does not exist
            # on origin falls back to the bare form + WARNING. The working tree is clean here (checked above).
            if ($branchOnOrigin) {
                Write-Output "=== git pull --rebase origin $pullBranch ==="
                Invoke-SSH -RemoteCmd "cd $RemoteRoot && git pull --rebase origin $pq" -Desc 'pull --rebase'
            } else {
                Write-Output "WARNING: falling back to a bare 'git pull --rebase origin' (current branch is '$pullBranch' (empty = detached HEAD): detached HEAD or not present on origin)."
                Write-Output "=== git pull --rebase origin ==="
                Invoke-SSH -RemoteCmd "cd $RemoteRoot && git pull --rebase origin" -Desc 'pull --rebase'
            }
            if ($LockToken) { Update-RemoteLockHeartbeat -RemoteRoot $hbRoot -Token $LockToken }
        }

        Write-Output ""
        Write-Output "=== git push origin ==="
        if ($DetachedPushBranch) {
            # v2.15.0: detached temp-worktree push. A rejected push (origin moved) is retried ONCE after
            # fetch + rebase onto origin/<branch>; a second failure is fatal (never downgraded to a warning:
            # the commit lives only in a throw-away worktree and would be lost).
            $dpq = Get-ShQuote $DetachedPushBranch
            $dpRef = Get-ShQuote "origin/$DetachedPushBranch"
            try {
                Invoke-SSH -RemoteCmd "cd $RemoteRoot && git push origin HEAD:refs/heads/$DetachedPushBranch" -Desc 'push origin (detached)' | Out-Null
            } catch {
                # v2.24.1 (SPEC section 4): query the state before the second attempt. A push whose response was lost may have landed:
                # fetch, and when HEAD is already an ancestor of origin/<branch> the commit is upstream -- no rebase, no second push.
                $dpLanded = $false
                try { Invoke-SSH -RemoteCmd "cd $RemoteRoot && git fetch -q origin $dpq && git merge-base --is-ancestor HEAD $dpRef" -Desc 'already-upstream probe' | Out-Null; $dpLanded = $true } catch { $dpLanded = $false }
                if ($dpLanded) {
                    Write-Output "NOTE: push reported an error ($($_.Exception.Message)) but HEAD is already on origin/$DetachedPushBranch; not pushing again."
                } else {
                Write-Output "WARNING: push rejected ($($_.Exception.Message)); fetching + rebasing onto origin/$DetachedPushBranch and retrying once."
                Invoke-SSH -RemoteCmd "cd $RemoteRoot && git fetch -q origin $dpq && git rebase $dpRef" -Desc 'fetch + rebase (retry)' | Out-Null
                Invoke-SSH -RemoteCmd "cd $RemoteRoot && git push origin HEAD:refs/heads/$DetachedPushBranch" -Desc 'push origin (detached, retry)' | Out-Null
                }
            }
            if ($LockToken) { Update-RemoteLockHeartbeat -RemoteRoot $hbRoot -Token $LockToken }
            Write-Output "OK push origin (HEAD:$DetachedPushBranch)"
            Set-SgbPushState -TreeRoot $RemoteRoot -Branch $DetachedPushBranch -Pushed $true
            # v2.21.0: the NAS main tree / local clones now lag upstream; say which sha went out and how to read it back.
            $pubSha = (@(Invoke-SSH-Silent -RemoteCmd "cd $RemoteRoot && git rev-parse HEAD" -BestEffort) | Select-Object -Last 1)
            if ($pubSha) { Get-PublishedHint -Sha "$pubSha".Trim() -Branch $DetachedPushBranch | ForEach-Object { Write-Output $_ } }
        } else {
            # v2.23.0: every non-detached push failure is the second hop failing after the first (commit) succeeded -> PARTIAL.
            # (was: write-commit / remove-commit / nas-commit-native only; plain publish died FAILED with the commit kept.)
            # write-commit only (v2.10.0): by this point the local commit above
            # already succeeded -- a real, permanent state. A push failure here
            # (e.g. upstream unreachable during a maintenance window) does not
            # undo that commit and does not need the caller to retry by hand --
            # any later successful push (of any kind) carries this commit along.
            # This is deliberately NOT the same downgrade for the pull --rebase
            # step above: a rebase failure means the local branch history
            # itself needs manual resolution, which is a different risk than
            # "commit is fine, just not pushed yet".
            try {
                Invoke-SSH -RemoteCmd "cd $RemoteRoot && git push origin$pushBranchArg" -Desc 'push origin'
                if ($LockToken) { Update-RemoteLockHeartbeat -RemoteRoot $hbRoot -Token $LockToken }
                Write-Output "OK push origin"
                Set-SgbPushState -TreeRoot $RemoteRoot -Branch $pullBranch -Pushed $true
            } catch {
                Write-Output "WARNING: push origin failed -- the local commit above already succeeded and is NOT lost or rolled back; it is simply not pushed yet."
                Write-Output "  error: $($_.Exception.Message)"
                Write-Output "  no action needed: the next successful push (of any file, by anyone) will carry this commit along too."
                # The contract does not let this pass as success: the commit is real but unpublished -> PARTIAL (non-zero exit).
                Set-SgbPushState -TreeRoot $RemoteRoot -Branch $pullBranch -Pushed $false
            }
        }

        Write-Output ""
        Write-Output "=== committed ==="
        Invoke-SSH -RemoteCmd "cd $RemoteRoot && git log -1 --oneline" -Desc 'log -1'

    } catch {
        Write-Output ""
        Write-Output "FAIL: publish failed. Inspect remote state manually on ${RemoteHost}:${RemoteRoot}."
        throw
    } finally {
        # Cleanup lives inside this script -- callers do not need Remove-Item in the tool call.
        # v2.23.0 (SPEC 8.8): best-effort and silent. $ErrorActionPreference='Stop' + a native command that writes stderr (ssh
        # warnings) throws NativeCommandError, which in a finally block would replace the original error or turn a pushed
        # publish into exit 1. So: lower EAP, -o LogLevel=ERROR, and never let the cleanup throw or touch $script:SgbExit.
        Remove-Item -Path $tmpLocal -Force -ErrorAction SilentlyContinue
        $cleanEAP = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try {
            & ssh -o LogLevel=ERROR -p $Port -i $SshKeyPath "${SshUser}@${RemoteHost}" "rm -f $tmpRemote $tmpRemote.paths" 2>$null | Out-Null
        } catch {
            $null = $_   # cleanup is best effort: a leftover temp file is harmless, the publish result stands
        } finally { $ErrorActionPreference = $cleanEAP }
    }
}

# ---- -DryRun of a mutating action (SPEC section 5) -------------------------------
# Each mutating action's -DryRun is EITHER a real rehearsal (same validations, read-only probes of the remote, a printed
# plan, nothing changed: no lock, no write, no scp, no commit/push) OR BLOCKED (non-zero exit, code DRYRUN_UNSUPPORTED:
# no rehearsal exists, so the dry run says so instead of pretending). Both answer through Write-SgbResult.
function Invoke-SgbDryRun {
    $ro = 'git --no-optional-locks -c core.quotepath=false'
    switch ([string]$Action) {
        'remove' {
            if (-not $RemotePath) { throw "-RemotePath required. Example: -RemotePath old-dir/" }
            if ($RemotePath -match '\.\.') { throw "-RemotePath must not contain '..': $RemotePath" }
            $t = $RemotePath.Trim('/')
            if (-not $t) { throw "-RemotePath must not be empty or root ('.' / '/') -- refusing to remove RemoteRoot itself." }
            $ex = (@(Invoke-SSH -RemoteCmd "test -e '$RemoteRoot/$t' && echo yes || echo no" -Desc 'dry-run existence probe') | Select-Object -Last 1)
            if ("$ex".Trim() -eq 'yes') { Write-Output "DRY RUN remove: would remove $t from the NAS working tree. Nothing was changed." }
            else { Write-Output "DRY RUN remove: $t is already absent on the remote; a real run would be a no-op. Nothing was changed." }
        }
        'move' {
            if (-not $RemotePath) { throw "-RemotePath required (source). Example: -RemotePath old-dir/" }
            if (-not $To)         { throw "-To required (destination). Example: -To new-dir/" }
            if ($RemotePath -match '\.\.') { throw "-RemotePath must not contain '..': $RemotePath" }
            if ($To -match '\.\.')         { throw "-To must not contain '..': $To" }
            $from = $RemotePath.Trim('/'); $dest = $To.Trim('/')
            if (-not $from) { throw "-RemotePath must not be empty or root." }
            if (-not $dest) { throw "-To must not be empty or root." }
            $exFrom = (@(Invoke-SSH -RemoteCmd "test -e '$RemoteRoot/$from' && echo yes || echo no" -Desc 'dry-run source probe') | Select-Object -Last 1)
            if ("$exFrom".Trim() -ne 'yes') { throw "Refusing move: source does not exist on remote: $RemoteRoot/$from" }
            if (-not $Force) {
                $exTo = (@(Invoke-SSH -RemoteCmd "test -e '$RemoteRoot/$dest' && echo yes || echo no" -Desc 'dry-run destination probe') | Select-Object -Last 1)
                if ("$exTo".Trim() -eq 'yes') { throw "Refusing move: destination already exists on remote: $RemoteRoot/$dest (pass -Force to overwrite)" }
            }
            Write-Output "DRY RUN move: would git mv $from -> $dest in the NAS working tree (staged, not committed). Nothing was changed."
        }
        'publish' {
            $null = Get-CommitMessage
            $pl = @(); if ($Paths) { $pl = @($Paths.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }
            if ($pl.Count -eq 0) { throw "-Paths required: publish commits only the named path(s) (comma separated, relative to the repo root)." }
            $rows = @(Invoke-SSH -RemoteCmd "cd $RemoteRoot && $ro status --short --untracked-files=all" -Desc 'dry-run status probe') | Where-Object { $_ -and "$_".Trim() -ne '' }
            $noise = @()
            if ($pl.Count -gt 0) {
                foreach ($row in $rows) {
                    $e = ConvertFrom-PorcelainLine -Line "$row"
                    if (-not (Test-PathCovered -EntryPath $e.Path -PathList $pl)) { $noise += $e.Path }
                }
                if ($noise.Count -gt 0 -and -not $IgnoreNoise) {
                    throw "publish refused: working tree has changes outside -Paths scope.`nnoise paths:`n  $($noise -join "`n  ")`nPass -IgnoreNoise to commit ONLY the -Paths files, or extend -Paths."
                }
            }
            $n = if ($pl.Count -gt 0) { "the -Paths scope ($($pl -join ', '))" } else { "$(@($rows).Count) pending working-tree change(s)" }
            Write-Output "DRY RUN publish: would commit $n and push to origin. Nothing was changed."
            if ($noise.Count -gt 0) { Write-Output "DRY RUN publish: -IgnoreNoise would leave $($noise.Count) path(s) outside the scope untouched." }
        }
        'revert-and-sync' {
            if (-not $Count -or $Count -le 0) { throw "-Count required and must be >= 1." }
            $shas = @(Invoke-SSH -RemoteCmd "cd $RemoteRoot && git log --format='%H' -$Count HEAD" -Desc "git log -$Count") | Where-Object { $_ -and "$_".Trim().Length -eq 40 }
            if (@($shas).Count -lt $Count) { throw "History too shallow: requested $Count commits but only $(@($shas).Count) available." }
            $merges = @(Invoke-SSH -RemoteCmd "cd $RemoteRoot && git log --merges --format='%H' -$Count HEAD" -Desc 'detect merges') | Where-Object { $_ -and "$_".Trim().Length -eq 40 }
            if (@($merges).Count -gt 0) { throw "Refusing revert-and-sync: top $Count commits contain merge commit(s): $($merges -join ', '). Resolve manually." }
            Write-Output "=== commits to revert (newest first) ==="
            $shas | ForEach-Object { Write-Output $_ }
            Write-Output "DRY RUN revert-and-sync: would revert the $(@($shas).Count) commit(s) above and push forward-only. Nothing was changed."
        }
        'stash-drop' {
            $dr = New-RemoteGitRunner
            if ($Ref -notmatch '^[0-9a-f]{40}$') { throw "-Ref must be a full 40-hex stash sha (not stash@{N}, not abbreviated): $Ref" }
            $dl = @(Get-StashEntries -RunGit $dr | Where-Object { $_.sha -eq $Ref })
            if ($dl.Count -eq 1) { Write-Output "DRY RUN stash-drop: would re-compare stash $Ref ($($dl[0].name)) with the work tree and the upstream tip and drop it only when every file is present. Nothing was changed." }
            else { Write-Output "DRY RUN stash-drop: stash $Ref is not in the stash list; a real run would refuse (BLOCKED). Nothing was changed." }
        }
        'remove-commit' {
            if (-not $RemotePath) { throw "-RemotePath required. Example: -RemotePath old-dir/" }
            if ($RemotePath -match '\.\.') { throw "-RemotePath must not contain '..': $RemotePath" }
            $t = $RemotePath.Trim('/')
            if (-not $t) { throw "-RemotePath must not be empty or root ('.' / '/') -- refusing to remove RemoteRoot itself." }
            $null = Get-CommitMessage
            $ex = (@(Invoke-SSH -RemoteCmd "test -e '$RemoteRoot/$t' && echo yes || echo no" -Desc 'dry-run existence probe') | Select-Object -Last 1)
            $rows = @(Invoke-SSH -RemoteCmd "cd $RemoteRoot && $ro status --porcelain --untracked-files=all" -Desc 'dry-run status probe') | Where-Object { $_ -and "$_".Trim() -ne '' }
            if ("$ex".Trim() -eq 'yes') { Write-Output "DRY RUN remove-commit: would remove $t, commit the deletion and push. Nothing was changed." }
            else { Write-Output "DRY RUN remove-commit: $t is already absent; $(@($rows).Count) other pending change(s) would decide whether a commit is made. Nothing was changed." }
        }
        'nas-commit-native' {
            if (-not $BranchName) { throw "-BranchName required. Example: -BranchName master" }
            $null = Get-CommitMessage
            $ncPl = @(); if ($Paths) { $ncPl = @($Paths.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }
            if ($ncPl.Count -eq 0) { throw "-Paths required: nas-commit-native commits only the named path(s) (comma separated, relative to the repo root)." }
            $rows = @(Invoke-SSH -RemoteCmd "cd $RemoteRoot && $ro status --porcelain --untracked-files=all" -Desc 'dry-run status probe') | Where-Object { $_ -and "$_".Trim() -ne '' }
            if (@($rows).Count -eq 0) { Write-Output "DRY RUN nas-commit-native: no pending changes; a real run would be a no-op. Nothing was changed." }
            else { Write-Output "DRY RUN nas-commit-native: would commit only the -Paths scope ($($ncPl -join ', ')) of the NAS working tree and push. Nothing was changed." }
        }
        'fetch-upstream-ref' {
            $frRepo = if ($LocalRepo) { Resolve-LocalPath $LocalRepo } else { (Get-Location).Path }
            Write-Output (Invoke-FetchUpstreamRef -Repo $frRepo -Remote $UpstreamRemote -Branch $BranchName -Commit $Commit -DryRun)
            $script:SgbState.Branch = $BranchName
        }
        default {
            Write-Output "DRY RUN ${Action}: BLOCKED -- this action has no rehearsal; nothing was run and nothing was changed."
            Write-SgbResult -Status 'BLOCKED' -Code 'DRYRUN_UNSUPPORTED' -SafeNext "no rehearsal exists for $Action; inspect with -Action status / rev-parse / diff-paths, then run it without -DryRun"
            return
        }
    }
    Write-SgbResult -Status 'COMPLETED' -Code 'DRYRUN_OK' -SafeNext 're-run the same command without -DryRun to apply it'
}

# ---- Acquire-phase watchdog (v2.43.0, SPEC section 12 qs-1) ---------------------------------------------------------
# Getting into the git queue sheet and the NAS lock must end within -LockTimeoutSec + 30 s whatever hangs (a sheet request, the
# queue loop, or an ssh that never answers). A background thread waits that long; when it fires it prints FAIL plus the result JSON
# (BLOCKED / LOCK_TIMEOUT, built beforehand) and ends the process with the BLOCKED exit code. Disarmed once the lock is held.
if (-not ('SgbAcquireWatchdog' -as [type])) {
    Add-Type -TypeDefinition @'
using System;
using System.Threading;
public static class SgbAcquireWatchdog {
    private static ManualResetEvent stop;
    public static void Arm(int ms, string text, int code) {
        Disarm();
        ManualResetEvent ev = new ManualResetEvent(false);
        stop = ev;
        Thread t = new Thread(delegate() {
            if (!ev.WaitOne(ms)) {
                try { Console.Out.WriteLine(text); Console.Out.Flush(); } catch (Exception) { }
                Environment.Exit(code);
            }
        });
        t.IsBackground = true;
        t.Start();
    }
    public static void Disarm() {
        ManualResetEvent ev = stop;
        stop = null;
        if (ev != null) { ev.Set(); }
    }
}
'@
}

function Start-SgbAcquireWatchdog {
    $limit = [int]$LockTimeoutSec + 30
    $branchOut = if ($BranchName) { [string]$BranchName } else { $null }
    $next = 'wait for the lock holder or the NAS connection to recover (check with -Action status), then re-run the same command; raise -LockTimeoutSec if the holder is slow'
    $json = [ordered]@{
        status = 'BLOCKED'; code = 'LOCK_TIMEOUT'; repo = "${RemoteHost}:${RemoteRoot}"; branch = $branchOut; action = $Action
        requested_paths = (Get-SgbRequestedPaths); commit = $null; published = $false; verified = $false; side_effects = @()
        requires_user_authorization = $false; safe_next_action = $next
    } | ConvertTo-Json -Compress
    $human = "FAIL: $Action did not get the git queue / NAS lock within $limit s (-LockTimeoutSec $LockTimeoutSec + 30 s); a sheet request or the NAS ssh connection is not answering. Nothing was changed. Next: $next"
    [SgbAcquireWatchdog]::Arm($limit * 1000, ($human + "`n" + $json), [int]$script:SgbExitCodes['BLOCKED'])
}
function Stop-SgbAcquireWatchdog { [SgbAcquireWatchdog]::Disarm() }

# ---- Git queue sheet span actions (v2.32.0) ----------------------------------------
# queue-hold: queue up in the git queue sheet and mark our row "hold" (no NAS lock); prints QUEUE_TOKEN <t>. Later calls pass
# -QueueToken <t> so they keep the row instead of queueing again, and with -QueueToken queue-hold just refreshes the heartbeat.
# queue-release -QueueToken <t> closes the row ("done"). See git-queue-sheet.ps1.
if ($Action -in @('queue-hold', 'queue-release')) {
    try {
        if (-not (Test-SgbQueueOn)) {
            Write-SgbResult -Status 'BLOCKED' -Code 'QUEUE_OFF' -Message 'the git queue sheet is disabled (SGB_QUEUE=off)' -SafeNext 'unset SGB_QUEUE (or drop the queue-hold/queue-release step), then re-run'
        } elseif ($Action -eq 'queue-hold') {
            Start-SgbAcquireWatchdog
            $qt = Invoke-SgbQueueHold -Repo $RemoteRoot -TimeoutSec $LockTimeoutSec -QueueToken $QueueToken
            Stop-SgbAcquireWatchdog
            Write-Output "QUEUE_TOKEN $qt"
            Add-SgbSideEffect "queue-token=$qt"
            $qc = if ($script:SgbQ.Down) { 'SHEET_DOWN' } elseif ($QueueToken) { 'QUEUE_HEARTBEAT' } else { 'QUEUE_HELD' }
            Write-SgbResult -Status 'COMPLETED' -Code $qc -SafeNext 'pass -QueueToken <token> to every backend call of this span, then run -Action queue-release -QueueToken <token>'
        } elseif (-not $QueueToken) {
            Write-SgbResult -Status 'BLOCKED' -Code 'ARGUMENT_INVALID' -Message '-QueueToken is required for queue-release' -SafeNext 'pass the QUEUE_TOKEN printed by queue-hold'
        } else {
            $script:SgbLastStatus = 'COMPLETED'; $script:SgbLastCode = 'QUEUE_RELEASED'
            Invoke-SgbQueueRelease -Repo $RemoteRoot -QueueToken $QueueToken
            $qc = if ($script:SgbQ.Down) { 'SHEET_DOWN' } else { 'QUEUE_RELEASED' }
            Write-SgbResult -Status 'COMPLETED' -Code $qc -SafeNext 'none'
            Invoke-SgbObQuietDrain $PSBoundParameters
        }
    } catch {
        Stop-SgbAcquireWatchdog
        Write-SgbError -ErrorRecord $_
        try { Complete-SgbQueue } catch { }
    }
    exit $script:SgbExit
}

function Invoke-SgbRealignCore {
    # v2.34.0: the body of realign-main-tree as a function (shared with sync-local-clone). Throws on a refusal / ssh failure;
    # returns Blocked=$true with Diffs when local-only commits are not proven superseded; otherwise Noop / Old / Now / Tip.
    $cur = Invoke-SSH-Silent -RemoteCmd "cd '$RemoteRoot' && git symbolic-ref --short -q HEAD"
    if (-not $cur) { throw 'realign-main-tree refused: the NAS main tree is on a detached HEAD.' }
    $dirty = Invoke-SSH-Silent -RemoteCmd "cd '$RemoteRoot' && git status --porcelain --untracked-files=no" -ZeroExpected
    if ($dirty) { throw "realign-main-tree refused: the NAS main tree has uncommitted changes:`n$dirty" }
    $run = New-RemoteGitRunner
    $tip = Get-UpstreamTip -RunGit $run -Remote $UpstreamRemote -Branch $cur
    if ($lockToken) { Update-RemoteLockHeartbeat -RemoteRoot $RemoteRoot -Token $lockToken }
    $old = (Invoke-SSH -RemoteCmd "cd '$RemoteRoot' && git rev-parse HEAD" -Desc 'rev-parse HEAD (before)').Trim()
    $script:SgbState.Branch = $cur
    $res = @{ Cur = $cur; Old = $old; Tip = $tip.Sha; Now = $old; Noop = $false; Blocked = $false; Diffs = @(); Count = 0 }
    if ($old -eq $tip.Sha) { $res.Noop = $true; return $res }
    $proof = Test-CommitsSupersededByUpstream -RunGit $run -Head $old -Tip $tip.Sha
    if (-not $proof.Ok) { $res.Blocked = $true; $res.Diffs = @($proof.Diffs); return $res }
    $res.Count = $proof.CommitCount
    Write-Output "=== align $cur from $old to upstream $($tip.Sha) ($($proof.CommitCount) local-only commit(s) proven superseded) ==="
    Invoke-SSH -RemoteCmd "cd '$RemoteRoot' && git checkout -q -B '$cur' $($tip.Sha)" -Desc "align $cur to upstream tip" | Out-Null
    $now = (Invoke-SSH -RemoteCmd "cd '$RemoteRoot' && git rev-parse HEAD" -Desc 'rev-parse HEAD (after)').Trim()
    if ($now -ne $tip.Sha) { throw "realign-main-tree: HEAD is $now after the alignment, expected $($tip.Sha)." }
    $res.Now = $now
    return $res
}

function Invoke-SgbLocalGit {
    # Runs git in the local clone; never throws on a non-zero exit. Returns Code and Out (combined, trimmed).
    param([string]$Repo, [string[]]$GitArgs)
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $o = & git -C $Repo @GitArgs 2>&1; $c = $LASTEXITCODE } finally { $ErrorActionPreference = $prev }
    return @{ Code = $c; Out = ((@($o) | ForEach-Object { "$_" }) -join "`n").Trim() }
}

# ---- record-note (v2.34.0; -Result v2.36.0) ---------------------------------------------------------
# Writes one NOTE row (or FAIL:<CODE> when -Result FAIL:<CODE> is given; any other -Result is ARGUMENT_INVALID) (I = -Summary, J = -Detail, secrets masked) to the git queue sheet; takes no queue turn and no NAS lock.
if ($Action -eq 'record-note') {
    try {
        if (-not (Test-SgbQueueOn)) {
            Write-SgbResult -Status 'BLOCKED' -Code 'QUEUE_OFF' -Message 'the git queue sheet is disabled (SGB_QUEUE=off)' -SafeNext 'unset SGB_QUEUE, then re-run record-note'
        } elseif (-not ([string]$Summary).Trim() -or -not ([string]$Detail).Trim()) {
            Write-SgbResult -Status 'BLOCKED' -Code 'ARGUMENT_INVALID' -Message '-Summary and -Detail are both required for record-note' -SafeNext 'pass -Summary <one line> -Detail <text>'
        } elseif ($PSBoundParameters.ContainsKey('RecordResult') -and ([string]$RecordResult -cnotmatch '^FAIL:[A-Z0-9_]+$')) {
            Write-SgbResult -Status 'BLOCKED' -Code 'ARGUMENT_INVALID' -Message '-Result for record-note must be FAIL:<CODE> (CODE = A-Z, 0-9, _)' -SafeNext 'omit -Result to write a NOTE row, or pass -Result FAIL:<CODE>'
        } else {
            $rn = if ($PSBoundParameters.ContainsKey('RecordResult')) { [string]$RecordResult } else { 'NOTE' }
            $nc = Invoke-SgbRecordNote -Repo $RemoteRoot -Summary $Summary -Detail $Detail -Result $rn
            Add-SgbSideEffect 'note-row-written'
            Write-SgbResult -Status 'COMPLETED' -Code $nc -SafeNext 'none'
        }
    } catch {
        Write-SgbError -ErrorRecord $_
    }
    exit $script:SgbExit
}

$obRegistered = $false
# ---- outbox-submit (v2.40.0) -------------------------------------------------------------------------
# Registers one publish request and returns at once: thin git bundle of -Commit (on top of the merge-base with <upstream>/<branch>) is
# copied to a NAS temp dir outside the work tree, and one pending row (action outbox) is appended to the git queue sheet.
# Registering takes no queue turn and no NAS lock and never touches the NAS main tree; afterwards it tries the NAS lock once (no wait) and, when it gets it, drains like outbox-drain does (SPEC section 11 ob-1, ob-2).
if ($Action -eq 'outbox-submit') {
    try {
        if (-not (Test-SgbQueueOn)) {
            Write-SgbResult -Status 'BLOCKED' -Code 'QUEUE_OFF' -Message 'the git queue sheet is disabled (SGB_QUEUE=off); the outbox lives on it' -SafeNext 'unset SGB_QUEUE, then re-run outbox-submit'
        } else {
            if (-not $LocalRepo) { throw 'outbox-submit: -LocalRepo is required (path of the local clone). Example: -LocalRepo C:/Users/User/.claude/agent-space-rumi' }
            if (-not $Commit -or $Commit -notmatch '^[0-9a-fA-F]{7,40}$') { throw 'outbox-submit: -Commit is required and must be a sha. Example: -Commit 0123456789abcdef0123456789abcdef01234567' }
            $obBranch = if ($BranchName) { $BranchName } else { 'master' }
            if ($obBranch -notmatch '^[A-Za-z0-9._/-]+$') { throw "outbox-submit: invalid branch name '$obBranch'" }
            $lr = Resolve-LocalPath $LocalRepo
            $full = Invoke-SgbLocalGit -Repo $lr -GitArgs @('rev-parse', '--verify', "$Commit^{commit}")
            if ($full.Code -ne 0) { throw "outbox-submit: commit $Commit not found in $lr : $($full.Out)" }
            $obSha = $full.Out
            $mb = Invoke-SgbLocalGit -Repo $lr -GitArgs @('merge-base', $obSha, "$UpstreamRemote/$obBranch")
            $obBase = if ($mb.Code -eq 0) { $mb.Out } else { '' }
            $obId = [guid]::NewGuid().ToString('N').Substring(0, 12)
            $obRef = "refs/sgb-outbox/$obId"
            $obLocal = Join-Path ([IO.Path]::GetTempPath()) "sgb-outbox-$obId.bundle"
            $mk = Invoke-SgbLocalGit -Repo $lr -GitArgs @('update-ref', $obRef, $obSha)
            if ($mk.Code -ne 0) { throw "outbox-submit: cannot create $obRef : $($mk.Out)" }
            try {
                $bargs = @('bundle', 'create', $obLocal, $obRef); if ($obBase) { $bargs += "^$obBase" }
                $bc = Invoke-SgbLocalGit -Repo $lr -GitArgs $bargs
                if ($bc.Code -ne 0 -or -not (Test-Path -LiteralPath $obLocal)) { throw "outbox-submit: git bundle create failed: $($bc.Out)" }
            } finally { [void](Invoke-SgbLocalGit -Repo $lr -GitArgs @('update-ref', '-d', $obRef)) }
            try {
                $obSan = $RemoteRoot -replace '[^a-zA-Z0-9]', '_'
                $obDir = "/tmp/sgb-outbox-$obSan"
                $obRemote = "$obDir/$obId.bundle"
                [void](Invoke-SSH -RemoteCmd "mkdir -p '$obDir'" -Desc 'outbox mkdir')
                $prevEAP = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
                try { & scp -o LogLevel=ERROR -P $Port -i $sshKeyPath $obLocal "${SshUser}@${RemoteHost}:${obRemote}"; $obScp = $LASTEXITCODE } finally { $ErrorActionPreference = $prevEAP }
                if ($obScp -ne 0) { throw "outbox-submit: scp of the bundle failed (exit $obScp)" }
            } finally { Remove-Item -LiteralPath $obLocal -ErrorAction SilentlyContinue }
            $obTok = Invoke-SgbOutboxSubmit -Repo $RemoteRoot -Summary "outbox $obBranch $($obSha.Substring(0, 8))" -Detail "branch=$obBranch base=$obBase commit=$obSha bundle=$obRemote"
            Add-SgbSideEffect "outbox row $obTok registered; bundle $obRemote on the NAS temp dir"
            $script:SgbState.Commit = $obSha
            Write-Output "OK outbox-submit: token $obTok commit $obSha branch $obBranch (pending; the drainer will publish it)."
            Write-SgbResult -Status 'COMPLETED' -Code 'OK' -SafeNext "none; read the result on the sheet row $obTok"
            $obRegistered = $true
        }
    } catch {
        Write-SgbError -ErrorRecord $_
    }
    # ob-1 / ob-2: registered. Try the NAS lock exactly once (never wait): lock free -> this call is the drainer and falls through to
    # the generic lock section and the outbox-drain action; lock held -> finish now, the holder drains the row (no LOCK_TIMEOUT).
    if (-not $obRegistered -or $DryRun -or $script:SgbExit) { exit $script:SgbExit }
    $Action = 'outbox-drain'
    $LockTimeoutSec = 0
    Initialize-SgbObTryOnce
}

# ---- Remote lock (v2.6.0+) ------------------------------------------------
# Acquired before any mutating action; see header doc comment for the contract.
$lockToken = $null
# -DryRun of a mutating action never takes the lock and never mutates: it rehearses or is BLOCKED (see Invoke-SgbDryRun).
if ($DryRun -and $Action -in $mutatingActions) {
    try { Invoke-SgbDryRun } catch { Write-SgbError -ErrorRecord $_ }
    exit $script:SgbExit
}
# ob-3: after the lock is released, an outbox-drain looks at the table once more and, when rows are still pending
# (for example a row whose registration try-lock failed), tries the lock once more; a failed try ends quietly (the holder drains).
$obExitCode = 0
do {
$obAgain = $false
# fetch-upstream-ref writes only a private ref of a LOCAL clone: it holds no remote lock (nothing remote is mutated).
# v2.32.0: the git queue sheet comes first (FIFO per repo across machines), then the NAS lock exactly as before.
if ($Action -in $mutatingActions -and -not $localOnlyAction) {
    try {
        Start-SgbAcquireWatchdog
        Enter-SgbQueue -Repo $RemoteRoot -ActionName $Action -TimeoutSec $LockTimeoutSec -QueueToken $QueueToken
        $script:SgbLockBusyOwner = ''
        $lockToken = Enter-RemoteLock -RemoteRoot $RemoteRoot -LockTimeoutSec $LockTimeoutSec
        if ($script:SgbLockBusyOwner) { Add-SgbQCode "CUT_IN:$($script:SgbLockBusyOwner)" }
        Set-SgbQHeld
        Stop-SgbAcquireWatchdog
    } catch {
        Stop-SgbAcquireWatchdog
        $obBusy = $script:SgbObTry -and ($_.TargetObject -and "$($_.TargetObject.Type)" -eq 'LOCK_TIMEOUT')
        if (-not $obBusy) { Write-SgbError -ErrorRecord $_ }
        if ($script:SgbLockBusyOwner) { Add-SgbQCode "CUT_IN:$($script:SgbLockBusyOwner)" }
        try { Complete-SgbQueue } catch { }
        if ($obBusy) { exit 0 }
        exit $script:SgbExit
    }
}

# ---- Actions -------------------------------------------------------------------
try {
switch ($Action) {

    'status' {
        Write-Output "=== git status (${SshUser}@${RemoteHost}:${RemoteRoot}) ==="
        Invoke-SSH -RemoteCmd "cd $RemoteRoot && git status --short" -Desc 'git status'
        Write-Output ""
        Write-Output "=== unpushed commits ==="
        Invoke-SSH -RemoteCmd "cd $RemoteRoot && git log '@{u}..HEAD' --oneline 2>/dev/null || true" -Desc 'git log @{u}..HEAD'
    }

    'stash-list' {
        # v2.35.0 read-only: the stash list as JSON, no remote lock.
        $slRun = New-RemoteGitRunner
        $slRows = Get-StashEntries -RunGit $slRun
        $result = [ordered]@{ stashes = @($slRows) }
        $result | ConvertTo-Json -Depth 4 -Compress
    }

    'stash-show' {
        # v2.35.0 read-only: per-file comparison of one stash (-Ref stash@{N} or a full sha) with the work tree and the upstream tip.
        $ssRun = New-RemoteGitRunner
        $ssEntry = Resolve-StashRef -RunGit $ssRun -Ref $Ref
        $ssTip = Get-UpstreamTip -RunGit $ssRun -Remote $UpstreamRemote -Branch $BranchName
        $ssCmp = Get-StashComparison -RunGit $ssRun -Sha $ssEntry.sha -UpstreamSha $ssTip.Sha
        $result = [ordered]@{ ref = $Ref; name = $ssEntry.name; sha = $ssEntry.sha; subject = $ssEntry.subject; upstream = $ssTip.Sha; all_present = $ssCmp.all_present; files = @($ssCmp.files) }
        $result | ConvertTo-Json -Depth 5 -Compress
    }

    'stash-drop' {
        # v2.35.0 protected: drop one stash by full sha, only when every file change is already in the work tree or the upstream tip.
        $sdRun = New-RemoteGitRunner
        $sdBlock = $null
        if (-not $Ref) { $sdBlock = '-Ref required: a full 40-hex stash sha' }
        elseif ($Ref -notmatch '^[0-9a-f]{40}$') { $sdBlock = "-Ref must be a full 40-hex stash sha (not stash@{N}, not abbreviated): $Ref" }
        else {
            $sdList = Get-StashEntries -RunGit $sdRun
            if (@($sdList | Where-Object { $_.sha -eq $Ref }).Count -ne 1) { $sdBlock = "stash $Ref is not in the stash list" }
        }
        if (-not $sdBlock) {
            $sdTip = Get-UpstreamTip -RunGit $sdRun -Remote $UpstreamRemote -Branch $BranchName
            $sdCmp = Get-StashComparison -RunGit $sdRun -Sha $Ref -UpstreamSha $sdTip.Sha
            if (-not $sdCmp.all_present) {
                $sdDiff = @($sdCmp.files | Where-Object { -not $_.present } | ForEach-Object { $_.path })
                $sdBlock = if ($sdCmp.files.Count -eq 0) { "stash $Ref has no file change to compare; refusing to drop" } else { "stash $Ref has file(s) not present in the work tree or upstream: $($sdDiff -join ', ')" }
            }
        }
        if ($sdBlock) {
            Write-Output "FAIL: $sdBlock"
            Write-SgbResult -Status 'BLOCKED' -Code 'STASH_DROP_REFUSED' -Message $sdBlock -SafeNext 'run stash-show -Ref <sha>, keep the stash and list the differing files; drop only a stash whose all_present is true'
        } else {
            $sdDropped = Invoke-StashDropGit -RunGit $sdRun -Sha $Ref
            Write-Output "OK stash-drop: dropped $($sdDropped.sha) (was $($sdDropped.name)): $($sdDropped.subject)"
            Add-SgbSideEffect "dropped stash $($sdDropped.sha) ($($sdDropped.subject))"
            Write-SgbResult
        }
    }

    'rev-parse' {
        # v2.21.0: default = the freshly fetched UPSTREAM tip (not the NAS main tree's HEAD, which lags after a
        # TempWorktree publish). -Ref <ref|sha> overrides; -Ref HEAD asks for the main tree's own HEAD explicitly.
        Write-Output (Invoke-UpstreamRevParse -RunGit (New-RemoteGitRunner) -Remote $UpstreamRemote -Branch $BranchName -Ref $Ref)
    }

    'log' {
        # Read-only: git log inspection, no side effects, no remote lock needed.
        # -BaseRef <sha>: full message + stat of that single commit.
        # otherwise: last -Count (default 10) commits, oneline, optionally scoped to -Paths, taken from the upstream tip
        # (v2.21.0; -Ref <ref|sha> overrides, -Ref HEAD = main tree).
        if ($BaseRef) {
            $cmd = "cd $RemoteRoot && git show --stat --no-patch '$BaseRef'"
            Invoke-SSH -RemoteCmd $cmd -Desc "git show $BaseRef"
        } else {
            $count = if ($Count -gt 0) { $Count } else { 10 }
            $pathList = @()
            if ($Paths) { $pathList = @($Paths.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }
            Write-Output (Invoke-UpstreamLog -RunGit (New-RemoteGitRunner) -Remote $UpstreamRemote -Branch $BranchName -Ref $Ref -Count $count -PathList $pathList)
        }
    }

    'diff-paths' {
        # Read-only: which files under -Paths changed between -BaseRef and the upstream tip (v2.21.0; before: main-tree HEAD),
        # one per line. -Ref <ref|sha> overrides the end point (-Ref HEAD = main tree).
        if (-not $BaseRef) { throw "-BaseRef required. Example: -BaseRef 5f4997c" }
        if (-not $Paths)   { throw "-Paths required. Example: -Paths 'skills/foo,hooks/bar'" }
        $pathList = @($Paths.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ })
        if ($pathList.Count -eq 0) { throw "-Paths resolved to zero entries after split/trim." }
        Write-Output (Invoke-UpstreamDiffPaths -RunGit (New-RemoteGitRunner) -Remote $UpstreamRemote -Branch $BranchName -Ref $Ref -BaseRef $BaseRef -PathList $pathList)
    }

    'find' {
        # Read-only: filename search under RemoteRoot (or RemoteRoot/-RemotePath).
        if (-not $Pattern) { throw "-Pattern required. Example: -Pattern '*handoff*'" }
        if ($RemotePath -match '\.\.') { throw "-RemotePath must not contain '..': $RemotePath" }
        $target = if ($RemotePath) { "$RemoteRoot/$RemotePath" } else { $RemoteRoot }
        $escapedPattern = $Pattern -replace "'", "'\\''"
        $cmd = "find '$target' -type f -iname '$escapedPattern' -not -path '*/.git/*' 2>/dev/null | sed 's|^$RemoteRoot/||' | sort | head -500"
        Invoke-SSH -RemoteCmd $cmd -Desc "find '$Pattern' under $target"
    }

    'grep' {
        # Read-only: content search under RemoteRoot (or RemoteRoot/-RemotePath).
        # -Pattern is a plain grep -E-compatible string (not shell-interpreted).
        if (-not $Pattern) { throw "-Pattern required. Example: -Pattern 'TODO\(agent\)'" }
        if ($RemotePath -match '\.\.') { throw "-RemotePath must not contain '..': $RemotePath" }
        $target = if ($RemotePath) { "$RemoteRoot/$RemotePath" } else { $RemoteRoot }
        $escapedPattern = $Pattern -replace "'", "'\\''"
        $cmd = "grep -rn --exclude-dir=.git -E '$escapedPattern' '$target' 2>/dev/null | sed 's|^$RemoteRoot/||' | head -200"
        Invoke-SSH -RemoteCmd $cmd -Desc "grep '$Pattern' under $target"
    }

    'nas-rev-sync' {
        # Read-only: NAS-leg dirty/head/ahead-behind in a single SSH round trip.
        # No lock (not in $mutatingActions) -- this never mutates the remote tree.
        if (-not $BranchName) { throw "-BranchName required. Example: -BranchName master" }
        # v2.23.0 (SPEC 8.8 / Contract AC10): READ-ONLY for the NAS repo. The upstream tip is read with `git ls-remote`, which
        # changes no ref, no FETCH_HEAD and fetches no object. Counts are exact when the tip commit is already an object of the
        # NAS repo; otherwise they are marked unknown (counts_known=false, ahead=0, behind=1: "not provably current").
        # An unreachable upstream or a missing branch exits non-zero (fail closed), never "0 ahead 0 behind".
        if ($BranchName -notmatch '^[A-Za-z0-9._/-]+$' -or $BranchName.StartsWith('-')) { throw "invalid -BranchName: '$BranchName'" }
        if ($UpstreamRemote -notmatch '^[A-Za-z0-9._-]+$') { throw "invalid upstream remote name: '$UpstreamRemote'" }
        $remote = $UpstreamRemote
        # The command must contain NO double quote and NO newline: Windows PowerShell 5.1 hands a native argument to ssh.exe without
        # escaping embedded double quotes, so they arrive stripped (b6r: `printf "%s" "$o"` became `printf %s $o` and the sha came back
        # glued to its ref name). Everything below is therefore quote-free: `set -- $o` splits the ls-remote line
        # `<sha><TAB>refs/heads/<branch>` on whitespace (the branch name is validated above, so no glob characters), `$1` is the sha.
        $cmd = "cd $RemoteRoot && " +
               "echo DIRTY_START && git status --porcelain && echo DIRTY_END && " +
               "echo HEAD_START && git rev-parse HEAD && echo HEAD_END && " +
               'o=$(git ls-remote ' + $remote + ' refs/heads/' + $BranchName + ') || exit 1; ' +
               'set -- $o; t=$1; ' +
               'case $t in ?*) ;; *) echo upstream has no branch ' + $BranchName + ' >&2; exit 1;; esac; ' +
               'case $t in *[!0-9a-f]*) echo upstream tip is not a sha >&2; exit 1;; esac; ' +
               'echo UPSTREAM_START; echo $t; echo UPSTREAM_END; ' +
               'if git cat-file -e $t''^{commit}'' 2>/dev/null; then ' +
               'echo COUNT_START; git rev-list --left-right --count HEAD...$t; echo COUNT_END; ' +
               'else echo COUNT_UNKNOWN; fi'
        $raw = Invoke-SSH -RemoteCmd $cmd -Desc "nas-rev-sync $BranchName vs $remote"
        $result = ConvertTo-RevSyncResult -RawLines @($raw) -Branch $BranchName -UpstreamRemote $remote
        $result | ConvertTo-Json -Compress
    }


    'branch-heads' {
        # v2.29.0, read-only (no lock): every refs/heads branch of the NAS repo and of -UpstreamRemote with its sha, plus the NAS
        # checked-out branch, in one SSH round trip, as one JSON line. Upstream is read with `git ls-remote` (changes no ref); an
        # unreachable upstream exits non-zero. Quote-free remote command (see nas-rev-sync).
        if ($UpstreamRemote -notmatch '^[A-Za-z0-9._-]+$') { throw "invalid upstream remote name: '$UpstreamRemote'" }
        $cmd = "cd $RemoteRoot && echo CUR_START && (git symbolic-ref -q --short HEAD || true) && echo CUR_END && " +
               "echo NAS_START && git for-each-ref '--format=%(objectname) %(refname)' refs/heads && echo NAS_END && " +
               "echo UP_START && git ls-remote $UpstreamRemote 'refs/heads/*' && echo UP_END"
        $raw = @(Invoke-SSH -RemoteCmd $cmd -Desc "branch-heads vs $UpstreamRemote")
        $bhCur = $null; $bhNas = [ordered]@{}; $bhUp = [ordered]@{}; $sec = ''
        foreach ($l in $raw) {
            $t = "$l".Trim()
            if ($t -in @('CUR_START','NAS_START','UP_START')) { $sec = $t; continue }
            if ($t -in @('CUR_END','NAS_END','UP_END')) { $sec = ''; continue }
            if (-not $t) { continue }
            if ($sec -eq 'CUR_START') { $bhCur = $t; continue }
            $f = @($t -split '\s+')
            if ($f.Count -lt 2 -or $f[1] -notlike 'refs/heads/*') { continue }
            $name = $f[1].Substring(11)
            if ($sec -eq 'NAS_START') { $bhNas[$name] = $f[0] } elseif ($sec -eq 'UP_START') { $bhUp[$name] = $f[0] }
        }
        if (-not ($raw -contains 'UP_END')) { throw "branch-heads: upstream listing did not complete" }
        $result = [ordered]@{ nas_current = $bhCur; upstream_remote = $UpstreamRemote; nas = $bhNas; upstream = $bhUp }
        $result | ConvertTo-Json -Compress
    }

    'read' {
        if (-not $RemotePath) { throw "-RemotePath required. Example: -RemotePath TODO.md" }
        $fullPath = "$RemoteRoot/$RemotePath"

        if ($Ref) {
            # v2.20.0: read the content committed at -Ref (not the working file) and record a baseline of those bytes.
            if (-not $LocalFile) { throw "-Ref requires -LocalFile (its purpose is to record a baseline for a later write)." }
            if ($Ref -notmatch '^[A-Za-z0-9._/-]+$' -or $Ref.StartsWith('-')) { throw "-Ref has illegal characters: $Ref" }
            if ($RemotePath -notmatch '^[A-Za-z0-9._/@+=,-]+$' -or $RemotePath.StartsWith('/') -or $RemotePath -match '(^|/)\.\.(/|$)') { throw "-RemotePath not allowed with -Ref: $RemotePath" }
            $refTmp = "/tmp/sgb-ref-" + [guid]::NewGuid().ToString('N')
            $fetch = ''
            if ($Ref.StartsWith("$UpstreamRemote/")) { $fetch = "git fetch -q '$UpstreamRemote' && " }
            $prepCmd = "cd '$RemoteRoot' && ${fetch}git cat-file --filters '${Ref}:${RemotePath}' > '$refTmp' && git rev-parse '${Ref}^{commit}'"
            $refLocalDir = Split-Path -Parent $LocalFile
            if ($refLocalDir -and -not (Test-Path $refLocalDir)) { New-Item -ItemType Directory $refLocalDir | Out-Null }
            $partial = "$LocalFile.sgbref.part"
            $refOk = $false
            try {
                $prepOut = Invoke-SSH -RemoteCmd $prepCmd -Desc "read -Ref $Ref $RemotePath"
                $refCommit = @(@($prepOut) | ForEach-Object { "$_".Trim() } | Where-Object { $_ -match '^[0-9a-f]{40}$' }) | Select-Object -Last 1
                $prevEAP = $ErrorActionPreference
                $ErrorActionPreference = 'Continue'
                try {
                    & scp -o LogLevel=ERROR -P $Port -i $sshKeyPath "${SshUser}@${RemoteHost}:${refTmp}" $partial
                    $scpCode = $LASTEXITCODE
                } finally { $ErrorActionPreference = $prevEAP }
                if ($scpCode -ne 0) { throw "SCP download failed (exit $scpCode): ${Ref}:${RemotePath}" }
                $hash = Get-LocalFileHash -FullPath $partial
                if (-not $hash) { throw "Downloaded ${Ref}:${RemotePath} but hash computation returned empty" }
                Move-Item -LiteralPath $partial -Destination $LocalFile -Force
                Set-Content -Path "$LocalFile.basehash" -Value $hash -Encoding ASCII -NoNewline
                $refOk = $true
                Write-Output "OK read -Ref ${Ref}: $RemotePath -> $LocalFile (baseline sha256=$hash recorded)"
                if ($refCommit) { Write-Output "ref-commit=$refCommit (pass as -BaseCommit when you upload an edit of this file)" }
            } finally {
                Invoke-SSH-Silent -RemoteCmd "rm -f '$refTmp'" -BestEffort | Out-Null
                if (Test-Path -LiteralPath $partial) { Remove-Item -LiteralPath $partial -ErrorAction SilentlyContinue }
                if (-not $refOk) { Remove-Item -LiteralPath "$LocalFile.basehash" -ErrorAction SilentlyContinue }
            }
            break
        }

        if ($LocalFile) {
            # scp remote -> LocalFile, then record sha256 sidecar for baseline-guard
            $localDir = Split-Path -Parent $LocalFile
            if ($localDir -and -not (Test-Path $localDir)) {
                New-Item -ItemType Directory -Force $localDir | Out-Null
            }
            $prevEAP = $ErrorActionPreference
            $ErrorActionPreference = 'Continue'
            try {
                & scp -o LogLevel=ERROR -P $Port -i $sshKeyPath "${SshUser}@${RemoteHost}:${fullPath}" $LocalFile
                $scpCode = $LASTEXITCODE
            } finally { $ErrorActionPreference = $prevEAP }
            if ($scpCode -ne 0) { throw "SCP download failed (exit $scpCode): $fullPath -> $LocalFile" }

            $hash = Get-LocalFileHash -FullPath $LocalFile
            if ($hash) {
                Set-Content -Path "$LocalFile.basehash" -Value $hash -Encoding ASCII -NoNewline
                Write-Output "OK read: $RemotePath -> $LocalFile (baseline sha256=$hash recorded)"
            } else {
                throw "Downloaded $LocalFile but hash computation returned empty"
            }
        } else {
            # Ephemeral stdout streaming (no baseline recorded)
            Invoke-SSH -RemoteCmd "cat '$fullPath'" -Desc "read $RemotePath"
        }
    }

    'write' {
        if (-not $RemotePath) { throw "-RemotePath required. Example: -RemotePath TODO.md" }
        if (-not $LocalFile)  { throw "-LocalFile required. Path to local source file to upload." }
        if (-not (Test-Path $LocalFile)) { throw (Get-LocalFileNotFoundMessage $LocalFile) }

        $fullPath     = "$RemoteRoot/$RemotePath"
        $parentDir    = ($fullPath -replace '/[^/]+$', '')
        $baseHashFile = "$LocalFile.basehash"

        # v2.26.0: with -BaseCommit the upload guard below is the only baseline check; the .basehash sidecar is not consulted.
        if (-not $Force -and -not $BaseCommit) {
            Assert-BaselineAllowsWrite -RemotePath $RemotePath -LocalFile $LocalFile -RemoteRoot $RemoteRoot
        }

        # v2.22.0: the upload must be based on the upstream copy; the force switch does not waive this.
        Assert-UploadBasedOnUpstream -ActionName 'write' -RemotePath $RemotePath -LocalFile $LocalFile -ForceGiven ([bool]$Force)

        # Ensure parent directory exists on remote
        Invoke-SSH -RemoteCmd "mkdir -p '$parentDir'" -Desc "mkdir -p $parentDir" | Out-Null

        # Upload via SCP
        $prevEAP = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try {
            & scp -o LogLevel=ERROR -P $Port -i $sshKeyPath $LocalFile "${SshUser}@${RemoteHost}:${fullPath}"
            $scpCode = $LASTEXITCODE
        } finally { $ErrorActionPreference = $prevEAP }
        if ($scpCode -ne 0) { throw "SCP upload failed (exit $scpCode): $LocalFile -> $fullPath" }
        Test-RemoteUploadVerified -LocalFile $LocalFile -FullPath $fullPath
        if ($lockToken) { Update-RemoteLockHeartbeat -RemoteRoot $RemoteRoot -Token $lockToken }

        # Refresh the sidecar with the hash of what was uploaded, also when the force switch is given (that switch only
        # waives the baseline check; it must not leave an old sidecar behind that makes the next round look like a conflict).
        $newHash = Get-LocalFileHash -FullPath $LocalFile
        if ($newHash) { Set-Content -Path $baseHashFile -Value $newHash -Encoding ASCII -NoNewline }

        Write-Output "OK write: $RemotePath (from $LocalFile) [remote size verified]"
        Write-Output ""
        Write-Output "File written to remote repo. To publish (commit + push), run:"
        Write-Output "  synology-git-backend.ps1 -Action publish -Message '<description>' -Paths '$RemotePath' <identity params>"
        Add-SgbSideEffect "uploaded $RemotePath to the NAS working tree (not committed)"
        Write-SgbResult
    }

    'write-commit' {
        # v2.10.0: single-file atomic check-write-commit-push. See header doc
        # comment "write-commit" for the full contract. This whole case body
        # runs inside the SAME Enter-RemoteLock hold acquired above (added to
        # $mutatingActions) -- unlike plain write followed later by a separate
        # publish call, there is no window here where the lock is released
        # between the freshness check and the commit landing.
        if (-not $RemotePath) { throw "-RemotePath required. Example: -RemotePath TODO.md" }
        if (-not $LocalFile)  { throw "-LocalFile required. Path to local source file to upload (full new content, not a diff)." }
        if (-not (Test-Path $LocalFile)) { throw (Get-LocalFileNotFoundMessage $LocalFile) }
        $wcMsg = Get-CommitMessage  # required up front -- this action always commits, unlike write.

        $fullPath     = "$RemoteRoot/$RemotePath"
        $parentDir    = ($fullPath -replace '/[^/]+$', '')
        $baseHashFile = "$LocalFile.basehash"

        # v2.26.0: with -BaseCommit the upload guard below is the only baseline check; the .basehash sidecar is not consulted.
        if (-not $Force -and -not $BaseCommit) {
            try {
                Assert-BaselineAllowsWrite -RemotePath $RemotePath -LocalFile $LocalFile -RemoteRoot $RemoteRoot
            } catch {
                # v2.10.0 addition over plain 'write': also fetch the current
                # remote content right here so the caller does not need a
                # separate -Action read round-trip before re-editing. Best
                # effort -- if this secondary scp itself fails, the original
                # baseline-mismatch error is still what gets thrown (this is
                # purely an added convenience, not a new failure mode).
                $remoteLatestPath = "$LocalFile.remote-latest"
                $origErr = $_
                try {
                    $prevEAP = $ErrorActionPreference
                    $ErrorActionPreference = 'Continue'
                    try {
                        & scp -o LogLevel=ERROR -P $Port -i $sshKeyPath "${SshUser}@${RemoteHost}:${fullPath}" $remoteLatestPath 2>$null
                        $rlCode = $LASTEXITCODE
                    } finally { $ErrorActionPreference = $prevEAP }
                    if ($rlCode -eq 0 -and (Test-Path $remoteLatestPath)) {
                        throw "$($origErr.Exception.Message)`n`nCurrent remote content downloaded to: $remoteLatestPath`nRead that file, re-apply your edits on top of it, then call write-commit again."
                    }
                } catch {
                    if ($_.Exception.Message -like '*remote-latest*') { throw }
                    # Secondary scp failed for its own reason -- surface the original error unchanged.
                }
                throw $origErr
            }
        }

        # v2.22.0: the upload must be based on the upstream copy; the force switch does not waive this.
        Assert-UploadBasedOnUpstream -ActionName 'write-commit' -RemotePath $RemotePath -LocalFile $LocalFile -ForceGiven ([bool]$Force)

        # Ensure parent directory exists on remote, then upload (same as 'write').
        Invoke-SSH -RemoteCmd "mkdir -p '$parentDir'" -Desc "mkdir -p $parentDir" | Out-Null
        $prevEAP = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try {
            & scp -o LogLevel=ERROR -P $Port -i $sshKeyPath $LocalFile "${SshUser}@${RemoteHost}:${fullPath}"
            $scpCode = $LASTEXITCODE
        } finally { $ErrorActionPreference = $prevEAP }
        if ($scpCode -ne 0) { throw "SCP upload failed (exit $scpCode): $LocalFile -> $fullPath" }
        Test-RemoteUploadVerified -LocalFile $LocalFile -FullPath $fullPath
        if ($lockToken) { Update-RemoteLockHeartbeat -RemoteRoot $RemoteRoot -Token $lockToken }

        $newHash = Get-LocalFileHash -FullPath $LocalFile
        if ($newHash) { Set-Content -Path $baseHashFile -Value $newHash -Encoding ASCII -NoNewline }

        Write-Output "OK write: $RemotePath (from $LocalFile) [remote size verified]"
        Write-Output ""

        # Scoped single-file commit+push, reusing the same core 'publish' uses.
        # -WarnOnPushFailure:$true is the one behavioral difference from a
        # plain 'publish' call -- see Invoke-PublishCore and the header doc
        # comment for why push failure (not rebase failure) is downgraded to
        # a warning here specifically.
        Invoke-PublishCore -MessageText $wcMsg -PathList @($RemotePath) -RemoteRoot $RemoteRoot `
            -Port $Port -SshUser $SshUser -RemoteHost $RemoteHost -SshKeyPath $sshKeyPath `
            -SkipRebase:$SkipRebase -LockToken $lockToken -IgnoreNoise:$IgnoreNoise -AuditLogPath $AuditLogPath `
            -WarnOnPushFailure

        Add-SgbSideEffect "uploaded $RemotePath to the NAS working tree and committed it"
        Show-PostCommitReminders
        Show-ProjectGovernanceReminder -TouchedPaths $script:SgbLastCommittedPaths
        Write-SgbResult
    }

    'remove-commit' {
        # v2.11.0: single-call atomic "confirm existence (idempotent no-op if
        # already absent) -> git rm -> commit (optionally merging caller
        # -Paths into the same commit) -> push". See header doc comment
        # "remove-commit" and
        # 07-plans/skills-delete-atomic-remove-commit/skills-delete-atomic-remove-commit.md
        # for the full design rationale. Runs inside the SAME Enter-RemoteLock
        # hold acquired above (added to $mutatingActions) -- unlike a plain
        # 'remove' call followed later by a separate 'publish' call, there is
        # no window here where the lock is released between the path leaving
        # the working tree and the deletion landing in a commit.
        if (-not $RemotePath) { throw "-RemotePath required. Example: -RemotePath old-dir/" }
        if ($RemotePath -match '\.\.') { throw "-RemotePath must not contain '..': $RemotePath" }
        $rcTrimmed = $RemotePath.Trim('/')
        if (-not $rcTrimmed) { throw "-RemotePath must not be empty or root ('.' / '/') -- refusing to remove RemoteRoot itself." }

        $rcMsg = Get-CommitMessage  # required up front -- this action always may commit.

        # No baseline-guard here by design: plain 'remove' never checked one either --
        # there is no "content" to hash-compare for a deletion.

        $rcFullPath = "$RemoteRoot/$rcTrimmed"
        $rcExists = Invoke-SSH-Silent -RemoteCmd "test -e '$rcFullPath' && echo yes || echo no" -ZeroExpected
        $rcRemoved = $false
        if ($rcExists -ne 'yes') {
            Write-Output "OK remove-commit: $RemotePath (already absent on remote, nothing to do)"
        } else {
            Invoke-SSH -RemoteCmd "rm -rf '$rcFullPath'" -Desc "remove $RemotePath" | Out-Null
            Remove-EmptyParentDirs -RemoteRoot $RemoteRoot -FullPath $rcFullPath
            if ($lockToken) { Update-RemoteLockHeartbeat -RemoteRoot $RemoteRoot -Token $lockToken }
            Write-Output "OK remove-commit: $RemotePath (removed from working tree)"
            $rcRemoved = $true
            Add-SgbSideEffect "removed $RemotePath from the NAS working tree"
        }
        Write-Output ""

        # Build the commit's PathList: expand RemotePath (which may be a
        # directory, e.g. a whole skill folder) into the individual tracked
        # file path(s) actually affected, plus any caller-supplied -Paths
        # (same comma-split convention as 'publish'/'push-files'; typical
        # use: skills-delete's already-uploaded archive file, folded into
        # this same commit).
        #
        # Bugfix (real skills-delete e2e testing, 2026-09-07): an earlier
        # draft added the bare directory pathspec ($rcTrimmed) to PathList
        # instead of expanding it. Invoke-PublishCore's publish-noise-guard
        # (see its own comment above) compares PathList entries against
        # per-file `git status` lines with an EXACT string match
        # ($PathList -notcontains $entryPath) -- it has no directory-prefix
        # concept. A directory pathspec in PathList never equals any of the
        # individual file lines `git status` reports for files inside it, so
        # every legitimate scoped removal of a directory was misreported as
        # "noise outside -Paths scope" and refused. Fix: parse the actual
        # per-file path out of each `git status --porcelain` line (same
        # Substring(3)/rename-arrow parsing the noise-guard itself uses, so
        # the two always agree) and add those exact paths instead -- this
        # also correctly covers "removed by a prior interrupted call but
        # never committed" (still shows as a pending deletion) and is a
        # no-op-safe zero-length list on an idempotent repeat call where
        # nothing is pending.
        #
        # NOTE: must use Invoke-SSH here, not Invoke-SSH-Silent -- the latter's
        # `($out -join "`n").Trim()` strips a leading space, which corrupts a
        # single-line porcelain status entry like " D path" (2-char status
        # code " D" losing its leading space becomes "D path", shifting every
        # subsequent Substring(3) offset by one and truncating the parsed
        # path's first character). Found via real e2e testing 2026-09-07 --
        # noise-guard's own equivalent status fetch already uses Invoke-SSH
        # for the same reason (see its call a few dozen lines above in
        # Invoke-PublishCore), this call site must match it.
        # v2.13.0: probe the FULL status (not pathspec-scoped) so a rename whose old half
        # lies outside '$rcTrimmed' is still seen as one R row; keep both halves of any
        # row touching the removed path (the old half is a staged deletion that would
        # otherwise stay behind in the index).
        $rcStatusLines = @(Invoke-SSH -RemoteCmd "cd $RemoteRoot && git -c core.quotepath=false status --porcelain --untracked-files=all" -Desc 'remove-commit status probe') |
            Where-Object { $_ -and $_.Trim() -ne '' }
        $rcPathList = @()
        foreach ($rcLine in $rcStatusLines) {
            $rcEntry = ConvertFrom-PorcelainLine -Line $rcLine
            $rcHit = (Test-PathCovered -EntryPath $rcEntry.Path -PathList @($rcTrimmed)) -or ($rcEntry.OldPath -and (Test-PathCovered -EntryPath $rcEntry.OldPath -PathList @($rcTrimmed)))
            if (-not $rcHit) { continue }
            if ($rcEntry.Path) { $rcPathList += $rcEntry.Path }
            if ($rcEntry.OldPath) { $rcPathList += $rcEntry.OldPath }
        }
        if ($Paths) { $rcPathList += ($Paths.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }

        # v2.23.0 (SPEC section 4): nothing pending in the working tree is not yet "synced" -- an earlier call may have committed the
        # removal locally and failed (or lost the response of) the push. Check HEAD against origin before answering.
        $rcPushOnly = $false
        if ($rcPathList.Count -eq 0) {
            $rcState = Get-SgbCommitScopeState -RemoteRoot $RemoteRoot -CommitPaths @($rcTrimmed) -ScopeAll $false -DetachedPushBranch ''
            $rcPushOnly = [bool]($rcState.NoChange -and $rcState.Unpushed)
        }
        if ($rcPushOnly) {
            Write-Output "NOTE remove-commit: $RemotePath is already removed in HEAD but the removal is not on upstream -- pushing only (completes an earlier PARTIAL)."
            Invoke-PublishCore -MessageText $rcMsg -PathList @($rcTrimmed) -RemoteRoot $RemoteRoot `
                -Port $Port -SshUser $SshUser -RemoteHost $RemoteHost -SshKeyPath $sshKeyPath `
                -SkipRebase:$SkipRebase -LockToken $lockToken -IgnoreNoise:$IgnoreNoise -AuditLogPath $AuditLogPath `
                -WarnOnPushFailure -PushOnly
            Show-PostCommitReminders
        } elseif ($rcPathList.Count -eq 0) {
            Write-Output "OK remove-commit: no pending changes to commit (idempotent no-op, no commit created)."
            if ($lockToken) { Update-RemoteLockHeartbeat -RemoteRoot $RemoteRoot -Token $lockToken }
            # nothing was committed and nothing is unpushed: never COMPLETED (a removed untracked-only path changed no tracked content)
            $script:SgbState.Noop = $true
        } else {
            Invoke-PublishCore -MessageText $rcMsg -PathList $rcPathList -RemoteRoot $RemoteRoot `
                -Port $Port -SshUser $SshUser -RemoteHost $RemoteHost -SshKeyPath $sshKeyPath `
                -SkipRebase:$SkipRebase -LockToken $lockToken -IgnoreNoise:$IgnoreNoise -AuditLogPath $AuditLogPath `
                -WarnOnPushFailure

            Show-PostCommitReminders
            Show-ProjectGovernanceReminder -TouchedPaths $script:SgbLastCommittedPaths
        }
        Write-SgbResult
    }

    'nas-commit-native' {
        # Branch 3 (nas-side-actions, 2026-10-02): NAS-side native commit,
        # mirrors write-commit's mutex/heartbeat structure but skips the scp
        # phase entirely -- commits whatever is ALREADY dirty in the remote
        # working tree (e.g. left behind by a prior sync step), but ONLY the
        # paths named by -Paths (required; Invoke-PublishCore has no
        # stage-everything fallback any more). No
        # baseline-guard here by design, same rationale
        # as remove-commit: there is no single new "content" being written by
        # THIS call to hash-compare against -- whatever is
        # dirty was already written by an earlier call that already passed
        # its own guards. Runs inside the SAME Enter-RemoteLock hold acquired
        # above (added to $mutatingActions).
        if (-not $BranchName) { throw "-BranchName required. Example: -BranchName master" }
        $ncMsg = Get-CommitMessage  # required up front -- this action always may commit.
        # AC6: scoped like publish -- no -Paths, no commit (there is no "commit whatever is dirty" fallback).
        $ncPathList = @(); if ($Paths) { $ncPathList = @($Paths.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }
        if ($ncPathList.Count -eq 0) { throw "-Paths required: nas-commit-native commits only the named path(s) (comma separated, relative to the repo root); it no longer commits everything that is dirty." }

        $ncStatusLines = @(Invoke-SSH -RemoteCmd "cd $RemoteRoot && git status --porcelain --untracked-files=all" -Desc 'nas-commit-native status probe') |
            Where-Object { $_ -and $_.Trim() -ne '' }
        if ($lockToken) { Update-RemoteLockHeartbeat -RemoteRoot $RemoteRoot -Token $lockToken }

        if ($ncStatusLines.Count -eq 0) {
            Write-Output "OK nas-commit-native: no pending changes to commit (idempotent no-op, no commit created)."
            $script:SgbState.Noop = $true
        } else {
            Invoke-PublishCore -MessageText $ncMsg -PathList $ncPathList -RemoteRoot $RemoteRoot `
                -Port $Port -SshUser $SshUser -RemoteHost $RemoteHost -SshKeyPath $sshKeyPath `
                -SkipRebase:$SkipRebase -LockToken $lockToken -IgnoreNoise:$IgnoreNoise -AuditLogPath $AuditLogPath `
                -WarnOnPushFailure

            Show-PostCommitReminders
            Show-ProjectGovernanceReminder -TouchedPaths $script:SgbLastCommittedPaths
        }
        Write-SgbResult
    }

    'sync-upload-ahead' {
        # Branch 3 (nas-side-actions, 2026-10-02): single-commit NAS-side
        # upload of -FileMapFile entries AND removal of -DeletePaths entries,
        # mirroring push-files' scp-then-stage technique for the upload side
        # (ALL prechecks for every entry complete before any scp begins)
        # plus an --ignore-unmatch removal pass for the delete side (see
        # Phase 4 below), both landing in exactly ONE Invoke-PublishCore
        # call inside the SAME
        # Enter-RemoteLock hold acquired above (added to $mutatingActions).
        if (-not $FileMapFile) { throw "-FileMapFile required. Path to a local JSON file: [ { `"local`": `"C:/tmp/a.md`", `"remote`": `"docs/a.md`" } ]" }
        if (-not (Test-Path $FileMapFile)) { throw "-FileMapFile not found: $FileMapFile" }
        $suaMsg = Get-CommitMessage

        $fmRaw = [System.IO.File]::ReadAllText($FileMapFile, [System.Text.Encoding]::UTF8)
        try {
            $fileMap = $fmRaw | ConvertFrom-Json -ErrorAction Stop
        } catch {
            throw "Refusing sync-upload-ahead: $FileMapFile is not valid JSON (fail-closed). parse error: $($_.Exception.Message)"
        }
        $suaItems = @($fileMap)
        foreach ($it in $suaItems) { if ($it.local) { $it.local = Resolve-LocalPath ([string]$it.local) } }
        foreach ($it in $suaItems) {
            if (-not $it.local)  { throw "Refusing sync-upload-ahead: entry missing 'local' key: $($it | ConvertTo-Json -Compress)" }
            if (-not $it.remote) { throw "Refusing sync-upload-ahead: entry missing 'remote' key: $($it | ConvertTo-Json -Compress)" }
            if (-not (Test-Path $it.local)) { throw "Refusing sync-upload-ahead: local file not found: $($it.local)" }
        }

        $suaDeleteList = @()
        if ($DeletePaths) { $suaDeleteList = @($DeletePaths.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }

        # v2.15.0 opt-in -TempWorktree: publish through a throw-away detached worktree so the NAS main
        # working tree (shared with peers, possibly dirty / behind origin) is never touched.
        # the remote lock and its heartbeat stay on the MAIN $RemoteRoot -- they derive their
        # paths from it and would silently no-op if handed the worktree path.
        $suaRoot = $RemoteRoot; $suaBranch = $null; $suaWt = $null; $suaSha = ''
        try {
        if ($TempWorktree) {
            $suaScope = @($suaItems | ForEach-Object { [string]$_.remote }) + @($suaDeleteList)
            $dirtyRows = @(Invoke-SSH -RemoteCmd "cd $RemoteRoot && git -c core.quotepath=false status --porcelain --untracked-files=all" -Desc 'temp-worktree dirty probe') | Where-Object { $_ -and $_.ToString().Trim() -ne '' }
            $suaOverlap = @()
            foreach ($row in $dirtyRows) {
                $de = ConvertFrom-PorcelainLine -Line $row.ToString()
                if (Test-PathCovered -EntryPath $de.Path -PathList $suaScope) { $suaOverlap += $de.Path }
                elseif ($de.OldPath -and (Test-PathCovered -EntryPath $de.OldPath -PathList $suaScope)) { $suaOverlap += $de.OldPath }
            }
            if ($suaOverlap.Count -gt 0) {
                throw "sync-upload-ahead -TempWorktree refused: the NAS main working tree has uncommitted changes that overlap this upload/delete scope (overlap):`n  $(($suaOverlap | Select-Object -Unique) -join "`n  ")`nNothing was uploaded and the main tree is untouched. Resolve or commit those paths first, or drop -TempWorktree."
            }
            $suaBranch = ([string](@(Invoke-SSH -RemoteCmd "cd $RemoteRoot && git rev-parse --abbrev-ref HEAD" -Desc 'temp-worktree branch') | Select-Object -Last 1)).Trim()
            if (-not $suaBranch -or $suaBranch -eq 'HEAD') { throw "sync-upload-ahead -TempWorktree refused: the NAS main tree is on a detached HEAD, cannot tell which branch to publish to." }
            $suaWt = "/tmp/sgb-wt-" + [guid]::NewGuid().ToString('N').Substring(0, 12)
            $suaRefQ = Get-ShQuote "origin/$suaBranch"
            $suaSetup = "cd $RemoteRoot && git worktree prune && git fetch -q origin $(Get-ShQuote $suaBranch) && git worktree add -q --detach '$suaWt' $suaRefQ"
            try { Invoke-SSH -RemoteCmd $suaSetup -Desc 'temp-worktree create' | Out-Null }
            catch {
                # v2.24.1 (SPEC section 4): probe whether the worktree was already created before running the setup again.
                if ($_.Exception.Message -match 'lock') {
                    $suaExists = "$(Invoke-SSH-Silent -RemoteCmd "test -e '$suaWt/.git' && echo yes; true" -BestEffort)".Trim()
                    if ($suaExists -ne 'yes') { Start-Sleep -Seconds 2; Invoke-SSH -RemoteCmd $suaSetup -Desc 'temp-worktree create (retry)' | Out-Null }
                }
                else { throw }
            }
            $suaRoot = $suaWt
            Write-Output "=== sync-upload-ahead: temp-worktree mode ($suaWt based on origin/$suaBranch; NAS main tree not touched; -SkipRebase has no effect) ==="
            $twLog = if ($AuditLogPath) { $AuditLogPath } else { Join-Path $PSScriptRoot 'publish-tempworktree-audit.log' }
            Add-Content -Path $twLog -Encoding UTF8 -Value "$((Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ'))`t[temp-worktree]`t$env:USERNAME@$env:COMPUTERNAME`tpaths=$($suaScope.Count)`tworktree=$suaWt"
        }

        # Phase 2: baseline-guard precheck over EVERY upload entry -- also
        # zero side effect (pure SSH read via Get-RemoteFileHash). Only after
        # BOTH rounds pass for ALL entries does scp begin.
        # v2.26.0: with -BaseCommit the upload guard below is the only baseline check; the .basehash sidecar is not consulted.
        if (-not $Force -and -not $BaseCommit) {
            foreach ($it in $suaItems) {
                Assert-BaselineAllowsWrite -RemotePath $it.remote -LocalFile $it.local -RemoteRoot $suaRoot
            }
        }

        # v2.22.0: every entry must be based on the upstream copy, in every mode; the force switch does not waive this.
        foreach ($it in $suaItems) {
            Assert-UploadBasedOnUpstream -ActionName 'sync-upload-ahead' -RemotePath $it.remote -LocalFile $it.local -ForceGiven ([bool]$Force)
        }

        Write-Output "=== sync-upload-ahead: prechecks passed for $($suaItems.Count) file(s); starting scp ==="

        # Phase 3: scp uploads. Deletes are layered on AFTER all uploads land
        # (matches push-files' scp-then-stage ordering).
        $suaWritten = @()
        foreach ($it in $suaItems) {
            $fullPath  = "$suaRoot/$($it.remote)"
            $parentDir = ($fullPath -replace '/[^/]+$', '')
            Invoke-SSH -RemoteCmd "mkdir -p '$parentDir'" -Desc "mkdir -p $parentDir" | Out-Null

            $prevEAP = $ErrorActionPreference
            $ErrorActionPreference = 'Continue'
            try {
                & scp -o LogLevel=ERROR -P $Port -i $sshKeyPath $it.local "${SshUser}@${RemoteHost}:${fullPath}"
                $scpCode = $LASTEXITCODE
            } finally { $ErrorActionPreference = $prevEAP }
            if ($scpCode -ne 0) {
                throw "Race detected mid-batch: SCP upload failed (exit $scpCode) for $($it.local) -> $fullPath, AFTER both zero-side-effect prechecks passed for all entries. Batch aborted; $(if ($suaWt) { 'temp-worktree mode: the throw-away worktree is removed and the NAS main tree was never written' } else { 'files already scp''d earlier in this batch are NOT rolled back -- inspect remote state manually' }). Already written: $($suaWritten -join ', ')"
            }
            if ($lockToken) { Update-RemoteLockHeartbeat -RemoteRoot $RemoteRoot -Token $lockToken }

            $newHash = Get-LocalFileHash -FullPath $it.local
            if ($newHash) { Set-Content -Path "$($it.local).basehash" -Value $newHash -Encoding ASCII -NoNewline }
            $suaWritten += $it.remote
            Add-SgbSideEffect "uploaded $($it.remote)"
            Write-Output "OK upload: $($it.remote) (from $($it.local))"
        }

        # Phase 4: delete side -- git rm each -DeletePaths entry from the
        # remote working tree. --ignore-unmatch keeps this idempotent-safe
        # (no separate existence check needed, same convention as
        # remove-commit's idempotent-no-op for an already-absent path).
        if ($suaDeleteList.Count -gt 0) {
            $suaDeleteArgs = ($suaDeleteList | ForEach-Object { Get-ShQuote $_ }) -join ' '
            Invoke-SSH -RemoteCmd "cd $suaRoot && git rm -r --ignore-unmatch -- $suaDeleteArgs" -Desc 'sync-upload-ahead git rm' | Out-Null
            if ($lockToken) { Update-RemoteLockHeartbeat -RemoteRoot $RemoteRoot -Token $lockToken }
            foreach ($d in $suaDeleteList) { Write-Output "OK delete: $d" }
        }

        # Single combined commit covering BOTH uploads and deletes.
        $suaScopeTargets = @($suaWritten) + @($suaDeleteList)

        Invoke-PublishCore -MessageText $suaMsg -PathList $suaScopeTargets -RemoteRoot $suaRoot -LockRoot $RemoteRoot -DetachedPushBranch $suaBranch `
            -Port $Port -SshUser $SshUser -RemoteHost $RemoteHost -SshKeyPath $sshKeyPath `
            -SkipRebase:$SkipRebase -LockToken $lockToken -IgnoreNoise:$IgnoreNoise -AuditLogPath $AuditLogPath `
            -WarnOnPushFailure -AllowUnknownPaths
        # v2.23.0: the commit that holds the published blobs; read only after the publish returned (a publish that threw never gets here).
        $suaSha = ([string](Invoke-SSH-Silent -RemoteCmd "cd $suaRoot && git rev-parse HEAD" -ZeroExpected)).Trim()
        } finally {
            if ($suaWt) { Invoke-SSH-Silent -RemoteCmd "cd $RemoteRoot && (git worktree remove --force '$suaWt' >/dev/null 2>&1; rm -rf '$suaWt'; git worktree prune)" -BestEffort | Out-Null }
        }

        # v2.23.0: an uncommitted copy of a published file would keep the local clone DIRTY. Revert it only when its blob equals the published
        # blob (read from the published commit in the NAS repo, never from the local file); a different copy is only printed.
        if ($suaSha -match '^[0-9a-f]{40}$') {
            Restore-PublishedLocalCopies -Entries $suaItems -GetPublishedBlob { param($p) ([string](Invoke-SSH-Silent -RemoteCmd "cd $RemoteRoot && git rev-parse ${suaSha}:$(Get-ShQuote $p)" -BestEffort)).Trim() }
        } else { Write-Output 'NOTE: published commit sha unknown; local copies were not restored' }

        Show-PostCommitReminders
        Show-ProjectGovernanceReminder -TouchedPaths $script:SgbLastCommittedPaths
        Write-SgbResult
    }

    'list' {
        # List entries under RemoteRoot/RemotePath (defaults to RemoteRoot itself).
        # -1 = one per line; --file-type appends '/' to directories so callers can distinguish.
        $target = if ($RemotePath) { "$RemoteRoot/$RemotePath" } else { $RemoteRoot }
        Invoke-SSH -RemoteCmd "ls -1 --file-type '$target' 2>/dev/null || (echo 'NOT_FOUND: $target' 1>&2 && exit 1)" -Desc "list $target"
    }

    'remove' {
        if (-not $RemotePath) { throw "-RemotePath required. Example: -RemotePath old-dir/" }
        if ($RemotePath -match '\.\.') { throw "-RemotePath must not contain '..': $RemotePath" }
        $trimmed = $RemotePath.Trim('/')
        if (-not $trimmed) { throw "-RemotePath must not be empty or root ('.' / '/') -- refusing to remove RemoteRoot itself." }

        $fullPath = "$RemoteRoot/$trimmed"
        $exists = Invoke-SSH-Silent -RemoteCmd "test -e '$fullPath' && echo yes || echo no" -ZeroExpected
        if ($exists -ne 'yes') {
            Write-Output "OK remove: $RemotePath (already absent on remote, nothing to do)"
            $script:SgbState.Noop = $true
        } else {
            Invoke-SSH -RemoteCmd "rm -rf '$fullPath'" -Desc "remove $RemotePath" | Out-Null
            Remove-EmptyParentDirs -RemoteRoot $RemoteRoot -FullPath $fullPath
            if ($lockToken) { Update-RemoteLockHeartbeat -RemoteRoot $RemoteRoot -Token $lockToken }
            Write-Output "OK remove: $RemotePath"
            Add-SgbSideEffect "removed $trimmed from the NAS working tree (not committed)"
        }
        Write-Output ""
        Write-Output "Path removed from remote working tree. To commit the deletion, run:"
        Write-Output "  synology-git-backend.ps1 -Action publish -Message '<description>' -Paths '$trimmed' <identity params>"
        Write-SgbResult
    }

    'move' {
        # v2.8.0: git mv wrapper, moves the path with git mv (same
        # contract as 'write': not a
        # per-file baseline concern). Fixes the 2026-08-26 footgun (git mv failing
        # because the destination's parent dir didn't exist yet) by doing
        # mkdir -p <dest-parent> then git mv in a single SSH round trip.
        if (-not $RemotePath) { throw "-RemotePath required (source). Example: -RemotePath old-dir/" }
        if (-not $To)         { throw "-To required (destination). Example: -To new-dir/" }
        if ($RemotePath -match '\.\.') { throw "-RemotePath must not contain '..': $RemotePath" }
        if ($To -match '\.\.')         { throw "-To must not contain '..': $To" }
        $trimmedFrom = $RemotePath.Trim('/')
        $trimmedTo   = $To.Trim('/')
        if (-not $trimmedFrom) { throw "-RemotePath must not be empty or root." }
        if (-not $trimmedTo)   { throw "-To must not be empty or root." }

        $fullFrom = "$RemoteRoot/$trimmedFrom"
        $fullTo   = "$RemoteRoot/$trimmedTo"
        $existsFrom = Invoke-SSH-Silent -RemoteCmd "test -e '$fullFrom' && echo yes || echo no" -ZeroExpected
        if ($existsFrom -ne 'yes') { throw "Refusing move: source does not exist on remote: $fullFrom" }
        if (-not $Force) {
            $existsTo = Invoke-SSH-Silent -RemoteCmd "test -e '$fullTo' && echo yes || echo no" -ZeroExpected
            if ($existsTo -eq 'yes') { throw "Refusing move: destination already exists on remote: $fullTo (pass -Force to overwrite)" }
        }

        $parentTo = ($fullTo -replace '/[^/]+$', '')
        Invoke-SSH -RemoteCmd "cd $RemoteRoot && mkdir -p '$parentTo' && git mv '$trimmedFrom' '$trimmedTo'" -Desc "move $trimmedFrom -> $trimmedTo" | Out-Null
        if ($lockToken) { Update-RemoteLockHeartbeat -RemoteRoot $RemoteRoot -Token $lockToken }

        Write-Output "OK move: $trimmedFrom -> $trimmedTo"
        Write-Output ""
        Write-Output "Move staged (git mv) on remote working tree but NOT committed. To publish, run:"
        Write-Output "  synology-git-backend.ps1 -Action publish -Message '<description>' -Paths '$trimmedFrom,$trimmedTo' <identity params>"
        Add-SgbSideEffect "moved $trimmedFrom to $trimmedTo in the NAS working tree (staged, not committed)"
        Write-SgbResult
    }

    'archive-plan' {
        # v2.4.0: one-shot archive of a plan file (or evidence dir) to
        # 08-archive/plans/<basename>-archived-<YYYYMMDD>.tar.gz. Consolidates
        # the /close intent 4 default flow (tar + upload + local-delete) into a
        # single verb so the caller does not spend tokens rediscovering it.
        #
        # Design: does NOT auto-publish (same convention as 'write' / 'remove').
        # Caller decides when to commit; usually /close batches with other
        # intent-3 pushes into a single commit.

        if (-not $LocalFile) { throw "-LocalFile required. Path to local plan file or evidence dir." }
        if (-not (Test-Path $LocalFile)) { throw (Get-LocalFileNotFoundMessage $LocalFile) }

        $item = Get-Item -LiteralPath $LocalFile
        $isDir = $item.PSIsContainer
        if ($isDir) {
            $basename  = $item.Name
            $sourceDir = $item.Parent.FullName
            $sourceName = $item.Name
        } else {
            $basename  = $item.BaseName
            $sourceDir = $item.Directory.FullName
            $sourceName = $item.Name
        }

        $today       = Get-Date -Format 'yyyyMMdd'
        $archiveName = "$basename-archived-$today.tar.gz"
        $remotePath  = "08-archive/plans/$archiveName"
        $fullRemote  = "$RemoteRoot/$remotePath"

        # Refuse if same-day archive of same basename already exists (unless -Force).
        if (-not $Force) {
            $existingHash = Get-RemoteFileHash -RemoteFullPath $fullRemote
            if ($existingHash) {
                throw @"
Refusing to archive: $remotePath already exists on remote.
  remote sha256: $existingHash
Same basename + same day collision. Either rename -LocalFile before archiving,
or pass -Force to overwrite (unusual -- usually means an earlier archive attempt
of the same source was already committed).
"@
            }
        }

        # Build tarball in a temp path.
        $procId       = [System.Diagnostics.Process]::GetCurrentProcess().Id
        $tempArchive  = Join-Path $env:TEMP "sgb-archive-plan-$procId-$archiveName"
        try {
            $prevEAP = $ErrorActionPreference
            $ErrorActionPreference = 'Continue'
            try {
                # --force-local: GNU tar (as shipped with Git for Windows, which often
                # shadows the Windows-native bsdtar on PATH) otherwise misparses a Windows
                # drive-letter path like C:\... as a remote host:path spec and fails with
                # "Cannot connect to C: resolve failed".
                & tar --force-local -czf $tempArchive -C $sourceDir $sourceName
                $tarCode = $LASTEXITCODE
            } finally { $ErrorActionPreference = $prevEAP }
            if ($tarCode -ne 0) { throw "tar failed (exit $tarCode) packing $LocalFile" }

            # Ensure remote parent exists.
            $parentDir = ($fullRemote -replace '/[^/]+$', '')
            Invoke-SSH -RemoteCmd "mkdir -p '$parentDir'" -Desc "mkdir -p $parentDir" | Out-Null

            # SCP upload.
            # v2.22.0: the archive must not replace an upstream copy it was not based on; the force switch does not waive this.
            Assert-UploadBasedOnUpstream -ActionName 'archive-plan' -RemotePath $remotePath -LocalFile $tempArchive -ForceGiven ([bool]$Force)
            $prevEAP = $ErrorActionPreference
            $ErrorActionPreference = 'Continue'
            try {
                & scp -o LogLevel=ERROR -P $Port -i $sshKeyPath $tempArchive "${SshUser}@${RemoteHost}:${fullRemote}"
                $scpCode = $LASTEXITCODE
            } finally { $ErrorActionPreference = $prevEAP }
            if ($scpCode -ne 0) { throw "SCP upload failed (exit $scpCode): $tempArchive -> $fullRemote" }
            if ($lockToken) { Update-RemoteLockHeartbeat -RemoteRoot $RemoteRoot -Token $lockToken }
        } finally {
            if (Test-Path $tempArchive) { Remove-Item -LiteralPath $tempArchive -Force -ErrorAction SilentlyContinue }
        }

        # Delete local source + sidecar. Directory removal is recursive.
        Remove-Item -LiteralPath $LocalFile -Recurse -Force
        $sidecar = "$LocalFile.basehash"
        if (Test-Path $sidecar) { Remove-Item -LiteralPath $sidecar -Force }

        Write-Output "OK archive-plan: $LocalFile -> $remotePath. Local deleted."
        Write-Output ""
        Write-Output "Archive staged on remote but NOT yet committed. Publish with:"
        Write-Output "  synology-git-backend.ps1 -Action publish -MessageFile <msg> -Paths '$remotePath' <identity params>"
        Add-SgbSideEffect "uploaded $remotePath to the NAS working tree (not committed)"
        Add-SgbSideEffect "deleted local $LocalFile after archiving"
        Write-SgbResult
    }

    'revert-and-sync' {
        # v2.5.0: revert the top N remote commits linearly, push forward-only,
        # then refresh every local governed file that the revert touched so their
        # .basehash sidecars align with the new remote HEAD. Consolidates the
        # multi-step "git revert on remote + push + local re-read for each file
        # + basehash refresh" flow into one verb.
        #
        # Refuses:
        #   - -Count missing or <= 0
        #   - any of the top N commits is a merge commit (this verb is linear-only)
        # Skips local overwrite (with warning) for any file that has uncommitted
        # local edits (sidecar hash != current on-disk hash).

        if (-not $Count -or $Count -le 0) { throw "-Count required and must be >= 1." }

        # Enumerate the top N commit SHAs (newest first).
        $shaListRaw = Invoke-SSH -RemoteCmd "cd $RemoteRoot && git log --format='%H' -$Count HEAD" -Desc "git log -$Count"
        $shas = @($shaListRaw) | Where-Object { $_ -and $_.Trim().Length -eq 40 }
        if ($shas.Count -lt $Count) {
            throw "History too shallow: requested $Count commits but only $($shas.Count) available."
        }

        # Reject if any of the top N commits is a merge.
        $mergeRaw = Invoke-SSH -RemoteCmd "cd $RemoteRoot && git log --merges --format='%H' -$Count HEAD" -Desc "detect merges"
        $merges = @($mergeRaw) | Where-Object { $_ -and $_.Trim().Length -eq 40 }
        if ($merges.Count -gt 0) {
            throw "Refusing revert-and-sync: top $Count commits contain merge commit(s): $($merges -join ', '). Resolve manually."
        }

        # v2.24.1 (SPEC section 4, gate sgb-6): query the state BEFORE reverting. When every one of the top N commits is itself a
        # revert commit (its message says 'This reverts commit <sha>') the revert this call asks for already exists -- a retry after a
        # lost response -- so it is never reverted again (that would re-apply the reverted work). Already on upstream: ALREADY_SYNCED;
        # committed on the NAS tree but not pushed: push only.
        $touchedSet = New-Object 'System.Collections.Generic.HashSet[string]'
        $rvStop = $false
        $rvDone = $true
        foreach ($sha in $shas) {
            $rvHit = "$(Invoke-SSH-Silent -RemoteCmd "cd $RemoteRoot && git show -s --format=%B $sha | grep -cE '^This reverts commit [0-9a-f]{40}' || true" -BestEffort)".Trim()
            if ($rvHit -notmatch '^[1-9]') { $rvDone = $false; break }
        }
        $rvBranch = ([string](Invoke-SSH-Silent -RemoteCmd "cd $RemoteRoot && git symbolic-ref --short -q HEAD" -BestEffort)).Trim()
        if ($rvDone) {
            if (-not $rvBranch) { throw "Refusing revert-and-sync: the NAS main tree is on a detached HEAD, cannot tell whether the existing revert is on upstream." }
            Write-Output "=== state check: the top $Count commit(s) already are revert commit(s); not reverting again ==="
            Invoke-SSH -RemoteCmd "cd $RemoteRoot && git fetch -q $UpstreamRemote $(Get-ShQuote $rvBranch)" -Desc 'fetch upstream (state check)' | Out-Null
            $rvAhead = "$(Invoke-SSH -RemoteCmd "cd $RemoteRoot && git rev-list --count $UpstreamRemote/$(Get-ShQuote $rvBranch)..HEAD" -Desc 'ahead count (state check)')".Trim()
            if ($rvAhead -eq '0') {
                $script:SgbState.Noop = $true
                $script:SgbState.Branch = $rvBranch
                $script:SgbState.Commit = ([string](Invoke-SSH-Silent -RemoteCmd "cd $RemoteRoot && git rev-parse HEAD" -BestEffort)).Trim()
                Write-Output "OK revert-and-sync: already reverted and on $UpstreamRemote/$rvBranch; nothing changed."
                $rvStop = $true
            }
            else { Write-Output "=== the revert is committed but $rvAhead commit(s) are not on $UpstreamRemote/$rvBranch; push only ===" }
        }
        if ($rvStop) { Write-SgbResult }
        else {

        if (-not $rvDone) {
        Write-Output "=== commits to revert (newest first) ==="
        $shas | ForEach-Object { Write-Output $_ }

        # Collect the set of touched paths BEFORE reverting (union across all N commits).
        foreach ($sha in $shas) {
            $filesRaw = Invoke-SSH -RemoteCmd "cd $RemoteRoot && git show --name-only --pretty= $sha" -Desc "files in $sha"
            foreach ($f in @($filesRaw)) {
                $ft = $f.Trim()
                if ($ft) { [void]$touchedSet.Add($ft) }
            }
        }

        Write-Output ""
        Write-Output "=== git revert (newest first) ==="
        foreach ($sha in $shas) {
            Invoke-SSH -RemoteCmd "cd $RemoteRoot && git revert --no-edit $sha" -Desc "revert $sha"
            if ($lockToken) { Update-RemoteLockHeartbeat -RemoteRoot $RemoteRoot -Token $lockToken }
        }

        }

        Write-Output ""
        Write-Output "=== git push origin (forward-only) ==="
        # SPEC 4/6: a rejected push after the revert commit exists is the second hop failing -> PARTIAL (the commit is kept), never a
        # FAILED that invites a blind re-run; the retry finds the revert already committed and only pushes.
        $rvPushed = $true
        try {
            Invoke-SSH -RemoteCmd "cd $RemoteRoot && git push origin" -Desc 'push origin' | Out-Null
            if ($lockToken) { Update-RemoteLockHeartbeat -RemoteRoot $RemoteRoot -Token $lockToken }
        } catch {
            $rvPushed = $false
            Write-Output "WARNING: push origin failed -- the revert commit is kept on the NAS tree and is NOT on upstream: $($_.Exception.Message)"
        }
        if (-not $rvPushed) {
            Add-SgbSideEffect "revert commit(s) kept on the NAS tree; push to origin failed"
            Set-SgbPushState -TreeRoot $RemoteRoot -Branch $rvBranch -Pushed $false
            Write-SgbResult
        } else {

        Show-ProjectGovernanceReminder -TouchedPaths @($touchedSet)

        # Refresh local sidecars for governed files that were reverted.
        Write-Output ""
        Write-Output "=== local sidecar refresh ==="
        $refreshed = @()
        $skipped = @()
        foreach ($remoteRel in $touchedSet) {
            # Governed files carry a .basehash sidecar under their canonical local dir.
            # We do NOT know the local path here from the remote path alone -- caller must
            # keep their tools mapping consistent. Best-effort: look under known local
            # tool/asset roots via convention. For this contract we simply announce which
            # remote paths were touched and let the caller re-read as needed.
            $skipped += "$remoteRel (local path unknown from remote path; re-read manually if governed)"
        }
        foreach ($p in $refreshed) { Write-Output "OK refreshed: $p" }
        foreach ($s in $skipped)   { Write-Output "SKIP: $s" }

        Write-Output ""
        Write-Output "OK revert-and-sync: $($shas.Count) commit(s) $(if ($rvDone) { 'already reverted; pushed' } else { 'reverted' }); touched paths listed above."
        Write-Output "Manually re-read any governed files with -Action read to sync their sidecars."
        Add-SgbSideEffect "$(if ($rvDone) { 'pushed the existing revert of' } else { 'reverted' }) $($shas.Count) commit(s) and pushed to origin"
        Set-SgbPushState -TreeRoot $RemoteRoot -Branch $rvBranch -Pushed $true
        Write-SgbResult
        }
        }
    }

    'publish' {
        # Contract action for 'commit the pending write batch'. Git implementation:
        # commit + optional rebase + push. Message required via -Message (raw string)
        # or -MessageFile (path). Core logic lives in Invoke-PublishCore (v2.7.0+,
        # extracted so 'push-files' can reuse it without recursing into this script).
        $msg = Get-CommitMessage
        $pathList = @()
        if ($Paths) { $pathList = $Paths.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ } }

        Invoke-PublishCore -MessageText $msg -PathList $pathList -RemoteRoot $RemoteRoot `
            -Port $Port -SshUser $SshUser -RemoteHost $RemoteHost -SshKeyPath $sshKeyPath `
            -SkipRebase:$SkipRebase -LockToken $lockToken -IgnoreNoise:$IgnoreNoise -AuditLogPath $AuditLogPath

        Show-PostCommitReminders
        Show-ProjectGovernanceReminder -TouchedPaths $script:SgbLastCommittedPaths
        Write-SgbResult
    }

    'push-files' {
        # v2.7.0: multi-file batch upload in a single mutex-held operation. See
        # header doc comment "push-files" for the full contract. FileMapFile is
        # a local JSON file: an array of { "local": <path>, "remote": <path> }.
        if (-not $FileMapFile) { throw "-FileMapFile required. Path to a local JSON file: [ { `"local`": `"C:/tmp/a.md`", `"remote`": `"docs/a.md`" } ]" }
        if (-not (Test-Path $FileMapFile)) { throw "-FileMapFile not found: $FileMapFile" }

        $fmRaw = [System.IO.File]::ReadAllText($FileMapFile, [System.Text.Encoding]::UTF8)
        try {
            $fileMap = $fmRaw | ConvertFrom-Json -ErrorAction Stop
        } catch {
            throw @"
Refusing push-files: $FileMapFile is not valid JSON (fail-closed).
  parse error: $($_.Exception.Message)
Path values must be legal JSON strings -- use forward slashes ('/') or escaped
backslashes ('\\\\'); a raw single backslash (e.g. "C:\path\file.md") is not a
legal JSON string escape and will fail to parse.
Example: [ { "local": "C:/tmp/a.md", "remote": "docs/a.md" } ]
"@
        }

        $items = @($fileMap)
        foreach ($it in $items) { if ($it.local) { $it.local = Resolve-LocalPath ([string]$it.local) } }
        if ($items.Count -eq 0) { throw "Refusing push-files: $FileMapFile parsed to zero entries." }
        foreach ($it in $items) {
            if (-not $it.local)  { throw "Refusing push-files: entry missing 'local' key: $($it | ConvertTo-Json -Compress)" }
            if (-not $it.remote) { throw "Refusing push-files: entry missing 'remote' key: $($it | ConvertTo-Json -Compress)" }
            if (-not (Test-Path $it.local)) { throw "Refusing push-files: local file not found: $($it.local)" }
        }

        # Phase 2: baseline-guard precheck over EVERY entry -- also zero side
        # effect (pure SSH read via Get-RemoteFileHash, same logic as -Action
        # write). Only after BOTH rounds pass for ALL entries does scp begin.
        # v2.26.0: with -BaseCommit the upload guard below is the only baseline check; the .basehash sidecar is not consulted.
        if (-not $Force -and -not $BaseCommit) {
            foreach ($it in $items) {
                Assert-BaselineAllowsWrite -RemotePath $it.remote -LocalFile $it.local -RemoteRoot $RemoteRoot
            }
        }

        # v2.22.0: every entry must be based on the upstream copy; the force switch does not waive this.
        foreach ($it in $items) {
            Assert-UploadBasedOnUpstream -ActionName 'push-files' -RemotePath $it.remote -LocalFile $it.local -ForceGiven ([bool]$Force)
        }

        Write-Output "=== push-files: prechecks passed for $($items.Count) file(s); starting scp ==="

        $writtenPaths = @()
        foreach ($it in $items) {
            $fullPath  = "$RemoteRoot/$($it.remote)"
            $parentDir = ($fullPath -replace '/[^/]+$', '')
            Invoke-SSH -RemoteCmd "mkdir -p '$parentDir'" -Desc "mkdir -p $parentDir" | Out-Null

            $prevEAP = $ErrorActionPreference
            $ErrorActionPreference = 'Continue'
            try {
                & scp -o LogLevel=ERROR -P $Port -i $sshKeyPath $it.local "${SshUser}@${RemoteHost}:${fullPath}"
                $scpCode = $LASTEXITCODE
            } finally { $ErrorActionPreference = $prevEAP }
            if ($scpCode -ne 0) {
                throw "Race detected mid-batch: SCP upload failed (exit $scpCode) for $($it.local) -> $fullPath, AFTER both zero-side-effect prechecks passed for all entries. This should be extremely rare (prechecks already excluded known failure sources). Batch aborted; files already scp'd earlier in this batch are NOT rolled back -- inspect remote state manually. Already written: $($writtenPaths -join ', ')"
            }
            if ($lockToken) { Update-RemoteLockHeartbeat -RemoteRoot $RemoteRoot -Token $lockToken }

            $newHash = Get-LocalFileHash -FullPath $it.local
            if ($newHash) { Set-Content -Path "$($it.local).basehash" -Value $newHash -Encoding ASCII -NoNewline }
            $writtenPaths += $it.remote
            Add-SgbSideEffect "uploaded $($it.remote)"
            Write-Output "OK write: $($it.remote) (from $($it.local))"
        }

        if ($Message) {
            Write-Output ""
            Invoke-PublishCore -MessageText $Message -PathList $writtenPaths -RemoteRoot $RemoteRoot `
                -Port $Port -SshUser $SshUser -RemoteHost $RemoteHost -SshKeyPath $sshKeyPath `
                -SkipRebase:$SkipRebase -LockToken $lockToken -IgnoreNoise:$IgnoreNoise -AuditLogPath $AuditLogPath
            Show-PostCommitReminders
            Show-ProjectGovernanceReminder -TouchedPaths $script:SgbLastCommittedPaths
        } else {
            Write-Output ""
            Write-Output "push-files: $($writtenPaths.Count) file(s) written to remote repo, not yet committed."
            Write-Output "To publish (commit + push), run:"
            Write-Output "  synology-git-backend.ps1 -Action publish -Message '<description>' -Paths '$($writtenPaths -join ',')' <identity params>"
        }
        Write-SgbResult
    }

    'verify-published' {
        # v2.9.0: this repo is a TWO-HOP mirror (dev machine -> jenkins host -> true upstream); proving hop 1 is not
        # proving hop 2. v2.21.0 (Upstream baseline rule): judged against the fetched UPSTREAM tip. The NAS main tree
        # lags upstream after a sync-upload-ahead -TempWorktree publish, so comparing its HEAD with upstream wrongly
        # reported a published commit as unpublished. Now: fetch upstream, then check the commit (-Commit <sha>, default
        # the main tree's HEAD) is in it. A failure names exactly one cause: NOT PUSHED TO UPSTREAM / MAIN TREE LAGS UPSTREAM.
        $vp = Test-CommitPublished -RunGit (New-RemoteGitRunner) -Remote $UpstreamRemote -Branch $BranchName -Commit $Commit
        # Contract AC9 / SPEC 8.5: the verdict is "the commit is an ancestor of upstream's tip", confirmed here as well, so a later
        # upstream advance never reads as failure and an unpublished commit never reads as OK. Anything but exit 0 fails closed.
        if ($vp.Ok) {
            $vpAnc = & (New-RemoteGitRunner) @('merge-base', '--is-ancestor', $vp.Target, $vp.Tip)
            if ($vpAnc.Code -ne 0) { throw "verify-published FAILED: NOT PUSHED TO UPSTREAM: git merge-base --is-ancestor $($vp.Target) $($vp.Tip) returned $($vpAnc.Code)." }
        }
        Write-Output "main tree (jenkins host) HEAD:  $($vp.MainHead)"
        Write-Output "upstream ($UpstreamRemote) tip:  $($vp.Tip)"
        if (-not $vp.Ok) { throw $vp.Message }
        Write-Output $vp.Message
    }

    'fetch-upstream-ref' {
        # v2.21.0: local-only. Fetches the upstream tip into the private ref refs/sgb/upstream/<remote>/<branch> of
        # -LocalRepo (default: current directory) so a lagging clone can read published content without touching its
        # working files, index, HEAD or branches. -Commit <sha> also checks that commit is in the fetched history.
        # -DryRun prints the plan and changes nothing. Holds no remote lock (nothing remote is mutated).
        $frRepo = if ($LocalRepo) { Resolve-LocalPath $LocalRepo } else { (Get-Location).Path }
        # v2.25.0: when the clone's origin IS the NAS main tree, the fetched tip is only hop 1 and can lag the real upstream; the real
        # tip is read on the NAS side (New-RemoteGitRunner) and compared, a lagging main tree is reported as MAIN TREE LAGS UPSTREAM.
        $frArgs = @{}
        if ($script:SgbNasCapable -and -not $DryRun) {
            $frOrigin = (& git -C $frRepo remote get-url $UpstreamRemote 2>$null)
            if ($LASTEXITCODE -eq 0 -and (Test-OriginIsNasMainTree -Url "$frOrigin".Trim() -RemoteHost $RemoteHost -Port $Port -RemoteRoot $RemoteRoot)) { $frArgs['GetNasRunGit'] = (New-RemoteGitRunner) }
        }
        Write-Output (Invoke-FetchUpstreamRef -Repo $frRepo -Remote $UpstreamRemote -Branch $BranchName -Commit $Commit -DryRun:$DryRun @frArgs)
        Add-SgbSideEffect "fetched $UpstreamRemote/$BranchName into the private ref refs/sgb of $frRepo"
        $script:SgbState.Branch = $BranchName
        Write-SgbResult
    }

    'rebase-continue' {
        # v2.18.0: finish a rebase left in progress on the NAS main tree (e.g. a publish pull --rebase that
        # stopped on a conflict) after the conflicted files were resolved with write. Without it an agent
        # could only ask the user to allow native ssh. Guarded: -Paths must equal the unmerged set exactly and
        # no conflict markers may remain. Push is by branch name; when upstream moved while the tree was stuck
        # (push rejected) it integrates once with the same pull step as publish, then pushes again. Rerun with
        # no rebase in progress but unpushed commits (a previous push failed) goes straight to the push step.
        # Holds the lock.
        if (-not $BranchName) { throw '-BranchName required for rebase-continue. Example: -BranchName master' }
        $rcProbe = 'cd ''' + $RemoteRoot + ''' && for d in rebase-merge rebase-apply; do test -d "$(git rev-parse --git-path $d)" && echo yes; done; true'
        function Get-RcUnmerged { @(Invoke-SSH-Silent -RemoteCmd "cd '$RemoteRoot' && git diff --name-only --diff-filter=U" -ZeroExpected) | Where-Object { $_ } }
        function Invoke-RcRaw([string]$Cmd) {
            $prevEAP = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
            try {
                $o = & ssh -o LogLevel=ERROR -p $Port -i $sshKeyPath "${SshUser}@${RemoteHost}" $Cmd 2>&1
                $c = $LASTEXITCODE
            } finally { $ErrorActionPreference = $prevEAP }
            $o | ForEach-Object { Write-Host "$_" }
            return $c
        }
        $rcNoop = $false
        if ((Invoke-SSH -RemoteCmd $rcProbe -Desc 'rebase-in-progress probe') -match 'yes') {
            if (-not $Paths) { throw "-Paths required: the comma-separated unmerged paths you resolved (see 'git status' UU lines)." }
            $rcWant = @($Paths.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ } | Sort-Object -Unique)
            $rcHave = @(Invoke-SSH -RemoteCmd "cd '$RemoteRoot' && git diff --name-only --diff-filter=U" -Desc 'unmerged list' |
                Where-Object { $_ -and $_.Trim() -ne '' } | ForEach-Object { $_.Trim() } | Sort-Object -Unique)
            if (($rcWant -join "`n") -ne ($rcHave -join "`n")) {
                throw "rebase-continue: -Paths must equal the unmerged set exactly. Unmerged: [$($rcHave -join ', ')]; -Paths: [$($rcWant -join ', ')]."
            }
            foreach ($p in $rcWant) {
                $hit = Invoke-SSH-Silent -RemoteCmd ("cd '$RemoteRoot' && grep -nE '^(<<<<<<<|>>>>>>>)( |$)' -- '" + $p + "'")
                if ($hit) { throw "rebase-continue: conflict markers remain in $p (resolve with write first):`n$hit" }
            }
            if ($lockToken) { Update-RemoteLockHeartbeat -RemoteRoot $RemoteRoot -Token $lockToken }
            $rcQuoted = ($rcWant | ForEach-Object { "'$_'" }) -join ' '
            Write-Output "=== git add -- $($rcWant -join ' ') ; git rebase --continue ==="
            $rcCode = Invoke-RcRaw "cd '$RemoteRoot' && git add -- $rcQuoted && GIT_EDITOR=true git rebase --continue"
            if ($rcCode -ne 0) {
                throw "rebase-continue: git rebase --continue stopped (exit $rcCode). New unmerged paths: [$((Get-RcUnmerged) -join ', ')]. Resolve them with write, then run rebase-continue again with those -Paths."
            }
            if ((Invoke-SSH -RemoteCmd $rcProbe -Desc 'rebase-done probe') -match 'yes') {
                throw 'rebase-continue: rebase is still in progress after --continue; inspect with status.'
            }
        } else {
            Invoke-SSH -RemoteCmd "cd '$RemoteRoot' && git fetch -q $UpstreamRemote $BranchName" -Desc 'fetch for ahead count' | Out-Null
            $rcAhead = "$(Invoke-SSH -RemoteCmd "cd '$RemoteRoot' && git rev-list --count $UpstreamRemote/$BranchName..HEAD" -Desc 'ahead count')".Trim()
            # v2.24.1 (SPEC section 4): no rebase to finish and nothing unpushed = the state this call asks for already holds
            # (a retry after the earlier run finished and pushed); report ALREADY_SYNCED instead of a refusal.
            if ($rcAhead -eq '0') { $rcNoop = $true; Write-Output "rebase-continue: no rebase in progress in $RemoteRoot and no unpushed commits; already finished and on $UpstreamRemote/$BranchName." }
            else { Write-Output "No rebase in progress; $rcAhead unpushed commit(s) -> push step." }
        }
        if ($rcNoop) {
            $script:SgbState.Noop = $true
            $script:SgbState.Branch = $BranchName
            $script:SgbState.Commit = ([string](Invoke-SSH-Silent -RemoteCmd "cd '$RemoteRoot' && git rev-parse HEAD" -BestEffort)).Trim()
            Write-SgbResult
        } else {
        if ($lockToken) { Update-RemoteLockHeartbeat -RemoteRoot $RemoteRoot -Token $lockToken }
        Write-Output "=== git push $UpstreamRemote $BranchName ==="
        if ((Invoke-RcRaw "cd '$RemoteRoot' && git push $UpstreamRemote $BranchName") -ne 0) {
            Write-Output "Push rejected; checking whether HEAD is already on $UpstreamRemote/$BranchName (a lost response) before integrating."
            $rcLanded = Invoke-RcRaw "cd '$RemoteRoot' && git fetch -q $UpstreamRemote $BranchName && git merge-base --is-ancestor HEAD $UpstreamRemote/$BranchName"
            if ($rcLanded -eq 0) {
                Write-Output "HEAD is already an ancestor of ${UpstreamRemote}/${BranchName} (earlier push landed); no second push."
            } else {
            Write-Output "=== git pull --rebase $UpstreamRemote $BranchName ==="
            if ((Invoke-RcRaw "cd '$RemoteRoot' && git pull --rebase $UpstreamRemote $BranchName") -ne 0) {
                $rcNew = Get-RcUnmerged
                if ($rcNew) { throw "rebase-continue: integrating upstream stopped on a conflict. Unmerged: [$($rcNew -join ', ')]. Resolve them with write, then run rebase-continue again with those -Paths." }
                throw 'rebase-continue: integrating upstream failed (see output above); inspect with status.'
            }
            if ($lockToken) { Update-RemoteLockHeartbeat -RemoteRoot $RemoteRoot -Token $lockToken }
            Write-Output "=== git push $UpstreamRemote $BranchName ==="
            Invoke-SSH -RemoteCmd "cd '$RemoteRoot' && git push $UpstreamRemote $BranchName" -Desc 'push after rebase-continue'
            }
        }
        Write-Output "OK rebase-continue: rebase finished and pushed. Confirm with -Action verify-published."
        Add-SgbSideEffect "rebase continued and pushed $BranchName to $UpstreamRemote"
        Set-SgbPushState -TreeRoot $RemoteRoot -Branch $BranchName -Pushed $true
        Write-SgbResult
        }
    }

    'merge-ff' {
        # v2.19.0: fast-forward the NAS main tree's current branch to -BranchName with git merge --ff-only; no push.
        # -BranchName is a bare local branch name (a NAS side branch), or '<upstream remote>/<current branch>' to
        # fast-forward to freshly fetched upstream (the NAS tree lags upstream after sync-upload-ahead -TempWorktree).
        # Refuses when the tree is dirty, HEAD is detached, or the target is not a descendant of HEAD. Holds the lock.
        if (-not $BranchName) { throw '-BranchName required for merge-ff. Example: -BranchName pr-range-evidence' }
        if ($BranchName -notmatch '^[A-Za-z0-9._/-]+$') { throw "merge-ff: invalid branch name '$BranchName'." }
        $mfCur = Invoke-SSH-Silent -RemoteCmd "cd '$RemoteRoot' && git symbolic-ref --short -q HEAD"
        if (-not $mfCur) { throw 'merge-ff refused: the NAS main tree is on a detached HEAD.' }
        $mfTarget = $BranchName
        if ($BranchName -eq "$UpstreamRemote/$mfCur") {
            Invoke-SSH -RemoteCmd "cd '$RemoteRoot' && git fetch -q $UpstreamRemote $mfCur" -Desc 'fetch upstream for merge-ff' | Out-Null
        } elseif ($BranchName -like '*/*') {
            throw "merge-ff: '$BranchName' is not a bare local branch name; the only remote-qualified form accepted is '$UpstreamRemote/$mfCur'."
        } elseif ($BranchName -eq $mfCur) {
            throw "merge-ff: '$BranchName' is the current branch; nothing to merge."
        }
        if (-not (Invoke-SSH-Silent -RemoteCmd "cd '$RemoteRoot' && git rev-parse --verify -q '$mfTarget^{commit}'")) { throw "merge-ff: branch '$mfTarget' does not exist in $RemoteRoot." }
        $mfDirty = Invoke-SSH-Silent -RemoteCmd "cd '$RemoteRoot' && git status --porcelain --untracked-files=no" -ZeroExpected
        if ($mfDirty) { throw "merge-ff refused: the NAS main tree has uncommitted changes:`n$mfDirty" }
        Invoke-SSH -RemoteCmd "cd '$RemoteRoot' && git merge-base --is-ancestor HEAD '$mfTarget'" -Desc "check $mfTarget descends from HEAD ($mfCur)" | Out-Null
        if ($lockToken) { Update-RemoteLockHeartbeat -RemoteRoot $RemoteRoot -Token $lockToken }
        # v2.24.1 (SPEC section 4): HEAD already is the target = the requested state holds (a retry); nothing to fast-forward.
        $mfBefore = (Invoke-SSH -RemoteCmd "cd '$RemoteRoot' && git rev-parse HEAD" -Desc 'rev-parse HEAD (before)').Trim()
        $mfTargetSha = (Invoke-SSH -RemoteCmd "cd '$RemoteRoot' && git rev-parse '$mfTarget^{commit}'" -Desc "rev-parse $mfTarget").Trim()
        if ($mfBefore -eq $mfTargetSha) {
            Write-Output "OK merge-ff: $mfCur is already at $mfTarget ($mfBefore); nothing to fast-forward."
            $script:SgbState.Noop = $true
            $script:SgbState.Branch = $mfCur
            $script:SgbState.Commit = $mfBefore
            Write-SgbResult
        } else {
        Write-Output "=== git merge --ff-only $mfTarget (on $mfCur) ==="
        Write-Output (Invoke-FastForwardVerified -RunGit (New-RemoteGitRunner) -Branch $mfCur -TargetSha $mfTargetSha -Remote $UpstreamRemote)
        $mfHead = $mfTargetSha
        $script:SgbState.Branch = $mfCur
        $script:SgbState.Commit = $mfHead
        Add-SgbSideEffect "fast-forwarded $mfCur to $mfTarget on the NAS main tree (not pushed)"
        Write-SgbResult
        }
    }

    'outbox-drain' {
        # The drain of the async publish outbox (SPEC section 11 ob-2, ob-3): the lock holder drains. Holds the queue + lock like any mutating
        # action, so a second drainer waits and then finds nothing pending. Pending outbox rows of this repo are worked
        # oldest first: fast-forward or cherry-pick the bundle onto the NAS main tree, push to upstream, verify, and write
        # the outcome back to the submitter's own row (done <sha> | FAIL:<CODE> <reason>). A row that fails never stops the others.
        if (-not (Test-SgbQueueOn)) {
            Write-SgbResult -Status 'BLOCKED' -Code 'QUEUE_OFF' -Message 'the git queue sheet is disabled (SGB_QUEUE=off); the outbox lives on it' -SafeNext 'unset SGB_QUEUE, then re-run outbox-drain'
        } else {
            $odRows = @(Get-SgbOutboxPending $RemoteRoot | Where-Object { -not $script:SgbObSeen.ContainsKey($_.Token) })
            if ($odRows.Count -eq 0) {
                Write-Output 'OK outbox-drain: no pending outbox rows; nothing to do.'
                $script:SgbState.Noop = $true
                Write-SgbResult
            } else {
                $odGit = New-RemoteGitRunner
                $odCur = Invoke-SSH-Silent -RemoteCmd "cd '$RemoteRoot' && git symbolic-ref --short -q HEAD"
                if (-not $odCur) { throw 'outbox-drain refused: the NAS main tree is on a detached HEAD.' }
                $odDirty = Invoke-SSH-Silent -RemoteCmd "cd '$RemoteRoot' && git status --porcelain --untracked-files=no" -ZeroExpected
                if ($odDirty) { throw "outbox-drain refused: the NAS main tree has uncommitted changes:`n$odDirty" }
                $odOk = 0; $odFail = 0
                # ob-2: whoever holds the lock drains until no pending row is left: re-query after every pass (rows registered
                # meanwhile by any machine are picked up in the same hold); a row already worked on is never taken twice.
                do {
                foreach ($odRow in $odRows) {
                    $script:SgbObSeen[$odRow.Token] = $true
                    if ($lockToken) { Update-RemoteLockHeartbeat -RemoteRoot $RemoteRoot -Token $lockToken }
                    $odRes = ''
                    $odBundle = ''; $odRef = ''
                    try {
                        $d = "$($odRow.Detail)"
                        $odBr = [regex]::Match($d, 'branch=(\S+)').Groups[1].Value
                        $odBase = [regex]::Match($d, 'base=([0-9a-f]{40})?').Groups[1].Value
                        $odCommit = [regex]::Match($d, 'commit=([0-9a-f]{40})').Groups[1].Value
                        $odBundle = [regex]::Match($d, 'bundle=(\S+)').Groups[1].Value
                        if (-not $odBr -or -not $odCommit -or $odBundle -notmatch '^/tmp/sgb-outbox-[A-Za-z0-9_]+/([0-9a-f]{12})\.bundle$') { throw 'FAIL:ROW the row detail cannot be read' }
                        $odRef = "refs/sgb-outbox/$($Matches[1])"
                        if ($odBr -ne $odCur) { throw "FAIL:BRANCH the row targets $odBr but the NAS main tree is on $odCur" }
                        $f = & $odGit @('fetch', '-q', $UpstreamRemote, $odBr)
                        if ($f.Code -ne 0) { throw "FAIL:FETCH $($f.Out)" }
                        $m = & $odGit @('merge', '--ff-only', "$UpstreamRemote/$odBr")
                        if ($m.Code -ne 0) { throw "FAIL:TREE the NAS main tree cannot fast-forward to $UpstreamRemote/$odBr. $($m.Out)" }
                        $b = & $odGit @('fetch', '-q', $odBundle, "+${odRef}:${odRef}")
                        if ($b.Code -ne 0) { throw "FAIL:BUNDLE $($b.Out)" }
                        $odBefore = "$((& $odGit @('rev-parse', 'HEAD')).Out)".Trim()
                        $already = & $odGit @('merge-base', '--is-ancestor', $odCommit, 'HEAD')
                        if ($already.Code -ne 0) {
                            $isFf = & $odGit @('merge-base', '--is-ancestor', 'HEAD', $odCommit)
                            if ($isFf.Code -eq 0) { $ap = & $odGit @('merge', '--ff-only', $odCommit) }
                            elseif ($odBase) { $ap = & $odGit @('cherry-pick', "$odBase..$odCommit") }
                            else { $ap = [pscustomobject]@{ Code = 1; Out = 'no base recorded for a non-fast-forward request' } }
                            if ($ap.Code -ne 0) {
                                [void](& $odGit @('cherry-pick', '--abort'))
                                [void](& $odGit @('reset', '-q', '--hard', $odBefore))
                                throw "FAIL:CONFLICT $($ap.Out -replace '\s+', ' ')"
                            }
                            $ps = & $odGit @('push', '-q', $UpstreamRemote, "HEAD:refs/heads/$odBr")
                            if ($ps.Code -ne 0) {
                                [void](& $odGit @('reset', '-q', '--hard', $odBefore))
                                throw "FAIL:PUSH $($ps.Out -replace '\s+', ' ')"
                            }
                        }
                        $odHead = "$((& $odGit @('rev-parse', 'HEAD')).Out)".Trim()
                        $vp = Test-CommitPublished -RunGit $odGit -Remote $UpstreamRemote -Branch $odBr -Commit $odHead
                        if (-not $vp.Ok) { throw "FAIL:VERIFY $($vp.Message)" }
                        $odRes = "done $odHead"
                        $script:SgbState.Commit = $odHead
                        $script:SgbState.Branch = $odBr
                        $odOk++
                    } catch {
                        $em = "$($_.Exception.Message)"
                        $odRes = if ($em -match '^FAIL:[A-Z]+') { $em } else { "FAIL:ERROR $em" }
                        if ($odRes.Length -gt 300) { $odRes = $odRes.Substring(0, 300) }
                        $odFail++
                    } finally {
                        if ($odRef) { [void](& $odGit @('update-ref', '-d', $odRef)) }
                        if ($odBundle -match '^/tmp/sgb-outbox-[A-Za-z0-9_]+/[0-9a-f]{12}\.bundle$') { [void](Invoke-SSH-Silent -RemoteCmd "rm -f '$odBundle'" -BestEffort) }
                    }
                    Set-SgbOutboxRowResult $odRow $odRes
                    Write-Output "  row $($odRow.Token): $odRes"
                }
                $odRows = @(Get-SgbOutboxPending $RemoteRoot | Where-Object { -not $script:SgbObSeen.ContainsKey($_.Token) })
                } while ($odRows.Count -gt 0)
                $script:SgbObDid = $true
                Write-Output "OK outbox-drain: $odOk published, $odFail failed (each result is on its own sheet row)."
                Add-SgbSideEffect "outbox-drain: $odOk published to $UpstreamRemote/$odCur, $odFail rows marked FAIL"
                Write-SgbResult
            }
        }
    }

    'realign-main-tree' {
        # v2.27.0: align a diverged NAS main tree (HEAD has commits upstream does not) to the freshly fetched upstream tip,
        # but only when every path each <tip>..HEAD commit touched already has the identical blob at the tip. Otherwise it
        # stops and lists commit / path / kind; HEAD, index, working files and branches stay as they were. Needs a clean
        # tracked tree and a branch checkout; untracked files are kept. Holds the lock. No -DryRun rehearsal (BLOCKED).
        $rm = Invoke-SgbRealignCore
        if ($rm.Noop) {
            Write-Output "OK realign-main-tree: $($rm.Cur) is already at upstream $($rm.Tip); nothing to align."
            $script:SgbState.Noop = $true
            $script:SgbState.Commit = $rm.Old
            Write-SgbResult
        } elseif ($rm.Blocked) {
            Write-Output "realign-main-tree refused: $(@($rm.Diffs).Count) path(s) in local-only commits differ from upstream $($rm.Tip); nothing was changed."
            foreach ($d in $rm.Diffs) { Write-Output "  $($d.Commit) $($d.Path) [$($d.Kind)]" }
            Write-SgbResult -Status 'BLOCKED' -Code 'LOCAL_COMMITS_NOT_SUPERSEDED' -SafeNext 'publish or discard-by-decision the listed local-only changes yourself (they are not on upstream), then re-run realign-main-tree'
        } else {
            Write-Output "OK realign-main-tree: $($rm.Cur) was $($rm.Old), is now $($rm.Now) (upstream tip). Nothing was pushed."
            $script:SgbState.Commit = $rm.Now
            Add-SgbSideEffect "aligned $($rm.Cur) on the NAS main tree from $($rm.Old) to upstream $($rm.Now) (old HEAD stays reachable by sha)"
            Write-SgbResult
        }
    }

    'sync-local-clone' {
        # v2.34.0: one command for "publish done, now bring my local clone to origin/master": realign-main-tree -> verify the
        # published -Commit is in origin/master -> backup branch at the old local HEAD -> reset --hard origin/master.
        # Any step failing stops before the next one; the local clone is only touched by the last step. The failure (step + reason)
        # goes to the git queue sheet column I through the normal result path. Uncommitted local changes are refused first.
        if (-not $LocalRepo) { throw 'sync-local-clone: -LocalRepo is required (path of the local clone). Example: -LocalRepo C:/Users/User/.claude/agent-space-rumi' }
        if (-not $Commit) { throw 'sync-local-clone: -Commit is required (the published sha that must be in origin/master). Example: -Commit 0123456789abcdef0123456789abcdef01234567 (the sha the publish result printed)' }
        if ($Commit -notmatch '^[0-9a-fA-F]{7,40}$') { throw "sync-local-clone: -Commit '$Commit' is not a sha" }
        $lr = Resolve-LocalPath $LocalRepo
        $scDirty = Invoke-SgbLocalGit -Repo $lr -GitArgs @('status', '--porcelain', '--untracked-files=no')
        if ($scDirty.Code -ne 0) { throw "sync-local-clone refused: $lr is not a readable git clone: $($scDirty.Out)" }
        if ($scDirty.Out) { throw "sync-local-clone refused: the local clone has uncommitted changes, nothing was touched:`n$($scDirty.Out)" }
        try { $rm = Invoke-SgbRealignCore } catch { throw "sync-local-clone refused at step realign: $($_.Exception.Message)" }
        if ($rm.Blocked) { throw "sync-local-clone refused at step realign: $(@($rm.Diffs).Count) path(s) in local-only NAS commits differ from upstream; the local clone was not touched." }
        $f = Invoke-SgbLocalGit -Repo $lr -GitArgs @('fetch', '-q', $UpstreamRemote)
        if ($f.Code -ne 0) { throw "sync-local-clone refused at step verify: git fetch $UpstreamRemote failed, the local clone was not touched: $($f.Out)" }
        $tipR = Invoke-SgbLocalGit -Repo $lr -GitArgs @('rev-parse', "$UpstreamRemote/master")
        if ($tipR.Code -ne 0) { throw "sync-local-clone refused at step verify: cannot read $UpstreamRemote/master: $($tipR.Out)" }
        $anc = Invoke-SgbLocalGit -Repo $lr -GitArgs @('merge-base', '--is-ancestor', $Commit, "$UpstreamRemote/master")
        if ($anc.Code -ne 0) { throw "sync-local-clone refused at step verify: commit $Commit is not in $UpstreamRemote/master (tip $($tipR.Out)); the local clone was not touched." }
        $headB = (Invoke-SgbLocalGit -Repo $lr -GitArgs @('rev-parse', 'HEAD')).Out
        $bkName = 'backup/sync-local-clone-' + (Get-Date).ToString('yyyyMMddHHmmss')
        $bk = Invoke-SgbLocalGit -Repo $lr -GitArgs @('branch', $bkName, $headB)
        if ($bk.Code -ne 0) { throw "sync-local-clone refused at step backup: cannot create $bkName, the local clone was not touched: $($bk.Out)" }
        $rs = Invoke-SgbLocalGit -Repo $lr -GitArgs @('reset', '--hard', '-q', $tipR.Out)
        if ($rs.Code -ne 0) { throw "sync-local-clone failed at step reset: $($rs.Out) (backup branch $bkName holds the old HEAD $headB)" }
        $headA = (Invoke-SgbLocalGit -Repo $lr -GitArgs @('rev-parse', 'HEAD')).Out
        Write-Output "OK sync-local-clone: backup $bkName at $headB; reset $lr from $headB to $headA ($UpstreamRemote/master)."
        $script:SgbState.Commit = $headA
        Add-SgbSideEffect "created backup branch $bkName at $headB in the local clone"
        Add-SgbSideEffect "reset the local clone from $headB to $headA ($UpstreamRemote/master)"
        Write-SgbResult -Status 'COMPLETED' -Code 'OK' -SafeNext "none; the old local HEAD is kept as $bkName"
    }

    'reclaim-uploads' {
        # v2.28.0: undo what push-files left in the NAS main tree. Takes the same -FileMapFile as push-files; for each entry
        # the NAS path is reverted (tracked: back to HEAD; new: removed) ONLY when its working copy is byte-identical to the
        # caller's local file, i.e. provably the caller's own upload. If any path cannot be proven the caller's, nothing is
        # touched (BLOCKED RECLAIM_FOREIGN_CHANGES). HEAD, branches and refs never move; other paths are never touched.
        # Already-clean paths are a no-op (ALREADY_SYNCED). Holds the lock. No -DryRun rehearsal (BLOCKED).
        if (-not $FileMapFile) { throw "-FileMapFile required. Path to a local JSON file: [ { `"local`": `"C:/tmp/a.md`", `"remote`": `"docs/a.md`" } ]" }
        if (-not (Test-Path $FileMapFile)) { throw "-FileMapFile not found: $FileMapFile" }
        try { $ruMap = [System.IO.File]::ReadAllText($FileMapFile, [System.Text.Encoding]::UTF8) | ConvertFrom-Json -ErrorAction Stop }
        catch { throw "Refusing reclaim-uploads: $FileMapFile is not valid JSON (fail-closed): $($_.Exception.Message)" }
        $ruItems = @($ruMap)
        if ($ruItems.Count -eq 0) { throw "Refusing reclaim-uploads: $FileMapFile parsed to zero entries." }
        $ruEntries = @()
        foreach ($it in $ruItems) {
            if (-not $it.local)  { throw "Refusing reclaim-uploads: entry missing 'local' key: $($it | ConvertTo-Json -Compress)" }
            if (-not $it.remote) { throw "Refusing reclaim-uploads: entry missing 'remote' key: $($it | ConvertTo-Json -Compress)" }
            $ruLocal = Resolve-LocalPath ([string]$it.local)
            if (-not (Test-Path $ruLocal)) { throw "Refusing reclaim-uploads: local file not found: $ruLocal" }
            $ruEntries += [pscustomobject]@{ remote = ([string]$it.remote); blob = (Get-GitBlobSha -Bytes ([System.IO.File]::ReadAllBytes($ruLocal))) }
        }
        $ruCur = Invoke-SSH-Silent -RemoteCmd "cd '$RemoteRoot' && git symbolic-ref --short -q HEAD" -ZeroExpected
        if ($ruCur) { $script:SgbState.Branch = $ruCur }
        if ($lockToken) { Update-RemoteLockHeartbeat -RemoteRoot $RemoteRoot -Token $lockToken }
        $ruRes = Invoke-ReclaimUploads -RunGit (New-RemoteGitRunner) -Entries $ruEntries
        if (-not $ruRes.Ok) {
            Write-Output "reclaim-uploads refused: $(@($ruRes.Foreign).Count) path(s) cannot be proven to be your own upload; nothing was changed."
            foreach ($f in $ruRes.Foreign) { Write-Output "  $($f.Path) -- $($f.Reason)" }
            Write-SgbResult -Status 'BLOCKED' -Code 'RECLAIM_FOREIGN_CHANGES' -SafeNext 'resolve the listed paths yourself (they hold changes that are not your upload), then re-run reclaim-uploads'
        } elseif ($ruRes.AlreadyClean -or @($ruRes.Reclaimed).Count -eq 0) {
            Write-Output "OK reclaim-uploads: all $(@($ruRes.Clean).Count) path(s) are already clean in the NAS main tree; nothing to reclaim."
            $script:SgbState.Noop = $true
            Write-SgbResult
        } else {
            foreach ($r in $ruRes.Reclaimed) { Write-Output "  reclaimed $r" }
            Write-Output "OK reclaim-uploads: reclaimed $(@($ruRes.Reclaimed).Count) path(s), $(@($ruRes.Clean).Count) already clean. HEAD and refs unchanged."
            Add-SgbSideEffect "reclaimed $(@($ruRes.Reclaimed).Count) of the caller's own uploaded path(s) in the NAS main tree (working copy equaled the caller's file); HEAD and refs unchanged"
            Write-SgbResult
        }
    }

    'push-branch' {
        # v2.29.0: second hop for non-checked-out branches. For each -BranchName (comma list) make the NAS refs/heads/<b> and the
        # upstream refs/heads/<b> point at the same commit, never with force: NAS has it -> `git push <remote> refs/heads/b:refs/heads/b`;
        # NAS lacks it or the push is refused because upstream is ahead -> `git fetch <remote> refs/heads/b:refs/heads/b` (fetch refuses a
        # non-fast-forward). Both refused = DIVERGED. The NAS checked-out branch is skipped (sync-upload-ahead / merge-ff own it).
        # Each branch is re-read afterwards; any branch not equal on both hops makes the result FAILED.
        if (-not $BranchName) { throw "-BranchName required (comma list). Example: -BranchName backup/pre-sync-20261103-015241" }
        if ($UpstreamRemote -notmatch '^[A-Za-z0-9._-]+$') { throw "invalid upstream remote name: '$UpstreamRemote'" }
        $pbList = @($BranchName.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ })
        if ($pbList.Count -eq 0) { throw "-BranchName resolved to zero entries after split/trim." }
        foreach ($b in $pbList) { if ($b -notmatch '^[A-Za-z0-9._/-]+$' -or $b.StartsWith('-')) { throw "invalid -BranchName entry: '$b'" } }
        $pbCur = "$(Invoke-SSH-Silent -RemoteCmd "cd $RemoteRoot && git symbolic-ref -q --short HEAD")".Trim()
        # Quote-free probe (see nas-rev-sync): N=<nas sha or empty>, U=<upstream sha or empty>; an unreadable upstream exits 1.
        $pbProbe = {
            param([string]$Br)
            $c = "cd $RemoteRoot && n=`$(git rev-parse -q --verify refs/heads/$Br); u=`$(git ls-remote $UpstreamRemote refs/heads/$Br) || exit 1; set -- `$u; echo N=`$n; echo U=`$1"
            $lines = @(Invoke-SSH -RemoteCmd $c -Desc "probe branch $Br")
            $n = (($lines | Where-Object { "$_" -like 'N=*' } | Select-Object -First 1) -replace '^N=', '').Trim()
            $u = (($lines | Where-Object { "$_" -like 'U=*' } | Select-Object -First 1) -replace '^U=', '').Trim()
            return @{ Nas = $n; Up = $u }
        }
        # Runs a git command on the NAS and returns its combined output plus exit code without throwing (RC= line, quote-free).
        $pbRun = {
            param([string]$GitCmd)
            $lines = @(Invoke-SSH -RemoteCmd "cd $RemoteRoot && $GitCmd 2>&1; echo RC=`$?" -Desc $GitCmd)
            $rc = [int](($lines | Where-Object { "$_" -like 'RC=*' } | Select-Object -Last 1) -replace '^RC=', '')
            return @{ Code = $rc; Out = (@($lines | Where-Object { "$_" -notlike 'RC=*' }) -join "`n") }
        }
        $pbFailed = New-Object System.Collections.ArrayList
        $pbChanged = $false
        foreach ($b in $pbList) {
            if ($pbCur -and $b -eq $pbCur) { Write-Output "BRANCH $b SKIPPED_CHECKED_OUT (use sync-upload-ahead / merge-ff for the NAS checked-out branch)"; continue }
            $p = & $pbProbe $b
            if (-not $p.Nas -and -not $p.Up) { Write-Output "BRANCH $b MISSING nas= upstream="; [void]$pbFailed.Add("$b MISSING"); continue }
            if ($p.Nas -eq $p.Up) { Write-Output "BRANCH $b SAME nas=$($p.Nas) upstream=$($p.Up)"; continue }
            $how = $null; $why = ''
            if ($p.Nas) {
                $r = & $pbRun "git push $UpstreamRemote refs/heads/${b}:refs/heads/$b"
                if ($r.Code -eq 0) { $how = 'PUSHED' } else { $why = $r.Out }
            }
            if (-not $how) {
                $r = & $pbRun "git fetch $UpstreamRemote refs/heads/${b}:refs/heads/$b"
                if ($r.Code -eq 0 -and $p.Up) { $how = 'FETCHED' } elseif ($why -eq '') { $why = $r.Out }
            }
            $q = & $pbProbe $b
            if ($how -and $q.Nas -and $q.Nas -eq $q.Up) {
                Write-Output "BRANCH $b $how nas=$($q.Nas) upstream=$($q.Up)"
                if ($how -eq 'PUSHED') { Add-SgbSideEffect "pushed branch $b to $UpstreamRemote ($($q.Nas))" } else { Add-SgbSideEffect "fetched branch $b from $UpstreamRemote into the NAS ($($q.Nas))" }
                $pbChanged = $true
            } else {
                $state = if ($why -match 'GL-HOOK-ERR') { 'SECRET_SCANNER_REJECTED' } elseif ($how) { 'VERIFY_MISMATCH' } elseif (-not $p.Up) { 'PUSH_REJECTED' } else { 'DIVERGED' }
                Write-Output "BRANCH $b $state nas=$($q.Nas) upstream=$($q.Up)"
                if ($why) { Write-Output (($why -split "`n" | Select-Object -Last 8) -join "`n") }
                [void]$pbFailed.Add("$b $state")
            }
        }
        $script:SgbState.Branch = ($pbList -join ',')
        if ($pbFailed.Count -gt 0) {
            Write-SgbResult -Status 'FAILED' -Code 'BRANCH_NOT_SYNCED' -Message ("not equal on both hops: " + ($pbFailed -join '; ')) -SafeNext 'DIVERGED: merge the two tips on a side branch first; SECRET_SCANNER_REJECTED: see git-fix Part A step 9; MISSING: check the branch name'
        } elseif (-not $pbChanged) {
            $script:SgbState.Noop = $true
            Write-SgbResult
        } else {
            $script:SgbState.Published = $true
            $script:SgbState.Verified = $true
            Write-SgbResult
        }
    }

    'snapshot-backup' {
        # v2.30.0: back up the NAS tree's uncommitted state (tracked changes and untracked, non-ignored files) as a commit on a new
        # branch backup/pre-sync-<UTC ts> whose parent is HEAD, built with a temporary index so the real index and working tree are
        # untouched; push the branch upstream and verify it there. -Align then removes the backed-up changes from the NAS tree
        # (reset --hard HEAD, clean -fd without -x) after a tar copy to /tmp/git-fix-<date>/. A clean tree is ALREADY_SYNCED.
        if ($UpstreamRemote -notmatch '^[A-Za-z0-9._-]+$') { throw "invalid upstream remote name: '$UpstreamRemote'" }
        $sbRun = {
            param([string]$Cmd)
            $lines = @(Invoke-SSH -RemoteCmd "cd $RemoteRoot && $Cmd 2>&1; echo RC=`$?" -Desc $Cmd)
            $rc = [int](($lines | Where-Object { "$_" -like 'RC=*' } | Select-Object -Last 1) -replace '^RC=', '')
            return @{ Code = $rc; Lines = @($lines | Where-Object { "$_" -notlike 'RC=*' } | ForEach-Object { "$_" }) }
        }
        $sbVal = { param($Lines, [string]$Key) ("$($Lines | Where-Object { $_ -like "$Key=*" } | Select-Object -First 1)" -replace "^$Key=", '').Trim() }
        $pr = & $sbRun 'g=$(git rev-parse --git-dir) && { test -e $g/MERGE_HEAD -o -d $g/rebase-merge -o -d $g/rebase-apply && echo BUSY=1; echo HEAD=$(git rev-parse HEAD); echo DIRTY=$(git status --porcelain --untracked-files=all | wc -l); }'
        $sbHead = & $sbVal $pr.Lines 'HEAD'
        if ((& $sbVal $pr.Lines 'BUSY') -eq '1') { throw "snapshot-backup: a merge or rebase is in progress on the NAS tree; finish it (rebase-continue) or abort it first." }
        if ($sbHead -notmatch '^[0-9a-f]{40}$') { throw "snapshot-backup: cannot read the NAS HEAD: $($pr.Lines -join ' | ')" }
        if ([int](& $sbVal $pr.Lines 'DIRTY') -eq 0) {
            Write-Output "SNAPSHOT none (the NAS tree has no uncommitted changes) head=$sbHead"
            $script:SgbState.Noop = $true
            Write-SgbResult
        } else {
            $sbTs = (Get-Date).ToUniversalTime().ToString('yyyyMMdd-HHmmss')
            $sbBranch = "backup/pre-sync-$sbTs"
            $mk = & $sbRun ("i=/tmp/sgb-snap-$sbTs.idx; GIT_INDEX_FILE=`$i git read-tree HEAD && GIT_INDEX_FILE=`$i git add -A && t=`$(GIT_INDEX_FILE=`$i git write-tree) && " +
                "c=`$(git commit-tree `$t -p HEAD -m 'backup: snapshot of uncommitted NAS tree') && git update-ref refs/heads/$sbBranch `$c '' && echo SHA=`$c; r=`$?; rm -f `$i; test `$r -eq 0")
            $sbSha = & $sbVal $mk.Lines 'SHA'
            if ($mk.Code -ne 0 -or $sbSha -notmatch '^[0-9a-f]{40}$') { throw "snapshot-backup: building the snapshot commit failed: $($mk.Lines -join ' | ')" }
            Add-SgbSideEffect "created branch $sbBranch ($sbSha) on the NAS"
            $files = & $sbRun "git diff --no-renames --name-status HEAD $sbSha"
            foreach ($l in $files.Lines) { if ($l -match '^([A-Z])\t(.+)$') { Write-Output "FILE $($Matches[1]) $($Matches[2])" } }
            $nFiles = @($files.Lines | Where-Object { $_ -match '^[A-Z]\t' }).Count
            $ps = & $sbRun "git push $UpstreamRemote refs/heads/${sbBranch}:refs/heads/$sbBranch"
            $up = & $sbRun "set -- `$(git ls-remote $UpstreamRemote refs/heads/$sbBranch); echo U=`$1"
            $sbUp = & $sbVal $up.Lines 'U'
            Write-Output "SNAPSHOT branch=$sbBranch sha=$sbSha head=$sbHead files=$nFiles upstream=$sbUp"
            $script:SgbState.Branch = $sbBranch
            if ($ps.Code -ne 0 -or $sbUp -ne $sbSha) {
                Write-Output (($ps.Lines | Select-Object -Last 8) -join "`n")
                $why = if (($ps.Lines -join "`n") -match 'GL-HOOK-ERR') { 'SECRET_SCANNER_REJECTED' } else { 'PUSH_NOT_VERIFIED' }
                Write-SgbResult -Status 'PARTIAL' -Code $why -Message "snapshot branch $sbBranch exists on the NAS only; the NAS tree was not aligned" -SafeNext "SECRET_SCANNER_REJECTED: see git-fix Part A step 9; otherwise re-run push-branch -BranchName $sbBranch, then snapshot-backup -Align again"
            } else {
                Add-SgbSideEffect "pushed branch $sbBranch to $UpstreamRemote ($sbSha)"
                $script:SgbState.Published = $true
                $script:SgbState.Verified = $true
                if ($Align) {
                    $sbDir = "/tmp/git-fix-$($sbTs.Substring(0, 8))"
                    $sbTar = "$sbDir/$(Split-Path -Leaf $RemoteRoot)-$sbTs.tar"
                    $cp = & $sbRun "mkdir -p $sbDir && git diff -z --no-renames --name-only --diff-filter=d HEAD $sbSha | xargs -0 -r git archive -o $sbTar $sbSha --"
                    if ($cp.Code -ne 0) { throw "snapshot-backup -Align: tar copy failed, the NAS tree was not aligned: $($cp.Lines -join ' | ')" }
                    $al = & $sbRun 'git reset -q --hard HEAD && git clean -fdq && echo LEFT=$(git status --porcelain --untracked-files=all | wc -l)'
                    if ($al.Code -ne 0 -or [int](& $sbVal $al.Lines 'LEFT') -ne 0) {
                        Write-SgbResult -Status 'FAILED' -Code 'ALIGN_NOT_CLEAN' -Message "the NAS tree is not clean after reset/clean: $($al.Lines -join ' | ')" -SafeNext 'inspect with -Action status; the backup branch is already upstream'
                    } else {
                        Write-Output "ALIGNED tree=clean head=$sbHead copy=$sbTar"
                        Add-SgbSideEffect "aligned the NAS tree to HEAD $sbHead (reset --hard, clean -fd); copy $sbTar"
                        Write-SgbResult
                    }
                } else {
                    Write-SgbResult
                }
            }
        }
    }

    'archive-branch' {
        # v2.30.0: closing route for a branch that will not be merged (its authored commits conflict with newer master). For each
        # -BranchName (comma list) that is equal on the NAS and upstream: create archive/<b> at the same sha on both, verify it,
        # then delete <b> upstream and on the NAS (update-ref -d guarded by the sha). Nothing is lost: the commits stay under
        # archive/<b>. A branch already moved (old name gone, archive/<b> equal on both) is ALREADY.
        if (-not $BranchName) { throw "-BranchName required (comma list). Example: -BranchName feature/x,feature/y" }
        if ($UpstreamRemote -notmatch '^[A-Za-z0-9._-]+$') { throw "invalid upstream remote name: '$UpstreamRemote'" }
        $abList = @($BranchName.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ })
        if ($abList.Count -eq 0) { throw "-BranchName resolved to zero entries after split/trim." }
        foreach ($b in $abList) { if ($b -notmatch '^[A-Za-z0-9._/-]+$' -or $b.StartsWith('-') -or $b.StartsWith('archive/')) { throw "invalid -BranchName entry: '$b' (archive/* is already archived)" } }
        $abCur = "$(Invoke-SSH-Silent -RemoteCmd "cd $RemoteRoot && git symbolic-ref -q --short HEAD")".Trim()
        $abProbe = {
            param([string]$Br)
            $c = "cd $RemoteRoot && n=`$(git rev-parse -q --verify refs/heads/$Br); u=`$(git ls-remote $UpstreamRemote refs/heads/$Br) || exit 1; set -- `$u; echo N=`$n; echo U=`$1"
            $lines = @(Invoke-SSH -RemoteCmd $c -Desc "probe branch $Br")
            $n = (($lines | Where-Object { "$_" -like 'N=*' } | Select-Object -First 1) -replace '^N=', '').Trim()
            $u = (($lines | Where-Object { "$_" -like 'U=*' } | Select-Object -First 1) -replace '^U=', '').Trim()
            return @{ Nas = $n; Up = $u }
        }
        $abRun = {
            param([string]$GitCmd)
            $lines = @(Invoke-SSH -RemoteCmd "cd $RemoteRoot && $GitCmd 2>&1; echo RC=`$?" -Desc $GitCmd)
            $rc = [int](($lines | Where-Object { "$_" -like 'RC=*' } | Select-Object -Last 1) -replace '^RC=', '')
            return @{ Code = $rc; Out = (@($lines | Where-Object { "$_" -notlike 'RC=*' }) -join "`n") }
        }
        $abFailed = New-Object System.Collections.ArrayList
        $abChanged = $false
        foreach ($b in $abList) {
            $a = "archive/$b"
            if ($abCur -and $b -eq $abCur) { Write-Output "BRANCH $b CHECKED_OUT (the NAS tree has it checked out; not archived)"; [void]$abFailed.Add("$b CHECKED_OUT"); continue }
            $p = & $abProbe $b; $q = & $abProbe $a
            if (-not $p.Nas -and -not $p.Up) {
                if ($q.Nas -and $q.Nas -eq $q.Up) { Write-Output "BRANCH $b ALREADY archive=$a sha=$($q.Nas)" }
                else { Write-Output "BRANCH $b MISSING nas= upstream= archive_nas=$($q.Nas) archive_upstream=$($q.Up)"; [void]$abFailed.Add("$b MISSING") }
                continue
            }
            if ($p.Nas -ne $p.Up) { Write-Output "BRANCH $b NOT_SYNCED nas=$($p.Nas) upstream=$($p.Up)"; [void]$abFailed.Add("$b NOT_SYNCED"); continue }
            $sha = $p.Nas
            if (($q.Nas -and $q.Nas -ne $sha) -or ($q.Up -and $q.Up -ne $sha)) { Write-Output "BRANCH $b ARCHIVE_EXISTS_DIFFERENT sha=$sha archive_nas=$($q.Nas) archive_upstream=$($q.Up)"; [void]$abFailed.Add("$b ARCHIVE_EXISTS_DIFFERENT"); continue }
            $why = ''
            if (-not $q.Nas) { $r = & $abRun "git update-ref refs/heads/$a $sha ''"; if ($r.Code -ne 0) { $why = $r.Out } }
            if (-not $why -and -not $q.Up) { $r = & $abRun "git push $UpstreamRemote refs/heads/${a}:refs/heads/$a"; if ($r.Code -ne 0) { $why = $r.Out } }
            $q = & $abProbe $a
            if ($why -or $q.Nas -ne $sha -or $q.Up -ne $sha) {
                $state = if ($why -match 'GL-HOOK-ERR') { 'SECRET_SCANNER_REJECTED' } else { 'ARCHIVE_NOT_VERIFIED' }
                Write-Output "BRANCH $b $state sha=$sha archive_nas=$($q.Nas) archive_upstream=$($q.Up)"
                if ($why) { Write-Output (($why -split "`n" | Select-Object -Last 8) -join "`n") }
                [void]$abFailed.Add("$b $state"); continue
            }
            Add-SgbSideEffect "created $a at $sha on the NAS and $UpstreamRemote"
            $r = & $abRun "git push $UpstreamRemote --delete $b"
            $r2 = & $abRun "git update-ref -d refs/heads/$b $sha"
            $p = & $abProbe $b
            if ($p.Nas -or $p.Up) {
                Write-Output "BRANCH $b DELETE_NOT_VERIFIED archive=$a sha=$sha nas=$($p.Nas) upstream=$($p.Up)"
                Write-Output (((@($r.Out, $r2.Out) -join "`n") -split "`n" | Select-Object -Last 8) -join "`n")
                [void]$abFailed.Add("$b DELETE_NOT_VERIFIED"); $abChanged = $true; continue
            }
            Add-SgbSideEffect "deleted branch $b on $UpstreamRemote and the NAS (kept as $a)"
            Write-Output "BRANCH $b ARCHIVED archive=$a sha=$sha"
            $abChanged = $true
        }
        $script:SgbState.Branch = ($abList -join ',')
        if ($abFailed.Count -gt 0) {
            Write-SgbResult -Status 'FAILED' -Code 'BRANCH_NOT_ARCHIVED' -Message ("not archived: " + ($abFailed -join '; ')) -SafeNext 'NOT_SYNCED: run push-branch first; ARCHIVE_EXISTS_DIFFERENT: compare the two tips and archive under another name by hand; CHECKED_OUT: switch the NAS tree away first'
        } elseif (-not $abChanged) {
            $script:SgbState.Noop = $true
            Write-SgbResult
        } else {
            $script:SgbState.Published = $true
            $script:SgbState.Verified = $true
            Write-SgbResult
        }
    }

    'delete-bundle' {
        # v2.38.0: -BundleName <file | repo/file> -ConfirmDelete. Removes one plain .bundle file from /home/jenkins/git-bundles/<repo>/.
        # The name is validated before anything touches the NAS: no blank, no .., no leading /, at most <repo>/<file>, legal characters,
        # must end in .bundle. The NAS side then refuses anything that is not a regular file. Output: DELETED <path> or the refusal reason.
        $dbRepo = ($RemoteRoot.TrimEnd('/') -split '/')[-1]
        if ($dbRepo -notmatch '^[A-Za-z0-9._-]+$') { throw "cannot derive a bundle directory from RemoteRoot '$RemoteRoot'" }
        $dbName = "$BundleName".Trim()
        if (-not $dbName) { throw "-BundleName required (a .bundle file name, or <repo>/<file>.bundle)" }
        if ($dbName.StartsWith('/') -or $dbName -match '(^|/)\.\.?(/|$)') { throw "invalid -BundleName '$dbName' (no leading /, no . or ..)" }
        $dbParts = @($dbName.Split('/'))
        if ($dbParts.Count -gt 2) { throw "invalid -BundleName '$dbName' (at most <repo>/<file>)" }
        if ($dbParts.Count -eq 2) { $dbRepoUse = $dbParts[0]; $dbFile = $dbParts[1] } else { $dbRepoUse = $dbRepo; $dbFile = $dbParts[0] }
        if ($dbRepoUse -notmatch '^[A-Za-z0-9._-]+$') { throw "invalid repo part in -BundleName '$dbName'" }
        if ($dbFile -notmatch '^[A-Za-z0-9._+@-]+\.bundle$' -or $dbFile.StartsWith('-')) { throw "invalid file part in -BundleName '$dbName' (a plain name ending in .bundle)" }
        $dbPath = "/home/jenkins/git-bundles/$dbRepoUse/$dbFile"
        if (-not $ConfirmDelete) {
            Write-SgbResult -Status 'BLOCKED' -Code 'CONFIRM_REQUIRED' -Message "delete-bundle would remove $dbPath" -SafeNext 'rerun with -ConfirmDelete to remove exactly that file'
        } else {
            $st = "$(Invoke-SSH-Silent -RemoteCmd "if [ -f '$dbPath' ] && [ ! -L '$dbPath' ]; then echo FILE; elif [ -e '$dbPath' ]; then echo OTHER; else echo NONE; fi")".Trim()
            if ($st -eq 'NONE') {
                Write-SgbResult -Status 'FAILED' -Code 'NOT_FOUND' -Message "no such bundle file: $dbPath" -SafeNext 'list /home/jenkins/git-bundles/<repo>/ through the backend to see what is there'
            } elseif ($st -ne 'FILE') {
                Write-SgbResult -Status 'FAILED' -Code 'NOT_A_FILE' -Message "$dbPath is not a regular file" -SafeNext 'only plain .bundle files are removed by delete-bundle'
            } else {
                Invoke-SSH -RemoteCmd "rm -f '$dbPath'" -Desc "delete bundle $dbFile" | Out-Null
                $after = "$(Invoke-SSH-Silent -RemoteCmd "if [ -e '$dbPath' ]; then echo PRESENT; else echo GONE; fi")".Trim()
                if ($after -ne 'GONE') {
                    Write-SgbResult -Status 'FAILED' -Code 'DELETE_NOT_VERIFIED' -Message "$dbPath still exists after rm" -SafeNext 'check permissions on the NAS bundle directory'
                } else {
                    Add-SgbSideEffect "deleted bundle $dbPath"
                    Write-Output "DELETED $dbPath"
                    $script:SgbState.Published = $true
                    $script:SgbState.Verified = $true
                    Write-SgbResult
                }
            }
        }
    }

    'bundle-branch' {
        # v2.31.0: -BranchName <name@sha,...>. For each branch whose NAS tip equals the given sha: write a self-contained git bundle to
        # /home/jenkins/git-bundles/<repo>/<name with / as __>-<sha12>.bundle, run git bundle verify, then prove it restores: fetch the
        # branch from the bundle into a throwaway bare repo and compare the sha. Nothing in the repo changes. Output per branch:
        # BRANCH <b> BUNDLED path= sha= bytes=  or  TIP_MISMATCH / BUNDLE_NOT_VERIFIED / MISSING.
        if (-not $BranchName) { throw "-BranchName required (comma list of name@sha). Example: -BranchName backup/pre-sync-1@0123456789abcdef0123456789abcdef01234567" }
        $bbRepo = ($RemoteRoot.TrimEnd('/') -split '/')[-1]
        if ($bbRepo -notmatch '^[A-Za-z0-9._-]+$') { throw "cannot derive a bundle directory from RemoteRoot '$RemoteRoot'" }
        $bbDir = "/home/jenkins/git-bundles/$bbRepo"
        $bbFailed = New-Object System.Collections.ArrayList
        foreach ($e in @($BranchName.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ })) {
            $at = $e.LastIndexOf('@')
            if ($at -lt 1) { throw "invalid -BranchName entry '$e' (expected name@sha). Example: -BranchName master@0123456789abcdef0123456789abcdef01234567" }
            $b = $e.Substring(0, $at); $sha = $e.Substring($at + 1)
            if ($b -notmatch '^[A-Za-z0-9._/-]+$' -or $b.StartsWith('-') -or $sha -notmatch '^[0-9a-f]{40}$') { throw "invalid -BranchName entry '$e'" }
            $nas = "$(Invoke-SSH-Silent -RemoteCmd "cd $RemoteRoot && git rev-parse -q --verify refs/heads/$b")".Trim()
            if (-not $nas) { Write-Output "BRANCH $b MISSING sha=$sha"; [void]$bbFailed.Add("$b MISSING"); continue }
            if ($nas -ne $sha) { Write-Output "BRANCH $b TIP_MISMATCH expected=$sha nas=$nas"; [void]$bbFailed.Add("$b TIP_MISMATCH"); continue }
            $file = "$bbDir/$($b -replace '/', '__')-$($sha.Substring(0, 12)).bundle"
            $cmd = 'cd @R@ && mkdir -p @D@ && git bundle create @F@ refs/heads/@B@ >/dev/null 2>&1 && git bundle verify @F@ >/dev/null 2>&1 && t=$(mktemp -d) && git init -q --bare $t && git -C $t fetch -q @F@ refs/heads/@B@:refs/heads/@B@ 2>/dev/null; r=$(git -C $t rev-parse -q --verify refs/heads/@B@ 2>/dev/null); rm -rf "$t"; echo RESTORED=$r; echo BYTES=$(stat -c %s @F@ 2>/dev/null)'
            $cmd = $cmd.Replace('@R@', $RemoteRoot).Replace('@D@', $bbDir).Replace('@F@', $file).Replace('@B@', $b)
            $lines = @(Invoke-SSH -RemoteCmd $cmd -Desc "bundle $b")
            $rest = (($lines | Where-Object { "$_" -like 'RESTORED=*' } | Select-Object -Last 1) -replace '^RESTORED=', '').Trim()
            $bytes = (($lines | Where-Object { "$_" -like 'BYTES=*' } | Select-Object -Last 1) -replace '^BYTES=', '').Trim()
            if ($rest -ne $sha) {
                Invoke-SSH-Silent -RemoteCmd "rm -f $file" -BestEffort | Out-Null
                Write-Output "BRANCH $b BUNDLE_NOT_VERIFIED sha=$sha restored=$rest"
                [void]$bbFailed.Add("$b BUNDLE_NOT_VERIFIED"); continue
            }
            Add-SgbSideEffect "bundle $file ($bytes bytes) holds $b at $sha, verified by restore"
            Write-Output "BRANCH $b BUNDLED path=$file sha=$sha bytes=$bytes"
        }
        $script:SgbState.Branch = $BranchName
        if ($bbFailed.Count -gt 0) {
            Write-SgbResult -Status 'FAILED' -Code 'BUNDLE_NOT_CREATED' -Message ("not bundled: " + ($bbFailed -join '; ')) -SafeNext 'MISSING / TIP_MISMATCH: re-read the NAS tip (branch-heads) and pass that sha; BUNDLE_NOT_VERIFIED: do not delete the branch'
        } else {
            $script:SgbState.Published = $true
            $script:SgbState.Verified = $true
            Write-SgbResult
        }
    }

    'retire-branch' {
        # v2.31.0: -BranchName <name@sha,...>. Deletes each branch on upstream and on the NAS tree, never forced: the NAS tip and the
        # upstream tip must each equal the given sha (or be absent), the NAS tree must not have it checked out, master/main are
        # refused. The ref delete is sha-guarded (git update-ref -d <ref> <sha>); a branch gone on both hops is ALREADY.
        # Output per branch: BRANCH <b> RETIRED sha=  or  ALREADY / TIP_MISMATCH / CHECKED_OUT / DELETE_NOT_VERIFIED.
        if (-not $BranchName) { throw "-BranchName required (comma list of name@sha)" }
        if ($UpstreamRemote -notmatch '^[A-Za-z0-9._-]+$') { throw "invalid upstream remote name: '$UpstreamRemote'" }
        $rbCur = "$(Invoke-SSH-Silent -RemoteCmd "cd $RemoteRoot && git symbolic-ref -q --short HEAD")".Trim()
        $rbProbe = {
            param([string]$Br)
            $c = "cd $RemoteRoot && n=`$(git rev-parse -q --verify refs/heads/$Br); u=`$(git ls-remote $UpstreamRemote refs/heads/$Br) || exit 1; set -- `$u; echo N=`$n; echo U=`$1"
            $lines = @(Invoke-SSH -RemoteCmd $c -Desc "probe branch $Br")
            return @{
                Nas = (($lines | Where-Object { "$_" -like 'N=*' } | Select-Object -First 1) -replace '^N=', '').Trim()
                Up  = (($lines | Where-Object { "$_" -like 'U=*' } | Select-Object -First 1) -replace '^U=', '').Trim()
            }
        }
        $rbRun = {
            param([string]$GitCmd)
            $lines = @(Invoke-SSH -RemoteCmd "cd $RemoteRoot && $GitCmd 2>&1; echo RC=`$?" -Desc $GitCmd)
            return (@($lines | Where-Object { "$_" -notlike 'RC=*' }) -join "`n")
        }
        $rbFailed = New-Object System.Collections.ArrayList
        $rbChanged = $false
        foreach ($e in @($BranchName.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ })) {
            $at = $e.LastIndexOf('@')
            if ($at -lt 1) { throw "invalid -BranchName entry '$e' (expected name@sha). Example: -BranchName master@0123456789abcdef0123456789abcdef01234567" }
            $b = $e.Substring(0, $at); $sha = $e.Substring($at + 1)
            if ($b -notmatch '^[A-Za-z0-9._/-]+$' -or $b.StartsWith('-') -or $sha -notmatch '^[0-9a-f]{40}$') { throw "invalid -BranchName entry '$e'" }
            if ($b -in 'master', 'main') { throw "retire-branch refuses $b" }
            if ($rbCur -and $b -eq $rbCur) { Write-Output "BRANCH $b CHECKED_OUT"; [void]$rbFailed.Add("$b CHECKED_OUT"); continue }
            $p = & $rbProbe $b
            if (-not $p.Nas -and -not $p.Up) { Write-Output "BRANCH $b ALREADY"; continue }
            if (($p.Nas -and $p.Nas -ne $sha) -or ($p.Up -and $p.Up -ne $sha)) {
                Write-Output "BRANCH $b TIP_MISMATCH expected=$sha nas=$($p.Nas) upstream=$($p.Up)"; [void]$rbFailed.Add("$b TIP_MISMATCH"); continue
            }
            $out = ''
            if ($p.Up) { $out += (& $rbRun "git push $UpstreamRemote --delete $b") }
            if ($p.Nas) { $out += (& $rbRun "git update-ref -d refs/heads/$b $sha") }
            $p = & $rbProbe $b
            if ($p.Nas -or $p.Up) {
                Write-Output "BRANCH $b DELETE_NOT_VERIFIED nas=$($p.Nas) upstream=$($p.Up)"
                Write-Output (($out -split "`n" | Select-Object -Last 8) -join "`n")
                [void]$rbFailed.Add("$b DELETE_NOT_VERIFIED"); $rbChanged = $true; continue
            }
            Add-SgbSideEffect "deleted branch $b (tip $sha) on $UpstreamRemote and the NAS tree"
            Write-Output "BRANCH $b RETIRED sha=$sha"
            $rbChanged = $true
        }
        $script:SgbState.Branch = $BranchName
        if ($rbFailed.Count -gt 0) {
            Write-SgbResult -Status 'FAILED' -Code 'BRANCH_NOT_RETIRED' -Message ("not retired: " + ($rbFailed -join '; ')) -SafeNext 'TIP_MISMATCH: the branch moved, re-read its tip and decide again; CHECKED_OUT: switch the NAS tree away first'
        } elseif (-not $rbChanged) {
            $script:SgbState.Noop = $true
            Write-SgbResult
        } else {
            $script:SgbState.Published = $true
            $script:SgbState.Verified = $true
            Write-SgbResult
        }
    }

    'delete-branch' {
        # v2.9.0: branch deletion on this two-hop mirror is also two operations,
        # and `git push origin --delete <branch>` only clears the SECOND hop
        # (the true upstream, since 'origin' from the jenkins host points
        # there). The jenkins host's own local branch ref (first hop, from the
        # dev machine's perspective) survives that push and will be re-fetched
        # by the dev machine's next `git fetch`, making deletion look like it
        # silently failed. This action does both steps in the correct order.
        if (-not $BranchName) { throw '-BranchName required for delete-branch' }
        # v2.19.0: a side branch that only ever existed on the NAS has nothing to delete on the second hop; skip it
        # instead of failing, so the first-hop `branch -d` (refuses unmerged) can still clear it.
        $dbUp = Invoke-SSH-Silent -RemoteCmd "cd $RemoteRoot && git ls-remote --heads $UpstreamRemote $BranchName" -ZeroExpected
        # v2.24.1 (SPEC section 4): state first. A branch that is gone on both hops is the requested end state (a retry after a lost response).
        $dbLocal = ("$(Invoke-SSH-Silent -RemoteCmd "cd $RemoteRoot && (git rev-parse --verify -q refs/heads/$BranchName >/dev/null && echo yes || echo no)" -ZeroExpected)" -match 'yes')
        if ((-not $dbUp) -and (-not $dbLocal)) {
            Write-Output "OK delete-branch: '$BranchName' does not exist on $UpstreamRemote or on the NAS main tree; nothing to delete."
            $script:SgbState.Noop = $true
            $script:SgbState.Branch = $BranchName
            Write-SgbResult
        } else {
        if ($dbUp) {
            Write-Output "=== git push $UpstreamRemote --delete $BranchName (second hop) ==="
            Invoke-SSH -RemoteCmd "cd $RemoteRoot && git push $UpstreamRemote --delete $BranchName" -Desc 'push --delete'
        } else {
            Write-Output "=== second hop skipped: '$BranchName' does not exist on $UpstreamRemote (NAS-only branch) ==="
        }
        Write-Output ""
        if ($dbLocal) {
            Write-Output "=== git branch -d $BranchName (first hop, refuses if unmerged) ==="
            Invoke-SSH -RemoteCmd "cd $RemoteRoot && git branch -d $BranchName" -Desc 'branch -d'
        } else {
            Write-Output "=== first hop skipped: '$BranchName' is already absent on the NAS main tree ==="
        }
        Write-Output ""
        Write-Output "OK delete-branch: both hops cleared on the jenkins host."
        Write-Output "Reminder: your OWN dev machine's remote-tracking ref for '$BranchName' is untouched by this."
        Write-Output "Run 'git fetch $UpstreamRemote --prune' on your dev machine to clear it there too."
        if ($dbUp) { Add-SgbSideEffect "deleted branch $BranchName on $UpstreamRemote (second hop)" }
        if ($dbLocal) { Add-SgbSideEffect "deleted branch $BranchName on the NAS main tree (first hop)" }
        $script:SgbState.Branch = $BranchName
        Write-SgbResult
        }
    }
}
} catch {
    # A mutating action reports every failure through the one result function (BLOCKED / FAILED); the rest rethrow as before.
    if ($Action -in $mutatingActions) { Write-SgbError -ErrorRecord $_ } else { throw }
} finally {
    if ($lockToken) {
        Exit-RemoteLock -RemoteRoot $RemoteRoot -Token $lockToken
    }
    # v2.32.0: close our git queue sheet row with the result (never fails the call).
    if ($script:SgbQ.On -and -not $script:SgbQ.Finished) {
        try {
            if ($script:SgbLastCode -eq 'UPLOAD_BASE_STALE') { Add-SgbQPushedUnder }
            Complete-SgbQueue
        } catch { [Console]::Error.WriteLine("WARN: git queue row not closed: $($_.Exception.Message)") }
    }
}
if ($script:SgbExit) { $obExitCode = $script:SgbExit; break }
if ($Action -eq 'outbox-drain' -and -not $DryRun) {
    $script:SgbObDid = $false
    $obLeft = @(Get-SgbOutboxPending $RemoteRoot | Where-Object { -not $script:SgbObSeen.ContainsKey($_.Token) })
    if ($obLeft.Count -gt 0) {
        $LockTimeoutSec = 0
        Initialize-SgbObTryOnce
        $QueueToken = ''
        $obAgain = $true
    }
}
} while ($obAgain)
# ob-2/ob-3: any other mutating call that held the lock is a lock holder too. After it released the lock (its own result is already
# printed, its exit code is not touched) it looks at the table and, when rows are pending, hands them to one quiet outbox-drain
# that tries the lock once. Output of that drain is discarded, so the caller still sees its own result JSON as the last line.
if ($Action -in $mutatingActions -and ($Action -notin @('outbox-submit', 'outbox-drain') -or $obExitCode) -and -not $localOnlyAction -and -not $DryRun -and $lockToken) {
    Invoke-SgbObQuietDrain $PSBoundParameters
}
# a lock holder whose own result was not a success has handed over above; now it ends with its own exit code
if ($obExitCode) { exit $obExitCode }
