---
name: permission-lifecycle
description: Use when managing Claude Code permission rules ??creating, archiving, or auditing allow/deny rules
version: v1.25.0
---

# permission-lifecycle

## Loading

When this skill is loaded, before doing any work:

1. Read `README.md` to confirm what "done" looks like for this session.
2. If the current task conflicts with README, stop and clarify with the user before proceeding.

---

Keeps allow prompts from interrupting work, and keeps the rule set healthy. Made of two mechanisms:

| Subsystem | Mechanism | Effect |
|--------|------|------|
| B. Hard-deny of destructive operations | PreToolUse hook (hard enforcement) + behavioral rules + whitelist pass-through | Destructive operations are denied **before** they ever reach the allow-once/always prompt; Claude switches to an alternative path instead. Clearly-safe exceptions pass through a whitelist channel with stderr audit logging (v1.7.0). |
| C. Snapshots & ruleless-repeat-command detection & wildcard-consolidation suggestions | SessionStart hook + PreToolUse log + UserPromptSubmit hook | Records a rule snapshot every day; detects commands that "keep recurring but have no allow rule"; **proactively suggests wildcard consolidations to reduce future allow prompts** (v1.4.1); the audit workflow now goes through the unified `permission-lifecycle-clean.ps1` CLI (v1.8.0). |

> The original §A Script Gateway was moved out to [[asset-governance]] in v1.6.0 -- "should a repeated operation be wrapped into a script" is an **asset-creation** concern, not part of permission-lifecycle. See §A below. The B/C subsystem labels are kept as-is to avoid breaking existing cross-references.

> **Naming-honesty statement**: this SKILL does not, and cannot, do "allow-once counting". The PreToolUse hook runs **before** the permission prompt, so no hook can ever know whether the user pressed "allow once" or "always allow" (verified empirically, 2026-07-23). Subsystem C therefore uses a **feasible proxy signal** instead: "a command keeps recurring but has no corresponding allow rule" -- this is usually a sign the user has been manually clicking allow over and over. See §C and the Hook Reference below for details.

---

## A. Turning repeated operations into assets -> see [[asset-governance]]

"Should a repeated operation be wrapped into a script/tool" is an **asset-creation** concern, owned by [[asset-governance]]'s create-flow, and out of scope for permission-lifecycle. permission-lifecycle only handles the aftermath: an **already-existing** script/tool gets passed through uniformly via a blanket rule (see "From-Zero Install" §Step 2); an operation that recurs without rule coverage gets a rule-addition suggestion from the §C-4 wildcard-consolidation suggester; if a genuinely dynamic candidate turns up (arguments differ every time, cannot be safely wildcard-covered), it is routed to asset-governance for asset creation instead.

**Migration background** (v1.6.0): before v1.5.4 this section had a built-in Script Gateway SOP + an "add a rule vs. wrap a script" decision table. On 2026-08-02 a diagnostic pass over the exec-log's 384 entries and 14 `[NO RULE]` entries found **zero candidates matching "dynamic -> wrap in script"** -- every dynamic pattern had already been pre-processed by asset-governance into a `.ps1`/`.exe` asset (`synology-git-backend.ps1`, `asset-governance-workflow.ps1`, `claude-allow-click.exe`, ...). What was left on the permission-lifecycle side was either "already a script but without blanket-rule coverage" or a "fixed CLI" -- both just need a rule added, so §A's provisions had no remaining use. Moving the section out lets each asset own a single responsibility.

---

## B. Hard-deny of destructive operations (behavioral rule, Claude must follow)

The following operations **must never be permanently allowed**. **Claude must not attempt to run them directly, and must proactively switch to an alternative path.**
`hook-pretooluse-block.ps1` hard-denies these before permission evaluation as a backstop, but Claude itself should proactively avoid them rather than relying on the hook to catch the problem.

### Destructive Bash operations

| Dangerous operation | Alternative |
|---------|---------|
| `rm -rf`, `rm -r` | Explain the intent, print the list of paths to be deleted, and let the user run it themselves |
| `del /f /s`, `rmdir /s /q` | Explain the intent and let the user run it themselves |
| `git restore .`, `git checkout -- .` | Explain the intent and let the user run it themselves |
| `git branch -D` (force-delete a branch) | Explain the intent and let the user run it themselves |

> **v1.14.0**: `git reset --hard`, `git clean -f`/`git clean -df`, and `git push --force`/`-f` were removed from this hard-deny table (and from the hook's Job 1 regex chain) at the user's explicit request -- these three commands are no longer blocked and run like any other command.

### Writes to paths outside the project scope

| Dangerous operation | Alternative |
|---------|---------|
| Write/Edit to `C:\Windows\`, `C:\Program Files\`, `C:\ProgramData\` | Write the script into `work-script/` instead, and let the user run it |
| Writing to a remote host (not via an already-allowed script) | Use the corresponding connection-memory scp/ssh template instead (the user handles connection details manually) |

> The hook's pattern matching **strips quoted content first** before matching, so a command that merely *mentions* a dangerous word (e.g. `echo "never run rm -rf"`) is not falsely blocked. **Exception (v1.12.0, rule b below)**: the `-Force` check is a deliberate exception to this -- see rule (b)'s row for why.

### B-2. Atomic-write-hardening rules (added in v1.12.0)

Two independent hard-deny rules, added via Contract `permission-lifecycle-atomic-write-hardening` (see `07-plans/permission-lifecycle-atomic-write-hardening/`). Both apply to **Bash and PowerShell** tool calls (Job 1's trigger was widened from Bash-only to `@('Bash','PowerShell')` in the same version so these rules -- and the pre-existing destructive chain -- cannot be bypassed just by routing the same command through the `PowerShell` tool).

| Rule | Trigger | Alternative |
|---|---|---|
| (a) Raw ssh git write against `git.synology.inc` (`rumilu/claude-skills`) | `ssh` + `git.synology.inc` (quote-stripped scan) **and** `rumilu` + `commit\|push\|receive-pack` (raw, unstripped command) | Use `synology-git-backend.ps1 -Action write` / `push-files` instead -- raw ssh writes bypass its taxonomy check, stale-baseline guard, and mutex-lock atomicity. (The existing git-guard hook deliberately exempts `rumilu/` per Q2; this is a separate, narrower rule, not a modification of that one.) |
| (b) `-Force` on any command | `-Force` present, matched against the **raw, unstripped** command (see note below) | Requires the user to explicitly type an authorization containing "允許" (>5 chars) in chat, checked against the most recent genuine-human transcript entry (`transcript_path`, `type=='user'` + string content + `origin.kind=='human'`). Standing exemption (v1.22.0), see below. |

**Rule (b) standing exemption (v1.22.0, user ruling 2026-10-16)**: a `synology-git-backend.ps1` call whose `-RemoteRoot` is `/home/jenkins/agent-workspace` or `/home/jenkins/agent-space-rumi` may carry `-Force` without the in-chat keyword (`Test-StandingForceAuth`, repo list `$StandingForceRepos` in the hook). It applies only when `-Force` occurs exactly once in the whole command, inside the backend call's own segment (the text after the script token, cut at `;`, `|`, `&&` or a newline), and that segment has exactly one `-RemoteRoot` naming an allowed repo; any other shape falls back to the keyword check. Each pass appends one `whitelist-log.jsonl` entry with `whitelistReason` `synology-git-backend-standing-auth`, so `whitelist-log-groups` shows how often it fires. The agent still checks the baseline criterion (remote head == local parent and remote file hashes == parent blobs) before using `-Force`; the exemption only removes the per-publish keyword turn. Other repos (agent-framework, agent-knowledge, ...) keep the keyword requirement.

**Rule (b)'s raw-match design (why it's an exception to the quote-stripping convention)**: unlike rule (a) (needs 4 co-occurring signal tokens) or the original 7 destructive patterns, rule (b) fires on `-Force` alone. A real invocation commonly wraps the whole sub-command in quotes (e.g. `powershell -NoProfile -Command "... -Force"`); quote-stripping would silently destroy `-Force` in that shape with no other signal to catch it -- a silent, total bypass. So rule (b) matches the RAW command instead. Accepted trade-off: this can also fire on a command that merely *mentions* `-Force` in an unrelated quoted string. For this specific rule the asymmetry is intentional -- an extra required "允許" turn is cheap; a silent bypass of the stale-baseline guard is not.

**Known limitation, confirmed by a real test during the hardening Contract's execution**: the "most recent genuine human message" is whatever the transcript holds *so far*, not necessarily "this turn." In a long autonomous run with no new human turns, it can match a stale message from many tool-calls earlier. If that stale message happened to contain "允許", it would silently authorize an unrelated, later `-Force` call. This was empirically observed (not just theorized) during the Contract's O3 verification and is **not fixed** by this version -- see the Contract's Evidence section for the concrete trace.

### B-3. Delete-action one-time authorization (added in v1.25.0)

Rule (c) of `hook-pretooluse-block.ps1` hard-denies `-Action skills-delete`, `-Action todo-delete` and `-Action local-file-delete` (the list lives in the hook; the last two are registered ahead of their implementation) unless the latest human-typed chat message contains the authorization keyword (more than 5 characters) and carries a `uuid` not yet spent.

- Authorization is one-time: when the hook allows a call it appends that message's `uuid` to `delete-auth-consumed.txt` in the hook data dir; the same `uuid` is denied on the next delete call, so a message does not carry over to a second deletion or to a similar target.
- Authorization comes only from a message the user typed (transcript `origin.kind` human). Command parameters do not count (`-IAmSure`, `-Confirm:$false`, `-Authorized`, `-Yes`, `-Approve` and the force switch all stay denied without it), a peer session's message does not count, and an AskUserQuestion answer does not count.
- Fail closed: an unreadable transcript, or a human message with no `uuid`, is denied.
- Only the `-Action <name>` call form is matched; a bare mention of the name inside a quoted string is not.
- Regression: `tests/self/test-delete-authorization.ps1`.

### B-1. Destructive whitelist (added in v1.7.0)

**Goal**: let clearly-safe, destructive-*looking* operations pass through a whitelist channel while still keeping an stderr audit trail, replacing the interruption cost of the user having to manually bypass or run the command themselves.

**Decision order** (hardcoded into the `$Whitelist` array at the top of `hook-pretooluse-block.ps1`):

1. The command first goes through the existing destructive-regex chain (rm -rf, git branch -D, ...).
2. **No match** -> Job 2 logs to exec-log and the command passes through normally.
3. **Match** -> scan `$Whitelist` (each entry is `@{ Pattern = '...'; Reason = '...' }`):
   - **A whitelist Pattern matches** (matched against the quote-stripped `$scan` regex) -> append one entry to `whitelist-log.jsonl`: `{ts, tool, subject(first 300 chars), destructiveReason, whitelistReason}`; the hook `exit 0`s without emitting a deny JSON, and the tool runs normally.
   - **No whitelist match** -> falls through to the original hard-deny path (append to `deny-log.jsonl`, emit deny JSON).

The order of **matching destructive first, then checking whitelist** is deliberate: the whitelist can never accidentally pass through some other command that destructive matching didn't catch.

**Seed entries** (fixed into the hook array as shipped in v1.7.0):

| Pattern | Reason | Covered scenario |
|---|---|---|
| `\brm\s+-[a-zA-Z]*r[a-zA-Z]*f[a-zA-Z]*\s+.*(AppData\\Local\\Temp\\claude\\|/AppData/Local/Temp/claude/)` | `scratchpad-cleanup` | Cleaning files inside a Claude session scratchpad |

> **v1.17.0**: the `git-clean-gitignored-only` whitelist entry is present in `hooks/hook-pretooluse-block.ps1` (it had been dropped in v1.14.0 together with the `git clean -f` hard-deny rule, but the copy that was merged in v1.17.0 still carried it). With `git clean -f` no longer hard-denied it is effectively inert; it is kept only so the merge loses no content.

**How to add a whitelist entry** (ongoing maintenance):

1. Append a new hashtable (Pattern + Reason) to the `$Whitelist` array at the top of `hook-pretooluse-block.ps1`
2. Manually run the same batch of whitelist / destructive counter-case verification (see the new cases added under "§Verify Install")
3. Observe `whitelist-log.jsonl` for two weeks: if no false positives show up and the passed-through entries match intent -> keep it; otherwise tighten the Pattern
4. Go through the asset-governance workflow to bump the minor version (extending this mechanism also counts as adding a new feature)

**Observation channel**: `whitelist-log.jsonl` is the only output. An empty file means the whitelist wasn't triggered this session; entries present are used to audit "is the whitelist too permissive". Auditing goes through `permission-lifecycle-clean.ps1 -Action whitelist-log-tail` / `-Action whitelist-log-groups` (v1.8.0).

---

## C. Snapshots & ruleless-repeat-command detection

### C-1. Daily rule snapshot (automatic)
`hook-session-start.ps1` records one entry per day of the user-wide `~/.claude/settings.json` allow list into `rule-log.jsonl` (the count comes from the shared `Get-PLRuleCount` in `lib-analysis.ps1`, the same function `update-watermark` uses; project-level `settings.local.json` is never counted), and when the rule count grows past the last audit watermark by more than **`$PL_RULE_GROWTH_THRESHOLD` (v1.4.1 = 30)**, it **writes the `pending-audit.json` audit flag** (read by `hook-userpromptsubmit-analysis-check.ps1`, which then asks Claude to update the `permission-lifecycle-audit` project's ([[asset-set]] project kind) `STATE.md` -- as of v1.3.0 it no longer calls the now-deleted `todo-manager.ps1` directly, and as of v1.9.0 it no longer accumulates TODO entries via the `todo-management` SKILL).

### C-2. Ruleless-repeat-command detection & wildcard-consolidation suggestions (automatic)
`hook-pretooluse-block.ps1` logs every Bash/PowerShell request into `execution-log.jsonl`.
`hook-userpromptsubmit-analysis-check.ps1` runs at most once per day, handling two signals:

- **Signal A**: first calls `Get-UnifiedSuggestions` (source A = execution-log, source B = existing rules, see C-4 for details). If there is a wildcard-consolidation suggestion, list it; only fall back to `Get-RulelessPatterns` if there are no consolidation candidates (a single pattern recurring **>= `$PL_SIGNAL_A_MIN_COUNT` (v1.4.1 = 5)** times with no corresponding rule)
- **Signal B**: `pending-audit.json` exists (from C-1)

**Gate order** (cheap -> expensive):
1. Daily flag (once-per-day cap)
2. Only run Signal A if the exec-log has grown
3. **Only run Signal A if the exec-log's total entry count >= `$PL_EXECLOG_MIN_TOTAL` (v1.4.1 = 200)** (added in v1.4.1; skip wildcard inference if the sample is too small)
4. Signal B runs independently, unaffected by the exec-log gate

Whichever signal fires, an information-only notice is injected. It is not handled mid-conversation: Claude does not edit settings or STATE files and does not delete `pending-audit.json`. `/close-check-rumi` step 7 runs `/permissions-organize` (Section C-3), which audits, updates the watermark and clears the flag; the next SessionStart rewrites the flag if the threshold is still exceeded.

All threshold constants are centralized as `$script:PL_*` at the top of `lib-analysis.ps1`, for easy future tuning.

Since v1.21.0 Signal A counts only exec-log entries after the last audit (`Get-PLWindowStart`: `watermark.json` `ts`, else `date`) and skips entries closed by `accepted-prompts.json`, so a batch already decided in an audit does not trigger the reminder again.

### C-5. Edit/Write path clusters (v1.5.1)

Goal: **when Edit/Write touches a different filename every time (session scratchpad, tmp files, timestamped files), it should still be able to trigger a proactive wildcard suggestion.**

Otherwise, although v1.5.0 started logging Edit/Write, each full `file_path` was used as its own pattern key, so `tmpABC.txt`/`tmpDEF.txt`/`tmpGHI.txt`... would each be a separate pattern that never reaches MinCount.

`Get-EditWritePathClusters` handles Edit/Write as follows:

- **Candidate key generation**: for each entry `C:\A\B\C\file.ext`, generate:
  - `C:\A\B\C\*.ext` (leaf-level, extension-specific)
  - `C:\A\B\C\**` (parent, recursive)
  - `C:\A\B\**`
  - `C:\A\**`
  - `C:\**`
- **Threshold**: `totalCount >= $PL_SIGNAL_A_MIN_COUNT` (5) AND `distinct file paths >= 2`. Single-file churn is handled by `Get-RulelessPatterns` and is not double-reported here
- **Dedup**: the longest qualifying prefix wins. When `*.ext` and `**` cover the same count under the same prefix, `*.ext` is chosen (more precise)
- **Risk flagging**: system paths only (`C:\Windows` / `Program Files` / `ProgramData`) -- bidirectional check (either the rule prefix is under the sensitive path, or the rule pattern covers the sensitive path)

### C-4. Wildcard-consolidation suggestions (v1.4.1)

Goal: **proactively find recurring commands that can be consolidated into a wildcard, so fewer allow prompts show up.**

This is not "list the recurring ruleless commands individually and tell you to add rules" -- it's "these 8 ruleless commands can actually be merged into one `Bash(scp * host:/*)`; adding this one rule solves all of them at once."

Two sources, unified through `Get-UnifiedSuggestions`:

- **Source A (exec-log observation)**: group execution-log.jsonl entries by token prefix; if the same stem accumulates **>= `$PL_WILDCARD_MIN_VARIANTS` (5) distinct variants** AND **>= `$PL_WILDCARD_MIN_TOTAL` (15) total hits** -> suggest `Tool(stem *)`
- **Source B (existing-rule consolidation)**: from the settings.json allow list, **>= `$PL_CONSOLIDATION_MIN_RULES` (3) exact rules sharing a token prefix** -> suggest collapsing them into `Tool(prefix *)` and list the old rules to remove

Both sources dedup with "**longest qualifying prefix wins**" (more specific = safer).

**Risk flagging**: if a suggested wildcard would cover a §B destructive pattern (e.g. `Bash(git *)` covers `git reset --hard`), the output flags it -- **but it's still a safe suggestion**, because the PreToolUse hard-deny is an **independent layer** that blocks before the permission check; a wildcard allow rule does not weaken the destructive-operation defenses. The `$destructive` array in `lib-analysis.ps1` is purely for audit risk-flagging and is not kept in sync with the §B-1 hook whitelist -- that side is a pure annotation and does not affect hard-deny or whitelist pass-through results (clarified in v1.7.0).

### C-3. Audit workflow (run when a STATE-update reminder is received; the actual SOP behind `/permissions-clean`)

> **Where cleanup writes go**: every add/change/remove-rule action **always writes back to the user-wide `~/.claude/settings.json`**, never to the project-level `.local.json`. See §D for details.

> **`<permission-lifecycle-hook-script>`**: the directory holding the code (`hooks\`, `script\`, `tests\`), i.e. this skill directory itself (`~/.claude/skills/permission-lifecycle` on a standard install). As of v1.17.0 this is the single code copy; runtime data never lives here (see the data-directory rule in the Full Hook Reference intro).

> **v1.8.0 update**: every audit action in this section now goes through the same CLI, `permission-lifecycle-clean.ps1` (lives next to `<permission-lifecycle-hook-script>`), following the asset-* family's "single entry point + `-Action <verb>`" convention. What used to be `Get-Content` / `Set-Content` / `Remove-Item` snippets scattered across 5 places has been consolidated into 13 `-Action` subcommands, making the audit workflow testable and dry-run-able. This section keeps each verb's parameters and intent below, but **no longer lists raw PowerShell snippets** -- to understand the implementation details, read the header comments in `permission-lifecycle-clean.ps1`.

**Reading current state**

```powershell
# Last 20 rule snapshots (-Last N is adjustable)
& "<permission-lifecycle-hook-script>\script\permission-lifecycle-clean.ps1" -Action rule-log-tail -Last 20

# Recurring but ruleless command patterns since the last audit (detailed report; -TopN / -MinCount adjustable, default 25 / 5; -All = whole log)
& "<permission-lifecycle-hook-script>\script\permission-lifecycle-clean.ps1" -Action analyze
```

**Determining stale rules**

```powershell
# Find stale candidates (a rule absent from the last 20 snapshots = stale candidate; -Since N adjustable)
& "<permission-lifecycle-hook-script>\script\permission-lifecycle-clean.ps1" -Action list-stale -Since 20
```

Criteria:
- A rule that appears in all of the last 20 snapshots -> still active
- A rule that is **absent from all** of the last 20 snapshots -> stale candidate, recommend removal

**Audit steps**

1. **List stale and ruleless**:
   ```powershell
   & "<permission-lifecycle-hook-script>\script\permission-lifecycle-clean.ps1" -Action list-stale
   & "<permission-lifecycle-hook-script>\script\permission-lifecycle-clean.ps1" -Action analyze
   ```

2. **Remove stale** (confirm with -DryRun first):
   ```powershell
   & "<permission-lifecycle-hook-script>\script\permission-lifecycle-clean.ps1" -Action remove-rule -Rule "Bash(foo *)" -DryRun
   & "<permission-lifecycle-hook-script>\script\permission-lifecycle-clean.ps1" -Action remove-rule -Rule "Bash(foo *)"
   ```

3. **Close every `[NO RULE]` line in this run (closed decision table, v1.21.0)**. `analyze` ends with `=== [NO RULE] uncovered segments to decide ===`: one line per **stem** (first two tokens of a simple command that no allow rule covers, after splitting on `&&` / `||` / `;` / `|`, so an `export X=1 &&` prefix is judged on its own; a leading `cd <dir>` segment is stripped first and only the rest is judged, v1.23.0), with the hit count, the distinct-variant count (`v`) and one example. Each line gets exactly one outcome from the table below; "no rule, nothing else" is not an outcome, and no line is left for a later run.

   | Segment shape | Outcome | Command |
   |---|---|---|
   | Fixed CLI or an existing script, arguments are data not code (`git log`, `gh pr`, `& "...\tool.ps1"`) | narrow rule on the stem | `add-rule -Rule "Bash(git log *)"` |
   | One variant repeated verbatim (`1v`), **including** an arbitrary-execution stem (`cd /abs/repo`, `export MSYS_NO_PATHCONV=1`) | exact-literal rule, no wildcard -- an exact literal cannot run anything else | `add-rule -Rule "Bash(export MSYS_NO_PATHCONV=1)"` |
   | Arbitrary-execution stem with varying arguments (`python -c`, `powershell -Command`, `bash -c`, `ssh <host>`, `eval`, `sed -i`, `tee`, `rm`) | accept: keep the prompt, stop reporting it | `accept-pattern -Rule "Bash(python -c *)" -Reason "<why>"` |
   | Path that no longer exists (retired script/tool) | none -- it cannot recur; the window drops it after `update-watermark` | (report as retired) |
   | Dynamic arguments that would be safe behind a script that does not exist yet | update the **one standing to-do** for missing scripts in place (add or bump this stem's line); do not open a new item per run and do not improvise a script during the audit ([[asset-governance]] creates it) | (the project's to-do mechanism) |

   The wildcard ban (never `Tool(<stem> *)` for an arbitrary-execution stem) applies only to wildcards; exact literals of such stems are allowed. Every `add-rule` / `accept-pattern` runs with `-DryRun` first:
   ```powershell
   & "<permission-lifecycle-hook-script>\script\permission-lifecycle-clean.ps1" -Action add-rule -Rule "Bash(new-cli *)" -DryRun
   & "<permission-lifecycle-hook-script>\script\permission-lifecycle-clean.ps1" -Action add-rule -Rule "Bash(new-cli *)"
   & "<permission-lifecycle-hook-script>\script\permission-lifecycle-clean.ps1" -Action accept-pattern -Rule "Bash(python -c *)" -Reason "arbitrary code" -DryRun
   ```

   **Accepted prompts** live in `accepted-prompts.json` in the data directory (`[{rule, reason, date}]`, same `Tool(pattern)` matching as allow rules). They never touch `settings.json`, so the prompt still appears at run time; an entry whose every uncovered segment matches one is class `[accepted]` in `analyze`, and its stem is never suggested again by `Get-RulelessPatterns` / `Get-WildcardSuggestions`. `list-accepted` prints them; removing one is a hand edit of the file.

   **Audit window**: `analyze`, `Get-RulelessPatterns` and the wildcard suggestions count only exec-log entries after the last audit (`watermark.json` `ts`, else `date`); `-All` restores the whole log. Step 4 moves the window, so a batch decided in this run does not resurface in the next one.

   **`[UNCHECKABLE]` commands are not `[NO RULE]` commands.** `analyze` classifies each Bash/PowerShell entry on its own content; an entry whose structure Claude Code cannot check before running (`$'...'`, `$(...)`, backticks, `$var`, command-line `for`/`while` loops, `git` after a leading `cd X;` (`cd-git`: after a `cd` into another directory Claude Code prompts for `git` whatever the rules say); a leading `cd X;` before anything else is not uncheckable, it is stripped and the rest is judged, v1.23.0) is reported under `[UNCHECKABLE]` with a count per pattern category, takes priority over `[ok]`/`[NO RULE]`/`[one-off]`, and never feeds wildcard suggestions. No allow rule on the command itself can stop these prompts, so none is suggested; the in-run outcome is to report each category with its rewrite first (see "Command-line patterns to avoid").

4. **Update watermark**:
   ```powershell
   & "<permission-lifecycle-hook-script>\script\permission-lifecycle-clean.ps1" -Action update-watermark
   ```

5. **If this audit was triggered by Signal B** (`pending-audit.json` exists), clear the flag once done:
   ```powershell
   & "<permission-lifecycle-hook-script>\script\permission-lifecycle-clean.ps1" -Action clear-audit-flag
   ```

6. **Check whitelist-log** (v1.7.0):
   ```powershell
   # Last 20 whitelist pass-through entries
   & "<permission-lifecycle-hook-script>\script\permission-lifecycle-clean.ps1" -Action whitelist-log-tail -Last 20

   # Grouped counts by whitelistReason
   & "<permission-lifecycle-hook-script>\script\permission-lifecycle-clean.ps1" -Action whitelist-log-groups
   ```
   Criteria: if a given `whitelistReason` fires far more often than the user actually performs that kind of operation (e.g. `scratchpad-cleanup` fires hundreds of times a week but actual scratchpad cleanup is rare) -> the Pattern may be over-permissive and needs tightening back in `hook-pretooluse-block.ps1`'s `$Whitelist`; or if the `subject` field shows commands that don't match the seed entry's intent -> tighten that Pattern directly. After tightening, go through the asset-governance workflow to bump the minor version.

7. **Check deny-log** (v1.6.0) -- observe whether the §B hard-deny has actually blocked anything:
   ```powershell
   & "<permission-lifecycle-hook-script>\script\permission-lifecycle-clean.ps1" -Action deny-log-tail -Last 20
   ```

**Full CLI action list** (`permission-lifecycle-clean.ps1 -Action <verb>`):

| Action | Description | Optional parameters |
|---|---|---|
| `rule-log-tail` | Print the last N snapshots from rule-log.jsonl | `-Last N` (default 20) |
| `list-stale` | Find rules in the current settings.json absent from the last N snapshots | `-Since N` (default 20) |
| `analyze` | Dispatch to analyze-execution-log.ps1 over the audit window (classes `[ok]` / `[accepted]` / `[NO RULE]` / `[one-off]` / `[UNCHECKABLE]`, then the uncovered-segment decision list) | `-TopN N` / `-MinCount N` / `-All` (whole log) |
| `update-watermark` | Update watermark.json to `{count, date, ts}` (rule count in settings.json; `ts` starts the next audit window) | `-DryRun` |
| `accept-pattern` (v1.21.0) | Add one `Tool(pattern)` to `accepted-prompts.json` in the data directory: the prompt is kept, `analyze` stops reporting it (no-op if present; never touches settings.json) | `-Rule "<Tool(pattern)>"` / `-Reason "<why>"` / `-DryRun` |
| `list-accepted` (v1.21.0) | Print accepted-prompts.json (date, rule, reason) | none |
| `clear-audit-flag` | Delete pending-audit.json | `-DryRun` |
| `whitelist-log-tail` | Print the last N entries from whitelist-log.jsonl | `-Last N` (default 20) |
| `whitelist-log-groups` | Grouped counts by whitelistReason | none |
| `deny-log-tail` | Print the last N entries from deny-log.jsonl | `-Last N` (default 20) |
| `remove-rule` | Remove one entry from `permissions.allow` in the user-wide settings.json | `-Rule "<str>"` / `-DryRun` |
| `add-rule` | Add one entry to `permissions.allow` (no-op if it already exists) | `-Rule "<str>"` / `-DryRun` |
| `clean-project-rules` (v1.13.0) | Clean a **project-level** `settings.local.json`: remove entries with byte-level corruption (U+FFFD), remove entries already covered by a user-wide rule, and report (never write) prefix-consolidation suggestions for the rest | `-ProjectSettingsPath "<path>"` / `-DryRun` |

**Constraint**: every mutating action that touches the **user-wide** `~/.claude/settings.json` (`remove-rule` / `add-rule` / `update-watermark` / `clear-audit-flag`) never touches the project-level `.local.json` (consistent with the §D cleanup-direction policy). The one exception is `clean-project-rules -ProjectSettingsPath "<path>"` (v1.13.0), which is scoped to **removal-only** operations on a project-level `.local.json` (corrupted rules, rules already covered by a user-wide rule); it never adds or merges rules into project-level, and its consolidation suggestions are report-only -- applying one still requires a separate manual `add-rule` against the user-wide settings.json. See §D for why this stays consistent with the cleanup-direction policy.

---

## D. Cleanup-direction policy (added in v1.6.1)

**Core rule**: every rule-cleanup action (wildcard consolidation, removing a stale rule, adding a blanket rule, Edit/Write path-cluster wildcard) **always writes back to the user-wide `~/.claude/settings.json`**, never to the project-level `<project-root>/.claude/settings.local.json`.

**Rationale**: the user's operating habits span sessions and projects -- once a wildcard is added for a commonly used script, the expectation is that **every session, every project** stops triggering allow prompts for it. Doing cleanup at the user-wide level means "do it once, effective everywhere"; doing it at the project level means starting over every time a new project is opened, defeating the whole purpose of this SKILL.

**Concrete mapping**:

| Action | Write target | Note |
|---|---|---|
| C-4 wildcard consolidation (`Tool(prefix *)`) | user-wide | If an old rule being consolidated originally lived in a project, remove it from the project too, keeping only the new user-wide version |
| The blanket allow rule in §From-Zero-Install §Step 2 | user-wide | Already user-wide by nature |
| Stale rules found during C-3 audit | remove from both | Stale is bad no matter where it lives, it should be cleaned everywhere |
| C-5 Edit/Write path-cluster wildcard | user-wide | Same as C-4 |
| A blanket wildcard for a newly added script/tool (e.g. `Tool(& "...\my.ps1" *)`) | user-wide | Such a script is usually a machine-wide, general-purpose asset |

**The sole exception**: a rule whose literal text carries project-only information (e.g. a scratchpad session UUID, or a path that should only apply to this specific project) -> keep it in the project-level `.local.json`. Rules like this also typically won't be suggested for consolidation by C-4 (their token prefixes all differ), so they naturally stay in the project.

**Cross-machine rollout**: updates to this SKILL propagate to each machine via NAS sync or git pull, and each machine follows the new policy starting from its next SessionStart. **Migrating legacy data** (e.g. moving pre-existing project-level rules to user-wide) does not happen automatically -- each machine needs to run an audit once (via `/permissions-clean` or a manual read -> migrate -> verify pass); once each machine has run it once, all new rules will land directly at user-wide from then on.

---

## Full Hook Reference

> This section lets someone who has only read the SKILL, and never opened a `.ps1` file, fully understand what each hook does, where it lives, and what its inputs/outputs look like. Every script fails silently with `exit 0`, ensuring a broken hook never blocks a session. Scripts locate sibling code via `$PSScriptRoot`, so the code directory can be anywhere; the physical location is the `<permission-lifecycle-hook-script>` placeholder (see the §C-3 blockquote). **As of v1.10.0**, the three hook entry points live under a `hooks\` subfolder and the three support scripts live under a `script\` subfolder. **As of v1.17.0 the data directory is fixed and independent of where the code lives**: every data/log/state file (`rule-log.jsonl`, `execution-log.jsonl`, `deny-log.jsonl`, `whitelist-log.jsonl`, `watermark.json`, `pending-audit.json`, `analysis-check-state.json`, daily flags) lives in `$env:PL_DATA_DIR` if set, else `$env:USERPROFILE\.claude\hooks\permission-lifecycle`, resolved by `Get-PLDataDir` in `lib-analysis.ps1` (the PreToolUse hook inlines the same two-step rule so it never depends on the lib). No script derives the data location from `$PSScriptRoot`; they use `$PSScriptRoot` only to find sibling code. Scripts must stay pure ASCII.

### Hook 1 -- `hook-session-start.ps1`

| Field | Content |
|------|------|
| **Purpose** | Daily snapshot of the allow-rule list + write an audit flag when the rule count exceeds the threshold |
| **Trigger** | `SessionStart` (every time a session starts) |
| **Full logic** | 1) dot-source `lib-analysis.ps1` to get `$PL_RULE_GROWTH_THRESHOLD` (v1.4.1 = 30). 2) Compute `currentCount` with `Get-PLRuleCount` (user-wide `~/.claude/settings.json` `permissions.allow` only). 3) If `rule-log.jsonl` hasn't logged an entry today yet (compare the last entry's `date`), append one `{date, ts, count, rules[]}`. 4) Read `count` from `watermark.json` and compute `delta = currentCount - watermark`; if `delta < THRESHOLD`, stop. 5) If `delta >= THRESHOLD` -> overwrite `pending-audit.json` (`{ts, currentCount, watermark, delta, threshold}`), which the UserPromptSubmit hook reads and then asks Claude to update the `permission-lifecycle-audit` project's `STATE.md`. |
| **File location** | `<permission-lifecycle-hook-script>\hooks\hook-session-start.ps1` |
| **I/O contract** | Input: SessionStart's stdin (not parsed by this hook). Output: no stdout (pure side effect: writes a log / writes a flag). |
| **Artifacts** | `rule-log.jsonl` (daily snapshot), `pending-audit.json` (audit flag, since v1.3.0) |

### Hook 2 -- `hook-pretooluse-block.ps1`

| Field | Content |
|------|------|
| **Purpose** | (Job 1) hard-deny destructive operations; (Job 1a, v1.7.0) after a destructive-pattern match, scan `$Whitelist`, and if matched, write to `whitelist-log.jsonl` and let it pass; (Job 1b, v1.6.0) log every real deny into `deny-log.jsonl` so denies are observable; (Job 2) log every Bash/PowerShell/Edit/Write request for analysis; (v1.12.0) rule (a)/(b) atomic-write-hardening, see §B-2 |
| **Trigger** | `PreToolUse`, matcher `""` (all tools); runs **before** permission evaluation |
| **Full logic** | 1) Read the stdin JSON, get `tool_name`/`tool_input`. 2) **Job 1**: if `Bash` or `PowerShell` (widened from Bash-only in v1.12.0), take `command`, **strip quoted content first** to get `$scan` (`-replace '"[^"]*"',''` then `-replace "'[^']*'",''`), and match `$scan` against the destructive patterns (rm -rf, del /f, git restore ., git branch -D), then rule (a) (§B-2, mixed `$scan`/raw-`$cmd` match), then rule (b) (§B-2, raw-`$cmd` match against transcript-based authorization). If `Write` and `file_path` falls under `C:\Windows\`/`Program Files`/`ProgramData\`, also flag it. 3) If a destructive pattern matches -> **Job 1a (v1.7.0)**: scan `$Whitelist` (a hardcoded array at the top, each entry `@{Pattern; Reason}`), try the regex against `$scan`; if a Pattern matches -> append one entry to `whitelist-log.jsonl`: `{ts, tool, subject(first 300 chars), destructiveReason, whitelistReason}`, skip Job 1b, and let it pass through normally (no deny JSON emitted, Job 2 still runs). 4) If a destructive pattern matches and it was NOT passed by the whitelist -> **Job 1b (v1.6.0)**: append one entry to `deny-log.jsonl`: `{ts, tool, subject(first 300 chars), reason}`. This is the only deny-observation channel. Emit the deny JSON to stdout and `exit 0`. 5) **Job 2** (no destructive-pattern match, or passed by the whitelist): append a log entry to `execution-log.jsonl` -- for Bash/PowerShell, `{ts, tool, cmd(first 300 chars)}`; for Edit/Write, `{ts, tool, file_path(full)}`. |
| **File location** | `<permission-lifecycle-hook-script>\hooks\hook-pretooluse-block.ps1` |
| **I/O contract** | Input stdin: `{"tool_name":"Bash","tool_input":{"command":"..."}}`. Output (when denying) to stdout:<br>`{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"[permission-lifecycle] BLOCKED -- ..."}}`<br>(the legacy `{"decision":"block","reason":...}` format still works as of the 2026-07 release but is deprecated; this hook uses the documented recommended format.) No stdout when not denying; no stdout when passed by the whitelist. |
| **Artifacts** | `execution-log.jsonl` (every Bash/PowerShell/Edit/Write request, since v1.5.0; v1.24.0: entries the hook auto-allowed carry `auto:"allow"`), `deny-log.jsonl` (every real deny event, since v1.6.0), `whitelist-log.jsonl` (every whitelist pass-through event, since v1.7.0), `autoallow-log.jsonl` (every auto-allow, since v1.24.0) |
| **Job 3 (v1.24.0)** | Auto-allow of uncheckable-structure Bash commands, see "Auto-allow of uncheckable commands" below. Runs after Job 1 (so deny and hard-deny always win) and before Job 2; emits `permissionDecision:"allow"` only when every simple command is covered. Any error or doubt emits nothing. |

### Hook 3 -- `hook-userpromptsubmit-analysis-check.ps1`

| Field | Content |
|------|------|
| **Purpose** | Detect two signals, and inject an information-only notice, handled by `/close-check-rumi` step 7 (`/permissions-organize`), not mid-session (**not** allow-once counting, see below) |
| **Trigger** | `UserPromptSubmit` (every time the user submits a message) |
| **Full logic** | 1) **Gate 1, daily flag**: if `analysis-reminded-<date>.flag` exists -> stop. 2) dot-source `lib-analysis.ps1` for constants and functions. 3) **Signal A** (runs only if all three gates pass): Gate 2, the exec-log has grown; Gate 3 (v1.4.1), the exec-log's total entry count >= `$PL_EXECLOG_MIN_TOTAL` (200). Run `Get-UnifiedSuggestions` -> if there are wildcard candidates, list the top 5 (with a source tag `[exec-log]`/`[existing-rules]`/`[exec-log+existing-rules]`, variant/count stats, old rules to remove, and destructive-coverage flags); only fall back to `Get-RulelessPatterns` (a list of individual patterns) if there are no candidates. Regardless of whether the gates pass, the line count is written back to state first. 4) **Signal B**: if `pending-audit.json` exists -> assemble a notice entry (including delta / current / watermark / threshold). Unaffected by the exec-log gate. 5) If neither fires -> stop. If either fires -> compose the message, write today's flag, `Write-Output` the reminder. |
| **File location** | `<permission-lifecycle-hook-script>\hooks\hook-userpromptsubmit-analysis-check.ps1` |
| **I/O contract** | Input: UserPromptSubmit's stdin (not parsed by this hook). Output to stdout (gets injected into Claude's context):<br>`[permission-lifecycle] Detected rule-hygiene issues (information only):`<br>followed by one or more entry / `Body` blocks, then a line saying not to handle them mid-session (`/close-check-rumi` step 7 does). Signal A's body contains one line per wildcard suggestion, `- Bash(prefix *)  [source]  [log:Nx/Kv]  [rules:M]`, plus indented replaces / destructive-coverage annotations below it. No stdout if nothing fires. |
| **Artifacts** | `analysis-check-state.json` (`lastLineCount`), `analysis-reminded-<date>.flag` (daily dedup flag) |

> **Why this is not allow-once counting**: the PreToolUse hook runs before the permission prompt, so it can never see whether the user pressed allow-once or always. The proxy used instead is `Get-RulelessPatterns`, which finds commands that "keep recurring but have no corresponding allow rule" -- the best observable approximation of "this has been manually allowed over and over."

### Supporting scripts (not hooks)

| Script | Purpose |
|--------|------|
| `lib-analysis.ps1` | Shared function library + global threshold constants (`$script:PL_*`). Functions: `Get-ExecEntries` / `Get-UncheckableReasons` / `Test-UncheckableEntry` (v1.20.0) / `Remove-PLLeadingCd` (v1.23.0) / `Get-AllowRules` / `Get-PatternKey` / `Get-EntryRaw` / `Test-CommandCovered` / `Test-PatternCovered` (legacy) / `Split-CommandTokens` / `Get-RulelessPatterns` / `Get-WildcardSuggestions` / `Get-RuleConsolidation` / `Get-UnifiedSuggestions` / `Get-EditWritePathClusters` (v1.5.1). **Defines only functions and constants; loading has no side effects**, and is dot-sourced by the three hooks plus the analyzer / CLI. The `$destructive` audit-flagging array inside the library is purely visual and is not kept in sync with the §B-1 hook whitelist. |
| `lib-autoallow.ps1` (v1.24.0) | Auto-allow decision library: `Get-AASimpleCommands` (splits a Bash command into simple commands, descending into `$(...)`, backticks, `<(...)`), `Test-AASegment`, `Get-AutoAllowDecision`, `Get-AARules`. Functions only, no side effects on load; dot-sourced by the PreToolUse hook only when a command has an uncheckable structure. |
| `analyze-execution-log.ps1` | A manually-run detailed report: prints per-class entry counts, lists top-N patterns (`[ok]`/`[NO RULE]`/`[one-off]`), an `[UNCHECKABLE]` section (Bash and PowerShell entries, counted per pattern category, v1.20.0) + a Wildcard Consolidation Suggestions section + an Edit/Write Path Clusters section (v1.5.1). Parameters `-TopN` (default 25), `-MinCount` (default `$PL_SIGNAL_A_MIN_COUNT` = 5). As of v1.8.0 also invoked via `permission-lifecycle-clean.ps1 -Action analyze`. |
| `permission-lifecycle-clean.ps1` (v1.13.0) | The unified CLI entry point for the audit workflow (a single script + `-Action <verb>` router). 11 verbs: `rule-log-tail` / `list-stale` / `analyze` / `update-watermark` / `clear-audit-flag` / `whitelist-log-tail` / `whitelist-log-groups` / `deny-log-tail` / `remove-rule` / `add-rule` / `clean-project-rules`. Mutating actions support `-DryRun`; exit-code semantics are the opposite of the hooks' (throw on error / exit != 0, no silent-exit). See the table at the end of §C-3 for the full mapping. All verbs except `clean-project-rules` only touch the user-wide settings.json (consistent with §D); `clean-project-rules -ProjectSettingsPath "<path>"` is the removal-only exception, see §C-3's Constraint note. |

---

## From-Zero Install

This section describes the steps to install from scratch onto a new machine. The scripts locate sibling code via `$PSScriptRoot` and the data directory via `Get-PLDataDir`, so no content changes are needed across machines. The body text never hardcodes a machine-specific absolute path.

> **`<permission-lifecycle-hook-script>`**: the directory holding the code (`hooks\`, `script\`, `tests\`), i.e. this skill directory itself (`~/.claude/skills/permission-lifecycle` on a standard install). As of v1.17.0 this is the single code copy; runtime data never lives here (see the data-directory rule in the Full Hook Reference intro).

### Steps

1. **Place the scripts**: the following 6 files ship inside this skill directory, under its `hooks\` / `script\` subfolders; there is no second copy to place:
   - `hooks\hook-session-start.ps1`
   - `hooks\hook-pretooluse-block.ps1`
   - `hooks\hook-userpromptsubmit-analysis-check.ps1`
   - `script\lib-analysis.ps1`
   - `script\analyze-execution-log.ps1`
   - `script\permission-lifecycle-clean.ps1` (added in v1.8.0)

   Installing the skill (git pull / NAS pull of the skills folder) is all that is needed; the data directory is created on first write.

2. **Confirm the blanket allow rules** (in `permissions.allow` of the user-wide `~/.claude/settings.json`) -- at minimum these four (`<permission-lifecycle-hook-script>` expands per the §C-3 blockquote):
   ```
   Read(<permission-lifecycle-hook-script>\**)
   Write(<permission-lifecycle-hook-script>\**)
   Edit(<permission-lifecycle-hook-script>\**)
   Bash(powershell -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\**)
   ```

   > Per §D "Cleanup-direction policy": blanket allow rules always write back to the user-wide `~/.claude/settings.json`, never project-level.

3. **Register the hooks**: pick one of two paths -- **automation is recommended**:

   - **(a) Recommended -- automatic idempotent apply**: go through the NAS-pull flow; the `hooks_to_ensure` entries in `workmode.json` idempotently patch the user-wide `~/.claude/settings.json` via the `update-config` skill (already-registered entries are not duplicated). No manual JSON-snippet maintenance is needed across machines; the absolute path inside `command` is computed on the apply side from that machine's live `$env:USERPROFILE`.

   - **(b) Manual fallback**: merge the following 3 hooks into the `hooks` block of the user-wide `~/.claude/settings.json` (if another hook already exists for the same event, add to its `hooks` array -- don't overwrite the whole block). `<permission-lifecycle-hook-script>` expands to the machine's physical path:
     ```json
     "hooks": {
       "SessionStart": [
         { "hooks": [
           { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"<permission-lifecycle-hook-script>\\hooks\\hook-session-start.ps1\"" }
         ] }
       ],
       "PreToolUse": [
         { "matcher": "", "hooks": [
           { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"<permission-lifecycle-hook-script>\\hooks\\hook-pretooluse-block.ps1\"" }
         ] }
       ],
       "UserPromptSubmit": [
         { "matcher": "", "hooks": [
           { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"<permission-lifecycle-hook-script>\\hooks\\hook-userpromptsubmit-analysis-check.ps1\"" }
         ] }
       ]
     }
     ```

4. **Restart the session** for the hooks to take effect.

### Verify install

> **`<permission-lifecycle-hook-script>`**: same as §C-3 (the skill directory).

```powershell
# (a) Are the hooks registered
(Get-Content "$env:USERPROFILE\.claude\settings.json" -Raw | ConvertFrom-Json).hooks.PSObject.Properties.Name

# (b) Does the PreToolUse hard-deny actually block -- should output JSON containing "permissionDecision":"deny"
'{"tool_name":"Bash","tool_input":{"command":"git branch -D some-branch"}}' |
  powershell -NoProfile -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\hooks\hook-pretooluse-block.ps1"

# (c) Does analysis run -- should print an analysis report
powershell -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\script\analyze-execution-log.ps1"

# (d) Destructive whitelist pass-through (v1.7.0) -- should produce empty output (a whitelist pass-through emits no deny JSON), and should append one entry to whitelist-log.jsonl
'{"tool_name":"Bash","tool_input":{"command":"rm -rf C:/Users/Synology/AppData/Local/Temp/claude/abc/scratchpad/foo"}}' |
  powershell -NoProfile -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\hooks\hook-pretooluse-block.ps1"

# (e) Does the CLI run (v1.8.0) -- should print the most recent 1 rule-log entry
& "<permission-lifecycle-hook-script>\script\permission-lifecycle-clean.ps1" -Action rule-log-tail -Last 1
```
(In a real session, commands like (b) will be blocked directly by the harness with a deny reason returned -- that is the proof it works end-to-end.)

---

## Auto-allow of uncheckable commands (v1.24.0)

Claude Code prompts for commands whose structure it cannot check before running (`$(...)`, backticks, `$var`, loops), whatever allow rules exist. The PreToolUse hook (Job 3) removes that prompt without changing agent behavior: for a **Bash** command with such a structure it splits the command into simple commands (descending into `$(...)`, backticks, `<(...)`), and returns `permissionDecision:"allow"` only if **every** simple command has a literal command name and is covered by an allow rule. Otherwise it emits nothing and Claude Code prompts as usual.

Rules read: allow, deny and ask rules from the user-wide settings plus the project-level settings files (same set as the audit coverage check). Registration must be user-wide: a project-level hook registration was not loaded in the 2026-10-16 experiment.

Not allowed (the prompt stays):
- the command name is a variable or expansion (`$cmd args`)
- `eval`, `source`, `.`, `exec`, `trap`, `alias`, `builtin`, `command`, `bash|sh -c`, `powershell|pwsh -Command`
- a command nested in `$(...)`, backticks or `<(...)` is not covered by an allow rule
- a simple command matches a deny or ask rule, or a hard-deny pattern (the hook's destructive patterns, the force flag, raw ssh git writes) appears anywhere in the text
- output redirected to a file (only `/dev/null` and fd duplication like `2>&1` are ignored), a heredoc, unbalanced quoting or nesting deeper than 6
- assignments to `PATH`, `IFS`, `LD_*` and similar

Allowed: variables as arguments, assignments (`S=$(cmd)`), `for`/`while`/`if` structure keywords (only the commands inside are judged), and `$(( ))` arithmetic.

Every allow is written to `autoallow-log.jsonl` before the decision is emitted (a failed write means no allow), and the matching `execution-log.jsonl` entry carries `auto:"allow"`. `analyze` prints an `Auto-allowed` count and removes those entries from `[UNCHECKABLE]`. PowerShell-tool commands are never auto-allowed. If many commands show `no-rule` segments, add the missing narrow rules with `add-rule`.

---

## Command-line patterns to avoid

Claude Code cannot check the structure of some Bash/PowerShell commands before running them, so it asks for approval every time and no allow rule can stop that. When writing Bash commands, avoid:

- `git` after a leading `cd X;` -- use `git -C <dir>` (any other leading `cd X;` is still better written with absolute paths)
- `$'...'` quoting -- use `grep -P '\r'` style patterns instead
- `$(...)`, backticks and `$var` expansion inside the command line
- `for` / `while` loops on the command line

Use the Grep tool for searching instead of shell pipelines. Write multi-step logic as a script file and call it as `bash <abs path>` or `powershell -File <abs path>`, then cover it with one narrow allow rule through `add-rule`.

---

## Limitations

- **`[UNCHECKABLE]` is a pattern heuristic** (v1.20.0): `Get-UncheckableReasons` matches the pattern list above on the command text (single-quoted spans are ignored); it does not reproduce Claude Code's own decision. The `-MinCount` threshold applies to `[NO RULE]` only; every uncheckable entry is counted. Only the first 300 characters of a command are logged, so a pattern after that point is not seen.

- **Coverage judgments see project-level rules too (v1.18.0)**: `analyze`, Signal A/B and the UserPromptSubmit hook treat a pattern as covered if it matches a user-wide rule OR a rule in `<cwd>\.claude\settings.local.json` / `~\.claude\settings.local.json` (`Get-EffectiveAllowRules`; override the file list with `$env:PL_PROJECT_SETTINGS`, `;`-separated). This only changes which patterns are reported as `[NO RULE]`; the rule count, rule writes and the user-wide covering check in `clean-project-rules` are unchanged.
- The audit rule count is **per machine and per user-wide `settings.json` only** (v1.17.0, reversing the earlier union with a project-level `settings.local.json`; made machine-neutral in v1.17.1). Every machine counts its own user-wide `permissions.allow` with the same `Get-PLRuleCount`, so the absolute number differs between machines and is never compared or synchronized across them. `watermark.json`, `rule-log.jsonl` and `pending-audit.json` live in each machine's own data directory and are git-ignored; the audit trigger is only the growth (`currentCount - watermark`) against that same machine's own last watermark. Project-scoped rule growth never moves the audit delta; the cleanup direction stays governed by Section D (always user-wide).
- **Scratch locations are filtered at analysis time** (v1.17.0): `Get-ExecEntries` drops Edit/Write `file_path` and Bash/PowerShell `cmd` values containing `\tmp\`, `\tmp_*`, `\scratchpad\`, `\staging\`, `\.trash\` or `\Temp\`, so they never become wildcard or path-cluster candidates (parent-prefix keys are not inflated either). The raw `execution-log.jsonl` is untouched.
- **PreToolUse registration is a deployment fact, not guaranteed by this skill**: if `hook-pretooluse-block.ps1` is not registered in `settings.json`, neither the hard-deny backstop nor `execution-log.jsonl` / `deny-log.jsonl` / `whitelist-log.jsonl` writes happen. Check the `hooks` block after install.
- pattern<->rule matching is a **loose substring heuristic** (`Test-PatternCovered`): it may over- or under-match coverage, and still requires human judgment during audits.
- Destructive-pattern matching strips quotes to avoid false positives, at the cost that the extreme case of "stuffing the entire dangerous command inside quotes" will slip through unblocked -- the behavioral rule (§B) is the primary line of defense; the hook is only a backstop.
- "Ruleless recurring command" is a **proxy signal** for allow-once, not an exact count (impossible in principle, see above).
- **Wildcard-consolidation suggestions only produce "suffix wildcards"** (`Tool(prefix *)`): for something like `scp file jenkins@host:/path`, where the middle changes but the head and tail are fixed, a middle wildcard (`Tool(scp * host:/path)`) is **not currently suggested** -- `Get-UnifiedSuggestions` only looks for a common prefix. This is a known gap as of v1.4.1, to be considered in a future version.
- **Wildcard suggestions follow token boundaries**: an existing rule like `Bash(powershell*Get-FileHash*)`, whose token itself contains a `*`, will tokenize such that each rule's first token looks different, so `Get-RuleConsolidation` won't group them together. Merging rules like this currently requires human judgment.
- **Edit/Write uses a dedicated path-cluster analysis** (v1.5.1): an Edit/Write `file_path` is a `\`-delimited path, unlike the whitespace-delimited token logic used for Bash/PowerShell -- so `Get-WildcardSuggestions` still only consumes Bash/PowerShell. Edit/Write is handled by the **new `Get-EditWritePathClusters`**: for each entry it generates `<parent>\*.<ext>` and `<ancestor>\**` candidate keys walking up from the parent directory to the root, dedup'd by longest-qualifying-prefix, with a threshold of `MinCount >= 5` AND `distinct paths >= 2` (single-file recurrence is handled by `Get-RulelessPatterns` and not double-reported).
- Code locates siblings via `$PSScriptRoot`; moving to a new machine only requires the three hook command lines in `settings.json` to point at `<permission-lifecycle-hook-script>\hooks\...`. Data stays in the fixed data directory regardless.
- **The destructive whitelist is a hardcoded array, with no dynamic extension mechanism** (v1.7.0): adding a whitelist entry requires editing the `$Whitelist` array at the top of `hook-pretooluse-block.ps1` and going through the asset-governance workflow to bump the minor version; this SKILL explicitly **does not** provide a dynamic UI, an interactive editor, or ML-based automatic whitelist learning.
- **The audit CLI's user-wide-only actions** `~/.claude/settings.json` (v1.8.0): `remove-rule` / `add-rule` / `update-watermark` / `clear-audit-flag` never touch the project-level `.local.json` (consistent with the §D cleanup-direction policy). The removal-only exception is `clean-project-rules` (v1.13.0) -- see §C-3.
- **Single code copy** (v1.17.0): the `.ps1` code exists only in this skill directory (`hooks\`, `script\`, `tests\self\`). Runtime products (`*.jsonl`, `watermark.json`, `pending-audit.json`, `analysis-check-state.json`, `analysis-reminded-*.flag`) are git-ignored and live only in the data directory. Self-tests: `powershell -NoProfile -ExecutionPolicy Bypass -File tests\self\run-all.ps1`.
- **Cross-machine manual step for v1.17.0**: each machine must repoint its `settings.json` hook commands from the old `...\hooks\permission-lifecycle\` code location to `<permission-lifecycle-hook-script>\hooks\` (and keep blanket allow rules covering the skill directory with `**`). A stale path fails closed with `exit 0`, so a missed update shows up only as missing snapshots/reminders.
- **Rule (b)'s authorization check is not turn-scoped** (v1.12.0): it matches "the most recent genuine human message in the transcript so far", which is not guaranteed to be the current turn. In a long autonomous run with no new human turns between an earlier "允許" and a later unrelated `-Force` call, the later call would be silently authorized by the stale earlier message. Empirically observed (not just theorized) during this version's hardening work; not fixed here -- see the Contract's Evidence section for the concrete trace. Also note: the `origin.kind` transcript field this check depends on is undocumented in the official hooks.md/sessions.md reference and its stability across Claude Code versions is unverified.
- **Rule (b) matches the raw (unstripped) command, not the quote-stripped scan** (v1.12.0): unlike every other destructive pattern in this file, a command that merely mentions `-Force` inside an unrelated quoted string (e.g. `echo "don't use -Force"`) will also require authorization. This is an intentional, disclosed trade-off (see §B-2) -- fixing rule (a)'s analogous quote-stripping false-negative the same way was considered but rule (a) still uses the quote-stripped scan for its `ssh`/`git.synology.inc` half, since those tokens reliably sit outside the quoted remote-command argument in the real invocation shape this rule targets.
- **`git reset --hard`, `git clean -f`/`-df`, and `git push --force`/`-f` are no longer hard-denied** (v1.14.0, removed at the user's explicit request): these three used to be blocked by Job 1's regex chain; they now run like any other command, with no PreToolUse-level backstop. `git restore .`/`git checkout -- .` and `git branch -D` remain hard-denied, unchanged. The `git-clean-gitignored-only` whitelist entry remains in the hook as an inert pass-through (see the B-1 v1.17.0 note).

---

## Completion

This asset is outcome-driven. On completion of a session using permission-lifecycle:

1. Read `README.md` -- confirm the goal bullets are satisfied.
2. Check the personal LLM wiki for any prior caveat matching the current task.
3. Use the hooks and CLI listed in this SKILL to reach the outcome.
4. If a new error or caveat surfaces that future runs should avoid, record it via `/wiki-save` to the personal LLM wiki instead of an asset-local file.
5. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
6. Deliver only when the goal bullets are satisfied.

- **`add-rule` on a settings.json without `permissions`/`allow` (v1.18.1)**: the verb now creates the missing keys instead of failing with a property-not-found error (fresh machine whose user-wide settings.json holds only hooks). Covered by `tests/self/test-add-rule.ps1`.

- **Compound commands are judged per segment (v1.19.0)**: `Test-CommandCovered` splits a command on `;`, `&&`, `||`, `|` and newline (outside quotes; heredoc bodies and `2>&1` are not split) and calls it covered only if every segment matches some allow rule, mirroring how the permission matcher checks each simple command. A narrow rule such as `Bash(cd /x*)` therefore no longer hides the uncovered tail of `cd /x; foo`. Single-segment commands behave as before. Covered by `tests/self/test-segments.ps1`.
