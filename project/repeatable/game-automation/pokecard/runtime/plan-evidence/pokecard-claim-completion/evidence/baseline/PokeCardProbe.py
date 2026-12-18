# -*- coding: utf-8 -*-
import sys, os, time
SRC = r"<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCard.sikuli\PokeCard.py"
f = open(SRC, "rb")
text = f.read().decode("utf-8")
f.close()
head = text.split("# ----------------------------- game run")[0]
from sikuli import *
setBundlePath(r"<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCard.sikuli")
exec(head)

sema = os.path.join(LogPath, "RemoteRun_lock.txt")
common.write_log("Probe9 waiting lock")
common.Semaphore(sema, "wait")
common.Semaphore(sema, "lock")
try:
    for n_, a_ in accounts.items():
        a_["enable"] = True
    DetectWindows()
    for name_ in ["account1", "account2"]:
        acc = accounts[name_]
        region = acc["region"]
        # 先回到乾淨大廳：若面板開著就關掉
        if region.exists("1778061107345.png", 0):
            common.pic_click("1778061107345.png", region=region)
            time.sleep(3)
        common.write_log("Probe9 %s start X=%s" % (name_, bool(region.exists("1778061107345.png", 0))))
        for n in range(4):
            click(Location(region.x + 462, region.y + 849))
            t0 = time.time()
            opened = False
            while time.time() - t0 < 12:
                time.sleep(1)
                if region.exists("1778061107345.png", 0):
                    opened = True
                    break
            common.write_log("Probe9 %s click#%d opened=%s after %ds" % (name_, n + 1, opened, time.time() - t0))
            if opened:
                break
        common.CapturePic("{}_{}P9end".format(time.strftime('%H%M%S'), name_))
        if region.exists("1778061107345.png", 0):
            common.pic_click("1778061107345.png", region=region)
            time.sleep(3)
except Exception as e:
    import traceback
    traceback.print_exc()
    common.write_log("Probe9 EXC " + str(e))
finally:
    common.Semaphore(sema, "release")
    common.write_log("Probe9 lock released")
