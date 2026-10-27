---
task-id: ts-cls-sasm-permissions-organize-uncheckable-command
runner: ollama
model: -
timeout-sec: 900
allowed-write: out/, result.md
expected-output-lines: 16
---
## Goal
Write out/classify.tsv: list the remaining work pieces of the item in input/item.md and give each piece one class from input/classes.md.
## Input
- input/item.md: the item (Chinese text).
- input/classes.md: the four classes and the rules.
## Steps
1. Read input/classes.md, then input/item.md.
2. Find the pieces of work the item still has to do (not the ones it says are done). At most 15 pieces.
3. For each piece copy a short exact phrase from input/item.md that names it (6 to 120 characters, copied character for character, no tab).
4. Give the piece one class: script, local-ai, keep-claude or leave.
5. For script and local-ai, write one English line naming one behaviour for a small model (start with a verb, at least 15 characters). For keep-claude and leave write a single "-".
6. Write one short reason (English or Chinese, one line).
## Output format
- out/classify.tsv: UTF-8, tab separated, first line exactly `no<TAB>piece<TAB>class<TAB>task<TAB>reason`, then one line per piece; the first column, no, holds the row number 1, 2, 3 in order. Every line has exactly 5 fields.
Example:
```
no	piece	class	task	reason
1	bytes and lines of each item	script	Write a Python function that returns the byte count and line count of a file	fixed rule, comparable output
2	update the command step 1 text	keep-claude	-	edits governed command text
```
## Done criteria
- [C1] out/classify.tsv exists and its first line is exactly the header.
- [C2] 1 to 15 data lines, each with exactly 5 tab separated fields, no = 1, 2, 3 in order.
- [C3] class is one of script, local-ai, keep-claude, leave.
- [C4] task is "-" for keep-claude and leave, and at least 15 characters otherwise; reason is not empty.
- [C5] every piece is 6 to 120 characters and appears exactly in input/item.md.
## Result file
Write result.md exactly like this:
```
---
task-id: ts-cls-sasm-permissions-organize-uncheckable-command
status: done
model: <model-id>
started: <time>
finished: <time>
---
## Summary
At most 20 lines.
## Output
- out/classify.tsv
## Problems
- None, or list them
```
## On failure
If you cannot do it, write result.md with status: failed and the reason. Do not guess, do not widen scope. Write only under out/ and result.md.

## Notes
Copy each piece character by character from input/item.md: do not reword, translate, shorten with "...", or join two places; keep it 6 to 120 characters, so pick a short exact phrase. Each line is no<TAB>piece<TAB>class<TAB>task<TAB>reason with exactly 4 TABs; never put a TAB inside a field, and write at most 15 data lines.
