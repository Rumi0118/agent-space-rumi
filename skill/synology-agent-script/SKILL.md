---
name: synology-agent-script
description: Unified agent CLI for general local file operations on this machine (skills-* / memory-* / archive-move / guarded-replace / git-sync-* actions). Split out of synology-git-tools -- git-* and todo-* responsibilities live elsewhere (synology-git-backend.ps1 directly, or script-steward.ps1). Boundary: this script owns local file manipulation and plain (non-git) file transfer to NAS shares, plus the local-clone-vs-NAS sync orchestration (git-sync-*) that calls into the backend for its NAS-side leg; synology-git-backend.ps1 owns the git/ssh-backed mutations themselves. The two collaborate (e.g. skills-delete and git-sync-* both call into the backend) but don't duplicate each other's scope.
version: v1.15.0
metadata:
  asset_type: script
  asset_class: script
  asset_kind: functional
---

# synology-agent-script

## Loading

When this asset is loaded, before doing any work:

1. Read `README.md` to confirm what "done" looks like for the current session.
2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.

This asset is a script bundle. The AI-facing capability is `synology-agent-script.ps1` and its actions below; this SKILL.md is the entry map, not the runtime.

## Actions

All actions are invoked via `synology-agent-script.ps1 -Action <name>`.

**skills-* (local/remote skill index)**
- `skills-drift`       [-JsonOut]
- `skills-sync-folder` -Name
- `skills-add`         -Name [-Kind]
- `skills-delete`      -Name
- `skills-init`        [-ConfigPath]
- `skills-show-config`

**memory-* (project memory files)**
- `memory-read`         -FileName
- `memory-write`        -FileName -LocalFile
- `memory-list`
- `memory-find`         -Pattern
- `memory-update-index` -Slug -Line

**archive-move (local folder -> NAS network share, plain file copy)**
- `archive-move` -LocalPath [-DestShare]
- `executions-audit` [-ExecutionsDir] [-Archive [-DestShare]]

**guarded-replace (all-or-nothing literal batch replace)**
- `guarded-replace` -LocalFile [-RulesJson | -RulesFile]

**git-sync-* (local/NAS branch convergence)**
- `git-sync-status`      -RepoName -ClonePath -RemoteRoot -Branch [-JsonOut]
- `git-sync-ff`          -RepoName -ClonePath -Branch
- `git-sync-test-merge`  -RepoName -ClonePath -Branch
- `git-sync-upload-ahead` -RepoName -ClonePath -RemoteRoot -Branch [-TempWorktree]
- `git-sync-branches`    -RepoName -ClonePath -RemoteRoot [-Branches a,b] [-PruneStale] [-Branch <base>]
- `git-archive-branches` -RepoName -ClonePath -RemoteRoot -Branches a,b
- `git-delete-branches`  -RepoName -ClonePath -RemoteRoot -Branches a,b [-Bundle]
- `git-snapshot-backup`  -RepoName -ClonePath -RemoteRoot [-Align]
- `py3-shim-install`      [-ShimDir <dir>] [-PythonHome <dir>] [-AddToBashrc [-BashrcPath <file>]]
- `git-fix-final-check`  [-Repos a,b] [-CloneRoot <dir>] [-RemoteBase <posix dir>] [-Branch <base>]

**meta**
- `describe` -- returns JSON: { name, version, actions[] }

## git-sync-branches

`git-sync-branches` (v1.5.0) makes every branch (all of `refs/heads` on the three layers, or the `-Branches` list) the same SHA on the
local clone, the NAS tree and upstream, never forced, without native ssh. Clone <-> NAS goes through the clone's `origin`
(push when the NAS lacks the branch or is behind, fetch when the clone lacks it or is behind); NAS <-> upstream goes through the
backend's `branch-heads` / `push-branch` (synology-git-backend v2.29.0); the clone leg runs again so upstream-only branches reach the clone.
A branch checked out behind on either side is left to `git-sync-ff` / `git-sync-upload-ahead`; diverged tips, upstream refusals
(including the secret scanner) and missing layers are reported per branch in `state`. Output is one JSON line
`{ok, repo_name, branch_count, missing_count, mismatch_count, stale_tracking, branches:[{name, clone, nas, upstream, state}]}`;
`ok` needs both counts 0, otherwise exit 1. `stale_tracking` lists `git remote prune --dry-run origin` refs, report only.
`-PruneStale` (v1.6.0) handles each stale `origin/X` before syncing: deleted (`pruned`) when a local branch contains its tip or
`git cherry <base> <tip>` (base `-Branch`, default `master`) shows nothing unmerged; otherwise local `X` is created at the tip (`restored`)
and synced in the same run; a local `X` that does not contain the tip is left (`kept`). The three lists are added to the JSON.
Live test: `tests/git-sync-branches.tests.ps1`.

## git-delete-branches

`git-delete-branches` (v1.7.0) is the closing route for a branch that has ended: it deletes `<b>` on the clone, the NAS tree and upstream,
never forced. The branch must hold the same tip on every layer that has it (`tips-differ` is refused), must not be checked out
(`checked-out`), and master/main are refused (`refused-main`). Without `-Bundle` it is for a branch whose content is already in main.
With `-Bundle` the NAS tip is first saved by the backend's `bundle-branch` to `/home/jenkins/git-bundles/<repo>/<branch with / as __>-<sha12>.bundle`
and proved restorable; a branch that is not BUNDLED is never deleted (`not-on-nas`, `bundle-*`). The delete is the backend's `retire-branch`
(NAS + upstream, sha-guarded), then the clone drops its own `<b>` and `origin/<b>`. Output: one JSON line
`{ok, repo_name, deleted_count, failed_count, branches:[{name, state, sha, bundle?}]}`; `ok` needs every state RETIRED or ALREADY, else exit 1.
Live test: `tests/git-archive-snapshot.tests.ps1 -Only D`.

## py3-shim-install

`py3-shim-install` (v1.14.0) gives Git Bash a working `python3` and `python`. It writes two extensionless bash shims into `-ShimDir` (default `~/.claude/py3-shim`). Each shim exports `PYTHONHOME` (the highest `%LOCALAPPDATA%\Programs\Python\Python3*` that holds `python.exe`, or `-PythonHome`) and `PYTHONUTF8=1`, converts any argument of the form `/<drive>/...` to `<drive>:/...` with `cygpath -m` (so a `/c/...` script path works under `MSYS_NO_PATHCONV=1`), then runs that `python.exe`. Install is idempotent: a file is rewritten only when its content differs. `-AddToBashrc` appends a marker block (`py3-shim-install begin` .. `end`) that puts the shim directory first on PATH in `-BashrcPath` (default `~/.bashrc`); the result field `bashrc` is `added`, `present` (marker already there, file untouched) or `skipped` (no `-AddToBashrc`, file never touched). A Git Bash check then runs `python3 -c 'print(40+2)'` with `PYTHONHOME` unset and expects 42. Output: one JSON line `{ok, shim_dir, python_home, files, bashrc, verified}`. Fail-closed: no `python.exe` found gives `{ok:false, reason:'python-not-found'}`, exit 1 and no file written; a failed Git Bash check gives `reason:'verify-failed'` and exit 1. Offline test: `tests/py3-shim-install.tests.ps1`.

## git-fix-final-check

`git-fix-final-check` (v1.15.0) is the one-call three-layer summary for the final check of a git-fix run. For each repo in `-Repos`
(default: agent-framework, agent-knowledge, agent-workspace, agent-space-rumi) it takes the clone at `<CloneRoot>/<repo>` (default
`CloneRoot` is `~/.claude`) and the NAS repo at `<RemoteBase>/<repo>` (default `RemoteBase` is `/home/jenkins`), and prints one line:
`REPO <name> porcelain=N local=<sha> nas=<sha> upstream=<sha> nas_dirty=N branch_count=N missing_count=N mismatch_count=N`, with a
trailing `reason=<list>` when the repo is not consistent. The last output line is JSON `{"ok":bool,"mismatched":[...]}`. Exit 0 only when
every repo is clean and all three HEADs are equal and there is no missing or mismatching branch; otherwise exit 1 and the repo is listed.
Reasons: `no-clone`, `local-dirty`, `nas-unreachable` (a non-POSIX `-RemoteBase` is rejected without opening ssh), `nas-dirty`,
`head-mismatch`, `branch-mismatch`, `branch-sync-failed`. The local side runs plain `git -C` inside the process, so it is not affected
by `MSYS_NO_PATHCONV=1`. The HEADs are read before `git-sync-branches` runs, because that action aligns branches and would hide a difference.
Live test: `tests/git-fix-final-check.tests.ps1`.

## git-archive-branches / git-snapshot-backup

`git-archive-branches` (v1.6.0) is the closing route for branches that will not be merged: the backend's `archive-branch`
(synology-git-backend v2.30.0) moves each NAS+upstream-equal branch to `archive/<b>` on both hops, then the clone fetches `archive/<b>`
and drops its own `<b>` (sha-guarded) and `origin/<b>`. A clone copy that differs from the NAS (`clone-differs-from-nas`), is clone-only
(`clone-only`) or is checked out (`clone-checked-out`) is refused before anything moves. Output: one JSON line
`{ok, repo_name, archived_count, failed_count, branches:[{name, state, archive, sha}]}`; `ok` needs every state ARCHIVED or ALREADY, else exit 1.

`git-snapshot-backup` (v1.6.0) backs up the clone's uncommitted state (tracked changes and untracked, non-ignored files) as a commit on
`backup/pre-sync-<UTC ts>-clone` built with a temporary index (parent HEAD; real index and tree untouched), pushes it to the NAS and upstream
(backend `push-branch`) and verifies it on both. `-Align` then copies the changed files to `C:\ClaudeCode\tmp\.trash\<date>\<repo>-<ts>\` and
runs `reset --hard HEAD` + `clean -fd` (ignored files kept). A clean tree prints `snapshot: null`. Output: one JSON line
`{ok, repo_name, snapshot, sha, head, files, nas, upstream, aligned, copy, reason}`; a branch not verified on both hops is `ok:false`
(exit 1) and the tree is not aligned. Live test: `tests/git-archive-snapshot.tests.ps1`.

## archive-move implementation note

`archive-move` is a single "move" action: compress `-LocalPath` into a sibling
`.zip`, copy that zip to `-DestShare` (default: `archiveShareRoot` in config;
a plain UNC network-share path -- no git/ssh, no synology-git-backend.ps1
involvement, since the destination isn't a git-tracked repo path), verify via
SHA256 that the copied file matches the local zip, and only then remove both
the original `-LocalPath` folder and the local zip. If the hash check fails,
nothing local is deleted and the action throws -- the local original and the
zip are left in place for inspection/retry.

Config note (v1.3.7+): `Get-Config` backfills any field that is missing (or null)
in an older `config.json` -- e.g. `archiveShareRoot` -- with the built-in default,
in memory only; the file itself is never rewritten. An explicitly empty value is
kept, and `archive-move` then fails with a message naming `archiveShareRoot` and
`-DestShare`. If the destination share is unreachable from this machine, pass
`-DestShare <path>` or fix `archiveShareRoot` in the config.

This is deliberately one call, not "archive here, then separately ask the
user to delete the original" -- a user-directed single "move" intent should
not be split into a step this script does and a step it asks the user to do
by hand just because the destructive half of it is harder to express safely.
The safety net is the hash verification gate, not a human-in-the-loop delete
step.

## executions-audit implementation note

`executions-audit` lists, and with `-Archive` archive-moves, the executions
artifact directories that are cleanup candidates. A candidate is a directory
at depth 1 or 2 under `-ExecutionsDir` (default: the executions directory under the user's Claude home)
whose name equals the `execution_id` of a COMPLETE record in `_audit.log`
(tab-separated: timestamp, execution_id, COMPLETE, ...). Malformed lines are
skipped; a file is never a candidate.

- Default: list only. One `CANDIDATE <path>` line per candidate, then
  `EXECUTIONS-AUDIT complete=<n> candidates=<m>`. Nothing is changed.
- Fail-closed: a missing `-ExecutionsDir` or a missing `_audit.log` exits
  non-zero, names the path, and prints no CANDIDATE line.
- `-Archive [-DestShare]`: each candidate goes through the existing
  `archive-move` flow only (zip, SHA256-verified copy, then the original is
  removed by that flow). The destination is
  `<DestShare>\<parent dir name>\<leaf>.zip`; a root-level candidate uses the
  executions dir's own name as the parent. If that zip already exists the
  candidate is reported as `SKIP-EXISTS <path>`, the original is kept and the
  existing zip is not overwritten. The final line adds `archived=N skipped=M`.
- The action code itself contains no delete call; the only removal is the one
  inside `archive-move`.

## guarded-replace implementation note

`guarded-replace` takes a JSON array of `{Find, Replace, Count}` rules (inline
via `-RulesJson`, or from a file via `-RulesFile`) and applies them to
`-LocalFile` as literal (non-regex) string replacements. Before touching the
file, it counts the ACTUAL occurrences of every rule's `Find` string and
compares that to the rule's expected `Count`; if even one rule's actual count
doesn't match, the whole batch is rejected -- nothing is written, exit is
non-zero, and the mismatch report lists every rule's expected vs. actual
count. Only when every rule's count matches does it apply all the
replacements and write the file.

This exists to close a specific class of mistake: a bare global find/replace
(e.g. `sed` without a hit-count check) silently touches every occurrence of a
literal string, including ones that carry a different meaning than the one
the caller intended to change (a current index entry vs. an unrelated
historical-narrative reference that happens to share the same substring).
Requiring an expected count up front forces the caller to already know how
many places should change, and the all-or-nothing gate means a wrong
assumption about that count fails loudly before anything is corrupted,
instead of silently over- or under-matching.

Implementation note: the JSON parsing must call
`ConvertFrom-Json -InputObject $rulesText` (explicit parameter), not the
piped form `$rulesText | ConvertFrom-Json` -- the piped form was observed to
hand back a multi-element JSON array as a single un-enumerated pipeline
object, making `.Count` and per-rule property access silently wrong.

Purely local file operation -- no git/ssh involvement, consistent with this
asset's boundary (synology-git-backend.ps1 owns anything that needs a
git-tracked remote path).

## git-sync-* implementation note

Mechanizes the close-check-rumi step 2 local-clone-vs-NAS sync check that was
previously done by hand each run. `git-sync-status` classifies a repo's local
clone against its NAS/origin leg into one of `OK` / `LOCAL_AHEAD` /
`LOCAL_BEHIND` / `DIVERGED` / `DIRTY` / `NO_LOCAL_CLONE` / `NAS_UNREACHABLE`;
the NAS-side leg is read via the backend's `nas-rev-sync` action (a single
SSH round trip), degrading to `reachable=false` rather than throwing when the
NAS is unreachable -- `NAS_UNREACHABLE` is checked after `DIRTY` (DIRTY still
wins even when the NAS is unreachable) and before the ahead/behind axis,
since that axis's correctness depends on NAS leg confirmation. Since v1.12.0, when `-RemoteRoot` is a Git Bash (MSYS) rewrite of a POSIX path that ends in `/home/...`
(install root `C:/Program Files/Git`, `C:/Program Files (x86)/Git`, `C:/Git`, `C:/msys64`, `C:/msys2`, `C:/cygwin64` or `C:/cygwin`),
the wrapper strips the install root before it dispatches any action, prints an ASCII `NOTE` on stderr, and goes on
(the NAS leg is not skipped and nothing aborts). A rewrite that is not followed by `/home/` keeps the earlier behaviour: the NAS leg
is skipped and a one-line stderr warning explains why (v1.3.4+; use `MSYS_NO_PATHCONV=1` or a leading `//`);
other non-POSIX values (local test fixtures) stay quiet. `git-sync-ff`
fast-forwards a `LOCAL_BEHIND` clone. `git-sync-
test-merge` trial-merges a `DIVERGED` clone (`merge --no-commit --no-ff`,
always aborted afterward) to see what a real merge would produce without
touching real history: a real conflict or a clean-but-tree-still-differs
result both stop and report for human judgment; only a clean merge whose
tree is identical to the NAS tree auto-aligns. `git-sync-upload-ahead`
uploads a `LOCAL_AHEAD` clone's unique commits to the NAS via the backend's
`sync-upload-ahead` action (content always read from the git-committed blob
via `git show HEAD:<path>`, never the working tree, and force-normalized to
LF -- `core.autocrlf` can silently reintroduce CRLF into a working-tree
read) and then aligns the local clone onto the result. Since v1.7.1 the LF
normalization applies to text only: a binary blob (one that holds a NUL byte
or is not valid UTF-8, e.g. PNG or exe) is uploaded byte for byte, unchanged
-- no CR/CRLF rewrite, no trailing LF (tests `binary-png-roundtrip-exact`,
`binary-exe-roundtrip-exact`).

Since v1.12.0 the `git-sync-upload-ahead` commit message keeps its first line
(`sync: upload N file(s), delete M file(s) from <repo> (<branch>)`) and then carries the full message (`%B`: subject, body and
trailers such as `Co-Authored-By`) of every commit in `origin/<Branch>..HEAD`, in `git log` order, separated by blank lines,
so a commit-body check on the NAS side sees the real bodies.

`git-sync-upload-ahead -TempWorktree` (v1.3.6+, opt-in) forwards the switch to the backend's `sync-upload-ahead -TempWorktree` (publish via a throw-away detached worktree when the NAS main tree is dirty with unrelated changes; see synology-git-backend v2.15.0 for refusal rules and caveats). Without it nothing changes.

`git-sync-upload-ahead` always passes `-Force` to the backend's
`sync-upload-ahead`. The backend's baseline guard ("no baseline recorded")
refuses every already-tracked file, because the content is a committed blob
uploaded to a fresh GUID staging path that has no baseline -- so the guard can
never be satisfied and protects nothing here. An ancestor check replaces it:
the action first fetches `origin/<branch>` (a failed fetch is fail-closed: it
refuses before any backend call, because a stale ref would make the check
unreliable), then runs `git merge-base --is-ancestor origin/<branch> HEAD`; if
`origin/<branch>` is not an ancestor of HEAD (the clone has DIVERGED), it does
not upload over the NAS-side commits the clone has not seen: since v1.4.0 a
diverged clone with a clean working tree is rebased onto `origin/<branch>`
first (see below), and only a dirty tree or a conflicting rebase refuses (merge
`origin/<branch>` yourself with `git merge`; `git-sync-test-merge` only
previews it). The guard has known limits: it does
not lock the NAS between the check and the upload, and it only sees committed
NAS state, so uncommitted changes in the NAS working tree for the same path are
not detected.

Since v1.3.8 the same call also passes `-BaseCommit <origin/<branch> tip>` (the
commit just fetched and proven an ancestor of HEAD). The backend (v2.22.0+)
uses it to refuse any file that upstream changed after that commit, even though
the force switch is set, and prints the changed lines; this closes the race the
ancestor check cannot see (upstream moved between the fetch and the upload). A
backend older than v2.22.0 rejects the unknown parameter, so the call fails
closed instead of uploading unguarded.

Since v1.3.9 the call also reads the real upstream tip from the NAS leg
(`nas-rev-sync` `upstream_sha`) and compares it with that base before anything
is uploaded. When the NAS main tree lags upstream, the base from `origin/<branch>`
is not the real tip: that case is handled by the v1.4.0 chain below (v1.3.9
only stopped with `MAIN TREE LAGS UPSTREAM` and named the remedy). A main tree
ahead of upstream stops with `NOT PUSHED TO UPSTREAM`; a real tip that cannot
be read fails closed (the upstream cannot be verified).

Since v1.4.0 `git-sync-upload-ahead` walks the whole publish chain itself,
using only existing backend actions (`nas-rev-sync`, `merge-ff`,
`sync-upload-ahead`, `verify-published`) and non-destructive git commands; no
action was added and the backend is unchanged. In order:

1. Before the upload: when the NAS leg shows the NAS main tree (the clone's
   `origin`) strictly behind the real upstream tip (`MAIN TREE LAGS UPSTREAM`),
   run the backend `merge-ff -BranchName origin/<branch>` (fast-forward only,
   no push) and `git fetch origin`, so `origin/<branch>` is the real tip and
   the `-BaseCommit` above is right. If the backend refuses (for example
   another session's uncommitted tracked files on the NAS main tree), nothing
   is uploaded, nothing is reset, stashed or cleaned, and the error carries the
   refusal text.
2. A diverged clone (`origin/<branch>` not an ancestor of HEAD) with a clean
   working tree has its commits rebased onto `origin/<branch>`; only its own commits'
   files are uploaded. A dirty working tree is not rebased and a conflicting
   rebase is aborted; both refuse with the local branch unchanged and nothing
   uploaded.
3. The upload reads each file from the HEAD sha taken just before it
   (`git show <sha>:<path>`), not from whatever HEAD is later.
4. After the upload: if the NAS main tree still lags (always after
   `-TempWorktree`), `merge-ff -BranchName origin/<branch>` again and fetch;
   the published commit (the backend's `PUBLISHED sha:`, else the origin tip)
   must be on `origin/<branch>`, and the backend `verify-published -Commit
   <sha>` must confirm it on upstream.
   Before each `git status --porcelain` dirty check (also in the diverged rebase) the wrapper runs `git update-index -q --refresh`, so a file whose mtime changed but whose content did not is not reported as dirty.
5. Only then is the local clone aligned (`checkout -B <branch> origin/<branch>`, no backup branch: everything it drops is already published), and only with a clean working tree
   and no local commit outside this upload. The result JSON reports `head_sha`
   (the new upstream tip), `upstream_tip`, `published_sha` and `verified:true`.

A failed alignment returns `ok:false` with a `reason` and leaves the local
clone untouched: `main-tree-not-fast-forwarded` (the backend refused
`merge-ff`; the upload itself is already published), `verify-published-failed`,
`published-not-on-origin`, `dirty-worktree` (exit 0; since v1.11.0 the result carries `verified:true`, `published_sha`, `local_aligned:false` and the `dirty_files` list, because verify-published already confirmed the upload before the local check),
`unpublished-local-commits` (another session's commits in the same clone,
listed by sha in `unpublished_commits`, which aligning would drop) and
`head-not-upstream-tip`. Every `ok:false` except `dirty-worktree` exits 1.
Since v1.8.0 a failure the backend leaves no queue row for is recorded in the
git queue sheet as `FAIL:<CODE>` through the backend's
`record-note -Result FAIL:<CODE>`, exactly once: a pre-check that stops before the backend call, and
a local alignment failure after the backend row already says OK (the `reason`
list above, `checkout -B` failure included). The success path and a failure of
the backend's own upload record nothing here. A failure of `record-note` itself
only prints a WARN line; the original result and exit code do not change.
Since v1.13.0 the recorded Detail names the branch, the local head, the origin tip, the published sha and the blocking, conflicting or dirty files, so the row alone says what to fix.
Manual handling after a wrapper failure (a rebase, a merge, a push you do by
hand) is recorded the same way with `record-note`: an attempt that failed uses
`-Result FAIL:<CODE>` and never only `NOTE`; a handling that succeeded stays
`NOTE`.
Tests: `tests/git-sync-upload-ahead.tests.ps1 -Only
lagging-main-tree-merge-ff | diverged-rebase-publish | align-to-published-tip |
unpublished-local-commit-kept | merge-ff-refused-stops | diverged-refused`
(offline, `tests/fixtures/stub-backend-chain.ps1` models upstream, the NAS main
tree and the clone with bare repos) and `tests/self/upload-ahead-publish-chain.ps1`.

Every realignment of `git-sync-ff` and the auto-align path of `git-sync-
test-merge` first creates a timestamped
`backup/pre-sync-<yyyyMMdd-HHmmss>` branch at the pre-realignment HEAD before
any `checkout -B` -- the local clone's prior state is always recoverable
from that branch, never force-discarded.

## skills-delete implementation note

`skills-delete` performs the whole asset-set-mandated archive flow (remote
tar.gz upload to `08-archive/skill/<name>-archived-<date>.tar.gz`, removal of
the original path, commit, push) through `synology-git-backend.ps1`'s
`write` and `remove-commit` actions -- it never shells out to raw
`ssh ... git rm / commit / push` itself. This means it correctly acquires
the backend's remote mutex lock for its mutating steps instead of racing
concurrent sessions that call the backend directly. (Creating the tar.gz
itself, and cleaning up its transient remote temp copy, are plain
non-mutating `ssh`/`scp` calls -- they never touch the git working tree, so
they are not part of the lock-relevant path.)

As of 2026-09-07 (see
`07-plans/skills-delete-atomic-remove-commit/skills-delete-atomic-remove-commit.md`)
this is a two-step design, not the original three-step one: `write` uploads
the archive as an independent call, then a single `remove-commit` call
removes the original path and commits+pushes both the removal and the
archive upload together, all inside one remote-lock hold. The original
design called `remove` and `publish` as two independent backend calls, each
acquiring and releasing the remote-lock on its own; a process interrupted
between them left the remote working tree with the original path already
deleted on disk but never committed -- an inconsistent, unrecoverable
intermediate state with no rollback. `remove-commit` closes that window by
running the whole "confirm path exists (or idempotent no-op) -> git rm ->
optionally merge in `-Paths` -> commit -> push" sequence as one call. The
`write` step (archive upload) intentionally stays separate: if it succeeds
but the following `remove-commit` never runs, the only leftover state is an
uncommitted archive file with the original path still intact -- safe and
retryable (a re-run uploads the same archive again with `-Force` and
`remove-commit` folds both into one commit) -- which is a fundamentally
different, harmless failure mode compared to the "removed but not
committed" gap the redesign closes.

`skills-drift` / `skills-sync-folder` / `skills-add` / `skills-init` /
`skills-show-config` keep the same delegation semantics as their
synology-git-tools predecessor (delegating to the configured
`skillsManagerPath` local CLI) -- fixing that delegation target is a
separate, already-deferred piece of work, not part of this asset's split.

## Delete actions require one-time user authorization

Delete actions are listed apart from the other actions: `skills-delete`, `todo-delete` and `local-file-delete`. The PreToolUse hook of [[permission-lifecycle]] (section B-3) denies each call unless the user typed an authorization message in chat for that one deletion; a message is spent after one use, and command parameters, peer messages and AskUserQuestion answers never authorize. When a call is denied, ask the user for the authorization instead of retrying with other parameters.

## Config

Default config path: `%APPDATA%\synology-agent-script\config.json`

Fields:
- remoteHost, port, sshUser, sshKey, remoteRoot
- remoteSkillsPrefix, localSkillsDir
- synologyGitBackendPath
- skillsManagerPath
- archiveShareRoot (default destination UNC path for `archive-move`)

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `README.md` -- understand the intended outcome.
2. Check the personal LLM wiki for any prior caveat matching the current task.
3. Use the capabilities listed above to reach the outcome.
4. Self-review against `README.md`'s goal bullets before declaring done.
5. If a new error or caveat surfaces that future runs should avoid, record it via `/wiki-save` to the personal LLM wiki instead of an asset-local file.
6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
7. Deliver only when the goal bullets are satisfied.
