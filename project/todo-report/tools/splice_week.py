# 用法: python -I splice_week.py <線上週報匯出 docx> <gen_wk_docx.py 產出的新週次 docx> <輸出 docx> <新週次 如 WK42> <上週 如 WK41>
# 把線上文件裡已存在的新週次段落（從新週次標題到上週標題前）換成產出的段落；線上還沒有新週次時，插在上週標題前。
# 同時把 run 的 <w:shd w:fill="#RRGGBB"/>（Synology 匯出的螢光筆格式，import 會丟掉）轉成標準 OOXML shd，否則覆蓋後全文螢光標記會消失。
import re, sys, zipfile
orig, gen, out, new_wk, prev_wk = sys.argv[1:6]
zo_ = zipfile.ZipFile(orig); zg = zipfile.ZipFile(gen)
d = zo_.read('word/document.xml').decode('utf-8'); g = zg.read('word/document.xml').decode('utf-8')
gb = g[g.index('<w:body>')+8:g.index('</w:body>')]
gp = gb[:gb.rindex('<w:sectPr')]
sp = [(m.start(), m.end()) for m in re.finditer(r'<w:p[ >].*?</w:p>', d, re.S)]
txt = lambda a, b: ''.join(re.findall(r'<w:t[^>]*>([^<]*)</w:t>', d[a:b]))
inew = [k for k, (a, b) in enumerate(sp) if txt(a, b).startswith(new_wk + '[')]
iprev = [k for k, (a, b) in enumerate(sp) if txt(a, b).startswith(prev_wk + '[')]
assert len(iprev) == 1 and len(inew) <= 1, (inew, iprev)
b = sp[iprev[0]][0]
a = sp[inew[0]][0] if inew else b
assert a <= b and '<w:tbl' not in d[a:b]
nd = d[:a] + gp + d[b:]
nd, n = re.subn(r'<w:shd w:fill="#(?!ffffff)([0-9a-fA-F]{6})"/>',
                lambda m: '<w:shd w:val="clear" w:color="auto" w:fill="%s"/>' % m.group(1).upper(), nd)
rels_o = zo_.read('word/_rels/document.xml.rels').decode(); rels_g = zg.read('word/_rels/document.xml.rels').decode()
add = ''.join(re.findall(r'<Relationship Id="rIdWK\d+x\d+"[^>]*/>', rels_g))
rels = rels_o.replace('</Relationships>', add + '</Relationships>')
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
    for it in zo_.infolist():
        data = zo_.read(it.filename)
        if it.filename == 'word/document.xml': data = nd.encode()
        elif it.filename == 'word/_rels/document.xml.rels': data = rels.encode()
        z.writestr(it, data)
print('replaced paras', (iprev[0] - inew[0]) if inew else 0, 'inserted', len(re.findall(r'<w:p[ >]', gp)), 'highlight converted', n)
