# 用法: python -I gen_wk_docx.py <解開的線上週報 docx 目錄> <草稿 md（去掉開頭註解）> <輸出 docx>
# 以上週（WK41）段落為樣板產生新週次 docx；tmpl 為「新段落 -> 上週段落」對照（數字=上週段落在 dump 中的行號，79=上週標題）
# 注意：<目錄> 的上一層要有 wr.docx（原始匯出檔）
import re, sys, os, shutil, zipfile, html
src_dir, md_path, out_docx = sys.argv[1:4]
d = open(os.path.join(src_dir,'word/document.xml'),encoding='utf-8').read()
body_start = d.index('<w:body>')+len('<w:body>')
body_end = d.index('</w:body>')
body = d[body_start:body_end]
paras = re.findall(r'<w:p[ >].*?</w:p>', body, re.S)
h = [k for k,p in enumerate(paras) if 'WK41[' in p][0]
T = lambda line: paras[h + (line-79)]   # out.txt line number -> WK41 paragraph
sect = re.findall(r'<w:sectPr.*?</w:sectPr>', body, re.S)[-1]
B = 'BLANK'
tmpl = [79, 80,81,82,83,84,85,(B,86), 87,98,99,100, 89,90,91,92,93,94,94,95,96,97,
        98,101,102,104,105,106,107,108,106,
        109,110,111,111,112,113,114,115,116,117,118,119,120,121,122,123,123,123,123,125,126,127,
        128,129,130,131,132,130,
        133,134,135,(B,136), 137,138,139,(B,140), 141,142,(B,143)]
lines = [l for l in open(md_path,encoding='utf-8').read().splitlines() if l.strip() and not l.startswith('<!--')]
def segs(line):
    t = re.sub(r'^\s*(#+\s*|\*\s+|\d+\.\s+)', '', line).replace('**','').replace('\\[','[').replace('\\]',']')
    out=[]; pos=0
    for m in re.finditer(r'\[([^\]]*)\]\(([^)]*)\)', t):
        if m.start()>pos: out.append((t[pos:m.start()],None))
        out.append((m.group(1),m.group(2))); pos=m.end()
    if pos<len(t): out.append((t[pos:],None))
    return out
rels_path = os.path.join(src_dir,'word/_rels/document.xml.rels')
rels = open(rels_path,encoding='utf-8').read()
newrels=[]; n=[0]
def rid(url):
    n[0]+=1; r='rIdWK42x%d'%n[0]
    newrels.append('<Relationship Id="%s" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/hyperlink" Target="%s" TargetMode="External"/>'%(r,html.escape(url,quote=True)))
    return r
out=[]; li=0
for t in tmpl:
    if isinstance(t,tuple):
        p=T(t[1]); out.append(re.sub(r'<w:r>.*</w:r>','',p,flags=re.S)); continue
    p=T(t); line=lines[li]; li+=1
    ppr=re.search(r'<w:pPr>.*?</w:pPr>',p,re.S).group(0)
    runs=re.findall(r'<w:r>(?:(?!</w:r>).)*?</w:r>',p,re.S)
    plain=None
    for r in runs:
        m=re.search(r'<w:rPr\s*/>|<w:rPr>.*?</w:rPr>',r,re.S)
        rp=m.group(0) if m else '<w:rPr/>'
        if '#0f7be9' in rp.lower() or '#0000c0' in rp.lower(): continue
        plain=rp; break
    if plain is None: plain='<w:rPr><w:shd w:fill="auto"/></w:rPr>'
    pl=plain if plain!='<w:rPr/>' else '<w:rPr></w:rPr>'
    link=re.sub(r'<w:color [^>]*/>|<w:u [^>]*/>','',pl).replace('</w:rPr>','<w:color w:val="#0f7be9"/><w:u w:val="single"/></w:rPr>')
    xs=[]
    for text,url in segs(line):
        tx='<w:t xml:space="preserve">%s</w:t>'%html.escape(text,quote=False)
        if url: xs.append('<w:hyperlink r:id="%s" w:history="1"><w:r>%s%s</w:r></w:hyperlink>'%(rid(url),link,tx))
        else: xs.append('<w:r>%s%s</w:r>'%(plain,tx))
    out.append('<w:p>'+ppr+''.join(xs)+'</w:p>')
assert li==len(lines), (li,len(lines))
nd=d[:body_start]+''.join(out)+sect+d[body_end:]
rels=rels.replace('</Relationships>',''.join(newrels)+'</Relationships>')
with zipfile.ZipFile(os.path.join(os.path.dirname(src_dir),'wr.docx')) as zi, zipfile.ZipFile(out_docx,'w',zipfile.ZIP_DEFLATED) as zo:
    for it in zi.infolist():
        data=zi.read(it.filename)
        if it.filename=='word/document.xml': data=nd.encode('utf-8')
        elif it.filename=='word/_rels/document.xml.rels': data=rels.encode('utf-8')
        zo.writestr(it,data)
print('ok paras',len(out),'links',n[0])
