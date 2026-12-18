# -*- coding: utf-8 -*-
# Jython 2.7 stub test of the dispatch block (pure Python runtime; no Sikuli Screen is initialised)
# v2 (QA round-3 fix D1/D2): one line per case with counts + expected vs actual; G/H are explicit aliases of A.
import sys, io, textwrap
src = io.open(sys.argv[1], encoding="utf-8").read()
try:
    compile(src.encode("utf-8"), "target_module", "exec")
    print("COMPILE OK (%s)" % sys.version.split("\n")[0])
except SyntaxError as e:
    print("COMPILE FAIL %s" % e); sys.exit(1)
lines = src.split("\n")
start = [i for i,l in enumerate(lines) if u"\u9032\u9801\u91cd\u8a66" in l][0]
end = [i for i in range(start, len(lines)) if lines[i].strip()=="BackTitle()"][0]
block = textwrap.dedent("\n".join(lines[start:end+1])).encode("utf-8")
print("block lines: %d (source lines %d-%d)" % (end-start+1, start+1, end+1))
HDR='1764308797771.png'
def run(hdr_seq, title_seq, click_seq):
    log=[]; hs=iter(hdr_seq); ts=iter(title_seq); cs=iter(click_seq)
    def exists(p,t=0):
        s=str(p)
        r = next(hs) if s.startswith("HDR") else next(ts)
        log.append(("exists",s,t,r)); return r
    class P(object):
        def __init__(s,n): s.n=n; s.o=None
        def targetOffset(s,x,y):
            q=P(s.n); q.o=(x,y); return q
        def __str__(s): return ("HDR" if s.n==HDR else "TTL")+(("@%s,%s"%s.o) if s.o else "")
    class C(object):
        def pic_click(self,p,**k):
            s=str(p); log.append(("click",s,k.get("method")))
            if s.startswith("TTL@"): return next(cs)
            return True
        def CapturePic(self,n): log.append(("cap",n[7:]))
        def write_log(self,m,k): log.append(("log",m))
    g={"Pattern":P,"exists":exists,"common":C(),"time":__import__("time"),
       "GetRewardClick":lambda: log.append(("GRC",)),"BackTitle":lambda: log.append(("BT",))}
    eval(compile(block,"blk","exec"), g)
    return log
def summarize(log):
    n=lambda f: len([e for e in log if f(e)])
    return {
     "hdr_click": n(lambda e: e[0]=="click" and e[1]=="HDR@141,245"),
     "hdr_exists0": n(lambda e: e[0]=="exists" and e[1]=="HDR"),
     "title_exists": n(lambda e: e[0]=="exists" and e[1].startswith("TTL")),
     "ms_click": n(lambda e: e[0]=="click" and e[1].startswith("TTL@")),
     "claim_exist": n(lambda e: e[0]=="click" and e[1]=="1764694778770.png" and e[2]=="exist"),
     "GRC": n(lambda e: e[0]=="GRC"),
     "caps": ",".join([e[1] for e in log if e[0]=="cap"]),
     "log": n(lambda e: e[0]=="log"),
     "BT": n(lambda e: e[0]=="BT"),
     "wait_clicks_all_wait": all(e[2]=="wait" for e in log if e[0]=="click" and (e[1].startswith("HDR@") or e[1].startswith("TTL@"))),
     "offsets": [e[1] for e in log if e[0]=="click" and (e[1].startswith("HDR@") or e[1].startswith("TTL@"))],
    }
PI,CL,GF="DispatchPageIn","DispatchClaimed","DispatchGuardFalse"
def exp(hc,he,te,ms,ce,grc,caps,lg):
    return {"hdr_click":hc,"hdr_exists0":he,"title_exists":te,"ms_click":ms,"claim_exist":ce,"GRC":grc,"caps":caps,"log":lg,"BT":1,"wait_clicks_all_wait":True}
A=([], [True], [True]*4, exp(1,0,1,4,4,4,PI+","+CL,0))
cases = [
 ("A  1st try enters",                      A),
 ("B  1st fails, 2nd enters (hdr present)", ([True],[False,True],[True]*4, exp(2,1,2,4,4,4,PI+","+CL,0))),
 ("C  both tries fail",                     ([True],[False,False],[], exp(2,1,2,0,0,0,GF,1))),
 ("D  slow entry: hdr gone, title found",   ([False],[False,True],[True]*4, exp(1,1,2,4,4,4,PI+","+CL,0))),
 ("E  slow entry: hdr gone, title absent",  ([False],[False,False],[], exp(1,1,2,0,0,0,GF,1))),
 ("F  2nd milestone wait fails -> break",   ([], [True], [True,False], exp(1,0,1,2,1,1,PI+","+CL,0))),
 ("F1 1st milestone wait fails -> break",   ([], [True], [False], exp(1,0,1,1,0,0,PI+","+CL,0))),
 ("G  alias of A (claimed-icon preview: no separate branch; in-game reaction unknown)", A),
 ("H  alias of A (all four already claimed: no separate branch; in-game reaction unknown)", A),
]
bad=0
print("case | hdr_click | hdr_exists0 | title_exists | ms_click | claim_exist | GRC | caps | write_log | BackTitle | result")
for name,(h,t,c,e) in cases:
    s = summarize(run(h,t,c))
    diffs = [k for k in e if s[k]!=e[k]]
    res = "PASS" if not diffs else "FAIL(%s)" % ",".join(diffs)
    if diffs: bad+=1
    print("%s | %d | %d | %d | %d | %d | %d | %s | %d | %d | %s" % (name,s["hdr_click"],s["hdr_exists0"],s["title_exists"],s["ms_click"],s["claim_exist"],s["GRC"],s["caps"],s["log"],s["BT"],res))
    print("    offsets=%s all_pic_click_method_wait=%s" % (s["offsets"], s["wait_clicks_all_wait"]))
print("independent branches: A-F + F1 = 7 ; aliases: G,H ; FAIL count = %d" % bad)
