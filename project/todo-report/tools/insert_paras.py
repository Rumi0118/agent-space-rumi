# 用法: python -I insert_paras.py <線上文件匯出 docx> <要插入的文字檔，一行一段，UTF-8> <輸出 docx> <區塊標題含的字 如 十月份> <錨點段落開頭 如 上 SNQ Jenkins>
# 在「區塊標題」之後、下一個 Heading1 之前，找開頭是錨點文字的唯一段落，把每一行插成新段落接在它後面；新段落沿用錨點的 pPr（清單層級）與第一個 run 的格式。
# 其他段落一字不動；只把 run 的 <w:shd w:fill="#RRGGBB"/>（Synology 匯出的螢光筆格式，import 會丟掉）轉成標準 OOXML shd。用於 Auto 會議文件這類多人共用文件。
import re, sys, zipfile
from xml.sax.saxutils import escape
orig, lines_f, out, heading, anchor = sys.argv[1:6]
zo = zipfile.ZipFile(orig)
d = zo.read('word/document.xml').decode('utf-8')
lines = [l.rstrip('\r\n') for l in open(lines_f, encoding='utf-8') if l.strip()]
sp = [(m.start(), m.end()) for m in re.finditer(r'<w:p[ >].*?</w:p>', d, re.S)]
txt = lambda k: ''.join(re.findall(r'<w:t[^>]*>([^<]*)</w:t>', d[sp[k][0]:sp[k][1]]))
h1 = lambda k: 'w:val="Heading1"' in d[sp[k][0]:sp[k][1]]
hk = [k for k in range(len(sp)) if h1(k) and heading in txt(k)]
assert len(hk) == 1, ('heading', hk)
end = next(k for k in range(hk[0] + 1, len(sp)) if h1(k))
ak = [k for k in range(hk[0] + 1, end) if txt(k).startswith(anchor)]
assert len(ak) == 1, ('anchor', ak)
k = ak[0]
assert [txt(k + 1 + i) for i in range(len(lines))] != lines, 'already inserted'
p = d[sp[k][0]:sp[k][1]]
ppr = re.search(r'<w:pPr>.*?</w:pPr>', p, re.S).group(0)
rpr = re.search(r'<w:r>(<w:rPr>.*?</w:rPr>)', p, re.S).group(1)
new = ''.join('<w:p>%s<w:r>%s<w:t xml:space="preserve">%s</w:t></w:r></w:p>' % (ppr, rpr, escape(l)) for l in lines)
nd = d[:sp[k][1]] + new + d[sp[k][1]:]
nd, n = re.subn(r'<w:shd w:fill="#(?!ffffff)([0-9a-fA-F]{6})"/>',
                lambda m: '<w:shd w:val="clear" w:color="auto" w:fill="%s"/>' % m.group(1).upper(), nd)
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
    for it in zo.infolist():
        z.writestr(it, nd.encode() if it.filename == 'word/document.xml' else zo.read(it.filename))
print('anchor para', k, 'inserted', len(lines), 'highlight converted', n)
