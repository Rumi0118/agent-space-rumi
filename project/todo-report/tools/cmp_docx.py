# 用法: python -I cmp_docx.py <覆蓋前匯出 docx> <覆蓋後（或試轉後）匯出 docx> <報告輸出檔>
# 逐段比對兩份 docx：先依文字對齊段落（列出新增／刪除的段落），再比對對上的段落格式（樣式、清單層級、對齊、縮排、行距、每個 run 的粗斜底線、顏色、字型、大小、螢光／底色、超連結網址）
# 與表格格子（合併、底色、寬度），最後比註解、書籤、圖片、超連結、螢光數量。shd 的 auto／白色視為無底色，numId 只要求兩邊一一對應。
import difflib, hashlib, re, sys, zipfile
def load(f):
    z = zipfile.ZipFile(f)
    d = z.read('word/document.xml').decode('utf-8')
    rels = dict(re.findall(r'<Relationship [^>]*?Id="([^"]+)"[^>]*?Target="([^"]+)"', z.read('word/_rels/document.xml.rels').decode('utf-8')))
    rels.update({a: b for b, a in re.findall(r'<Relationship [^>]*?Target="([^"]+)"[^>]*?Id="([^"]+)"', z.read('word/_rels/document.xml.rels').decode('utf-8'))})
    media = sorted(hashlib.md5(z.read(n)).hexdigest() for n in z.namelist() if n.startswith('word/media/'))
    com = z.read('word/comments.xml').decode('utf-8') if 'word/comments.xml' in z.namelist() else ''
    return d, rels, media, com
def fill(x):
    m = re.search(r'<w:shd [^>]*w:fill="#?([0-9A-Za-z]+)"', x or '')
    v = m.group(1).upper() if m else ''
    return '' if v in ('', 'AUTO', 'FFFFFF') else v
def val(x, tag):
    m = re.search(r'<w:%s(?: [^>]*?)?(?: w:val="([^"]*)")?[^>]*/>' % tag, x or '', re.I)
    return None if not m else (m.group(1) or 'on')
def attrs(x, tag):
    m = re.search(r'<w:%s ([^>]*)/>' % tag, x or '', re.I)
    return '' if not m else ' '.join(sorted(a.lower() for a in re.findall(r'\S+="[^"]*"', m.group(1))))
def rsig(r, rels, link):
    rp = (re.search(r'<w:rPr>(.*?)</w:rPr>', r, re.S) or [None, ''])[1]
    font = re.search(r'w:ascii="([^"]*)"', rp, re.I)
    col = val(rp, 'color')
    return (''.join(re.findall(r'<w:t[^>]*>([^<]*)</w:t>', r)), val(rp, 'b'), val(rp, 'i'), val(rp, 'u'), val(rp, 'strike'),
            col.upper().lstrip('#') if col else None, val(rp, 'sz'), font.group(1).lower() if font else None, fill(rp),
            val(rp, 'vertAlign'), rels.get(link, link) if link else None)
def psig(p, rels):
    ppr = (re.search(r'<w:pPr>(.*?)</w:pPr>', p, re.S) or [None, ''])[1]
    ppr_nr = re.sub(r'<w:rPr>.*?</w:rPr>', '', ppr, flags=re.S)
    runs = []
    for m in re.finditer(r'<w:hyperlink [^>]*?r:id="([^"]+)"[^>]*>(.*?)</w:hyperlink>|(<w:r[ >].*?</w:r>)', p, re.S):
        rs = re.findall(r'<w:r[ >].*?</w:r>', m.group(2), re.S) if m.group(1) else [m.group(3)]
        runs += [rsig(r, rels, m.group(1)) for r in rs]
    merged = []
    for r in runs:
        if not r[0]: continue
        if merged and merged[-1][1:] == r[1:]: merged[-1] = (merged[-1][0] + r[0],) + r[1:]
        else: merged.append(r)
    return dict(style=val(ppr_nr, 'pStyle'), ilvl=val(ppr_nr, 'ilvl'), num=val(ppr_nr, 'numId'), jc=val(ppr_nr, 'jc'),
                ind=attrs(ppr_nr, 'ind'), spacing=attrs(ppr_nr, 'spacing'), pshd=fill(ppr_nr), runs=merged,
                draw=len(re.findall(r'<w:drawing>|<w:pict>', p)))
def tsig(d):
    out = []
    for t in re.findall(r'<w:tbl>.*?</w:tbl>', d, re.S):
        cells = [(fill(c), val(c, 'gridSpan'), val(c, 'vMerge'), attrs(c, 'tcW')) for c in re.findall(r'<w:tcPr>(.*?)</w:tcPr>', t, re.S)]
        out.append((len(re.findall(r'<w:tr[ >]', t)), cells))
    return out
A, B = load(sys.argv[1]), load(sys.argv[2])
pa = [m.group(0) for m in re.finditer(r'<w:p[ >].*?</w:p>', A[0], re.S)]
pb = [m.group(0) for m in re.finditer(r'<w:p[ >].*?</w:p>', B[0], re.S)]
sa, sb = [psig(p, A[1]) for p in pa], [psig(p, B[1]) for p in pb]
ta = [''.join(r[0] for r in s['runs']) for s in sa]; tb = [''.join(r[0] for r in s['runs']) for s in sb]
o = []; numap = {}; diffs = 0
for tag, i1, i2, j1, j2 in difflib.SequenceMatcher(None, ta, tb, autojunk=False).get_opcodes():
    if tag != 'equal':
        o += ['%s A[%d:%d] B[%d:%d]' % (tag, i1, i2, j1, j2)] + ['  - ' + ta[i] for i in range(i1, i2)] + ['  + ' + tb[j] for j in range(j1, j2)]
        if tag != 'replace': continue
    for i, j in zip(range(i1, i2), range(j1, j2)):
        x, y = dict(sa[i]), dict(sb[j])
        if x['num'] or y['num']:
            if numap.setdefault(x['num'], y['num']) != y['num']: o.append('A%d/B%d numId mapping %s->%s conflicts' % (i, j, x['num'], y['num'])); diffs += 1
        x.pop('num'); y.pop('num')
        if x != y and tag == 'equal':
            diffs += 1
            o.append('A%d/B%d %s' % (i, j, ta[i][:40]))
            for k in x:
                if x[k] != y[k]: o.append('   %s: %s\n   %s  %s' % (k, x[k], ' ' * len(k), y[k]))
cnt = lambda d, pat: len(re.findall(pat, d))
o.append('paragraph format diffs (aligned): %d' % diffs)
o.append('tables equal: %s (%d vs %d)' % (tsig(A[0]) == tsig(B[0]), len(tsig(A[0])), len(tsig(B[0]))))
o.append('media identical: %s (%d vs %d)' % (A[2] == B[2], len(A[2]), len(B[2])))
for name, pat, src in [('comment ranges', r'<w:commentRangeStart', 0), ('comments', r'<w:comment ', 3), ('bookmarks', r'<w:bookmarkStart', 0), ('hyperlinks', r'<w:hyperlink ', 0)]:
    o.append('%s: %d vs %d' % (name, cnt(A[src], pat), cnt(B[src], pat)))
hl = lambda d: sorted(fill(s) for s in re.findall(r'<w:shd [^>]*/>', d) if fill(s))
o.append('colored shd: %d vs %d, same multiset: %s' % (len(hl(A[0])), len(hl(B[0])), hl(A[0]) == hl(B[0])))
open(sys.argv[3], 'w', encoding='utf-8').write('\n'.join(o) + '\n')
print('written', sys.argv[3], 'format diffs', diffs)
