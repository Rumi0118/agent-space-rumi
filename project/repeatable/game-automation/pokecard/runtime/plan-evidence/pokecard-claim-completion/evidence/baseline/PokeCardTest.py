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

# 驗證 PokeCard.py 內新增的 daily_reward_v2（只從大廳單跑，不改檔尾）
sema = os.path.join(LogPath, "RemoteRun_lock.txt")
common.write_log("PokeCardTest DRv2 waiting lock")
common.Semaphore(sema, "wait")
common.Semaphore(sema, "lock")
try:
    for n_, a_ in accounts.items():
        a_["enable"] = True
    if not DetectWindows() >= set(["account1", "account2"]):
        common.write_log("PokeCardTest windows missing -> EnterGame()")
        EnterGame()
    DetectWindows()
    for name_ in ["account1", "account2"]:
        acc = accounts[name_]
        acc["status_time"] = time.time()
        acc["daily_reward_claimed"] = False
        t0 = time.time()
        common.write_log("PokeCardTest DRv2 START " + name_)
        acc["status"] = STATUS_DAILY_REWARD
        handle_daily_reward(name_, acc)
        r = (acc["status"] == STATUS_MAIL_RECEIVE)
        common.write_log('PokeCardTest handler %s status=%s -> %s' % (name_, acc["status"], r))
        common.write_log("PokeCardTest DRv2 %s -> %s in %ds claimed=%s" % (name_, r, time.time() - t0, acc.get("daily_reward_claimed")))
except Exception as e:
    import traceback
    traceback.print_exc()
    common.write_log("PokeCardTest EXC " + str(e))
finally:
    common.Semaphore(sema, "release")
    common.write_log("PokeCardTest lock released")
