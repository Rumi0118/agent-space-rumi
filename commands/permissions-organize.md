# /permissions-organize

Tidy the allow-rule lists by following the audit workflow in §C-3 of the `permission-lifecycle` SKILL, then print the fixed-format report.

**Scope change record (2026-10-05)**: the former second phase (delegation-maintenance health check) and third phase (MEMORY sync) were removed from this command. The second phase's concern was folded into Intent 2 (token-saving opportunities: consolidate into script/skill/command) of `agent-framework/commands/close-session-check.md`; the third phase was dropped because MEMORY does not suit cross-machine collaboration. This command now does the first phase only.

**Scope change record (2026-10-08)**: the audit used to cover only user-wide rules and missed the project-level `settings.local.json` (example: 0 user-wide rules, 432 project-level rules, yet "0 changes" was reported). Both layers, user-wide and project-level, are now checked.

## Execution

1. After loading the `permission-lifecycle` SKILL, run its §C-3 "audit workflow" step by step:
   - **Inventory the rule counts of both layers first**: user-wide (`~/.claude/settings.json`) and project-level (`<project root>/.claude/settings.local.json`, plus `~/.claude/settings.local.json`). Read the `permissions.allow` count of each so no layer is skipped (the counts are a working check only and are not printed in the report). **Never look at user-wide only**: `rule-log-tail` / `list-stale` / `update-watermark` reflect user-wide only, so with 0 user-wide rules they are all 0, which does not mean there is nothing to tidy (2026-10-08 example: 0 user-wide rules, 432 project-level rules, wrongly reported as "0 changes").
   - **Project-level cleanup** (each existing project-level file that has allow rules): first run `clean-project-rules -ProjectSettingsPath "<path>" -DryRun`, and after confirming, run it again without `-DryRun` (removal-type operations only: garbled rules and rules already covered by user-wide). Judge each of its "Consolidation suggestions" one by one: keep-worthy ones are written to user-wide with `add-rule`, then `clean-project-rules` is rerun to remove the old rules now covered. A rule whose stem runs arbitrary content or is destructive (such as `cd`, `rm`, `sed -i`, `python -c`, `powershell -Command`, `export`, `tee`) is only reported, never merged into a wildcard. A rule containing a session UUID, scratchpad or one-off temp path is one-off and is not merged.
   - Read the current state (`rule-log-tail` / `list-stale` / `analyze`).
   - Decide which rules are stale; confirm each with a DryRun, then run `remove-rule`.
   - **Close every line of `analyze`'s `[NO RULE] uncovered segments to decide` list in this run, using the closed decision table in SKILL §C-3 step 3; do not merely mention them in the report.** (A user's "allow once" click never reaches any settings file and the hook cannot see the choice, so the `analyze` output over `execution-log.jsonl` is the only proxy.) `analyze` already counts only entries since the last audit and drops accepted ones, so every line it shows is new and must get one outcome from that table: narrow rule, exact-literal rule, `accept-pattern`, retired (no action), or an in-place update of the single standing to-do for missing scripts. "Arbitrary-execution stem, so no rule" with nothing else is not an outcome.
   - **Rewrite first; add a rule only when a rewrite cannot remove the prompt.** This applies to the `[UNCHECKABLE]` step and the `cd`-prefixed step below: first give the rewrite that removes the prompt at its source, and add an allow rule only for what is still left after the rewrite and a rule would actually stop. Every rule added this way names, in the report, why a rewrite was not enough.
   - **Handle `[UNCHECKABLE]` commands separately; they are not `[NO RULE]` commands.** `analyze` lists them in their own section, counted per pattern category, for Bash and PowerShell entries. Claude Code cannot check their structure before running them, so no allow rule on the command itself can stop their prompts; do not put them into the `[NO RULE]` decision table. List the categories by frequency and give a rewrite for each, using these four; the only rule this step may add is the narrow script-path rule the first rewrite needs:
     - Multi-step logic: write it as a script file and call it as `bash <abs path>` or `powershell -File <abs path>`; then add one narrow rule covering only that script's absolute path (never an interpreter wildcard such as `Bash(bash *)` or `Bash(powershell *)`), through the existing user-wide `add-rule` flow (DryRun first, then for real).
     - Searching: use the Grep or Read tool instead of a shell pipeline.
     - `cd X;` followed by `git` (category `cd-git`): use `git -C <dir>`.
     - `$'\r'`: use `grep -P '\r'` instead.

     The patterns to avoid and their replacements are defined in the `permission-lifecycle` SKILL ("Command-line patterns to avoid"); refer to it rather than restating it.
   - **`cd`-prefixed commands are routed by `analyze` itself.** A leading `cd X;` is not uncheckable by itself: Claude Code splits a compound command on `;`, `&&`, `||`, `|` and newlines and checks each segment on its own, and a `cd` into a working directory or an additional directory is read-only and needs no rule (https://code.claude.com/docs/en/permissions). `analyze` strips the leading `cd <dir>` segment and judges the rest, which gives three routes; take each in the step its output appears in:
     1. The rest has an uncheckable structure (`$(...)`, a backtick, a `$` variable, `$'...'`, a `for`/`while`/`until` loop): it is counted under that `[UNCHECKABLE]` category.
     2. The rest runs `git`: it is counted under the `[UNCHECKABLE]` category `cd-git`. After a `cd` into another directory Claude Code prompts for `git` whatever the rules say, because git can run that directory's hooks, so a rule would not help; the rewrite is `git -C <dir> ...`.
     3. Anything else: the rest's segments appear in the `[NO RULE]` list like any other command. Before deciding one with the table, check whether dropping the `cd` (absolute paths, or the Grep / Read tool for searching and reading) removes the prompt; `analyze` prints a shortened example, so find the full command in `execution-log.jsonl` with the Grep tool. Never add a rule for the `cd <dir>` segment itself.
   - **Check the whitelist-log and the deny-log** (SKILL §C-3 steps 6 and 7; the SKILL decides the criteria): `whitelist-log-tail`, `whitelist-log-groups`, `deny-log-tail`.
   - Closing actions: `update-watermark`; if `pending-audit.json` exists, run `clear-audit-flag`. These run only after step 2 passes.
2. **Review gate: every handling decision passes `/initiative` and `/simply-check` before any real write** (user ruling 2026-12-01, see `skill/permission-lifecycle/USER-PROMPT.md`). In step 1, run every writing action (`clean-project-rules`, `remove-rule`, `add-rule`, `accept-pattern`, standing to-do update) as DryRun only, and write each decision as one line of a decision list in `C:\tmp\permissions-organize-<YYYYMMDD-HHMMSS>.md`: the item, its outcome, the SKILL §C-3 table row or step it relies on, and the exact rule text (or rewrite) it would write. Then:
   1. `/initiative` self-check on each line: is the blocker solved, or only recorded, classified or skipped? A line that is only recorded (for example an `[UNCHECKABLE]` category given a rewrite while its source keeps producing it, or a merge reported but not made) is solved now, by the means step 1 already allows (a script plus its narrow rule, or the rewrite applied at its source), or it carries what was verified, why it cannot be solved, and a recommendation.
   2. `/simply-check` by a fresh read-only subagent, given locations only: target = the decision list; sources = `permission-lifecycle` SKILL §C-3 and `skill/permission-lifecycle/USER-PROMPT.md`. On `SIMPLY FAIL`, fix the listed lines (delete the unsourced decision, or quote the user's ruling) and rerun; only on `SIMPLY PASS` run the same actions for real, then the closing actions.
3. The full definition of the steps, script actions, parameters and criteria is always the `permission-lifecycle` SKILL §C-3. This command does not repeat them, so the two documents cannot drift apart (that duplication was the root cause of the two stale bugs the previous version left behind: a hard-coded single-machine path and a reference to a retired tool; keeping the same information in two places means one copy eventually goes stale).
4. When everything is done, print the fixed report format below.

## Completion report

The report carries exactly three counts, each defined below, so the user never has to guess what a number counts. Do not print rule totals, before -> after counts, any other log count or a changes-in-total footer anywhere in the report; the detail lines are plain lists.

**Counting rules** (one item = one action or one decision of this run):
- `processed this run` = rules removed (project-level cleanup + stale) + allow rules added (including exact literals and wildcard merges) + `accept-pattern` entries + `[NO RULE]` lines closed as retired or as a standing to-do update + `[UNCHECKABLE]` categories given a rewrite suggestion (`cd-git` is one such category). Candidates judged "keep" (for example a `list-stale` hit that was added after the last snapshot) are not items.
- `remaining unprocessed` = decision-list lines left without an outcome + lines in the standing to-do for missing scripts that are still open. By design this is normally 0; when it is not, the line names each remaining item.
- `unprocessed log entries` = the `[one-off]` + `[UNCHECKABLE]` entries of `analyze`'s audit window, taken from its `Entries by class` line and broken down by class. These executions have no covering rule and no rule can be added for them, so they will prompt again next time; the count is shown even though `remaining unprocessed` is 0.

```
## /permissions-organize completion report

- processed this run: <N> (<short breakdown, e.g. "27 project-level duplicate rules removed, 3 [UNCHECKABLE] categories given rewrites">)
- remaining unprocessed: <M> (<each remaining item, or "none">); unprocessed log entries: <L> (one-off <a>, [UNCHECKABLE] <b>)

Details:
- project-level cleanup (garbled, already covered by user-wide): <list or none>
- `[NO RULE]` decisions (each decision-list line: rule added / exact-literal rule added / accepted / retired / standing to-do updated <path>): <list or none>
- `[UNCHECKABLE]` handling (top categories, rewrites given, rules added with why a rewrite was not enough): <summary or none>
- `cd`-prefixed commands (`cd-git` entries given `git -C`; `[NO RULE]` segments after a leading `cd` closed by dropping the `cd` instead of a rule): <summary or none>
- stale rules removed: <list or none>
- allow rules added: <list or none>
- wildcard merges: <list or none>
- whitelist-log (reasons seen, whether too broad): <summary or no data>
- deny-log (what was blocked recently): <summary or no data>
- review gate: decision list <path>; `/initiative` (lines solved now / lines left with verified-why-recommendation, each named); `/simply-check` answer line(s) and verdict, verbatim
- watermark: updated
- audit flag: <cleared / not present>
```

## Boundaries

- **Added or merged rules go only into user-wide `~/.claude/settings.json`** (per permission-lifecycle §D). The project-level `.local.json` only allows the removal-type operations of `clean-project-rules`; no rule is added or merged into it.
- **The audit scope must be complete**: user-wide, project-level `settings.local.json`, `~/.claude/settings.local.json`, the exec-log `[NO RULE]` and `[UNCHECKABLE]` classes with the `cd`-prefixed routing, and the whitelist/deny logs (six places in all) must each have a report line; "no data" must still be written out, and no line may be omitted.
- **Stale-rule criterion**: absent from all of the last 20 snapshots (`-Since 20`).
- **Accepted prompts** (`accept-pattern`) go into `accepted-prompts.json` in the permission-lifecycle data directory, never into any settings file; the prompt keeps appearing at run time, only the audit stops reporting it.
- **This command only does the audit and tidying of permission-lifecycle §C-3.** The delegation-maintenance health check was merged into `agent-framework/commands/close-session-check.md`; MEMORY sync is out of scope because it does not suit cross-machine collaboration.
- **No hook script's physical path is hard-coded in this command**; paths can differ per machine. The solution is in permission-lifecycle SKILL §C-3 as `<permission-lifecycle-hook-script>` (that is, the permission-lifecycle skill directory itself; the data directory is fixed, see the SKILL).
