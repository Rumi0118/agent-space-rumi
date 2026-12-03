# /permissions-organize

Tidy the allow-rule lists by following the audit workflow in §C-3 of the `permission-lifecycle` SKILL, then print the fixed-format report.

**Scope change record (2026-10-05)**: the former second phase (delegation-maintenance health check) and third phase (MEMORY sync) were removed from this command. The second phase's concern was folded into Intent 2 (token-saving opportunities: consolidate into script/skill/command) of `agent-framework/commands/close-session-check.md`; the third phase was dropped because MEMORY does not suit cross-machine collaboration. This command now does the first phase only.

**Scope change record (2026-10-08)**: the audit used to cover only user-wide rules and missed the project-level `settings.local.json` (example: 0 user-wide rules, 432 project-level rules, yet "0 changes" was reported). Both layers, user-wide and project-level, are now checked.

## 0. Read gate

Read these files with the Read tool: this command file, the `[[permission-lifecycle]]` skill's `SKILL.md` and its `README.md`. Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.

## Execution

1. After loading the `permission-lifecycle` SKILL, run its §C-3 "audit workflow" step by step:
   - **Inventory the rule counts of both layers first**: user-wide (`~/.claude/settings.json`) and project-level (`<project root>/.claude/settings.local.json`, plus `~/.claude/settings.local.json`). Read the `permissions.allow` count of each so no layer is skipped. **Never look at user-wide only**: `rule-log-tail` / `list-stale` / `update-watermark` reflect user-wide only, so with 0 user-wide rules they are all 0, which does not mean there is nothing to tidy.
   - **Project-level cleanup** (each existing project-level file that has allow rules): first run `clean-project-rules -ProjectSettingsPath "<path>" -DryRun` (the real run waits for step 2; removal-type operations only: garbled rules and rules already covered by user-wide). Judge each of its "Consolidation suggestions" one by one: keep-worthy ones are written to user-wide with `add-rule`, then `clean-project-rules` is rerun to remove the old rules now covered. What may be merged follows the §C-3 wildcard ban and §D.
   - Read the current state (`rule-log-tail` / `list-stale` / `analyze`).
   - Decide which rules are stale; confirm each with a `remove-rule` DryRun (the real run waits for step 2).
   - **Close every line of `analyze`'s `[NO RULE] uncovered segments to decide` list in this run, using the closed decision table in SKILL §C-3 step 3; do not merely mention them in the report.**
   - **Handle `[UNCHECKABLE]` commands separately; they are not `[NO RULE]` commands.** `analyze` lists them in their own section, counted per pattern category; no allow rule on the command itself can stop their prompts, so they do not go into the `[NO RULE]` decision table. List the categories by frequency and give each the rewrite defined in the `permission-lifecycle` SKILL ("Command-line patterns to avoid"). The only rule this step may add is the narrow script-path rule that the script-file rewrite needs (DryRun here, for real after step 2).
   - **Check the whitelist-log and the deny-log** (SKILL §C-3 steps 6 and 7; the SKILL decides the criteria): `whitelist-log-tail`, `whitelist-log-groups`, `deny-log-tail`.
   - Closing actions: `update-watermark`; if `pending-audit.json` exists, run `clear-audit-flag`.
2. **Review gate: every handling decision passes `/initiative` and `/simply-check` before any real write** (user ruling 2026-12-01, see `skill/permission-lifecycle/USER-PROMPT.md`). In step 1, run every writing action that has `-DryRun` as DryRun only and make no other write, and write each decision as one line of a decision-list file: the item, its outcome, the SKILL §C-3 table row or step it relies on, and the exact rule text (or rewrite) it would write. Then:
   1. Run `/initiative`'s pre-closeout self-check on each line (the `initiative` SKILL defines it).
   2. Run `/simply-check` (the `simply-check` SKILL defines who answers and how a no is fixed) with target = the decision list and sources = `permission-lifecycle` SKILL §C-3 and `skill/permission-lifecycle/USER-PROMPT.md`; on `SIMPLY FAIL`, fix and rerun. Only on `SIMPLY PASS` run the same actions for real, then the closing actions.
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
- `[UNCHECKABLE]` handling (top categories, rewrites given): <summary or none>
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
- **This command only does the audit and tidying of permission-lifecycle §C-3** (see the 2026-10-05 scope record above).
- **No hook script's physical path is hard-coded in this command**; paths can differ per machine. The solution is in permission-lifecycle SKILL §C-3 as `<permission-lifecycle-hook-script>` (that is, the permission-lifecycle skill directory itself; the data directory is fixed, see the SKILL).
