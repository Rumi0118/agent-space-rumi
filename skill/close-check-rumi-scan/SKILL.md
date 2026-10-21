---
name: close-check-rumi-scan
description: Read-only re-verification scanner for the pending items of the close-check-rumi project. Ships reverify.py (runs each item's reverify block, one result row per item), check_block.py (gate that reports new items lacking a valid block) and convert_block.py (turns free-text recheck notes into a block without a model writing the block).
version: v0.4.0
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

## check_block.py

```
python3 script/check_block.py <items-dir> [--from YYYYMMDD-HHMMSS] [--only NAME[,NAME...]]
```

The gate for newly written items. It reuses the parser and whitelist of `reverify.py` and executes nothing.

- An item is enforced when its name is `close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4hex>-<slug>.md` with a timestamp at or after the cutoff (default `20261021-000000`, `--from` overrides it). Every other `*.md` (legacy numbering, older timestamps, `README.md`, names starting with `_`) is skipped and only counted. `--only` limits the candidates to the named files.
- stdout: one row per enforced item, `OK|FAIL<TAB>name<TAB>detail`, sorted by name. `FAIL` means no `reverify` fence at all (`NO-BLOCK`), an empty block, a syntax error, an unknown condition, or a check outside the whitelist (`BAD-BLOCK <reason>`). stderr: `enforced=N fail=N skipped=N`.
- Exit codes: 0 no `FAIL`; 1 at least one `FAIL`; 2 bad arguments (stdout empty). Nothing is written.

## convert_block.py

```
python3 script/convert_block.py extract  <item.md>
python3 script/convert_block.py cases    <item.md> [<item.md> ...]
python3 script/convert_block.py assemble <item.md> <directions.tsv>
python3 script/convert_block.py apply    <item.md> <directions.tsv>
```

Converts the free-text recheck notes of an old item into a block. The script finds the commands and writes the block; a model may only supply, per command, the direction of `still-true-if`. Never let a model write the block itself.

- Candidates: backticked spans outside fenced code whose first word is a command word, numbered from 1, duplicates dropped. Status per candidate: `nas` (see below), `ssh` (any other ssh), `denied` (fails the whitelist), `unsafe` (a `/home/` path, or a non-git command with a relative path), otherwise `ok`.
- NAS rewrites (`nas_form`): a plain `ssh <NAS> "<one command>"` (optional `-p` with the fixed port; host must be the fixed NAS identity or an alias such as `NAS`) becomes `nas <command>`; `cd <dir> && git ...` (or `;`) becomes `nas git -C <dir> ...`; `ls <dir> | grep <literal>` becomes `nas ls <dir>` with a `contains`/`not-contains <literal>` condition (direction `exit0`/`nonempty` maps to `contains`, `exit-nonzero`/`empty` to `not-contains`); a bare whitelisted command containing an absolute path under the NAS home area becomes `nas <command>`. The rewritten form must pass the same gate as `reverify.py`; anything else (`ps`, other hosts, other pipelines, redirects) stays `manual: needs ssh`.
- `extract` prints `N<TAB>STATUS<TAB>command`. `cases` prints, per item, a heading and `N<TAB>command<TAB>context` for the `ok` and `nas` candidates only; this is the model's whole input.
- `directions.tsv` rows are `name<TAB>N<TAB>direction` with direction one of `exit0`, `exit-nonzero`, `empty`, `nonempty`, `unclear`. Anything else counts as `unclear`.
- `assemble` prints the block: check pairs for `ok` and `nas` candidates with a valid direction, then each distinct manual reason (`unclear condition`, `needs ssh`, `local path not portable`, `command not allowed`); no candidates gives a single `manual: no mechanical recheck method`.
- `apply` appends the block after the original text and leaves the original bytes unchanged. An item that already has a block is skipped. A block that fails the parser or whitelist is not written (exit 1).
- Exit 2 for bad arguments (stdout empty).

## reverify block

A fenced block tagged `reverify` inside an item. Lines, in any number of pairs:

```
check: <read-only command> | nas <read-only command>
still-true-if: exit0 | exit-nonzero | empty | nonempty | contains <text> | not-contains <text>
manual: <reason>
```

`still-true-if` states the condition under which the phenomenon still holds. Blank lines and `#` comment lines are ignored. Commands run without a shell, from the caller's working directory, with a 30 second limit. `not-contains <text>` holds when the output lacks the text.

`nas <command>` runs the inner command on the NAS through one fixed ssh invocation (batch mode, 10 second connect timeout, quoted words, no shell on the caller side). The identity defaults to the project NAS and can be overridden with the environment variables `REVERIFY_NAS_HOST`, `REVERIFY_NAS_PORT` and `REVERIFY_SSH_ARGV` (a JSON list for the ssh program, used by tests to inject a fake ssh). The inner command passes the same whitelist and forbidden-character rules, must contain at least one absolute path under the NAS home area, and may not use `~`, a `..` path segment or a nested `nas`. An ssh failure (exit 255) is always `ERROR`, whatever the condition, so an unreachable NAS never yields `RESOLVED`.

## Check did not run

A check whose command did not run cleanly never yields `RESOLVED`. A leading `~` in a word is expanded to the home directory; if it cannot be expanded the item is `ERROR`. A command that cannot start or times out is `ERROR`. Normal exit codes are `0` for every command, plus `1` for `grep`, `test` and `git` (no match, test false); any other exit code with a condition that does not hold is `ERROR` (for example `ls` or `cat` on a missing path, `grep` on a missing file, a git failure). A condition that does hold stays `STILL-TRUE`, so an absence check such as `ls <path>` with `exit-nonzero` still works.

## Result priority

1. Any syntax or whitelist problem in the item: `ERROR`, and none of its checks run.
2. Any check whose condition holds: `STILL-TRUE`.
3. A `manual:` line and no true check: `MANUAL`.
4. Checks present, all false: `RESOLVED`.
5. No block at all: `NO-BLOCK`.

## Whitelist

First word one of `ls`, `test`, `grep`, `head`, `wc`, `cat`, `stat`, `git`. For `git` only `log`, `status`, `rev-parse`, and `branch` with `--list` or `--show-current` (an optional leading `-C <dir>` is allowed). Any word starting with `--output` is rejected. Characters `; & | < > $ ( )` backslash and backtick are rejected. There is no free-form `ssh`: a check that needs the NAS uses the `nas` check type above (same whitelist, read-only by construction), otherwise `manual:`.

## Limits

The scanner and the gate only report; the converter only appends a block. Deciding whether a `RESOLVED` item is fact-type, archiving it, and editing the index belong to the command that calls it. `RESOLVED` is a candidate, not a verdict.

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `README.md` -- understand the intended outcome.
2. Check the personal LLM wiki for any prior caveat matching the current task.
3. Use the capabilities listed above to reach the outcome.
4. Self-review against `README.md`'s goal bullets before declaring done.
5. If a new error or caveat surfaces that future runs should avoid, record it via `/wiki-save` to the personal LLM wiki instead of an asset-local file.
6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
7. Deliver only when the goal bullets are satisfied.
