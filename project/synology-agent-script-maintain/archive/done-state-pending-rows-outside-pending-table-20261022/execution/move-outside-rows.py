"""One-time move of the pipe rows after the '## 範疇' heading into the pending index table of STATE.md.

usage: python -I move-outside-rows.py <project-root>
Idempotent: with no pipe rows after the heading it changes nothing.
"""
import re
import sys
from pathlib import Path

root = Path(sys.argv[1])
state = root / 'STATE.md'
raw = state.read_bytes().decode('utf-8')
eol = '\r\n' if '\r\n' in raw else '\n'
lines = raw.split(eol)

scope = next(i for i, l in enumerate(lines) if l.startswith('## 範疇'))
head = next(i for i, l in enumerate(lines) if re.match(r'^## 待辦索引表（\d+ 項）\s*$', l))
nxt = next(i for i in range(head + 1, len(lines)) if lines[i].startswith('## '))
last_row = max(i for i in range(head + 1, nxt) if lines[i].startswith('|'))

outside = [i for i in range(scope + 1, len(lines)) if lines[i].lstrip().startswith('|')]
if not outside:
    print('nothing to move')
    sys.exit(0)

rows = []
for i in outside:
    m = re.search(r'\]\((items/[^)]+\.md)\)', lines[i])
    if not m:
        sys.exit('ERROR: no items link on line %d: %s' % (i + 1, lines[i][:80]))
    path = m.group(1)
    d = re.search(r'-(\d{4})(\d{2})(\d{2})(?:/item)?\.md$', path)
    date = '%s-%s-%s' % d.groups() if d else ''
    cells = [c.strip() for c in lines[i].strip().strip('|').split('|')]
    link_text = re.match(r'\[(.*)\]\(', cells[0]).group(1)
    if link_text.startswith('todo-'):
        body = (root / path).read_text(encoding='utf-8').splitlines()
        heads = [re.sub(r'^#+\s+', '', l).strip() for l in body if re.match(r'^#+\s', l)]
        link_text = heads[0] if heads else link_text
    summary = link_text.replace('|', '/')
    rows.append('| %s | %s | [%s](%s) |' % (date, summary, path, path))

for i in sorted(outside, reverse=True):
    del lines[i]
# drop blank lines left at the end of the file, keep one final newline
while lines and lines[-1] == '':
    lines.pop()
lines.append('')
lines[last_row + 1:last_row + 1] = rows

# heading count = data rows of the table
head_end = last_row + len(rows)
n = sum(1 for i in range(head + 1, head_end + 1) if lines[i].startswith('|')) - 2
lines[head] = re.sub(r'（\d+ 項）', '（%d 項）' % n, lines[head])
state.write_bytes(eol.join(lines).encode('utf-8'))
print('moved %d rows; heading now %d' % (len(rows), n))
