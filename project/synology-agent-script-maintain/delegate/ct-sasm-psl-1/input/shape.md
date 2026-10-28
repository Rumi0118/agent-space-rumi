# How to write the task for a small model

You write the pieces of one task directory. Another small model will later do that task. The caller adds the frontmatter and the "Result file" section, so you do not write them.

## Files you write (all under out/)

1. out/task/body.md
2. out/task/check.sh
3. out/task/input/<file> : one or more small made-up sample files the task reads
4. out/ref/<path> : a correct product, as files placed into the task dir
5. out/bad/<path> : a wrong product, as files placed into the task dir

## out/task/body.md

First line exactly: `expected-output-lines: N` (N = lines the model must write in total, 1 to 60).
Then these five sections, in this order, each not empty:

- `## Goal` : one or two sentences, one behaviour only.
- `## Input` : one bullet per file under input/, written as `input/<name>`.
- `## Steps` : numbered 1., 2., ... at most 7 steps.
- `## Output format` : the exact output file names under out/ and their format.
- `## Done criteria` : bullets `- [C1] ...`, `- [C2] ...`, at most 6 bullets.

Never write a path that starts with `/`, `~/` or `../`. Only use paths like `input/x` and `out/x`.

## out/task/check.sh

- Bash. It runs inside the task dir. Use `python3` for anything more than one line.
- For every `[Cn]` in Done criteria it has a comment line `# [Cn]` and checks it.
- On failure it prints one line `[Cn] <reason>` per failed criterion and exits 1. On success it exits 0.
- With no out/ directory at all it must fail and print a `[Cn]` line.
- A script task: the product is a Python file under out/; check.sh runs it on input/ and compares with the expected rows (write the expected rows inside check.sh or as an input file).
- A local-ai task: the product is a text file under out/; check.sh checks the format and that copied text appears in input/.

## out/ref and out/bad

- They hold only files under `out/` (for example out/ref/out/count.py). Never task.md, check.sh or input/.
- With out/ref copied into the task dir, check.sh exits 0.
- With out/bad copied into the task dir, check.sh exits 1. Make bad a believable mistake (wrong count, missing row, wrong field), not an empty file.
- Keep them short.

## Small example (a script task)

out/task/body.md:
```
expected-output-lines: 12
## Goal
Write out/count.py that prints the line count of every file named in input/list.txt.
## Input
- input/list.txt: one file name per line
- input/a.txt, input/b.txt: sample files
## Steps
1. Read input/list.txt.
2. For each name print `<name><TAB><lines>`.
## Output format
- out/count.py, run as `python3 out/count.py input/list.txt`, prints one line per file.
## Done criteria
- [C1] out/count.py exists.
- [C2] Its output equals `a.txt<TAB>2` and `b.txt<TAB>1`.
```
out/task/check.sh:
```
#!/bin/bash
# [C1]
[ -f out/count.py ] || { echo "[C1] out/count.py missing"; exit 1; }
# [C2]
got=$(cd input && python3 ../out/count.py list.txt)
want=$(printf 'a.txt\t2\nb.txt\t1')
[ "$got" = "$want" ] || { echo "[C2] output differs"; exit 1; }
```
out/ref/out/count.py: a correct script. out/bad/out/count.py: the same script but it counts characters instead of lines.

## Rules from repeated failures

Each rule comes from tasks that failed the same way more than once. Follow all of them.

- R1 Copy words from the data. A value, state word, column header or field name that exists in an input file is copied letter for letter into body.md and check.sh. Never replace it with a synonym and never invent a name that is not in the input.
- R2 Nothing depends on the run. The product and check.sh never depend on today's date, the time, the user name, the machine or the order of files on disk. Sample data are fixed.
- R3 Names come from content. A heading, label or id in the product is taken from the text of the input, never from a file name or a prefix of one.
- R4 check.sh judges content. It compares the product with expected values, not only that a file exists or is not empty; out/bad is a believable wrong product that check.sh really rejects.
- R5 Keep the input small. Every file under input/ stays well under 20000 bytes and 250 lines; a bigger source is cut into pieces, one task each.
- R6 No mktemp and no /tmp. check.sh keeps any temporary file inside the task dir under a relative path and never passes python a /tmp path.
- R7 ASCII in, ASCII out. When the product must be ASCII, body.md is written in ASCII too: the model copies every character it sees.
- R8 Steps, samples and check.sh say the same thing, with the same words and values. When a failure shows that one of them is wrong, rewrite all of them together; a note added at the end does not change what the model does.
