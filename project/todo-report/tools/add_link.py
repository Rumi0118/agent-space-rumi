# 用法: python -I add_link.py <解壓目錄 x> <顯示文字> <URL> ；把含該文字的單一 run 切成 前/超連結/後，並在 rels 新增 External hyperlink（之後用 pack_docx.py 打包、fixshd.py 補 shd）
import re,sys
# 用法: link.py <x目錄> <顯示文字> <URL>；把含該文字的 run 切成 前/連結/後，並加 relationship
x,txt,url=sys.argv[1:4]
p=x+'/word/document.xml'; d=open(p,encoding='utf8').read()
r=x+'/word/_rels/document.xml.rels'; rl=open(r,encoding='utf8').read()
ids=[int(n) for n in re.findall(r'Id="rId(\d+)"',rl)]; rid='rId%d'%(max(ids)+1)
rl=rl.replace('</Relationships>','<Relationship Id="%s" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/hyperlink" Target="%s" TargetMode="External"/></Relationships>'%(rid,url))
n=0
def sub(m):
    global n
    rpr,t=m.group(1),m.group(2)
    if txt not in t: return m.group(0)
    n+=1
    a,b=t.split(txt,1)
    run=lambda s,extra='':('<w:r><w:rPr>%s%s</w:rPr><w:t xml:space="preserve">%s</w:t></w:r>'%(rpr,extra,s)) if s else ''
    return run(a)+'<w:hyperlink r:id="%s" w:history="1">'%rid+run(txt,'<w:color w:val="#0F7BE9"/><w:u w:val="single"/>')+'</w:hyperlink>'+run(b)
d=re.sub(r'<w:r><w:rPr>((?:(?!</w:rPr>).)*)</w:rPr><w:t xml:space="preserve">([^<]*)</w:t></w:r>',sub,d)
print('runs changed',n); assert n>=1
open(p,'w',encoding='utf8').write(d); open(r,'w',encoding='utf8').write(rl)
