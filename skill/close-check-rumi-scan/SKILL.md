---
name: close-check-rumi-scan
description: Read-only re-verification scanner for the pending items of the close-check-rumi project. Ships reverify.py, which runs each item's reverify block and prints one result row per item.
version: v0.2.0
metadata:
  asset_type: script
  asset_class: skill
  asset_kind: functional
---

# close-check-rumi-scan

## Loading

When this asset is loaded, before doing any work:

1. Read `README.md` to confirm what "done" looks like.
2. If the current task conflicts with README, stop and clarify with the user before proceeding.

## reverify.py

```
python3 script/reverify.py <items-dir>
```

- Reads every `*.md` in `<items-dir>` except `README.md` and names starting with `_`.
- stdout: one row per item, `RESULT<TAB>name<TAB>detail`, sorted by name. stderr: one summary line `items=N KEY=n ...`.
- Exit codes: 0 done; 2 bad arguments (stdout empty). Nothing is written anywhere.

## reverify block

A fenced block tagged `reverify` inside an item. Lines, in any number of pairs:

```
check: <read-only command>
still-true-if: exit0 | exit-nonzero | empty | nonempty | contains <text>
manual: <reason>
```

`still-true-if` states the condition under which the phenomenon still holds. Blank lines and `#` comment lines are ignored. Commands run without a shell, from the caller's working directory, with a 30 second limit.

## Check did not run

A check whose command did not run cleanly never yields `RESOLVED`. A leading `~` in a word is expanded to the home directory; if it cannot be expanded the item is `ERROR`. A command that cannot start or times out is `ERROR`. Normal exit codes are `0` for every command, plus `1` for `grep`, `test` and `git` (no match, test false); any other exit code with a condition that does not hold is `ERROR` (for example `ls` or `cat` on a missing path, `grep` on a missing file, a git failure). A condition that does hold stays `STILL-TRUE`, so an absence check such as `ls <path>` with `exit-nonzero` still works.

## Result priority

1. Any syntax or whitelist problem in the item: `ERROR`, and none of its checks run.
2. Any check whose condition holds: `STILL-TRUE`.
3. A `manual:` line and no true check: `MANUAL`.
4. Checks present, all false: `RESOLVED`.
5. No block at all: `NO-BLOCK`.

## Whitelist

First word one of `ls`, `test`, `grep`, `head`, `wc`, `cat`, `stat`, `git`. For `git` only `log`, `status`, `rev-parse`, and `branch` with `--list` or `--show-current` (an optional leading `-C <dir>` is allowed). Any word starting with `--output` is rejected. Characters `; & | < > $ ( )` backslash and backtick are rejected. The whitelist has no `ssh`: a check that needs the NAS must be written against a local mirror or as `manual:`.

## Limits

The scanner only reports. Deciding whether a `RESOLVED` item is fact-type, archiving it, and editing the index belong to the command that calls it. `RESOLVED` is a candidate, not a verdict.

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `README.md` -- understand the intended outcome.
2. Check the personal LLM wiki for any prior caveat matching the current task.
3. Use the capabilities listed above to reach the outcome.
4. Self-review against `README.md`'s goal bullets before declaring done.
5. If a new error or caveat surfaces that future runs should avoid, record it via `/wiki-save` to the personal LLM wiki instead of an asset-local file.
6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
7. Deliver only when the goal bullets are satisfied.
