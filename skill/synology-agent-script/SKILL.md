---
name: synology-agent-script
description: Unified agent CLI for general local file operations on this machine (skills-* / memory-* / archive-move actions). Split out of synology-git-tools -- git-* and todo-* responsibilities live elsewhere (synology-git-backend.ps1 directly, or script-steward.ps1). Boundary: this script owns local file manipulation and plain (non-git) file transfer to NAS shares; synology-git-backend.ps1 owns git/ssh-backed mutations against the NAS git repos. The two collaborate (e.g. skills-delete calls into the backend) but don't duplicate each other's scope.
version: v1.0.0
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

**meta**
- `describe` — returns JSON: { name, version, actions[] }

## archive-move implementation note

`archive-move` is a single "move" action: compress `-LocalPath` into a sibling
`.zip`, copy that zip to `-DestShare` (default: `archiveShareRoot` in config;
a plain UNC network-share path -- no git/ssh, no synology-git-backend.ps1
involvement, since the destination isn't a git-tracked repo path), verify via
SHA256 that the copied file matches the local zip, and only then remove both
the original `-LocalPath` folder and the local zip. If the hash check fails,
nothing local is deleted and the action throws -- the local original and the
zip are left in place for inspection/retry.

This is deliberately one call, not "archive here, then separately ask the
user to delete the original" -- a user-directed single "move" intent should
not be split into a step this script does and a step it asks the user to do
by hand just because the destructive half of it is harder to express safely.
The safety net is the hash verification gate, not a human-in-the-loop delete
step.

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

1. Read `README.md` — understand the intended outcome.
2. Check the personal LLM wiki for any prior caveat matching the current task.
3. Use the capabilities listed above to reach the outcome.
4. Self-review against `README.md`'s goal bullets before declaring done.
5. If a new error or caveat surfaces that future runs should avoid, record it via `/wiki-save` to the personal LLM wiki instead of an asset-local file.
6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
7. Deliver only when the goal bullets are satisfied.
