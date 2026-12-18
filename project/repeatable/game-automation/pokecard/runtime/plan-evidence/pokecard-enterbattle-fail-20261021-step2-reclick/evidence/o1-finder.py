# O1 offline Finder comparison: template 1778119210457.png vs step-2 (home) EBStuck screenshots.
# Run: java -cp <Sikulix-new\sikulix.jar> org.python.util.jython o1-finder.py
# Region origin = account window region from Detail log "Save Region" lines (constant all day):
#   account1 (292,26,516,965)   account2 (1114,26,516,965)
import java.io.File as File
import javax.imageio.ImageIO as ImageIO
from org.sikuli.script import Finder, Pattern

DETAIL = r"<DROPBOX-ROOT>/Game/Ankulua/0AutoLog/Detail/"
TPL = r"<DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/1778119210457.png"
TABLE = r"<LEGACY-BACKUP-REPO>/plans/pokecard-enterbattle-fail-20261021-step2-reclick/evidence/o1-table.md"
REG = {"account1": (292, 26, 516, 965), "account2": (1114, 26, 516, 965)}
NAV4 = (357, 934)  # 4th bottom-nav icon centre in region coords (from 210050/191638 screenshots: x~649-292, y~960-26)

tpl = ImageIO.read(File(TPL))
print "template size", tpl.getWidth(), "x", tpl.getHeight()

rows = []
for line in open(TABLE).read().splitlines()[2:]:
    c = [x.strip() for x in line.split("|")]
    if len(c) > 5 and c[3] == "2":
        rows.append((c[1], c[5], c[6]))
print "step-2 rows:", len(rows)

def best(img, floor):
    f = Finder(img)
    f.find(Pattern(TPL).similar(floor))
    if f.hasNext():
        m = f.next()
        return m.getScore(), m.getX(), m.getY(), m.getW(), m.getH()
    return None

print "\t".join(["#", "png", "acct", "region best score", "ctr(x,y) in region", "on nav4(+-40px)", ">=0.80", ">=0.60", "full-desktop best", "full ctr(x,y)", "full inside region"])
n80 = n60 = onnav = 0
for (num, png, acct) in rows:
    full = ImageIO.read(File(DETAIL + png))
    rx, ry, rw, rh = REG[acct]
    sub = full.getSubimage(rx, ry, min(rw, full.getWidth() - rx), min(rh, full.getHeight() - ry))
    b = best(sub, 0.30)
    fb = best(full, 0.30)
    if b:
        cx, cy = b[1] + b[3] / 2, b[2] + b[4] / 2
        on = abs(cx - NAV4[0]) <= 40 and abs(cy - NAV4[1]) <= 40
        s = b[0]
        if s >= 0.80: n80 += 1
        if s >= 0.60: n60 += 1
        if on: onnav += 1
        rs = "%.3f\t(%d,%d)\t%s\t%s\t%s" % (s, cx, cy, on, s >= 0.80, s >= 0.60)
    else:
        rs = "none(<0.30)\t-\t-\tFalse\tFalse"
    if fb:
        fx, fy = fb[1] + fb[3] / 2, fb[2] + fb[4] / 2
        inside = rx <= fx <= rx + rw and ry <= fy <= ry + rh
        fs = "%.3f\t(%d,%d)\t%s" % (fb[0], fx, fy, inside)
    else:
        fs = "none(<0.30)\t-\t-"
    print "%s\t%s\t%s\t%s\t%s" % (num, png, acct, rs, fs)
print "TOTAL rows=%d  >=0.80:%d  >=0.60:%d  on-nav4:%d" % (len(rows), n80, n60, onnav)
