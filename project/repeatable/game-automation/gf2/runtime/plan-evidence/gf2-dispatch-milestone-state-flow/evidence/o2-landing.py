# usage: jython o2-landing.py <list: path TAB matchX TAB matchY TAB score> <outfile>
# landing point = match origin + template center (71,18) + targetOffset (883,0)
# dialog X glyph is dimmed behind the popup overlay, so its bbox is taken from two no-popup dialog frames (must agree)
# and cross-checked on each popup frame with a lower threshold (dimmed glyph, min-channel > 50)
import sys, math
import java.lang
from javax.imageio import ImageIO
from java.io import File
OX, OY = 883, 0
TCX, TCY = 71, 18   # 142x36 template center (integer)
REFS = ["<LEGACY-BACKUP-REPO>/plans/gf2-dispatch-scroll-diagnostic-frame/evidence/obs-20261017/205324_DispatchM355.png",
        "<LEGACY-BACKUP-REPO>/plans/gf2-dispatch-scroll-diagnostic-frame/evidence/obs-20261017/062727_DispatchM355.png"]
out = open(sys.argv[2], "w")
def bbox(img, x0, y0, x1, y1, th):
    xs = []; ys = []
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            p = img.getRGB(x, y)
            r, g, b = (p >> 16) & 255, (p >> 8) & 255, p & 255
            if r > th and g > th and b > th:
                xs.append(x); ys.append(y)
    if not xs: return None
    return (min(xs), min(ys), max(xs), max(ys))
refbb = [bbox(ImageIO.read(File(r)), 1350, 238, 1420, 290, 180) for r in REFS]
out.write("dialog X glyph bbox from no-popup frames: %s  %s  agree=%s\n" % (refbb[0], refbb[1], refbb[0] == refbb[1]))
db = refbb[0]
for line in open(sys.argv[1]):
    f = line.rstrip("\n").split("\t")
    if len(f) < 4: continue
    path, mx, my, sc = f[0], int(f[1]), int(f[2]), f[3]
    img = ImageIO.read(File(path))
    lx, ly = mx + TCX + OX, my + TCY + OY
    pb = bbox(img, 1395, 300, 1470, 346, 180)   # popup X glyph (bright, not dimmed)
    dim = bbox(img, 1350, 238, 1420, 290, 50)   # dimmed dialog X glyph in this frame (cross-check)
    inpop = pb is not None and pb[0] <= lx <= pb[2] and pb[1] <= ly <= pb[3]
    indlg = db[0] <= lx <= db[2] and db[1] <= ly <= db[3]
    dx = max(db[0] - lx, 0, lx - db[2]); dy = max(db[1] - ly, 0, ly - db[3])
    dist = math.sqrt(dx * dx + dy * dy)
    out.write("%s\tscore=%s\tmatch=(%d,%d)\tlanding=(%d,%d)\tpopupX_bbox=%s\tdialogX_bbox(ref)=%s\tdialogX_dimmed_bbox(this frame)=%s\tin_popupX=%s\tin_dialogX=%s\tdist_to_dialogX_bbox=%.1f\n" % (path.split("/")[-1], sc, mx, my, lx, ly, pb, db, dim, inpop, indlg, dist))
out.close()
print "done"
