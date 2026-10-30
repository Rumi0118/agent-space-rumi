# 用法: python -I replace_para.py <線上文件匯出 docx> <新段落文字檔，一行一段，UTF-8> <輸出 docx> <起點段落開頭 如 WK42[> <終點段落開頭 如 WK41[> <要換掉的段落全文> [第幾個同文段落，從 1 起]
# 在起點段落與終點段落之間，找全文等於指定文字的唯一段落（有給第 7 個參數時取區間內第 n 個），換成文字檔裡的各行；每行用 Tab 切成多個 run，
# 第 i 個 run 沿用原段落第 i 個 run 的 rPr（超過就用最後一個），pPr（清單層級、行距）照原段落。
# 其他段落一字不動；只把 <w:shd w:fill="#RRGGBB"/>（Synology 匯出的螢光筆格式，import 會丟掉）轉成標準 OOXML shd。
import re, sys, zipfile
from xml.sax.saxutils import escape, unescape
orig, lines_f, out, start, end, old = sys.argv[1:7]
zo = zipfile.ZipFile(orig)
d = zo.read('word/document.xml').decode('utf-8')
lines = [l.rstrip('\r\n') for l in open(lines_f, encoding='utf-8') if l.strip()]
sp = [(m.start(), m.end()) for m in re.finditer(r'<w:p[ >].*?</w:p>', d, re.S)]
txt = lambda k: unescape(''.join(re.findall(r'<w:t[^>]*>([^<]*)</w:t>', d[sp[k][0]:sp[k][1]])))
s = [k for k in range(len(sp)) if txt(k).startswith(start)]
assert len(s) == 1, ('start', s)
e = next(k for k in range(s[0] + 1, len(sp)) if txt(k).startswith(end))
ak = [k for k in range(s[0] + 1, e) if txt(k) == old]
nth = int(sys.argv[7]) if len(sys.argv) > 7 else 0
if nth:
    assert len(ak) >= nth, ('old', ak)
    k = ak[nth - 1]
else:
    assert len(ak) == 1, ('old', ak)
    k = ak[0]
p = d[sp[k][0]:sp[k][1]]
ppr = re.search(r'<w:pPr>.*?</w:pPr>', p, re.S).group(0)
rprs = re.findall(r'<w:r>(<w:rPr/>|<w:rPr>.*?</w:rPr>)', p, re.S)
new = ''.join('<w:p>%s%s</w:p>' % (ppr, ''.join('<w:r>%s<w:t xml:space="preserve">%s</w:t></w:r>' % (rprs[min(i, len(rprs) - 1)], escape(r))
                                               for i, r in enumerate(l.split('\t')))) for l in lines)
nd = d[:sp[k][0]] + new + d[sp[k][1]:]
nd, n = re.subn(r'<w:shd w:fill="#(?!ffffff)([0-9a-fA-F]{6})"/>',
                lambda m: '<w:shd w:val="clear" w:color="auto" w:fill="%s"/>' % m.group(1).upper(), nd)
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
    for it in zo.infolist():
        z.writestr(it, nd.encode() if it.filename == 'word/document.xml' else zo.read(it.filename))
print('replaced para', k, 'with', len(lines), 'highlight converted', n)
