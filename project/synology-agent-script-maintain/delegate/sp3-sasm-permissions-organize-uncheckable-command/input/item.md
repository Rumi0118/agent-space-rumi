## Contract

> Drafted by: fresh general-purpose subagent (drafting only, not a qa-coverage-verifier), agent id a5a578b5aa09db092, 2026-10-15 (v9). Input was locations only; no history.md and no earlier Contract were given. Pasted verbatim from the drafter's reply; the drafter's `## Contract` heading is kept and the harness's per-line indent is removed. The Tier is obtained by a separate callback after this commit (project-run section 15) and recorded in `## Tier`.

**Sources.** `Item` is the item's verbatim instruction (2026-10-14). `UP-A` is the USER-PROMPT.md entry of 2026-10-15 ("讓 allow 請求不再一直跳出來 / 這種另外加規則的不要吧…專心處理我想要處理的事情"). `UP-B` is the 2026-10-15 entry "B+". `UP-C` is the 2026-10-15 entry "要：翻譯整個 permissions-organize.md 也算本次工作". `UP-D` is the 2026-10-15 entry "預防規則落點：permission-lifecycle SKILL.md；[UNCHECKABLE] 涵蓋範圍：也涵蓋 PowerShell".

### Goal
Allow prompts stop recurring (Item, UP-A). Today `/permissions-organize` only handles Bash commands that have no allow rule (`[NO RULE]`). It does not see commands whose structure Claude Code cannot check before running (`A variable in this command can't be checked before it runs`, `Text with escape codes in this command can't be checked before it runs`), and no allow rule can stop those prompts. The goal is for the audit to detect that class, report rewrite suggestions for it, and have the agent-loaded rules prevent the class at the source. Scope is B+ (UP-B): detection, rewrite suggestions, the prevention rule, and the Item's "script plus one narrow allow rule" suggestion. Nothing else is in scope (UP-A).

### Outputs that must exist
1. **Detection.** `permission-lifecycle-clean.ps1 -Action analyze` (and the analyzer/library code it uses) outputs a separate `[UNCHECKABLE]` class. It is counted separately from `[NO RULE]` (Item step 1).
2. **Handling.** `commands/permissions-organize.md` has a dedicated step for `[UNCHECKABLE]`, and its completion report has a new `[UNCHECKABLE] 處理` line (Item step 2).
3. **Prevention.** A rule is written into `permission-lifecycle` SKILL.md, the place chosen in UP-D (Item step 3). It tells agents to avoid `cd X;` prefixes, `$'…'`, `$(…)` and command-line loops in Bash commands, to use the Grep tool for searching, and to write multi-step work as a script file.
4. **English command file.** The whole of `permissions-organize.md` is translated to English (UP-C).
5. **Skill files kept in step.** The changed `SKILL.md`, and the permission-lifecycle `README.md`, `USER-PROMPT.md` and `tests/self` where required below.

### Necessary conditions
- **Detection patterns.** Detection recognizes at least these patterns, taken from the Item: `$'`, `$(`, backtick, `$variable`, `for`/`while` loops, and `cd X;` at the start.
- **PowerShell coverage.** `[UNCHECKABLE]` also covers commands run through the PowerShell tool, not only Bash (UP-D).
- **No allow rules for the class.** `[UNCHECKABLE]` commands never get an allow rule (Item step 2).
- **Rewrite suggestions.** Suggestions are produced by frequency. They include the Item's four examples:
  - Write multi-step logic as a script file called with `bash|powershell -File <absolute path>`, then add one narrow rule. This is the "script plus narrow allow rule" part of B+.
  - Use Grep or Read for searching.
  - Use absolute paths or `git -C` instead of `cd`.
  - Use `grep -P '\r'` instead of `$'\r'`.
- **Narrow rule goes through the existing path.** A narrow allow rule is added via the existing user-wide `add-rule` flow (§D of the SKILL, DryRun first). No new rule-writing mechanism is added.
- **No extra rules.** No rule, threshold, default, hook or class beyond the above is added (UP-A).

### Acceptance criteria (each checkable against the finished product)
**Behavior (Item)**
1. Running `analyze` on a log that contains commands with `$'\r'`, `$(…)`, `$var`, `for … do`, backticks, or a leading `cd X;` lists them under `[UNCHECKABLE]`. They do not appear under `[NO RULE]`, and a count is shown for each of the two classes.
2. The same holds for PowerShell-tool log entries with an uncheckable structure.
3. A command with an ordinary structure and no rule is still reported as `[NO RULE]`, so existing classification is unchanged.
4. `permissions-organize.md` has a step that, for `[UNCHECKABLE]`, adds no rule and writes frequency-based rewrite suggestions containing the four examples above.
5. The completion-report format in `permissions-organize.md` contains the `[UNCHECKABLE] 處理` line.
6. The `permission-lifecycle` SKILL.md contains the prevention rule listed in output 3.
7. Item step 4 (verification): after the prevention rule is in effect, a rerun of a QA-type workflow gives an `[UNCHECKABLE]` count lower than the count before the change. The `/permissions-organize` report from that rerun lists the class's handling result.

**asset-set / skill checks (the SKILL/README items of the skills named or changed)**
8. `permission-lifecycle` SKILL.md:
   - It is entirely English (CJK only inside literal quotes or code spans).
   - Its `version` is bumped.
   - It still starts with `## Loading` and ends with `## Completion`.
   - It embeds no concrete path or host.
   - The analyze verb description, the full CLI/Hook reference text and the Limitations text are updated where they describe `analyze` output or `[NO RULE]`, so they stay consistent with the product.
9. `permissions-organize.md` is wholly English and loses no rule from the Chinese original (asset-set runnable rule, UP-C). It does not copy rules from the `permission-lifecycle` SKILL verbatim, and delegates to it by reference. Its existing boundary rules are preserved:
   - Added rules go to user-wide only.
   - All five audit locations get a report line.
   - The stale-rule criterion is unchanged.
10. The permission-lifecycle `README.md` goal bullets are checked and updated to match (the asset-set "related-asset sync" check). Each bullet stays a single independently checkable goal.
11. Scripts touched or added under `script/`, `hooks/` or `tests/` are pure ASCII and resolve paths through environment variables.
12. `tests/self` holds a check for the new `[UNCHECKABLE]` classification, and the full `tests/self` of permission-lifecycle passes (`run-all.ps1`).
13. The user's original text for this change is appended verbatim to the permission-lifecycle `USER-PROMPT.md`, and no existing entry is altered.
14. asset-set's check for splitting responsibilities out of the changed assets (the `asset-refactor` question) has its result recorded in one line.
15. The delivered files match their remote or deployed copies, per asset-set's upload-path check.

### Write flows and remote-side checks this change touches
- **Write flows (existing, called or described by the changed files):**
  - `permission-lifecycle-clean.ps1` actions `add-rule`, `remove-rule`, `clean-project-rules`, `update-watermark` and `clear-audit-flag` (called by `permissions-organize.md`, including the new narrow-rule step).
  - Edits to `SKILL.md`, `README.md`, `USER-PROMPT.md`, `tests/self` and the `analyze` code.
  - The upload of the changed assets to the remote.
  - `analyze` itself reads only and writes nothing.
- **Remote-side checks:** arrival of the changed `permission-lifecycle` and `permissions-organize` files at the remote, and consistency of their deployed copies (criterion 15).

### Adjacent observations
`execution-log.jsonl` writes every entry twice and only stores `ts`/`tool`/`cmd`, so there is no record of the prompt reason or of whether the user allowed the command. The Item says only "可順便檢查", so it is noted here and not made a requirement.

## 起草紀錄 (v9)

- 起草者：fresh general-purpose subagent（專為起草，非 qa-coverage-verifier），agent id a5a578b5aa09db092，2026-10-15。
- 輸入只有位置：item.md、專案 USER-PROMPT.md、SPEC、project-run / permission-lifecycle / asset-set / gate 的 SKILL（含 README）、permissions-organize command。沒有 history.md，沒有任何舊版 Contract，沒有結論或範圍指示。
- Dispatch prompt 原文：

```
You are drafting a Contract for one work item. Draft only; do not edit, create or delete any file, and do not run any command that changes state. Read-only reading is fine.

Task: write the Contract for the item below, following project-run SKILL section 15 (Contract drafting). The Contract states: the goal, the outputs that must exist, the necessary conditions, and the acceptance criteria for the final product, including the SKILL/README check items of every skill the item or the user's words name and of the skill being changed, plus the list of write flows and remote-side checks this change touches (write "none" when there are none). Add "Adjacent observations" of at most one line if any. Every requirement must trace to the user's own words in the item or USER-PROMPT.md; do not add rules, thresholds or defaults the user did not ask for. Do not include a Tier. Return the Contract as your final reply text (markdown). Do not write it to a file.

Locations (read these yourself):
- Item (holds the user's verbatim instruction): C:\Users\rumilu\.claude\agent-space-rumi\project\synology-agent-script-maintain\items\todo-permissions-organize-uncheckable-command-prompts-20261014\item.md
- Project USER-PROMPT.md: C:\Users\rumilu\.claude\agent-space-rumi\project\synology-agent-script-maintain\USER-PROMPT.md
- SPEC: C:\ClaudeCode\agent-workspace\asset-maintain\project-running-maintain\CONTRACT-PLAN-EXECUTE-QA-SPEC.md
- project-run SKILL and README: C:\Users\rumilu\.claude\skills\project-run\SKILL.md , C:\Users\rumilu\.claude\skills\project-run\README.md
- permission-lifecycle SKILL and README: C:\Users\rumilu\.claude\skills\permission-lifecycle\SKILL.md , C:\Users\rumilu\.claude\skills\permission-lifecycle\README.md
- permissions-organize command: C:\Users\rumilu\.claude\commands\permissions-organize.md
- asset-set SKILL and README: C:\Users\rumilu\.claude\skills\asset-set\SKILL.md , C:\Users\rumilu\.claude\skills\asset-set\README.md
- gate SKILL: C:\Users\rumilu\.claude\skills\gate\SKILL.md
```

- 主 session 紀錄：Contract 內容未改動，只去掉 harness 加的逐行縮排。

## Tier

> Recorded verbatim from the v9 drafter's callback reply (agent a5a578b5aa09db092, 2026-10-15), obtained after the Contract commit fa4fc5e (project-run section 15).

Tier: 2
Reason: Risk is moderate. The change edits a skill's SKILL.md, the analyze script and tests, and a user-level command. No destructive or irreversible write is involved, and the existing mutating actions are only called, not changed. Planning complexity is also moderate. It spans several coordinated files (analyzer code, test, command with a full translation, SKILL, README, USER-PROMPT) and needs consistency between them. It is still a single-skill change with clear acceptance criteria, so it does not need the Tier 3 treatment.

## Gate contract (v9)

> Reviewer: fresh read-only qa-coverage-verifier aa48c47d28796c5b5, 2026-10-15, input locations only. Answer recorded verbatim below (round 1 of max 5).

**contract-2：是**
- 證據：item.md:40 寫明「Drafted by: fresh general-purpose subagent (drafting only, not a qa-coverage-verifier), agent id a5a578b5aa09db092, 2026-10-15 (v9)」。
- item.md:40 也寫明內容是從起草者回覆逐字貼上，只去掉 harness 的逐行縮排。
- item.md:107 的起草紀錄重複記了 agent id。
- item.md:127 記錄「Contract 內容未改動」。
- 限制：agent 的原始回覆文字我看不到，只能採信 item 的紀錄。
- 同一個 item 另有一份 `history.md`，裡面是被取代的 v5 到 v8 版本。我沒有讀它，因為 section 15 規定被取代的 Contract 不當輸入。

**contract-3：是**
