# -*- coding: utf-8 -*-
# Evaluates the OLD and NEW New_spath expressions from Bahamut.py/Ankulua.py:29 with the real LogPath value.
# BasePath is the literal in Bahamut.py:16 / Ankulua.py:16; LogPath formula is libs/common.py:41.
import os
BasePath = r"<DROPBOX-ROOT>\Game"
LogPath = os.path.join(BasePath, "Ankulua", "0AutoLog")
content = "x"

class C: pass
common = C()
common.LogPath = LogPath

old = str(common.LogPath) + "Detail\\" + str(content) + ".png"
new = os.path.join(str(common.LogPath), "Detail", str(content) + ".png")
print("LogPath = " + LogPath)
print("OLD     = " + old)
print("NEW     = " + new)
print("OLD contains '0AutoLogDetail' (bug reproduced): " + str("0AutoLogDetail" in old))
print("NEW contains '0AutoLog\\Detail\\' : " + str("0AutoLog\\Detail\\" in new))
print("NEW expected == r'<DROPBOX-ROOT>\\Game\\Ankulua\\0AutoLog\\Detail\\x.png' : " + str(new == r"<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail\x.png"))
print("isdir(dirname(NEW)) = " + str(os.path.isdir(os.path.dirname(new))))
print("isdir(dirname(OLD)) = " + str(os.path.isdir(os.path.dirname(old))))
