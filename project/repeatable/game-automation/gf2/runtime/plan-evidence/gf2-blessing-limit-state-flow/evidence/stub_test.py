# -*- coding: utf-8 -*-
# stub unit test: texts taken verbatim from real GF2.py / common.py, exec'd with fake objects
import re, textwrap
GF2 = open("<DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/GF2.sikuli/GF2.py", "rb").read().decode("utf-8")
COM = open("<DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/libs/common.py", "rb").read().decode("utf-8")
lines = GF2.split("\n")
s = [i for i, l in enumerate(lines) if l == "        FLOW = ["]
assert len(s) == 1 or True
i0 = [i for i in s if "gf2-bless-limit.png" in lines[i + 1]]
assert len(i0) == 1, i0
i0 = i0[0]
i1 = [i for i in range(i0, i0 + 10) if lines[i].startswith("        common.run_flow(FLOW")][0]
block = textwrap.dedent("\n".join(lines[i0:i1 + 1]))
def grab(name):
    m = re.search(r"^def %s\(.*?(?=^def |\Z)" % name, COM, re.S | re.M)
    return m.group(0)
funcs = grab("detect_stage") + "\n" + grab("run_flow")

class Pat(object):
    def __init__(self, n): self.n = n; self.sim = None
    def similar(self, v): self.sim = v; return self

def run(scn):
    calls = []
    state = {"recovered": False}
    def write_log(m, *a): calls.append(("log", m))
    def exists(p, t=0):
        calls.append(("exists", p.n, p.sim, t))
        return scn["det"](state)
    def pic_click(img, **kw):
        calls.append(("pic_click", img, kw.get("method")))
        if img == "1755769090766.png": state["recovered"] = True; return True
        return scn["click_ok"]
    class C(object): pass
    common = C(); common.pic_click = pic_click; common.write_log = write_log
    common.savelog = lambda *a: calls.append(("savelog",) + a)
    ns = {"exists": exists, "Pattern": Pat, "common": common, "write_log": write_log,
          "GetRewardClick": lambda: calls.append(("GetRewardClick",))}
    exec funcs in ns
    common.run_flow = ns["run_flow"]
    exec block in ns
    return calls, ns["FLOW"]

def seq(calls):
    return [c for c in calls if c[0] != "exists"] 

CL = [("log", "run BlessClaim"), ("GetRewardClick",), ("savelog", 1, "GetRewardFriendHelp", "Complete")]
scns = {
 "S1": dict(det=lambda st: True, click_ok=True,
   exp=[("log","check BlessClaim"),("log","check BlessAll"),("log","detect BlessAll"),("log","current stage = BlessAll")] + CL),
 "S2": dict(det=lambda st: st["recovered"], click_ok=True,
   exp=[("log","check BlessClaim"),("log","check BlessAll"),("log","unknown stage"),("pic_click","1755769090766.png","wait"),
        ("log","check BlessClaim"),("log","check BlessAll"),("log","detect BlessAll"),("log","current stage = BlessAll")] + CL),
 "S3": dict(det=lambda st: False, click_ok=True,
   exp=[("log","check BlessClaim"),("log","check BlessAll"),("log","unknown stage"),("pic_click","1755769090766.png","wait"),
        ("log","check BlessClaim"),("log","check BlessAll"),("log","unknown after recover, start from step 0"),
        ("log","run BlessAll"),("pic_click","1755769139373.png","wait")] + CL),
 "S4": dict(det=lambda st: False, click_ok=False,
   exp=[("log","check BlessClaim"),("log","check BlessAll"),("log","unknown stage"),("pic_click","1755769090766.png","wait"),
        ("log","check BlessClaim"),("log","check BlessAll"),("log","unknown after recover, start from step 0"),
        ("log","run BlessAll"),("pic_click","1755769139373.png","wait"),("log","BlessAll fail")]),
}
allok = True
for k in sorted(scns):
    calls, FLOW = run(scns[k])
    act = seq(calls)
    ok = (act == scns[k]["exp"])
    ex = [c for c in calls if c[0] == "exists"]
    ok2 = all(c[1] == "gf2-bless-limit.png" and c[2] == 0.95 and c[3] == 1 for c in ex)
    ok3 = all(c[2] == "wait" for c in calls if c[0] == "pic_click")
    print k, "PASS" if (ok and ok2 and ok3) else "FAIL", "seq_ok=%s exists_args_ok=%s wait_only=%s" % (ok, ok2, ok3)
    print "  expected:", scns[k]["exp"]
    print "  actual  :", act
    print "  exists  :", ex
    if not (ok and ok2 and ok3): allok = False
# check side-effect free: check() calls do not add pic_click/savelog/GetRewardClick
calls, FLOW = run(scns["S3"])
before = len(calls)
r0 = FLOW[0]["check"](); r1 = FLOW[1]["check"]()
added = calls[before:]
side = [c for c in added if c[0] not in ("exists",)]
print "check_side_effect_free", "PASS" if not side and r1 is False else "FAIL", added
if side or r1 is not False: allok = False
print "ALL", "PASS" if allok else "FAIL"
