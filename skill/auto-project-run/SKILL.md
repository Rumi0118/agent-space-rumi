---
name: auto-project-run
description: Script of the personal /auto-project-run command. Ships list_runnable.py, which lists the runnable items for run mode step run-1. The archive mechanics live in [[project-run]].
version: v0.6.0
metadata:
  asset_type: script
  asset_class: skill
  asset_kind: functional
---

# auto-project-run

Deterministic helper for the personal command `commands/auto-project-run.md`; shared mechanisms live in [[project-run]].

## Archiving and the prefix check

The archive mechanics (`archive_item.py`, including `--base` and `--rename`, and `check_archive_prefixes.py`) are not shipped here: they belong to [[project-run]] (`skills/project-run/script/`, SKILL section 9), where `/project-run` closeout and `/auto-project-run` review-2 both use them.

## list_runnable.py

```
python3 script/list_runnable.py <project-root> [--base <folder>]
```

Run mode step run-1. Read-only. Walks `items/` (base inferred from `STATE.md` links, or given by `--base`), takes every file-form `<prefix>-x.md` and folder-form `<prefix>-x/item.md` whose prefix is `todo-`, `contract-`, `plan-`, `execute-` or `qa-`, and classifies it by the item handoff sections defined in `commands/auto-project-run.md`:

- `open-ruling`: a `- [ ]` line under a `## <U+5F85><U+88C1><U+6C7A>` heading.
- `no-instruction`: no `## <U+57F7><U+884C><U+6307><U+793A>` heading with a segment title (a `#` heading line inside it, any level) lacking `<U+53D6><U+4EE3>`.
- otherwise runnable.

Output: `RUNNABLE <path>` or `SKIP <reason> <path>` per item, then `RUNNABLE-COUNT <N>`. Exit 0; 2 on bad arguments or a base that cannot be inferred.

## Provenance and limits

- Python 3 standard library only, pure ASCII, forward-slash relative paths.

## Tests

`python3 tests/list_runnable_test.py` (unittest, builds a throwaway project in a temp directory) and `python3 tests/command_refs_test.py` (checks `commands/auto-project-run.md` keeps routing to the shared mechanisms and this skill ships only `list_runnable.py`).

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `README.md` -- understand the intended outcome.
2. Check the personal LLM wiki for any prior caveat matching the current task.
3. Use the capabilities listed above to reach the outcome.
4. Self-review against `README.md`'s goal bullets before declaring done.
5. If a new error or caveat surfaces that future runs should avoid, record it via `/wiki-save` to the personal LLM wiki instead of an asset-local file.
6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
7. Deliver only when the goal bullets are satisfied.
