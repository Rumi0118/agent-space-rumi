---
task-id: ct-sasm-psl-1
runner: ollama
model: -
timeout-sec: 1200
allowed-write: out/, result.md
expected-output-lines: 80
---
## Goal
Write the pieces of one small task directory (task id sas-psl-1) for the work piece in input/row.tsv, following input/shape.md.
## Input
- input/row.tsv: the work piece (no, piece, class, task). The task column is the behaviour.
- input/item.md: the item the piece comes from (Chinese text), for context only.
- input/shape.md: exactly what to write and how it is checked.
- input/task-id.txt: the id of the task you write.
## Steps
1. Read input/shape.md, then input/row.tsv, then the parts of input/item.md about the piece.
2. Write out/task/body.md for one behaviour: the task column of input/row.tsv.
3. Write small made-up sample files under out/task/input/ and out/task/check.sh that judges every [Cn].
4. Write a correct product under out/ref/out/ and a believable wrong one under out/bad/out/.
5. Do not touch real files or networks; everything the task needs is in its own input/.
## Output format
- out/task/body.md, out/task/check.sh, out/task/input/..., out/ref/out/..., out/bad/out/... as input/shape.md says.
## Done criteria
- [C1] out/task/body.md starts with expected-output-lines 1..60 and has the five sections in order, none empty.
- [C2] Steps 1..7, Done criteria 1..6 bullets tagged [Cn], no path outside the task dir, every named input file exists.
- [C3] out/task/check.sh has a "# [Cn]" line per criterion; out/task/input holds 1+ files, under 20000 bytes and 250 lines.
- [C4] The assembled task fails on an empty product and prints a [Cn] line.
- [C5] With out/ref copied in, the assembled check.sh exits 0.
- [C6] With out/bad copied in, the assembled check.sh exits non-zero.
## Result file
Write result.md exactly like this:
```
---
task-id: ct-sasm-psl-1
status: done
model: <model-id>
started: <time>
finished: <time>
---
## Summary
At most 20 lines.
## Output
- out/task/, out/ref/, out/bad/
## Problems
- None, or list them
```
## On failure
If you cannot do it, write result.md with status: failed and the reason. Do not guess, do not widen scope. Write only under out/ and result.md.
