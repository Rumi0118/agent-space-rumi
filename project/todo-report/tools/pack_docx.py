# 用法: python -I pack_docx.py <原 docx> <解壓目錄 x> <輸出 docx> ；把 x 內改過的 document.xml 與 rels 放回原 docx
import zipfile,sys
src,x,out=sys.argv[1:4]
zi=zipfile.ZipFile(src)
with zipfile.ZipFile(out,'w',zipfile.ZIP_DEFLATED) as z:
    for it in zi.infolist():
        f=x+'/'+it.filename
        z.writestr(it, open(f,'rb').read() if it.filename in('word/document.xml','word/_rels/document.xml.rels') else zi.read(it.filename))
