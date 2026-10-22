---
name: auto-project-run
description: Scripts that take over the purely mechanical steps of /auto-project-run. Currently ships archive_item.py, which archives a finished item of an Index+items project (STATE.md rows, move to archive/, link rewrite) in one call.
version: v0.1.2
metadata:
  asset_type: script
  asset_class: skill
  asset_kind: functional
---

# auto-project-run

Deterministic helpers so the agent does not hand-edit STATE.md and move item files itself.

## archive_item.py

```
python3 script/archive_item.py <project-root> <slug> <basis>
```

- `<project-root>` holds `STATE.md`, `items/` and `archive/`.
- `<slug>` is the item name without the `todo-` prefix (file form `items/todo-<slug>.md` or folder form `items/todo-<slug>/item.md`). Other phase prefixes are not handled.
- `<basis>` is one line without `|`; it becomes the description cell of the new completed-index row.

Effects, in order: remove the pending-table row that links to the item, append a completed-index row dated today, rewrite the number N of every heading count written `(N <U+9805>)` (full-width or ASCII brackets) so that it equals the data-row count of the table under that heading (a heading without such a count is left alone), write STATE.md, move the item to `archive/done-<slug>` (renaming `todo-` to `done-`), then rewrite every link to the old path across the project tree (`.git` and `.prl` are skipped). Output is one `ARCHIVED ...` line.

Exit codes: 0 done; 1 no STATE.md row links to the item (nothing changed); 2 bad arguments. A missing item or an existing archive target raises `ValueError` before anything is written.

Run the project's consistency check (`check-state-items-consistency.ps1`) before and after.

## Provenance and limits

- The seven functions (the six original ones plus sync_heading_counts, produced by the queue task ap-sync-heading-counts) were produced by local or free models through the then-current /project-run-local, which is now retired and replaced by /local-item (one task, one behavior, one top-level function each); the caller-written main only checks arguments and assembles them. Do not hand-patch the functions; fix the task and regenerate it through /local-item.
- Python 3 standard library only, pure ASCII, forward-slash relative paths.
- Not provided yet: the inventory script and the command-file change that calls these scripts.

## Tests

`python3 tests/archive_item_test.py` (unittest, builds a throwaway project in a temp directory).

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `README.md` -- understand the intended outcome.
2. Check the personal LLM wiki for any prior caveat matching the current task.
3. Use the capabilities listed above to reach the outcome.
4. Self-review against `README.md`'s goal bullets before declaring done.
5. If a new error or caveat surfaces that future runs should avoid, record it via `/wiki-save` to the personal LLM wiki instead of an asset-local file.
6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
7. Deliver only when the goal bullets are satisfied.
