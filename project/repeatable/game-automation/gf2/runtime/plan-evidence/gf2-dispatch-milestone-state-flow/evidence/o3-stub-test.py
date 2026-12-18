# -*- coding: utf-8 -*-
# O3 stub unit test (Jython 2.7, offline, no screen, imports no project lib, creates no $py.class)
# usage: java -cp D:/Tools/sikulixide-2.0.5.jar org.python.util.jython o3-stub-test.py <GF2.py> <common.py> <outfile>
# Code under test is taken as PLAIN TEXT from the landed GF2.py (two functions + the 'for dx' loop) and
# detect_stage/run_flow are taken as plain text from common.py.  Expected sequences are produced by an
# independent model written here from the Contract / O1 (a) (not by reading the new code).
import sys, io, re

GF2, COMMON, OUTF = sys.argv[1], sys.argv[2], sys.argv[3]
out = io.open(OUTF, "w", encoding="utf-8")
def w(s=u""):
    if isinstance(s, str): s = s.decode("utf-8")
    out.write(s + u"\n")

gf2_lines = io.open(GF2, encoding="utf-8").read().split(u"\n")
com_lines = io.open(COMMON, encoding="utf-8").read().split(u"\n")

# ---------- plain-text extraction ----------
i0 = [i for i, l in enumerate(gf2_lines) if l.startswith(u"def DispatchPopupClose")][0]
i1 = [i for i, l in enumerate(gf2_lines) if l.startswith(u"def FinishMission")][0]
FUNC_TEXT = u"\n".join(gf2_lines[i0:i1]) + u"\n"

f0 = [i for i, l in enumerate(gf2_lines) if l == u"        for dx in (31, 139, 247, 355):"]
assert len(f0) == 1, "for-dx line not found exactly once: %r" % f0
f0 = f0[0]
f1 = None
for i in range(f0 + 1, len(gf2_lines)):
    if gf2_lines[i].strip() == u"break" and u"common.run_flow" in gf2_lines[i - 1]:
        f1 = i; break
assert f1 is not None
loop_raw = gf2_lines[f0:f1 + 1]
for l in loop_raw:
    assert l.startswith(u"        "), "unexpected indent: %r" % l
LOOP_TEXT = u"\n".join([l[8:] for l in loop_raw]) + u"\n"
assert LOOP_TEXT.split(u"\n")[0] == u"for dx in (31, 139, 247, 355):"   # a1: four values verbatim

c0 = [i for i, l in enumerate(com_lines) if l.startswith(u"def detect_stage(")][0]
c1 = [i for i, l in enumerate(com_lines) if l.startswith(u"def slow_type(")][0]
COMMON_TEXT = u"\n".join(com_lines[c0:c1]) + u"\n"
assert u"def run_flow(" in COMMON_TEXT

# ---------- fake environment ----------
class Pat(object):
    def __init__(self, name, sim=None, off=None):
        self.name, self.sim, self.off = name, sim, off
    def similar(self, s): return Pat(self.name, s, self.off)
    def targetOffset(self, x, y): return Pat(self.name, self.sim, (x, y))
    def __repr__(self): return "P(%s,sim=%s,off=%s)" % (self.name, self.sim, self.off)

POPUP = "gf2-itemdetail-title.png"
STEP2PROBE = {"ClosePopupAfterOpen": "open", "ProbeAfterClaim": "after-claim",
              "ClosePopupAfterScroll": "after-scroll", "ClosePopupAfterReward": "after-reward"}

class Env(object):
    def __init__(self, appear=None, close_works=True, fail_milestone=False):
        self.events = []; self.logs = []
        self.appear = appear; self.close_works = close_works; self.fail_milestone = fail_milestone
        self.appeared = False; self.closed = False
        self.pending = None; self.check_violations = []
    def visible(self): return self.appeared and not self.closed
    def log(self, message=None, level="normal"):
        # (i) check() side-effect watch: events must not change between "check X" and the next log line
        if self.pending is not None and len(self.events) != self.pending:
            self.check_violations.append(message)
        self.pending = len(self.events) if message.startswith("check ") else None
        self.logs.append((level, message))
        if message.startswith("run "):
            probe = STEP2PROBE.get(message[4:])
            if probe is not None and probe == self.appear: self.appeared = True

def build_ns(env):
    ns = {}
    class FakeTime(object):
        def strftime(self, fmt): return "000000"
    def exists(pat, sec=3):
        env.events.append(("exists", repr(pat), sec))
        if getattr(pat, "name", None) == POPUP: return bool(env.visible())
        return False
    def sleep(n): env.events.append(("sleep", n))
    def hover(loc): env.events.append(("hover", repr(loc)))
    def wheel(d, n): env.events.append(("wheel", d, n))
    class Location(object):
        def __init__(self, x, y): self.x, self.y = x, y
        def __repr__(self): return "L(%s,%s)" % (self.x, self.y)
    def GetRewardClick(): env.events.append(("GetRewardClick",))
    class FakeCommon(object):
        def pic_click(self, pat, sec=None, method=None, delay=None, random_click=None):
            env.events.append(("pic_click", pat if isinstance(pat, str) else repr(pat), sec, method, delay, random_click))
            if getattr(pat, "name", None) == POPUP and pat.off == (883, 0):
                if env.close_works: env.closed = True
                return True
            if getattr(pat, "name", None) == "1764309017387.png" and env.fail_milestone: return False
            return True
        def CapturePic(self, item): env.events.append(("CapturePic", item))
        def write_log(self, message=None, level="normal"): env.log(message, level)
    fc = FakeCommon()
    ns.update({"Pattern": Pat, "exists": exists, "sleep": sleep, "hover": hover, "wheel": wheel, "Location": Location,
               "WHEEL_DOWN": "WD", "time": FakeTime(), "GetRewardClick": GetRewardClick, "common": fc,
               "write_log": fc.write_log})
    exec COMMON_TEXT in ns          # real detect_stage / run_flow text (they call bare write_log)
    fc.run_flow = ns["run_flow"]; fc.detect_stage = ns["detect_stage"]
    exec FUNC_TEXT in ns            # DispatchPopupClose / DispatchScrollDiag from landed GF2.py
    return ns

def run_scenario(dxs, **kw):
    env = Env(**kw); ns = build_ns(env)
    text = LOOP_TEXT.replace(u"(31, 139, 247, 355)", u"(" + u"".join([u"%d, " % d for d in dxs]) + u")")
    exec text in ns
    return env

# ---------- independent expected model ----------
ORDER = ["open", "after-claim", "after-scroll", "after-reward"]
PNAME = "P(%s,sim=0.9,off=None)" % POPUP
CLOSEP = "P(%s,sim=0.9,off=(883, 0))" % POPUP
STEPS = ["OpenMilestone", "ClosePopupAfterOpen", "Claim", "ProbeAfterClaim", "ScrollDiag", "ClosePopupAfterScroll", "GetReward", "ClosePopupAfterReward"]

def orig_seq(dx):
    # O1 (a) a2,a3,a4,[a5-a8 if dx==355],a9 -- the pre-rewrite sequence
    s = [("pic_click", "P(1764309017387.png,sim=None,off=(%d, 49))" % dx, 10, "wait", None, False),
         ("CapturePic", "000000_DispatchM%d" % dx),
         ("pic_click", "1764694778770.png", 10, "exist", 3, None)]
    if dx == 355:
        s += [("hover", "L(960,560)"), ("wheel", "WD", 3), ("sleep", 1), ("CapturePic", "000000_DispatchScroll")]
    s += [("GetRewardClick",)]
    return s

def model(dx, appear=None, close_works=True, fail=False):
    """returns (events, logs) expected for one milestone"""
    ev = []; lg = []
    for _ in range(2):                                   # detect_stage x2, all check False
        for n in reversed(STEPS): lg.append(("detail", "check " + n))
        if _ == 0: lg.append(("normal", "unknown stage"))
    lg.append(("detail", "unknown after recover, start from step 0"))
    st = {"appeared": False, "closed": False}
    def vis(): return st["appeared"] and not st["closed"]
    def probe(stage, do_close):
        if appear == stage: st["appeared"] = True
        ev.append(("exists", PNAME, 1))
        if vis():
            lg.append(("detail", "[LivingRoom] dispatch popup found at " + stage))
            ev.append(("CapturePic", "000000_DispatchPopup"))
            if do_close:
                ev.append(("pic_click", CLOSEP, 10, "wait", None, False))
                if close_works: st["closed"] = True
                ev.append(("sleep", 1))
                ev.append(("exists", PNAME, 0))
                if vis(): lg.append(("detail", "[LivingRoom] dispatch popup still present after close at " + stage))
    for n in STEPS:
        lg.append(("detail", "run " + n))
        if n == "OpenMilestone":
            ev.append(("pic_click", "P(1764309017387.png,sim=None,off=(%d, 49))" % dx, 10, "wait", None, False))
            if fail:
                lg.append(("detail", "OpenMilestone fail")); return ev, lg
            ev.append(("CapturePic", "000000_DispatchM%d" % dx))
        elif n == "ClosePopupAfterOpen": probe("open", True)
        elif n == "Claim": ev.append(("pic_click", "1764694778770.png", 10, "exist", 3, None))
        elif n == "ProbeAfterClaim": probe("after-claim", False)
        elif n == "ScrollDiag":
            if dx == 355: ev += [("hover", "L(960,560)"), ("wheel", "WD", 3), ("sleep", 1), ("CapturePic", "000000_DispatchScroll")]
        elif n == "ClosePopupAfterScroll": probe("after-scroll", True)
        elif n == "GetReward": ev.append(("GetRewardClick",))
        elif n == "ClosePopupAfterReward": probe("after-reward", True)
    return ev, lg

# ---------- run ----------
results = []
def fmt(seq): return u"\n".join([u"    %02d %s" % (i, repr(e)) for i, e in enumerate(seq)])
def check(name, desc, env, exp_ev, exp_lg, extra=None):
    act_ev = env.events; act_lg = env.logs
    ok_ev = (act_ev == exp_ev); ok_lg = (act_lg == exp_lg); ok_chk = (env.check_violations == [])
    ok = ok_ev and ok_lg and ok_chk and (extra is None or extra[0])
    results.append((name, ok))
    w(u"=== %s  %s" % (name, desc))
    w(u"events: expected %d, actual %d -> %s" % (len(exp_ev), len(act_ev), "PASS" if ok_ev else "FAIL"))
    w(u"logs:   expected %d, actual %d -> %s" % (len(exp_lg), len(act_lg), "PASS" if ok_lg else "FAIL"))
    w(u"check() side-effect watch (assert i): violations=%r -> %s" % (env.check_violations, "PASS" if ok_chk else "FAIL"))
    if extra is not None: w(u"extra: %s -> %s" % (extra[1], "PASS" if extra[0] else "FAIL"))
    w(u"actual events:"); w(fmt(act_ev))
    w(u"actual logs:"); w(u"\n".join([u"    %02d %s | %s" % (i, l[0], l[1]) for i, l in enumerate(act_lg)]))
    if not (ok_ev and ok_lg):
        w(u"expected events:"); w(fmt(exp_ev))
        w(u"expected logs:"); w(u"\n".join([u"    %02d %s | %s" % (i, l[0], l[1]) for i, l in enumerate(exp_lg)]))
    w()

def exp_for(dxs, **kw):
    ev = []; lg = []
    for dx in dxs:
        e, l = model(dx, **kw); ev += e; lg += l
    return ev, lg

# S1: no popup, 4 dx
env = run_scenario([31, 139, 247, 355])
e, l = exp_for([31, 139, 247, 355])
no_probe = [x for x in env.events if x[0] != "exists"]
orig = []
for dx in (31, 139, 247, 355): orig += orig_seq(dx)
n_unknown = len([x for x in env.logs if x[1] == "unknown stage"]); n_detail = len([x for x in env.logs if x[0] == "detail"])
n_probe = len([x for x in env.events if x[0] == "exists"])
ex = (no_probe == orig and n_unknown == 4 and n_probe == 16,
      "events minus exists probes == O1(a) original sequence: %s; 'unknown stage' lines=%d (expect 4); detail lines=%d; total log lines=%d; exists probes=%d (expect 16)" % (no_probe == orig, n_unknown, n_detail, len(env.logs), n_probe))
check("S1", "no popup, all four dx", env, e, l, ex)
w(u"S1 log counts: total=%d detail=%d normal=%d unknown_stage=%d (per milestone: %.1f lines)" % (len(env.logs), n_detail, len(env.logs) - n_detail, n_unknown, len(env.logs) / 4.0)); w()
# S2
env = run_scenario([31], appear="open"); e, l = exp_for([31], appear="open")
ex = (("CapturePic", "000000_DispatchPopup") in env.events and ("pic_click", CLOSEP, 10, "wait", None, False) in env.events, "found+capture+click(883,0)+re-probe present")
check("S2", "popup appears at open (dx=31)", env, e, l, ex)
# S3
env = run_scenario([31], appear="after-claim"); e, l = exp_for([31], appear="after-claim")
i_found = [i for i, x in enumerate(env.events) if x == ("CapturePic", "000000_DispatchPopup")]
# step window of ProbeAfterClaim = between 2nd and 3rd exists events
ex_idx = [i for i, x in enumerate(env.events) if x[0] == "exists"]
win = env.events[ex_idx[1] + 1: ex_idx[2]] if len(ex_idx) > 2 else None
claim_logs = [x for x in env.logs if x[1] == "[LivingRoom] dispatch popup found at after-claim"]
ex = (win is not None and [x[0] for x in win] == ["CapturePic"] and len(claim_logs) == 1 and
      len([x for x in env.logs if x[1] == "[LivingRoom] dispatch popup found at after-scroll"]) == 1 and
      len([x for x in env.logs if x[1] == "[LivingRoom] dispatch popup found at after-reward"]) == 0,
      "after-claim step window events=%r (only CapturePic, no click); found at after-scroll once and closed; none at after-reward" % (win,))
check("S3", "popup appears at after-claim (dx=31): that step only logs+captures, next probe closes", env, e, l, ex)
# S4
env = run_scenario([355], appear="after-scroll"); e, l = exp_for([355], appear="after-scroll")
i_scroll = env.events.index(("CapturePic", "000000_DispatchScroll")); i_popup = env.events.index(("CapturePic", "000000_DispatchPopup"))
ex = (i_scroll < i_popup, "_DispatchScroll capture index %d is before first popup capture index %d" % (i_scroll, i_popup))
check("S4", "popup appears at after-scroll (dx=355)", env, e, l, ex)
# S5
env = run_scenario([31], appear="after-reward"); e, l = exp_for([31], appear="after-reward")
check("S5", "popup appears at after-reward (dx=31)", env, e, l)
# S6
env = run_scenario([31, 139, 247, 355], fail_milestone=True); e, l = exp_for([31], fail=True)
ex = (len(env.events) == 1 and env.events[0][0] == "pic_click", "exactly one call (the milestone click), loop aborted (events=%d)" % len(env.events))
check("S6", "milestone click fails -> one attempt, loop aborted (original break)", env, e, l, ex)
# S7
env = run_scenario([31, 139, 247, 355]); e, l = exp_for([31, 139, 247, 355])
idx355 = [i for i, x in enumerate(env.events) if x == ("pic_click", "P(1764309017387.png,sim=None,off=(355, 49))", 10, "wait", None, False)][0]
before355 = env.events[:idx355]
ex = ([x for x in before355 if x[0] in ("hover", "wheel") or x == ("CapturePic", "000000_DispatchScroll")] == [] and
      len([x for x in env.events if x[0] == "hover"]) == 1 and len([x for x in env.events if x[0] == "wheel"]) == 1 and
      len([x for x in env.events if x == ("CapturePic", "000000_DispatchScroll")]) == 1,
      "no hover/wheel/_DispatchScroll before the dx=355 milestone (%d events); exactly one each overall" % len(before355))
check("S7", "only dx==355 has hover/wheel/_DispatchScroll", env, e, l, ex)
# S8
env = run_scenario([31], appear="open", close_works=False); e, l = exp_for([31], appear="open", close_works=False)
ex = (any(x[1] == "[LivingRoom] dispatch popup still present after close at open" for x in env.logs) and
      env.events[-1] == ("exists", PNAME, 0) and any(x[0] == "GetRewardClick" for x in env.events),
      "'still present after close at open' logged and flow continued to GetRewardClick")
check("S8", "popup stays after close click", env, e, l, ex)

w(u"SUMMARY: " + u", ".join([u"%s=%s" % (n, "PASS" if ok else "FAIL") for n, ok in results]))
w(u"ALL_PASS" if all([ok for n, ok in results]) else u"SOME_FAIL")
out.close()
print "ALL_PASS" if all([ok for n, ok in results]) else "SOME_FAIL"
