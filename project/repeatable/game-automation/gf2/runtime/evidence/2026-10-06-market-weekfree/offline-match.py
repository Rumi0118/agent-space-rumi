# offline test: Finder on saved screenshots only (no screen / no remote)
import java.lang.System as S
base = r"C:\Users\Rumi_v4\AppData\Local\Temp\claude\C--ClaudeCode\66231e7a-5661-4eb7-8809-bf4fbd433dba\scratchpad\offline"
shots = ["s_1001_tier", "s_1004_tier", "s_1005_landing", "s_1005_period", "s_1006_landing"]
tmpls = ["t_tier", "t_period", "t_quality"]
out = open(base + r"\result.txt", "w")
for s in shots:
    for t in tmpls:
        try:
            f = Finder(base + "\\" + s + ".png")
            f.findAll(Pattern(base + "\\" + t + ".png").similar(0.45))
            res = []
            while f.hasNext():
                m = f.next()
                res.append((m.getScore(), m.getX(), m.getY()))
            res.sort(reverse=True)
            top = ["%.3f@(%d,%d)" % r for r in res[:4]]
            out.write("%s | %s | n=%d | %s\n" % (s, t, len(res), "  ".join(top)))
        except Exception, e:
            out.write("%s | %s | ERROR %s\n" % (s, t, e))
        out.flush()
out.close()
