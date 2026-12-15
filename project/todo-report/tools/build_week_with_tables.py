# 用法: python -I build49.py <匯出 docx> <輸出 docx>  把 WK48 整段(含表格)複製為 WK49 插在 WK48 前，再改 nano4 與 Completed
import re,sys,zipfile,html
src,out=sys.argv[1:3]
zi=zipfile.ZipFile(src); d=zi.read('word/document.xml').decode('utf8')
PRE=r'<w:p[ >]'
def para_start(idx):
    return max(d.rfind('<w:p>',0,idx), d.rfind('<w:p ',0,idx))
a=para_start(d.index('WK48['))
b=para_start(d.index('WK47['))
blk=d[a:b]
strip=lambda s: re.sub(r'<w:(bookmarkStart|bookmarkEnd|commentRangeStart|commentRangeEnd)\b[^>]*/>|<w:r>(?:(?!</w:r>).)*?<w:commentReference[^>]*/>(?:(?!</w:r>).)*?</w:r>','',s,flags=re.S)
blk=strip(blk)
T=lambda p:html.unescape(''.join(re.findall(r'<w:t[^>]*>([^<]*)</w:t>',p)))
def setp(p,new):
    ts=list(re.finditer(r'(<w:t[^>]*>)([^<]*)(</w:t>)',p))
    assert ts and '<w:hyperlink' not in p,T(p)
    s=p
    # 第一個 w:t 放新文字，其餘清空
    for k,m in reversed(list(enumerate(ts))):
        s=s[:m.start()]+m.group(1)+(html.escape(new,quote=False) if k==0 else '')+m.group(3)+s[m.end():]
    return s
def edit_para(blk,old,new,nth=0):
    hits=[m for m in re.finditer(r'<w:p[ >].*?</w:p>',blk,re.S) if T(m.group(0))==old]
    assert len(hits)>nth,(old,len(hits))
    m=hits[nth]
    return blk[:m.start()]+(setp(m.group(0),new) if new is not None else '')+blk[m.end():]
blk=blk.replace('WK48[12/07~12/11]','WK49[12/14~12/18]',1)
# Completed -> NA
for t in ['0705 升級測試 - Done','QChecker 26986、26972','上架後檢查 - Done','已知問題：Macbook Neo（A18）裝不起 VPN Plus Client','記錄 #3323（掛 1.4.14）']:
    blk=edit_para(blk,t,None)
blk=edit_para(blk,'VPN Plus server 1.4.13 - Release (12/09)','NA')
# nano4 時程
blk=edit_para(blk,'時程（整體延一週）','時程（12/15 會後口頭協調，PM 尚未改文件）')
blk=edit_para(blk,'Checklist 12/21 ~ 12/24','Upgrade test 12/21 ~ 12/24',0) if False else blk
# nano4 的五行在 cell 內；TPS 也有 Checklist/Upgrade test 行，故用位置定位
m=re.search(r'SRM 1\.3\.2 nano4',html.unescape(blk)); 
cells=list(re.finditer(r'<w:tc>.*?</w:tc>',blk,re.S))
ci=[k for k,c in enumerate(cells) if 'Verified 9、Verifying 2' in T(c.group(0))]
assert len(ci)==1
c=cells[ci[0]].group(0)
ps=list(re.finditer(r'<w:p[ >].*?</w:p>',c,re.S))
texts=[T(p.group(0)) for p in ps]
i0=texts.index('Bug verify 12/07 ~ 12/18')
assert texts[i0+1:i0+5]==['Checklist 12/21 ~ 12/24','Upgrade test 12/28 ~ 12/30','Field test 12/31 ~ 01/06','Verify milestone 01/07 ~ 01/13'],texts
new=['Upgrade test 12/21 ~ 12/24','Notify Field test 12/24','Field test 12/24 ~ 01/06','Verify milestone 01/07 ~ 01/13']
cc=c
for k in reversed(range(4)):
    p=ps[i0+1+k]; cc=cc[:p.start()]+setp(p.group(0),new[k])+cc[p.end():]
last=ps[i0+4].group(0)
extra=setp(last,'待辦：Nano Update 版號尚未取得')
cc=cc.replace(setp(last,new[3]),setp(last,new[3])+extra,1)
cell=cells[ci[0]]
blk=blk[:cell.start()]+cc+blk[cell.end():]
nd=d[:a]+blk+d[a:]
nd,n=re.subn(r'<w:shd w:fill="#(?!ffffff)([0-9a-fA-F]{6})"/>',lambda m:'<w:shd w:val="clear" w:color="auto" w:fill="%s"/>'%m.group(1).upper(),nd)
with zipfile.ZipFile(out,'w',zipfile.ZIP_DEFLATED) as z:
    for it in zi.infolist():
        z.writestr(it,nd.encode('utf8') if it.filename=='word/document.xml' else zi.read(it.filename))
print('ok shd',n)
