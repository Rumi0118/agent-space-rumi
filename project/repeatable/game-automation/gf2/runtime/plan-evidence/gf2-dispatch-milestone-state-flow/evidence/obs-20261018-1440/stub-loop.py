import re, sys
src = open(sys.argv[1]).read()
a = src.index("def DispatchPopupClose"); b = src.index("def FinishMission")
body = src[a:b]
def run(name, vis):
    # vis: dict of key-> list of booleans consumed per exists call for that key; last value sticks
    ev = []; logs = []
    class P(object):
        def __init__(s, n): s.n = n
        def similar(s, x): return s
        def targetOffset(s, x, y): s.n = s.n + "@T"; return s
    class C(object):
        def pic_click(s, p, **kw):
            n = p.n if hasattr(p, "n") else p
            ev.append("click:" + n)
            if n.endswith("@T") and "itemdetail" in n: vis["popup"] = [False]
            if n == "1764694778770.png": vis["claim"] = [False]; vis["reward"] = [True]
            return True
        def CapturePic(s, n): ev.append("cap:" + n[7:] if len(n) > 7 else "cap"); return True
        def write_log(s, m, k=None): logs.append(m)
    def key(p):
        n = p.n if hasattr(p, "n") else p
        return {"gf2-dispatch-dialog-title.png": "dialog", "gf2-itemdetail-title.png": "popup", "1753837175128.png": "reward", "1764694778770.png": "claim"}[n]
    def exists(p, t=0):
        k = key(p); l = vis.get(k, [False]); v = l[0] if len(l) == 1 else l.pop(0)
        ev.append("ex:%s:%s=%s" % (k, t, v)); return v
    def GetRewardClick():
        ev.append("GetRewardClick"); vis["reward"] = [False]
    ns = {"exists": exists, "Pattern": P, "common": C(), "time": __import__("time"), "sleep": lambda x: None,
          "hover": lambda x: ev.append("hover"), "wheel": lambda a, b: ev.append("wheel"), "Location": lambda x, y: (x, y), "WHEEL_DOWN": 1, "GetRewardClick": GetRewardClick}
    exec body in ns
    ns["GetRewardClick"] = GetRewardClick
    ns["DispatchDialogLoop"]()
    print "== " + name; print "  " + " | ".join(ev); print "  LOG " + " ; ".join(logs)
run("S1 all-claimed", {"dialog": [True]})
run("S2 no-dialog", {"dialog": [False]})
run("S3 popup then claim", {"dialog": [True], "popup": [True], "claim": [True]})
