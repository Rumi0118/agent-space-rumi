# -*- coding: utf-8 -*-
# O2(c) offline harness (Jython 2.7, run with: java -cp <sikulix.jar> org.python.util.jython o2-c-harness.py <PokeCard.before.py> <PokeCard.py> <common.py> <outdir>)
# What is real: libs/common.py detect_stage / run_flow / pic_click / slow_type / write_log / CapturePic (exec'd from the real source).
# What is stubbed: the sikuli module (Region.exists/wait, click, sleep, wait, type, capture, Screen, Pattern, FindFailed, Location)
#   driven by a per-scenario screen-state table and a virtual clock.
# NOT game evidence: all results below are offline stub behaviour only.
import sys, re, os, types, shutil, tempfile

before_py, after_py, common_py, outdir = sys.argv[1:5]

class S(object):
    pass
ST = S()

def reset_state(scn):
    ST.T = 0.0
    ST.scn = scn
    ST.set_click_t = None
    ST.setup_t = None
    ST.ok_click_t = None
    ST.clicks = []
    ST.types = []
    ST.waits = []
    ST.logs = []
    ST.captures = 0
    ST.events = []

class FindFailed(Exception):
    pass

class FakePattern(object):
    def __init__(self, name):
        self.name = name
    def similar(self, s):
        return self
    def __str__(self):
        return self.name

class Location(object):
    def __init__(self, x, y):
        self.x = x
        self.y = y

IMG_BASE = {}
def img_base(name):
    if name not in IMG_BASE:
        IMG_BASE[name] = (len(IMG_BASE) + 1) * 1000
    return IMG_BASE[name]
def base_to_img(x):
    for k, v in IMG_BASE.items():
        if v == x:
            return k
    return "?%s" % x

class FakeMatch(object):
    def __init__(self, name):
        self.name = name
    def getW(self):
        return 0
    def getH(self):
        return 0
    def getX(self):
        return img_base(self.name)
    def getY(self):
        return 0
    def __nonzero__(self):
        return True

def imgname(i):
    if isinstance(i, FakePattern):
        return i.name
    return str(i)

def vis(name, t):
    s = ST.scn
    # marker
    if name == "pvp_password_ready_marker.png":
        if s.get("marker_start"):
            return True
        if s.get("marker_abs") is not None and t >= s["marker_abs"]:
            return True
        if s.get("marker_after_ok") is not None and ST.ok_click_t is not None and t >= ST.ok_click_t + s["marker_after_ok"]:
            return True
        return False
    if name == "pvp_private_room_header.png":
        return bool(s.get("header", True))
    if name == "pvp_password_set_btn.png":
        return bool(s.get("set_btn", True))
    if name in ("pvp_password_input_host.png", "pvp_password_input_guest.png"):
        off = s.get("host" if name.endswith("host.png") else "guest")
        if off is None:
            return False
        if off == "pre":
            return True
        if ST.setup_t is None:
            return False
        return t >= ST.setup_t + off
    if name == "pvp_password_ok_btn.png":
        return bool(s.get("ok", True)) and (dialog_open(t))
    return False

def dialog_open(t):
    s = ST.scn
    for k in ("host", "guest"):
        off = s.get(k)
        if off == "pre":
            return True
        if off is not None and ST.setup_t is not None and t >= ST.setup_t + off:
            return True
    return False

def miss():
    return ST.scn.get("miss_value", None)

class FakeRegion(object):
    def exists(self, img, sec=0):
        name = imgname(img)
        t0 = ST.T
        if vis(name, t0):
            return FakeMatch(name)
        if sec and sec > 0:
            k = 1
            while k * 0.25 <= sec + 1e-9:
                if vis(name, t0 + k * 0.25):
                    ST.T = t0 + k * 0.25
                    return FakeMatch(name)
                k += 1
            ST.T = t0 + sec
        return miss()
    def wait(self, img, sec=0):
        r = self.exists(img, sec)
        if not r:
            raise FindFailed("wait failed: %s" % imgname(img))
        return r

def f_click(x):
    if isinstance(x, Location):
        name = base_to_img(x.x)
    else:
        name = x.name
    ST.clicks.append((round(ST.T, 2), name))
    if name == "pvp_password_set_btn.png":
        ST.set_click_t = ST.T
    if name == "pvp_password_ok_btn.png":
        ST.ok_click_t = ST.T
def f_sleep(s):
    ST.T += s
def f_wait(s):
    ST.waits.append((round(ST.T, 2), s))
    ST.T += s
def f_type(ch):
    ST.types.append(ch)
_tmpd = tempfile.mkdtemp()
def f_capture(scr):
    ST.captures += 1
    p = os.path.join(_tmpd, "cap%d.png" % ST.captures)
    f = open(p, "wb"); f.write("x"); f.close()
    return p
def f_Screen(*a):
    return "SCREEN"

fake = types.ModuleType("sikuli")
fake.Pattern = FakePattern
fake.FindFailed = FindFailed
fake.Location = Location
fake.click = f_click
fake.sleep = f_sleep
fake.wait = f_wait
fake.type = f_type
fake.capture = f_capture
fake.Screen = f_Screen
fake.SCREEN = FakeRegion()
sys.modules["sikuli"] = fake

common = types.ModuleType("common")
common.__file__ = common_py
src = open(common_py).read()
exec(compile("# -*- coding: utf-8 -*-\n" + src, common_py, "exec"), common.__dict__)
logroot = tempfile.mkdtemp()
common.init_paths(logroot, "HARN", 0)

real_wl = common.write_log
def wl(message=None, level="normal"):
    ST.logs.append((round(ST.T, 2), level, message))
    if message == "Self_pvp_password setup":
        ST.setup_t = ST.T
    real_wl(message, level)
common.write_log = wl

captured = {}
real_rf = common.run_flow
def rf(FLOW, recover):
    captured["FLOW"] = FLOW
    return real_rf(FLOW, recover)
common.run_flow = rf

def load_func(path):
    txt = open(path).read()
    m = re.search(r"^def Self_pvp_password\(acc\):.*?(?=^def PersonalEnterSelfPVP)", txt, re.S | re.M)
    code = "# -*- coding: utf-8 -*-\n" + m.group(0)
    ns = {"common": common, "wait": f_wait}
    exec(compile(code, path + "#Self_pvp_password", "exec"), ns)
    return ns["Self_pvp_password"], txt

def outer_names(txt):
    m = re.search(r"^def PersonalEnterSelfPVP.*?(?=^def )", txt, re.S | re.M)
    return re.findall(r'"name":\s*"(\w+)"', m.group(0))

old_f, old_txt = load_func(before_py)
new_f, new_txt = load_func(after_py)

SCNS = [
    ("S1 marker visible at entry", dict(marker_start=True, header=True, set_btn=True)),
    ("S2 normal: dialog at setup+0, all ok", dict(host=0, guest=0, marker_after_ok=1)),
    ("S3a dialog open at entry, header hidden", dict(header=False, host="pre", guest="pre", marker_after_ok=1)),
    ("S3b dialog open at entry, header visible", dict(header=True, host="pre", guest="pre", marker_after_ok=1)),
    ("S4 set_btn ok but host/guest never appear", dict()),
    ("S4b-1 host+guest appear at setup+12 persistently", dict(host=12, guest=12, marker_after_ok=1)),
    ("S4b-2 only guest at setup+12, host never matches", dict(guest=12, marker_after_ok=1)),
    ("S5 header hidden, host/guest hidden (set_btn visible)", dict(header=False)),
    ("S6a set_btn miss returns False", dict(set_btn=False, miss_value=False)),
    ("S6b set_btn miss returns None", dict(set_btn=False, miss_value=None)),
    ("S7 host+guest ok, ok_btn missing, no marker", dict(host=0, guest=0, ok=False)),
    ("S7b host ok, guest missing, ok present, marker after ok", dict(host=0, guest=None, marker_after_ok=1)),
    ("S8a state0 False but marker appears at abs t=10", dict(marker_abs=10)),
    ("S8b run_flow True but marker never", dict(host=0, guest=0, ok=True)),
]

out = []
def P(s=""):
    out.append(s)

def run(f, scn):
    reset_state(scn)
    captured.pop("FLOW", None)
    r = f({"region": FakeRegion()})
    return r

def fmt(label, r):
    seq = ",".join([c[1].replace("pvp_password_", "").replace("pvp_private_room_", "").replace(".png", "") + "@" + str(c[0]) for c in ST.clicks])
    ctypes = "".join(ST.types)
    wl_ = ",".join(["%s@%s" % (w[1], w[0]) for w in ST.waits])
    normal = [l[2] for l in ST.logs if l[1] == "normal"]
    return "  %-4s ret=%-5s virt_sec=%-6s clicks=[%s] type=%r waits=[%s] captures=%d" % (label, r, round(ST.T, 2), seq, ctypes, wl_, ST.captures), normal

res = {}
for name, scn in SCNS:
    P("== " + name + "  scenario=" + repr(scn))
    for label, f in (("OLD", old_f), ("NEW", new_f)):
        r = run(f, scn)
        line, normal = fmt(label, r)
        P(line)
        P("       normal-level logs: " + " | ".join([str(x) for x in normal]))
        if label == "NEW":
            P("       detail/other logs: " + " | ".join(["%s@%s" % (l[2], l[0]) for l in ST.logs if l[1] != "normal"]))
        res[(name, label)] = (r, list(ST.clicks), "".join(ST.types), round(ST.T, 2), list(ST.waits))
    P("")

# S9: detect_stage probe makes no clicks, under three screens
P("== S9 detect_stage probe click count (using the PW_FLOW captured from a NEW run)")
reset_state(dict(host=0, guest=0, marker_after_ok=1))
new_f({"region": FakeRegion()})
FL = captured["FLOW"]
P("  PW_FLOW names: %r" % [s["name"] for s in FL])
for lab, scn in (("marker visible", dict(marker_start=True)), ("dialog visible (host pre)", dict(host="pre", guest="pre")), ("nothing visible", dict())):
    reset_state(scn)
    idx = common.detect_stage(FL)
    P("  screen=%s -> detect_stage idx=%s, clicks=%d, types=%d, virt_sec=%s" % (lab, idx, len(ST.clicks), len(ST.types), ST.T))

# S10 outer FLOW names
on, nn = outer_names(old_txt), outer_names(new_txt)
P("== S10 outer FLOW names")
P("  OLD: %r" % on)
P("  NEW: %r" % nn)
P("  identical: %s" % (on == nn))

# assertions summary
P("")
P("== assertions (computed)")
def A(label, cond):
    P("  [%s] %s" % ("PASS" if cond else "FAIL", label))
def g(n, v): return res[(n, v)]
n = lambda s: [x for x in SCNS if x[0].startswith(s)][0][0]
A("S1 both True, click/type 0", all(g(n("S1"), v)[0] is True and not g(n("S1"), v)[1] and not g(n("S1"), v)[2] for v in ("OLD", "NEW")))
seq = lambda r: [c[1] for c in r[1]]
want2 = ["pvp_password_set_btn.png", "pvp_password_input_host.png", "pvp_password_input_guest.png", "pvp_password_ok_btn.png"]
A("S2 OLD/NEW click sequence identical = set_btn,host,guest,ok; both True; type 8 chars", seq(g(n("S2"), "OLD")) == want2 and seq(g(n("S2"), "NEW")) == want2 and g(n("S2"), "NEW")[0] is True and g(n("S2"), "OLD")[0] is True and len(g(n("S2"), "NEW")[2]) == 8)
A("S2 wait(3)/wait(7) once each in both", all([w[1] for w in g(n("S2"), v)[4] if w[1] in (3, 7)] == [3, 7] for v in ("OLD", "NEW")))
A("S3a NEW True without set_btn click; OLD False", g(n("S3a"), "NEW")[0] is True and "pvp_password_set_btn.png" not in seq(g(n("S3a"), "NEW")) and g(n("S3a"), "OLD")[0] is False)
A("S3b NEW does not click set_btn; OLD clicks set_btn", "pvp_password_set_btn.png" not in seq(g(n("S3b"), "NEW")) and "pvp_password_set_btn.png" in seq(g(n("S3b"), "OLD")))
a4o, a4n = g(n("S4"), "OLD"), g(n("S4"), "NEW")
A("S4 NEW False, type 0, only set_btn click, virt 23", a4n[0] is False and a4n[2] == "" and seq(a4n) == ["pvp_password_set_btn.png"] and a4n[3] == 23.0)
A("S4 OLD False, type 8 chars, virt 47", a4o[0] is False and len(a4o[2]) == 8 and a4o[3] == 47.0)
A("S4b-1 NEW True and host clicked", g(n("S4b-1"), "NEW")[0] is True and "pvp_password_input_host.png" in seq(g(n("S4b-1"), "NEW")))
A("S4b-1 OLD host not clicked (Failed) and still True", g(n("S4b-1"), "OLD")[0] is True and "pvp_password_input_host.png" not in seq(g(n("S4b-1"), "OLD")))
A("S4b-2 NEW True, virt_sec > OLD virt_sec (extra host wait)", g(n("S4b-2"), "NEW")[0] is True and g(n("S4b-2"), "NEW")[3] > g(n("S4b-2"), "OLD")[3])
A("S5 both False, set_btn click 0", all(g(n("S5"), v)[0] is False and "pvp_password_set_btn.png" not in seq(g(n("S5"), v)) for v in ("OLD", "NEW")))
A("S6a/S6b both versions False, type 0", all(g(n(k), v)[0] is False and g(n(k), v)[2] == "" for k in ("S6a", "S6b") for v in ("OLD", "NEW")))
A("S7 both False, no 'setup check'", all(g(n("S7"), v)[0] is False for v in ("OLD", "NEW")))
A("S7b OLD/NEW click sequences + type identical", seq(g(n("S7b"), "OLD")) == seq(g(n("S7b"), "NEW")) and g(n("S7b"), "OLD")[2] == g(n("S7b"), "NEW")[2])
A("S8a NEW final True though state0 returned False", g(n("S8a"), "NEW")[0] is True)
A("S8b NEW final False though run_flow True (ok click happened)", g(n("S8b"), "NEW")[0] is False and "pvp_password_ok_btn.png" in seq(g(n("S8b"), "NEW")))
A("S10 outer names identical", on == nn)

f = open(os.path.join(outdir, "o2-c-harness-output.txt"), "w")
f.write("\n".join(out) + "\n")
f.close()
sys.stdout.write("\n".join(out) + "\n")
