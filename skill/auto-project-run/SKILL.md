---
name: auto-project-run
description: Scripts that take over the purely mechanical steps of /auto-project-run. Currently ships archive_item.py, which archives a finished item of an Index+items project (STATE.md rows, move to archive/, link rewrite) in one call, list_runnable.py, which lists the runnable items for run mode step run-1, and run_loop.py, which runs run mode one item per fresh claude process.
version: v0.4.0
metadata:
  asset_type: script
  asset_class: skill
  asset_kind: functional
---

# auto-project-run

Deterministic helpers so the agent does not hand-edit STATE.md and move item files itself.

## archive_item.py

```
python3 script/archive_item.py <project-root> <slug> <basis> [--prefix done|dropped|merged] [--base <folder>]
python3 script/archive_item.py <project-root> <slug> --rename [--base <folder>]
```

- `<project-root>` holds `STATE.md`; the folder holding `items/` and `archive/` is the base (the project root itself, or a sub-folder such as `runtime/`).
- `--base <folder>` names that folder (relative to `<project-root>`). When omitted it is inferred from the `STATE.md` links; links that point at more than one base are an error rather than a guess.
- `--rename` corrects an item archived under the wrong name `archive/done-todo-<slug>` (file or folder) to `archive/done-<slug>`: it moves it and rewrites every link target to the old path across the project tree (link label text is not changed; STATE.md rows are not added or removed). It takes no `<basis>`, works only with the `done` prefix (anything else exits 2), and prints one `RENAMED ...` line; a missing archived item or an existing corrected name exits 1 with nothing changed.
- `<slug>` is the item name without the `todo-` prefix (file form `items/todo-<slug>.md` or folder form `items/todo-<slug>/item.md`). Other phase prefixes are not handled.
- `--prefix` picks the archive prefix (default `done`). Meanings follow [[asset-set]] v0.27.0 section 1 "Archive-only prefixes": `done-` passed /gate-qa; `merged-` folded into another item (name the target by relative link inside the file); `dropped-` premise gone or goal only partly met (state reason and date inside the file). An unknown prefix exits 2.
- `<basis>` is one line without `|`; it becomes the description cell of the new completed-index row.

Effects, in order: remove the pending-table row that links to the item, append a completed-index row dated today, rewrite the number N of every heading count written `(N <U+9805>)` (full-width or ASCII brackets) so that it equals the data-row count of the table under that heading (a heading without such a count is left alone), write STATE.md, move the item to `archive/<prefix>-<slug>` (renaming `todo-` to the chosen prefix), then rewrite every link to the old path across the project tree (`.git` and `.prl` are skipped). Output is one `ARCHIVED ...` line.

Exit codes: 0 done; 1 no STATE.md row links to the item or the retargeted archive path exists (nothing changed); 2 bad arguments, unknown prefix, or a base that cannot be inferred or is ambiguous. A missing item or an existing archive target raises `ValueError` before anything is written.

Run the project's consistency check before and after: `check-state-items-consistency.ps1`, or the Python counterpart `check_state_items_consistency.py <project-root> [--base <folder>]` shipped with [[project-run]] (same findings, no `-FixOrphan`). Both infer the base from the `STATE.md` links the same way as this script.

## check_archive_prefixes.py

```
python3 script/check_archive_prefixes.py [--asset-set <SKILL.md>] [--script <archive_item.py>]
```

Compares the prefixes in [[asset-set]] SKILL.md section 1 "Archive-only prefixes" (default: the installed [[asset-set]] SKILL.md) with `ARCHIVE_PREFIXES` in `archive_item.py`. Exit 0 `OK:`; 1 `DRIFT:` (sets differ); 3 `CANNOT PARSE:`. `/auto-project-run` step 2 runs it before archiving. Upstream: [[asset-set]] v0.27.0 section 1.

## list_runnable.py

```
python3 script/list_runnable.py <project-root> [--base <folder>]
```

Run mode step run-1. Read-only. Walks `items/` (base inferred from `STATE.md` links the same way as `archive_item.py`, or given by `--base`), takes every file-form `<prefix>-x.md` and folder-form `<prefix>-x/item.md` whose prefix is `todo-`, `contract-`, `plan-`, `execute-` or `qa-`, and classifies it by the item handoff sections defined in `commands/auto-project-run.md`:

- `open-ruling`: a `- [ ]` line under a `## <U+5F85><U+88C1><U+6C7A>` heading.
- `no-instruction`: no `## <U+57F7><U+884C><U+6307><U+793A>` heading with a segment title (a `#` heading line inside it, any level) lacking `<U+53D6><U+4EE3>`.
- otherwise runnable.

Output: `RUNNABLE <path>` or `SKIP <reason> <path>` per item, then `RUNNABLE-COUNT <N>`. Exit 0; 2 on bad arguments or a base that cannot be inferred.

## run_loop.py

```
python3 script/run_loop.py <project NAS path> [--model sonnet] [--claude <exe>] [--log-dir <dir>] [-- <extra claude args>]
```

- Outer loop for run mode. Each round starts a new `claude -p "/auto-project-run <project> --run --one" --model <model>` process, so nothing from the previous item stays in context.
- Reads the last line matching `AUTO-RUN-ONE (DONE|RULING|BLOCKED|NONE) [<item>]` in the process output. Prints `ITEM <n> <kind> <item>` and starts the next round; on `NONE` prints `LOOP-END none-runnable runs=<n>` and exits 0.
- Stops with exit 1 on a non-zero exit code or no result line (`LOOP-STOP no-result`), a result without an item (`LOOP-STOP no-item`), or the same item twice (`LOOP-STOP repeated <item>`).
- `--log-dir` keeps each round's full output as `run-<n>.log`. Tools that need permission are refused in `-p` mode; pass them after `--`, e.g. `-- --permission-mode auto`.

## Provenance and limits

- The seven functions (the six original ones plus sync_heading_counts, produced by the queue task ap-sync-heading-counts) were produced by local or free models through the then-current /project-run-local, which is now retired and replaced by /local-item (one task, one behavior, one top-level function each); the caller-written main only checks arguments and assembles them.
- Python 3 standard library only, pure ASCII, forward-slash relative paths.
- Not provided yet: the inventory script and the command-file change that calls these scripts.

## Tests

`python3 tests/archive_item_test.py`, `python3 tests/check_archive_prefixes_test.py`, `python3 tests/list_runnable_test.py` and `python3 tests/run_loop_test.py` (unittest, builds a throwaway project in a temp directory).

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `README.md` -- understand the intended outcome.
2. Check the personal LLM wiki for any prior caveat matching the current task.
3. Use the capabilities listed above to reach the outcome.
4. Self-review against `README.md`'s goal bullets before declaring done.
5. If a new error or caveat surfaces that future runs should avoid, record it via `/wiki-save` to the personal LLM wiki instead of an asset-local file.
6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
7. Deliver only when the goal bullets are satisfied.
