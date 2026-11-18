---
name: auto-project-run
description: Script and Stop hook of the personal /auto-project-run command. Ships list_runnable.py, which lists the runnable items for run mode step run-1, and a Stop hook that keeps a --run going until RUNNABLE-COUNT 0. The archive mechanics live in [[project-run]].
version: v0.8.2
metadata:
  asset_type: script
  asset_class: skill
  asset_kind: functional
---

# auto-project-run

Deterministic helper for the personal command `commands/auto-project-run.md`; shared mechanisms live in [[project-run]].

## Archiving and the prefix check

The archive mechanics (`archive_item.py`, including `--base`, and `check_archive_prefixes.py`) are not shipped here: they belong to [[project-run]] (`skills/project-run/script/`, SKILL section 9), where `/project-run` closeout and `/auto-project-run` review-2 both use them.

## list_runnable.py

```
python3 script/list_runnable.py <project-root> [--base <folder>]
```

Run mode step run-1. Read-only. Walks `items/` (base inferred from `STATE.md` links, or given by `--base`), takes every file-form `<prefix>-x.md` and folder-form `<prefix>-x/item.md` whose prefix is `todo-`, `contract-`, `plan-`, `execute-` or `qa-`, and classifies it by the item handoff sections defined in `commands/auto-project-run.md`:

- `open-ruling`: a `- [ ]` line under a `## <U+5F85><U+88C1><U+6C7A>` heading.
- `no-instruction`: no `## <U+57F7><U+884C><U+6307><U+793A>` heading with a segment title (a `#` heading line inside it, any level) lacking `<U+53D6><U+4EE3>`.
- otherwise runnable.

Output: `RUNNABLE <path>` or `SKIP <reason> <path>` per item, then `RUNNABLE-COUNT <N>`. Exit 0; 2 on bad arguments or a base that cannot be inferred.

## hook-stop-auto-run-guard.ps1

Stop hook, registered by the space repo's hook manifest and deployed by `/space-install`. Reads only the session transcript named in the hook input. It only counts the output of Bash tool calls whose command runs `list_runnable.py` (tool results are matched to their call by `tool_use_id`). When the last human-typed prompt is `/auto-project-run` with `--run` among its args and the last `RUNNABLE-COUNT <N>` line (a standalone line) printed by such a call since then is missing or not 0, it prints `{"decision":"block","reason":...}`; the reason names the next steps (run-4, run-6, run-7). Any other case prints nothing. A later human prompt releases it. It is independent of the shared [[project-run]] hooks and reads none of their files.

## Provenance and limits

- `list_runnable.py`: Python 3 standard library only. `hooks/hook-stop-auto-run-guard.ps1`: Windows PowerShell 5.1, reads only the transcript. Both pure ASCII, no machine paths.
- The Stop hook does not look at `stop_hook_active`: run-7 keeps the run going without ending the turn, so short of `RUNNABLE-COUNT 0` only a new human prompt releases it. A count printed by any other command is ignored, and a non-zero count from `list_runnable.py` after a 0 blocks again, so a 0 printed on a broken partial copy is overridden by the next real run.

## Tests

`python3 tests/list_runnable_test.py` (unittest, builds a throwaway project in a temp directory) and `python3 tests/command_refs_test.py` (checks `commands/auto-project-run.md` keeps routing to the shared mechanisms and this skill ships only `list_runnable.py` under `script/`). `tests/self/self-test-run-mode-stop-guard.ps1` feeds fake transcripts to the Stop hook.

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `README.md` -- understand the intended outcome.
2. Check the personal LLM wiki for any prior caveat matching the current task.
3. Use the capabilities listed above to reach the outcome.
4. Self-review against `README.md`'s goal bullets before declaring done.
5. If a new error or caveat surfaces that future runs should avoid, record it via `/wiki-save` to the personal LLM wiki instead of an asset-local file.
6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
7. When this run changes the asset directly (not inside a `/project-run` run) and the asset has a `tests/self`, run `[[execute-item]]`'s `script/run-self-tests.ps1 -AssetPath <asset-root>` and go on only when it exits 0.
8. Deliver only when the goal bullets are satisfied.
