# usage: jython o2-match.py <template.png> <listfile (one path per line)> <outfile>
# differs from o1-match.py: missing file -> VANISHED; catches java.lang.Throwable (IIOException no longer ends the script early)
import sys, os
import java.lang
from javax.imageio import ImageIO
from java.io import File
from org.sikuli.script import Finder, Pattern
tpl, lst, outf = sys.argv[1], sys.argv[2], sys.argv[3]
tw = ImageIO.read(File(tpl)); TW, TH = tw.getWidth(), tw.getHeight()
out = open(outf, "w")
n = 0
for line in open(lst):
    p = line.strip()
    if not p: continue
    n += 1
    if not os.path.exists(p):
        out.write("VANISHED\t-\t-\t%s\n" % p); continue
    try:
        img = ImageIO.read(File(p))
        if img is None:
            out.write("UNREADABLE\t%s\n" % p); continue
        W, H = img.getWidth(), img.getHeight()
        if W < TW or H < TH:
            out.write("SKIP-SMALL\t%dx%d\t%s\n" % (W, H, p)); continue
        f = Finder(p)
        f.find(Pattern(tpl).similar(0.50))
        if f.hasNext():
            m = f.next()
            out.write("%.4f\t%d,%d\t%dx%d\t%s\n" % (m.getScore(), m.getX(), m.getY(), W, H, p))
        else:
            out.write("<0.50\t-\t%dx%d\t%s\n" % (W, H, p))
        f.destroy()
    except java.lang.Throwable, e:
        out.write("UNREADABLE\t%s\t%s\n" % (p, e))
out.close()
print "rows", n
