---
task-id: sp2-sasm-permissions-organize-uncheckable-command
runner: ollama
model: -
timeout-sec: 900
allowed-write: out/, result.md
expected-output-lines: 16
---
## Goal
Write out/split.tsv: one row for each piece of work the item in input/item.md still asks for.
## Input
- input/item.md: the item (Chinese text).
- input/lines.txt: the lines of input/item.md that are 6 to 120 characters long, one per line.
## Steps
1. Read input/item.md.
2. Write one row for each piece of work the item still asks for; do not list its done criteria or its history. At most 15 rows.
3. Copy `piece` as one whole line of input/lines.txt, character for character: no added or removed characters, no backticks, no translation, no shortening.
4. Set `label` to `本地` when a script or a local model can do it and the result can be checked by a script; otherwise set it to `Claude`.
## Output format
- out/split.tsv: UTF-8, tab separated, first line exactly `no<TAB>piece<TAB>label`, then one line per piece; no = 1, 2, 3 in order. Every line has exactly 3 fields.
Example:
```
no	piece	label
1	bytes and lines of each item	本地
2	update the command step 1 text	Claude
```
## Done criteria
- [C1] out/split.tsv exists and its first line is exactly the header.
- [C2] 1 to 15 data lines, each with exactly 3 tab separated fields, no = 1, 2, 3 in order.
- [C3] label is 本地 or Claude.
- [C4] every piece is 6 to 120 characters and appears exactly in input/item.md.
## Result file
Write result.md exactly like this:
```
---
task-id: sp2-sasm-permissions-organize-uncheckable-command
status: done
model: <model-id>
started: <time>
finished: <time>
---
## Summary
At most 20 lines.
## Output
- out/split.tsv
## Problems
- None, or list them
```
## On failure
If you cannot do it, write result.md with status: failed and the reason. Do not guess, do not widen scope. Write only under out/ and result.md.

## Previous failure
The earlier task ts-cls-sasm-permissions-organize-uncheckable-command for this item was BLOCKED: same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-3/), rewrite or split the task and put it back on the queue. This time copy every piece by selecting a short run of characters from input/item.md and pasting it unchanged.

## Previous failure (2)
The task sp-sasm-permissions-organize-uncheckable-command was BLOCKED: [C4] failed in two rounds in a row; pieces were not found verbatim in input/item.md or were outside 6 to 120 characters. This time every piece must be one whole line taken from input/lines.txt and pasted unchanged.

Note: input/item.md holds only the first 150 lines of the item (the input cap is 20000 bytes).
