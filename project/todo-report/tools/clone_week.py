# 用法: python -I clone_week.py <線上週報匯出 docx> <編輯指令檔> <輸出 docx> <上週 如 WK42>
# 把上週整段（上週標題到下一週標題前）原樣複製一份插在上週標題前，再依指令檔改複製出來的段落；上週以下不動。
# 複製段落的書籤、註解範圍拿掉（避免 id 重複）；超連結沿用原 rel id。
# 指令檔每行一條，欄位用 Tab 分隔；<段落> 是複製區內段落全文（w:t 串起來），必須唯一，重複時寫成「全文#第幾個」：
#   set   <段落>  <新全文>   整段文字換掉，格式沿用第一個 run；段落內不能有超連結
#   del   <段落>  [段數]      從該段起刪掉 N 段（預設 1）
#   after <段落>  <新全文>   在該段後面插一段，格式照該段（段落內不能有超連結）；要往下接多段，下一條的 <段落> 寫上一條插入的新全文
# 最後跟 splice_week.py 一樣把 Synology 匯出的螢光筆 shd 轉成標準 OOXML shd。
import re, sys, zipfile, html
orig, spec, out, prev_wk = sys.argv[1:5]
zi = zipfile.ZipFile(orig)
d = zi.read('word/document.xml').decode('utf-8')
sp = [(m.start(), m.end()) for m in re.finditer(r'<w:p[ >].*?</w:p>', d, re.S)]
txt = lambda x: ''.join(re.findall(r'<w:t[^>]*>([^<]*)</w:t>', x))
heads = [k for k, (a, b) in enumerate(sp) if re.match(r'WK\d+\[', html.unescape(txt(d[a:b])))]
ip = [k for k in heads if html.unescape(txt(d[sp[k][0]:sp[k][1]])).startswith(prev_wk + '[')]
assert len(ip) == 1, ip
nxt = [k for k in heads if k > ip[0]][0]
a, b = sp[ip[0]][0], sp[nxt][0]
block = d[a:b]
assert '<w:tbl' not in block
paras = re.findall(r'<w:p[ >].*?</w:p>', block, re.S)
assert ''.join(paras) == block, 'block 內有段落以外的內容'
strip = lambda p: re.sub(r'<w:(bookmarkStart|bookmarkEnd|commentRangeStart|commentRangeEnd)\b[^>]*/>|<w:r>(?:(?!</w:r>).)*?<w:commentReference[^>]*/>(?:(?!</w:r>).)*?</w:r>', '', p, flags=re.S)
paras = [strip(p) for p in paras]
ptext = lambda p: html.unescape(txt(p))
def find(key):
    key, _, nth = key.partition('#') if re.search(r'#\d+$', key) else (key, '', '')
    hits = [k for k, p in enumerate(paras) if ptext(p) == key]
    if nth: return hits[int(nth) - 1]
    assert len(hits) == 1, (key, len(hits))
    return hits[0]
def settext(p, new):
    assert '<w:hyperlink' not in p, ('段落有超連結', ptext(p))
    runs = re.findall(r'<w:r>(?:(?!</w:r>).)*?</w:r>', p, re.S)
    rp = re.search(r'<w:rPr\s*/>|<w:rPr>.*?</w:rPr>', runs[0], re.S) if runs else None
    rp = rp.group(0) if rp else ''
    ppr = re.search(r'<w:pPr>.*?</w:pPr>|<w:pPr\s*/>', p, re.S)
    head = p[:p.index('>') + 1]
    return head + (ppr.group(0) if ppr else '') + '<w:r>%s<w:t xml:space="preserve">%s</w:t></w:r></w:p>' % (rp, html.escape(new, quote=False))
for line in open(spec, encoding='utf-8').read().splitlines():
    if not line.strip() or line.startswith('#'): continue
    f = line.split('\t')
    if f[0] == 'set':
        k = find(f[1]); paras[k] = settext(paras[k], f[2])
    elif f[0] == 'del':
        k = find(f[1]); n = int(f[2]) if len(f) > 2 else 1
        del paras[k:k + n]
    elif f[0] == 'after':
        k = find(f[1]); paras.insert(k + 1, settext(paras[k], f[2]))
    else:
        raise SystemExit('未知指令: ' + f[0])
nd = d[:a] + ''.join(paras) + d[a:]
nd, n = re.subn(r'<w:shd w:fill="#(?!ffffff)([0-9a-fA-F]{6})"/>',
                lambda m: '<w:shd w:val="clear" w:color="auto" w:fill="%s"/>' % m.group(1).upper(), nd)
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
    for it in zi.infolist():
        data = zi.read(it.filename)
        if it.filename == 'word/document.xml': data = nd.encode('utf-8')
        z.writestr(it, data)
print('inserted', len(paras), 'highlight converted', n)
for p in paras: print(ptext(p))
