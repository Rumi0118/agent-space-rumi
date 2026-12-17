---
name: auto-project-run
description: Documentation and tests of the personal /auto-project-run command, which picks one item from a project and runs it through /project-run. Ships no script and no hook. The archive mechanics live in [[project-run]].
version: v0.10.0
metadata:
  asset_type: skill
  asset_class: skill
  asset_kind: functional
---

# auto-project-run

Companion of the personal command `commands/auto-project-run.md`; shared mechanisms live in [[project-run]].

## Behavior

`/auto-project-run <project>` picks one pending item of the project (prefix `todo-`, `contract-`, `plan-`, `execute-` or `qa-`) by the ordering considerations in the command file, runs it through `/project-run`, commits and pushes only that item's files, and ends. It does not loop; the command has no `--run` argument and no review mode.

## Archiving and the prefix check

The archive mechanics (`archive_item.py`, including `--base`, and `check_archive_prefixes.py`) are not shipped here: they belong to [[project-run]] (`skills/project-run/script/`, SKILL section 9), where the `/project-run` closeout uses them.

## Tests

`python3 tests/command_refs_test.py` checks that `commands/auto-project-run.md` has no `--run`, review-N or run-N and routes to `/project-run`, and that this asset has no `script/` or `hooks/`. `tests/self/` holds one self-test per README goal bullet.

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `README.md` -- understand the intended outcome.
2. Check the personal LLM wiki for any prior caveat matching the current task.
3. Use the capabilities listed above to reach the outcome.
4. Self-review against `README.md`'s goal bullets before declaring done.
5. If a new error or caveat surfaces that future runs should avoid, record it via `/wiki-save` to the personal LLM wiki instead of an asset-local file.
6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
7. Deliver only when the goal bullets are satisfied.
