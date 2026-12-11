# 用法: python -I fixshd.py in.docx out.docx ；<w:shd> 缺 w:val 的補 w:val="clear" w:color="auto"（Synology 匯出的 shd 缺屬性，import 會丟螢光色）
import re,sys,zipfile
zi=zipfile.ZipFile(sys.argv[1]); d=zi.read('word/document.xml').decode('utf-8')
def f(m):
    s=m.group(0)
    if 'w:val=' in s: return s
    return s.replace('<w:shd ','<w:shd w:val="clear" w:color="auto" ',1)
nd,_=re.subn(r'<w:shd [^>]*/>',f,d)
with zipfile.ZipFile(sys.argv[2],'w',zipfile.ZIP_DEFLATED) as z:
    for it in zi.infolist(): z.writestr(it,nd.encode() if it.filename=='word/document.xml' else zi.read(it.filename))
print('shd fixed:',len(re.findall(r'<w:shd [^>]*/>',nd)))
