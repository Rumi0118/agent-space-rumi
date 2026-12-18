# -*- coding: utf-8 -*-
# usage: java -cp <sikulix.jar> org.python.util.jython classify_friendclick_ticks.py <detail_log> [HH:MM:SS_from] [HH:MM:SS_to] [-v]
# 輸出在 Windows 帶 CRLF；貼進 Evidence／item 前須 tr -d '\r'。
# detail log 為「最新在上」；本腳本反轉成時間順序，以 "accountN run. ####" 行切 tick（所有 tick 都切，不論 status）。
# from > to 視為跨午夜區間（只過濾被統計的 account2/account1 friend_click tick）。
# 名詞：fc＝tick 內有 Status: friend_click；zero＝fc 且無 [click_all] Clicked 且無導航；
#   nav＝有 run EnterFriendListEntry/EnterOthersCollectionPage；productive＝Clicked>=1；
#   inq（在佇列頁）＝Clicked>=1 或有 run ProcessFriendQueue；
#   overlap_q＝account2 的 fc tick，其「前一個 account1 tick（任何 status）」是 fc 且 inq，且兩者起點相差 <=90 秒
#     （90＝account1 佇列 tick 最長 74 秒再留餘裕）；
#   sig＝bug 簽章（輔助人工確認，不是排除條件）：tick 含 "current stage = ProcessFriendQueue" 且無 click_all 相關行且 fail 且 dur 31~33。
import sys, re, io
args = [a for a in sys.argv[1:] if a != "-v"]
path = args[0]
lo = args[1] if len(args) > 1 else None
hi = args[2] if len(args) > 2 else None
lines = [l.rstrip("\n") for l in io.open(path, encoding="utf-8", errors="replace")]
lines.reverse()
RUN = re.compile(r"^(\d\d:\d\d:\d\d)_(account\d) run\. #+")
ticks = []
cur = None
for ln in lines:
    m = RUN.match(ln)
    if m:
        cur = {"t": m.group(1), "acc": m.group(2), "lines": []}
        ticks.append(cur)
    elif cur is not None:
        cur["lines"].append(ln)
def secs(t):
    h, m, s = map(int, t.split(":")); return h * 3600 + m * 60 + s
def inrange(t):
    if lo is None or hi is None: return True
    if lo <= hi: return lo <= t <= hi
    return t >= lo or t <= hi
for i, tk in enumerate(ticks):
    body = "\n".join(tk["lines"])
    nxt = ticks[i + 1]["t"] if i + 1 < len(ticks) else tk["t"]
    tk["dur"] = (secs(nxt) - secs(tk["t"])) % 86400
    tk["fc"] = "Status: friend_click" in body
    tk["clicked"] = len(re.findall(r"\[click_all\] Clicked", body))
    tk["nav"] = ("run EnterFriendListEntry" in body) or ("run EnterOthersCollectionPage" in body)
    tk["inq"] = tk["clicked"] > 0 or ("run ProcessFriendQueue" in body)
    tk["fail"] = "ProcessFriendQueue fail" in body
    tk["zero"] = tk["fc"] and tk["clicked"] == 0 and not tk["nav"]
    tk["sig"] = ("current stage = ProcessFriendQueue" in body and "click_all" not in body
                 and tk["fail"] and 31 <= tk["dur"] <= 33)
    tk["overlap_q"] = False
    if tk["acc"] == "account2" and tk["fc"]:
        for j in range(i - 1, -1, -1):
            if ticks[j]["acc"] == "account1":
                p = ticks[j]
                tk["overlap_q"] = p["fc"] and p["inq"] and ((secs(tk["t"]) - secs(p["t"])) % 86400) <= 90
                break
res = [t for t in ticks if t["fc"] and inrange(t["t"])]
for acc in ("account1", "account2"):
    rs = [r for r in res if r["acc"] == acc]
    z = [r for r in rs if r["zero"]]
    oq = [r for r in rs if r["overlap_q"]]
    print("%s friend_click ticks=%d zero_click_nonnav=%d zero_secs=%d zero_sig=%d nav_ticks=%d productive_ticks=%d overlap_q_ticks=%d overlap_q_zero=%d overlap_q_nav=%d overlap_q_productive=%d" % (
        acc, len(rs), len(z), sum(r["dur"] for r in z), sum(1 for r in z if r["sig"]),
        sum(1 for r in rs if r["nav"]), sum(1 for r in rs if r["clicked"] > 0), len(oq),
        sum(1 for r in oq if r["zero"]), sum(1 for r in oq if r["nav"]), sum(1 for r in oq if r["clicked"] > 0)))
if "-v" in sys.argv:
    for r in res:
        print({k: r[k] for k in ("t", "acc", "dur", "clicked", "nav", "inq", "fail", "zero", "sig", "overlap_q")})
