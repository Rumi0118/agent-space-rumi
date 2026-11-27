---
task-id: close-check-rumi-item-20261103-032900-7c1e-mirror-remote-project-for-list-runnable-and-backend-config-split
runner: ollama
model: -
timeout-sec: 900
allowed-write: out/, result.md
expected-output-lines: 21
---
## Goal
Write out/split.tsv: break the work the item in input/lines.tsv still asks for into steps, until every step is 本地 or 決定.
## Input
- input/lines.tsv: the item (Chinese text), one line per row as `<line number><TAB><text>`.
## Steps
1. Read input/lines.tsv. Do not list the item's done criteria, its history (logs, records, queue tables, answers to checks), or work it already records as done or answered.
2. Find each piece of work it still asks for. For each piece use the line number (the first field of input/lines.tsv) of the one line that names it; use only a number that is the first field of some line.
3. Break each piece into steps until every step is one of two kinds:
   - 本地: a script or a small local model can do it, and a script can check the result.
   - 決定: one question only a person can answer.
   A piece that is too big, or that mixes work with a judgement, becomes several rows with the same line number.
4. For each step write `step`: one short sentence in Chinese saying what the step does. A 決定 step is written as a question ending in `？`.
5. Write out/split.tsv as the Output format says. At most 20 rows.
## Output format
- out/split.tsv: UTF-8, tab separated, first line exactly `no<TAB>line<TAB>label<TAB>step`, then one line per step numbered 1, 2, 3 in order. Every line has exactly 4 fields; no tab inside `step`.
Example:
```
no	line	label	step
1	3	本地	用 grep 列出 SKILL.md 裡含「archive」的行號
2	3	決定	第 1 步列出的行要改成新寫法還是刪掉？
3	5	本地	對照兩個檔案的版本字串，輸出不同的那一行
```
## Done criteria
- [C1] out/split.tsv exists and its first line is exactly the header.
- [C2] 1 to 20 data lines, each with exactly 4 tab separated fields, no = 1, 2, 3 in order.
- [C3] label is 本地 or 決定.
- [C4] every line is a line number that exists in input/lines.tsv.
- [C5] step is not empty; a 決定 step ends in ？.
## Result file
Write result.md exactly like this:
```
---
task-id: close-check-rumi-item-20261103-032900-7c1e-mirror-remote-project-for-list-runnable-and-backend-config-split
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
