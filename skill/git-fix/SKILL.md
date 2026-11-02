---
name: git-fix
description: Repair a DIRTY / out-of-date / diverged agent git clone by following the /framework-install procedure, then judge success by re-running /framework-verify. Covers untracked runtime junk, other sessions' WIP, unpublished edits, and per-item setup refusals.
version: v0.1.0
metadata:
  asset_type: skill
  asset_class: skill
  asset_kind: functional
---

# git-fix

## Loading

Read `README.md` first to confirm the goal. Method details of each step are owned by agent-framework's `framework-lifecycle` skill (`## Install flow`); this file records the order and the judgment calls only.

## Scripts (agent-framework `skills/framework-lifecycle/script/`)

`clean-runtime.ps1 -ClonePath`, `sync-status.ps1`, `restore-published.ps1 -ClonePath`, `deploy-item.ps1 -Op check|create -ItemId <id>`.

## Order

1. `clean-runtime.ps1 -ClonePath <clone>`: removes untracked hook logs (`allow-log.jsonl`, `deny-log.jsonl`) so they do not make the clone `DIRTY`.
2. `sync-status.ps1`, then branch on the state:
   - `OK` -> leave the clone alone.
   - `OUT_OF_DATE` -> `git pull --ff-only`.
   - `DIRTY` -> `restore-published.ps1 -ClonePath <clone>`, quote its output verbatim:
     - exit 0 -> everything was already upstream and is restored; rerun `sync-status.ps1`.
     - exit 1 -> `UNPUBLISHED` files exist. First decide whose they are (below). Yours: commit them to a side branch `wip/<topic>-<yyyyMMdd>` with a pathspec, switch back, report the branch. Someone else's: leave untouched.
     - exit 2 -> refuse; touch nothing.
   - Untracked junk that is not a hook log (for example `__pycache__`): move it to `C:\ClaudeCode\tmp\.trash\<YYYYMMDD>\` (hooks block `rm -rf` and `find -delete`); do not delete.
   - `UNREACHABLE` -> refuse and report the reason.
   - `DIVERGED` -> fetch, check that every file in the extra remote commits already exists locally; all present -> `git merge -s ours origin/<branch>`; any missing -> refuse and list the files.
   - `LOCAL_AHEAD` -> publish through `synology-agent-script` `git-sync-upload-ahead`, then rerun `sync-status.ps1`.
3. Redeploy every manifest item whose `deploy-item.ps1 -Op check` is not `OK`: `-Op create -ItemId <id>`. Never force-overwrite; `CONFLICT` needs the user's explicit consent.
   - `type: skill-setup` (`SETUP_NEEDED` / `SETUP_STALE`) -> `-Op create`; a smoke test can take 180s+, so run it with a long timeout.
   - `REFUSED: UNREACHABLE` / `NEEDS_AUTH` is a per-item refusal: quote the output, continue with the other items.
4. Rerun `/framework-verify` (or `/space-verify` for agent-space-rumi). That result, not steps 1-3, decides success.

## Whose is the dirty file

Check `mtime` against the current time and `git log` / STATE / items for an owner. Modified within the last few minutes, related processes still running, or ownership unclear -> treat as another session's WIP: do not restore, stash, checkout or rebase; report the file list and judgment basis. Only content confirmed as this session's own is committed.

## Publishing a note or fix

The local clone's origin is the NAS working tree, so it cannot push. When the NAS tree is dirty or diverged (other sessions' WIP), push one commit like this on the NAS host: `git fetch origin`, `git worktree add --detach <tmp> origin/master`, apply the change there, `git add` + `git commit --only -- <paths>`, `git push origin HEAD:master`, `git worktree remove` the temp tree. Confirm with `git ls-remote origin master` on the NAS.

## Leftovers

Anything not fixed (setup smoke timeout, other sessions' WIP, a diverged repo) is written as a three-part item (phenomenon / why the agent cannot handle it / suggested next step) in the owning project's `items/`, with its `STATE.md` row.

## Completion

1. Read `README.md`.
2. Follow Order; judge by the final verify.
3. Report briefly in the user's language: what is `OK`, what is still not and why, where it is recorded.
