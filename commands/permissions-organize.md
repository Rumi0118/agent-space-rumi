# /permissions-organize

Tidy the allow-rule lists by following the audit workflow in §C-3 of the `permission-lifecycle` SKILL, then print the fixed-format report.

**Scope change record (2026-10-05)**: the former second phase (delegation-maintenance health check) and third phase (MEMORY sync) were removed from this command. The second phase's concern was folded into Intent 2 (token-saving opportunities: consolidate into script/skill/command) of `agent-framework/commands/close-session-check.md`; the third phase was dropped because MEMORY does not suit cross-machine collaboration. This command now does the first phase only.

**Scope change record (2026-10-08)**: the audit used to cover only user-wide rules and missed the project-level `settings.local.json` (example: 0 user-wide rules, 432 project-level rules, yet "0 changes" was reported). Both layers, user-wide and project-level, are now checked.

## Execution

1. After loading the `permission-lifecycle` SKILL, run its §C-3 "audit workflow" step by step:
   - **Inventory the rule counts of both layers first**: user-wide (`~/.claude/settings.json`) and project-level (`<project root>/.claude/settings.local.json`, plus `~/.claude/settings.local.json`). Read the `permissions.allow` count of each and put it in the report. **Never look at user-wide only**: `rule-log-tail` / `list-stale` / `update-watermark` reflect user-wide only, so with 0 user-wide rules they are all 0, which does not mean there is nothing to tidy (2026-10-08 example: 0 user-wide rules, 432 project-level rules, wrongly reported as "0 changes").
   - **Project-level cleanup** (each existing project-level file that has allow rules): first run `clean-project-rules -ProjectSettingsPath "<path>" -DryRun`, and after confirming, run it again without `-DryRun` (removal-type operations only: garbled rules and rules already covered by user-wide). Judge each of its "Consolidation suggestions" one by one: keep-worthy ones are written to user-wide with `add-rule`, then `clean-project-rules` is rerun to remove the old rules now covered. A rule whose stem runs arbitrary content or is destructive (such as `cd`, `rm`, `sed -i`, `python -c`, `powershell -Command`, `export`, `tee`) is only reported, never merged into a wildcard. A rule containing a session UUID, scratchpad or one-off temp path is one-off and is not merged.
   - Read the current state (`rule-log-tail` / `list-stale` / `analyze`).
   - Decide which rules are stale; confirm each with a DryRun, then run `remove-rule`.
   - **Handle every high-frequency `[NO RULE]` pattern individually; do not merely mention them in the report.** (A user's "allow once" click never reaches any settings file and the hook cannot see the choice, so the `analyze` output over `execution-log.jsonl` is the only proxy.) A fixed CLI or an existing script: DryRun, then `add-rule` into user-wide. A stem that runs arbitrary content or is destructive (same non-merge list as above): add no rule. A command with dynamic arguments and no matching script/tool: do not improvise a script during the audit. **Every pattern that gets no rule must be written up as a to-do in three parts (symptom / why it cannot be handled directly / suggested next step)**, in whatever to-do mechanism the current project uses (for example step 5 of `/close-check-rumi`). "Add a rule" and "write a to-do" are the two options; neither may be left blank.
   - **Handle `[UNCHECKABLE]` commands separately; they are not `[NO RULE]` commands.** `analyze` lists them in their own section, counted per pattern category, for Bash and PowerShell entries. Claude Code cannot check their structure before running them, so no allow rule can stop their prompts: **add no rule for the class, and do not put it into the `[NO RULE]` "add a rule or write a to-do" choice.** Instead, list the categories by frequency and give a rewrite suggestion for each, using these four:
     - Multi-step logic: write it as a script file and call it as `bash <abs path>` or `powershell -File <abs path>`; then add one narrow rule covering only that script's absolute path (never an interpreter wildcard such as `Bash(bash *)` or `Bash(powershell *)`), through the existing user-wide `add-rule` flow (DryRun first, then for real).
     - Searching: use the Grep or Read tool instead of a shell pipeline.
     - `cd X;` prefix: use absolute paths, or `git -C <dir>` for git.
     - `$'\r'`: use `grep -P '\r'` instead.

     The patterns to avoid and their replacements are defined in the `permission-lifecycle` SKILL ("Command-line patterns to avoid"); refer to it rather than restating it.
   - **Check the whitelist-log and the deny-log** (SKILL §C-3 steps 6 and 7; the SKILL decides the criteria): `whitelist-log-tail`, `whitelist-log-groups`, `deny-log-tail`.
   - Closing actions: `update-watermark`; if `pending-audit.json` exists, run `clear-audit-flag`.
2. The full definition of the steps, script actions, parameters and criteria is always the `permission-lifecycle` SKILL §C-3. This command does not repeat them, so the two documents cannot drift apart (that duplication was the root cause of the two stale bugs the previous version left behind: a hard-coded single-machine path and a reference to a retired tool; keeping the same information in two places means one copy eventually goes stale).
3. When everything is done, print the fixed report format below.

## Completion report

```
## /permissions-organize completion report

- allow rule counts (user-wide / project-level, before -> after): <n / n -> n / n>
- project-level cleanup (garbled, already covered by user-wide): <list or none>
- `[NO RULE]` handling (each: rule added / to-do written <path> / none of this kind): <list or none>
- `[UNCHECKABLE]` 處理 (count, top categories, rewrite suggestions given, narrow rules added; no rule is added for the class itself): <summary or none>
- stale rules removed: <list or none>
- allow rules added: <list or none>
- wildcard merges: <list or none>
- whitelist-log (count by reason, whether too broad): <summary or no data>
- deny-log (recent block count and summary): <summary or no data>
- watermark: updated
- audit flag: <cleared / not present>

---
N changes in total.
```

## Boundaries

- **Added or merged rules go only into user-wide `~/.claude/settings.json`** (per permission-lifecycle §D). The project-level `.local.json` only allows the removal-type operations of `clean-project-rules`; no rule is added or merged into it.
- **The audit scope must be complete**: user-wide, project-level `settings.local.json`, `~/.claude/settings.local.json`, the exec-log `[NO RULE]` and `[UNCHECKABLE]` classes, and the whitelist/deny logs (six places in all) must each have a report line; "no data" must still be written out, and no line may be omitted.
- **Stale-rule criterion**: absent from all of the last 20 snapshots (`-Since 20`).
- **This command only does the audit and tidying of permission-lifecycle §C-3.** The delegation-maintenance health check was merged into `agent-framework/commands/close-session-check.md`; MEMORY sync is out of scope because it does not suit cross-machine collaboration.
- **No hook script's physical path is hard-coded in this command**; paths can differ per machine. The solution is in permission-lifecycle SKILL §C-3 as `<permission-lifecycle-hook-script>` (that is, the permission-lifecycle skill directory itself; the data directory is fixed, see the SKILL).
