---
name: synology-git-backend
description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
version: v2.11.4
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

This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 18 contract actions; this SKILL.md is the entry map, not the runtime.

## Capabilities

- **18 contract actions** -- status / read / write / list / remove / publish / describe / rev-parse / diff-paths / find / grep / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit. Every write action goes through baseline-guard (`.basehash` sidecar, `remove`/`remove-commit` excepted -- deletion has no content to hash). `archive-plan` uses a same-day / same-basename collision guard; `revert-and-sync` uses a merge-commit / history-depth guard.
- **`write-commit` action (v2.10.0+)** -- single-file atomic "taxonomy check -> baseline freshness check -> scp -> scoped commit -> push", holding one remote-mutex for the whole sequence. Eliminates the race window where two sessions interleave a separate `write` + `publish` on the same file and clobber each other. On a stale baseline, downloads the current remote content to `<LocalFile>.remote-latest` for the caller to read (no auto-merge, no auto-retry). A push failure (not a rebase failure) only warns; the local commit already stands.
- **`remove-commit` action (v2.11.0+)** -- single-path atomic "confirm existence (idempotent success if already gone) -> git rm (optionally folding in already-written `-Paths` from the same batch) -> scoped commit -> push", holding one remote-mutex for the whole sequence. Eliminates the "deleted but not committed" intermediate state a separate `remove` + `publish` can leave mid-interruption. No-op with no pending changes reports idempotent success (no empty commit); a push failure only warns, no rollback.
- **TAXONOMY rule engine (v2.0.0+)** -- `write` refuses paths that violate remote `TAXONOMY.rules.json`; `-Force` does NOT bypass. Only triggers when `-RemoteRoot` equals the claude-skills repo path.
- **publish -Paths scoped commit (v2.1.0+)** -- `git commit -F msg -- <paths>` guarantees commit range equals the `-Paths` set.
- **auto-skill-sync (v1.5.0+)** -- every claude-skills action silently pulls conflict-free lagging governed files and refreshes their sidecar before running the requested action.
- **PreToolUse version-check hook (v2.2.0+)** -- `hooks/hook-pretooluse-version-check.ps1` denies Edit / Write / MultiEdit / NotebookEdit on governed files when the sidecar shows no local edits and the remote HEAD has moved since the last sync. Registered via `~/.claude/settings.json` PreToolUse array.
- **Companion `validate-taxonomy.ps1`** -- pre-flight rules.json coverage checker (exit 0/1/2/3 for clean / parse-fail / unmatched / denied).
- **`archive-plan` action (v2.4.0+)** -- one-shot archive: tar.gz a local plan file or evidence dir, upload to `08-archive/plans/<basename>-archived-<YYYYMMDD>.tar.gz`, delete local source + sidecar. Refuses same-day / same-basename collision unless `-Force`. Does NOT auto-publish. Uses `tar --force-local` (v2.11.2+) so a Windows drive-letter local path (e.g. `C:\...`) is not misparsed by GNU tar as a remote `host:path` spec.
- **`revert-and-sync` action (v2.5.0+)** -- one-shot revert: `git revert HEAD~N..HEAD --no-edit` (linear only) -> forward-only push -> prints touched-path list for caller to re-read manually. Refuses `-Count <= 0`, merge commits in the top N, or shallow history.
- **`publish-noise-guard` (v2.5.0+, publish behavior)** -- when `-Paths` is scoped, publish refuses if the remote working tree has any status entry outside that scope. Prevents accidentally sweeping another session's in-progress changes. Fail-closed; no auto-stash.
- **`push-files` action (v2.7.0+)** -- multi-file batch upload in a single mutex-held operation; `-FileMapFile` points to a local JSON array of `{local, remote}` pairs. Two zero-side-effect precheck rounds (taxonomy, then baseline) across all entries before any scp begins.
- **remote mutex lock (v2.6.0+)** -- `write` / `remove` / `publish` / `archive-plan` / `revert-and-sync` / `push-files` / `delete-branch` all acquire an exclusive remote lock before mutating, serializing concurrent sessions against the same repo.
- **`publish -IgnoreNoise` partial-force (v2.9.0+, NEW)** -- explicit opt-in switch: when publish-noise-guard would otherwise refuse due to out-of-scope working-tree noise, `-IgnoreNoise` commits only the `-Paths` files and leaves the noise untouched (no stash, no delete). Every use appends one line to an audit log (`publish-ignorenoise-audit.log` next to the script by default, or `-AuditLogPath`) recording caller, committed paths, and timestamp. Without the switch, behavior is unchanged (hard refuse). This is the first audit-log mechanism this asset ships -- git commit history remains the audit trail for what WAS committed, but noise deliberately left behind needed its own record.
- **`verify-published` action (v2.9.0+, NEW)** -- this repo is a two-hop mirror (dev machine -> jenkins host -> true upstream `git.synology.inc`). This action independently confirms the SECOND hop by comparing the jenkins host's own HEAD to `git ls-remote -UpstreamRemote` run ON the jenkins host, and fails (non-zero exit) on any mismatch or unreadable upstream. Closes the gap where `publish`'s own exit code, or a caller-side `git ls-remote origin`, only ever proved the first hop.
- **`delete-branch` action (v2.9.0+, NEW)** -- does both hops of branch deletion in one call: `git push -UpstreamRemote --delete <branch>` (second hop) then `git branch -d <branch>` (first hop, refuses unmerged), and reminds the caller their own dev machine still needs `git fetch --prune` to clear its remote-tracking ref.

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

Use the absolute path or a single `$backend` variable. Do NOT invent alternate wrap names (`$sgb` / `$tool` / `$be` etc.) -- those miss the allow rule and prompt-storm.

`-Paths` is a comma-separated string (`"a,b,c"`), never a PowerShell array. `-Message` is raw string; `-MessageFile` reads a file.

## Related MEMORY slugs

Update these MEMORY entries whenever this asset changes:

| Slug | What to update |
|---|---|
| `reference-synology-git-backend-tool` | version, capabilities list, refresh SOP, call-convention section |
| `reference-sync-tool` | version in the "preferred tool" section |
| `reference-asset-storage-path-synology-git-backend-script` | local install path if it moves |

## Related assets

- `asset-storage-path` SKILL -- defines the backend contract this script implements
- `synology-agent-script` SKILL -- calls this script's `write`/`remove`/`publish` for its `skills-delete` action
- `script-steward.ps1` (local, non-git, `C:\ClaudeCode\work-script\`) -- a separate physical copy this asset does not govern; kept in sync manually for the two new v2.9.0 actions per its own Contract-recorded decision to stay on a minimal action set otherwise

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `README.md` -- understand the intended outcome for this session.
2. Use the capabilities listed here to reach the outcome.
3. Self-review against `README.md`'s goal bullets before declaring done.
4. If a new caveat surfaces, record it via `/wiki-save` to the personal LLM wiki (asset-set v0.9+: this asset has no `KNOWLEDGE.md`, caveats do not live in an asset-local file).
5. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
6. Deliver only when the goal bullets are satisfied.
