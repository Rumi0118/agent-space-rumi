---
task-id: ap-sync-heading-counts
runner: opencode
model: free/x
timeout-sec: 600
expected-output-lines: 30
allowed-write: out/, result.md
---
## Goal
Write one Python function `sync_heading_counts(text)` into `out/sync_heading_counts.py`. It takes the text of a markdown file and returns the same text in which, for every pipe table, the number written in the nearest heading above the table equals the number of data rows of that table. Nothing else in the text changes.

## Input
- input/example.txt: one worked example (a python string before and after).

## Steps
1. Write `out/sync_heading_counts.py`. Its only content is the line `import re` and then one top-level `def sync_heading_counts(text):` (no other top-level statement; ASCII only, so the three characters of the count pattern are written as the escapes `\uff08`, `\uff09` and `\u9805` inside the regex).
2. Split the text with `lines = text.split('\n')`. A line may end with `\r`; keep every `\r`, and strip it only when a line is tested against a pattern (use `line.rstrip('\r')`).
3. Find tables by scanning `i` from 0. Line `i` is a table header when `re.match(r'^\s*\|', line)` matches and line `i+1` matches `re.match(r'^\s*\|[\s:|-]+\|\s*$', line)` and contains a `-`. The table then runs over every following line that matches `^\s*\|`. Its data rows are the lines after the separator line (line `i+1`): rows = last_index - i - 1. Continue scanning after the last line of the table. A line that does not start a table is skipped.
4. For a table, walk upwards from line `i-1` to the first line matching `^\s{0,3}#{1,6}\s` (the nearest heading). No heading above: leave the table alone.
5. In that heading line (without its `\r`), search the pattern `[\uff08(]\s*(\d+)\s*\u9805\s*[\uff09)]` with `re.search`. No match: leave the table alone. When `int(group 1)` differs from rows, replace only the digits of group 1 by `str(rows)` and keep every other character of the line, including a final `\r`.
6. Return `'\n'.join(lines)`. Text without a counted heading over a table comes back identical.

## Output format
- out/sync_heading_counts.py: Python 3 source, ASCII only, `import re` and one function, no `print`, no file access, no `main`.

## Done criteria
- [C1] out/sync_heading_counts.py exists, is ASCII only, and its only top-level statements are `import re` and the function `sync_heading_counts`.
- [C2] A heading with a wrong count over a table gets the data-row count (up and down), the rest of the text is unchanged.
- [C3] Text whose count is already right, text with no count in the heading, and text with no table come back identical.
- [C4] Text with `\r\n` line endings keeps every `\r`; only the digits change.
- [C5] Two tables under two counted headings each get their own count.
- [C6] The nearest heading above the table is the one used, even with a paragraph line between them; a nearer heading without a count leaves a farther counted heading alone.
- [C7] A count in ASCII brackets `(3 \u9805)` and one with spaces inside the full-width brackets are both recognized.
- [C8] Pipe lines whose second line is not a separator are not a table (count stays); a table with only header and separator has 0 data rows.

## Result file
Write result.md with the line `status: done`.
