# -*- coding: utf-8 -*-
def grab():
    return Screen().capture(0, 0, 1920, 1080).getImage()

def save(img, name):
    ImageIO.write(img, "png", File(os.path.join(OUT, name + ".png")))

def bright(img, x, y):
    v = img.getRGB(x, y)
    return (((v >> 16) & 255) + ((v >> 8) & 255) + (v & 255)) // 3

def rows(img):
    # cell centres: runs of bright pixels down the left margin of column 1
    res, start = [], None
    for y in range(GTOP, GBOT + 1):
        on = y < GBOT and bright(img, XS[0]-52, y) > 120
        if on and start is None:
            start = y
        if not on and start is not None:
            if y - start >= 96:
                res.append((start + y - 1) // 2)
            start = None
    return res

def signature(img):
    return [[bright(img, x + dx, y) for x in XS for dx in (-30, -10, 10, 30)] for y in range(GTOP, GBOT)]

def shift(a, b, lo, hi):
    best, bd = 1e9, 0
    n = len(a)
    for d in range(max(lo, 0), min(hi, n - 130) + 1):
        s, c = 0, 0
        for y in range(0, n - d, 3):
            ra, rb = a[y + d], b[y]
            for k in range(0, len(ra), 2):
                s += abs(ra[k] - rb[k])
                c += 1
        s = float(s) / c
        if s < best:
            best, bd = s, d
    return bd, best

def selected(img, cx, cy):
    hit = 0
    for dx in range(-64, -54):
        v = img.getRGB(cx + dx, cy)
        r, g, b = (v >> 16) & 255, (v >> 8) & 255, v & 255
        if r > 180 and 60 < g < 160 and b < 100:
            hit += 1
    return hit >= 2

def has_cell(img, cx, cy):
    s = 0
    for dx in (-44, -20, 0, 20, 44):
        if bright(img, cx + dx, cy + 40) > 110:
            s += 1
    return s >= 3

def bar_lit(img):
    # first stat bar, left end: loaded panels measure >=180, fading ones <=160
    return max([(img.getRGB(1365, y) >> 16) & 255 for y in range(386, 407)]) >= 200

def same_panel(a, b):
    s, c = 0, 0
    for y in range(340, 600, 4):
        for x in range(1355, 1785, 6):
            s += abs(bright(a, x, y) - bright(b, x, y))
            c += 1
    return float(s) / c < 1.5

def take(cx, cy, tag):
    sel = None
    for t in range(4):
        click(Location(cx, cy))
        sleep(0.3)
        prev = grab()
        t0 = time.time()
        while time.time() - t0 < 2.5 + 1.5 * t:
            sleep(0.2)
            img = grab()
            if selected(img, cx, cy):
                sel = img
                if bar_lit(img) and same_panel(prev, img):
                    save(img.getSubimage(1340, 150, 460, 560), tag + "_p")
                    save(img.getSubimage(cx - 57, cy - 54, 114, 108), tag + "_c")
                    return True
            prev = img
    if sel is not None:
        # never loads: keep what is on screen, it is listed as unreadable (= kept)
        save(sel.getSubimage(1340, 150, 460, 560), tag + "_p")
        save(sel.getSubimage(cx - 57, cy - 54, 114, 108), tag + "_c")
        save(sel, "unstable_" + tag)
        return True
    save(img, "fail_" + tag)
    return False

def scan(maxrows):
    Settings.MoveMouseDelay = 0.05
    prev_sig, pos, done_rows, total, pitch, y0, page = None, 0, set(), 0, 119.6, None, 0
    log = codecs.open(os.path.join(OUT, "scan.log"), "w", "utf-8")
    while True:
        hover(Location(1500, 850))
        sleep(0.8)
        img = grab()
        sig = signature(img)
        if prev_sig is not None:
            exp = TICKS[0] * 22
            d, err = shift(prev_sig, sig, exp - 55, exp + 55)
            if err > 6:
                d, err = shift(prev_sig, sig, 0, exp + 120)
            log.write("page %d shift=%d err=%.2f\n" % (page, d, err))
            if d < 3:
                log.write("bottom reached\n")
                break
            if err > 12:
                log.write("ABORT shift unreliable\n")
                save(img, "fail_shift%d" % page)
                break
            pos += d
        rs = rows(img)
        if y0 is None:
            y0 = rs[0]
        for cy in rs:
            idx = int(round((cy + pos - y0) / pitch))
            if idx in done_rows or len(done_rows) >= maxrows:
                continue
            if idx > 0:
                pitch = 0.7 * pitch + 0.3 * (float(cy + pos - y0) / idx)
            for col, cx in enumerate(XS):
                if not has_cell(img, cx, cy):
                    break
                if not take(cx, cy, "r%03dc%d" % (idx, col)):
                    log.write("ABORT select failed r%d c%d\n" % (idx, col))
                    log.close()
                    return
                total += 1
            done_rows.add(idx)
        missing = [i for i in range(max(done_rows) + 1) if i not in done_rows]
        log.write("page %d rows=%s done=%d total=%d pitch=%.2f missing=%s\n" % (page, rs, len(done_rows), total, pitch, missing))
        log.flush()
        if len(done_rows) >= maxrows:
            break
        hover(Location(750, 500))
        prev_sig = signature(grab())
        wheel(Location(750, 500), WHEEL_DOWN, TICKS[0])
        page += 1
    log.write("END rows=%d total=%d\n" % (len(done_rows), total))
    log.close()

