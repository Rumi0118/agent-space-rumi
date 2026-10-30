# 用法: python -I move_paras.py <線上文件匯出 docx> <輸出 docx> <起點段落開頭 如 WK42[> <終點段落開頭 如 WK41[> <要搬的第一段全文> <段數> <錨點段落全文> <錨點是區間內第幾個同文段落，從 1 起> [補段文字檔]
# 在起點與終點段落之間，把「第一段＋其後共 <段數> 段」原樣（含超連結、run 格式）搬到錨點段落之後；
# 有給補段文字檔時，在搬過去的段落後面再補幾段，每行一段，pPr／rPr 照錨點段落（Tab 切 run，規則同 replace_para.py）。
# 其他段落一字不動；只把 <w:shd w:fill="#RRGGBB"/>（Synology 匯出的螢光筆格式，import 會丟掉）轉成標準 OOXML shd。
import re, sys, zipfile
from xml.sax.saxutils import escape, unescape
orig, out, start, end, first, cnt, anchor, nth = sys.argv[1:9]
cnt, nth = int(cnt), int(nth)
zo = zipfile.ZipFile(orig)
d = zo.read('word/document.xml').decode('utf-8')
sp = [(m.start(), m.end()) for m in re.finditer(r'<w:p[ >].*?</w:p>', d, re.S)]
txt = lambda k: unescape(''.join(re.findall(r'<w:t[^>]*>([^<]*)</w:t>', d[sp[k][0]:sp[k][1]])))
s = [k for k in range(len(sp)) if txt(k).startswith(start)]
assert len(s) == 1, ('start', s)
e = next(k for k in range(s[0] + 1, len(sp)) if txt(k).startswith(end))
fk = [k for k in range(s[0] + 1, e) if txt(k) == first]
assert len(fk) == 1, ('first', fk)
f = fk[0]
assert f + cnt <= e, 'block past end'
ak = [k for k in range(s[0] + 1, e) if txt(k) == anchor]
assert len(ak) >= nth, ('anchor', ak)
a = ak[nth - 1]
assert not f <= a < f + cnt, 'anchor inside block'
block = ''.join(d[sp[k][0]:sp[k][1]] for k in range(f, f + cnt))
ap = d[sp[a][0]:sp[a][1]]
if len(sys.argv) > 9:
    ppr = re.search(r'<w:pPr>.*?</w:pPr>', ap, re.S).group(0)
    rprs = re.findall(r'<w:r>(<w:rPr/>|<w:rPr>.*?</w:rPr>)', ap, re.S)
    lines = [l.rstrip('\r\n') for l in open(sys.argv[9], encoding='utf-8') if l.strip()]
    block += ''.join('<w:p>%s%s</w:p>' % (ppr, ''.join('<w:r>%s<w:t xml:space="preserve">%s</w:t></w:r>' % (rprs[min(i, len(rprs) - 1)], escape(r))
                                                      for i, r in enumerate(l.split('\t')))) for l in lines)
bs, be = sp[f][0], sp[f + cnt - 1][1]
ins = sp[a][1]
if ins < bs:
    nd = d[:ins] + block + d[ins:bs] + d[be:]
else:
    nd = d[:bs] + d[be:ins] + block + d[ins:]
nd, n = re.subn(r'<w:shd w:fill="#(?!ffffff)([0-9a-fA-F]{6})"/>',
                lambda m: '<w:shd w:val="clear" w:color="auto" w:fill="%s"/>' % m.group(1).upper(), nd)
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
    for it in zo.infolist():
        z.writestr(it, nd.encode() if it.filename == 'word/document.xml' else zo.read(it.filename))
print('moved paras', f, '..', f + cnt - 1, 'after', a, 'highlight converted', n)
