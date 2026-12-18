# O2 Evidence — 實作與靜態驗證（2026-10-04；尚未 commit 到 game-automation repo）

修改檔：`<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCard.sikuli\PokeCard.py`（folder mode，下次程序重啟才生效）。修改前工作區備份 sha256 `c0238d5f7d27e584a7329fc0ad960ff17e12ab812f63fdca1e9ecbecd9a5e375`、1347 行（含上一個 Contract 尚未 commit 的 `EnterGame` 改寫與使用者 WIP）；修改後 md5 `db21a160a3f82396ae49f31162a9bebc`、1363 行。P1 檢查：`tasklist` 無 PokeCard 的 java 行程（僅一個無 `-r` 的空白 SikuliX IDE，非 PokeCard）、`RemoteRun_lock.txt` 不存在。

## 執行後審核修正記錄

QA 執行後審核（第 1 次）：程式碼核准；指出測試鑑別力不足（QA 的變異測試（回報時 30 個，`mut_driver.py` 現含 32 個）倖存 4 個：M12 force 路徑漏掉 `status_time` 重設、M20 force 沒有跳過 `RunningCheck()`、M24 非 force 且 `RunningCheck` 通過時提前 return、M27 重開機路徑漏掉 `home_since` 重設）、清除與 `ls` 缺漏、(C) 帳號欄缺漏、(h) accept 理由與註解矛盾、9a 證據缺 grep 實際輸出。已處理：stub 測試的 `status_time` 初值改為與假時鐘不同（避免空斷言）；新增 2（重開機路徑 `home_since`／`status_time` 重設）、4a（非 force 重開機路徑重設）、4b2（`RunningCheck` 通過仍會繼續到最後重新驗證）、4c／4c2（force 時不呼叫 `RunningCheck`，即使它會回 True）斷言；用 QA 的 `mut_driver.py` 重跑全部變異：基線 0 FAIL，其餘 32 個變異全數被抓到（見下）。程式碼本身未再修改。

## (a) diff：修改前工作區備份 vs 修改後工作區

8 個 hunk：`accounts` 兩個帳號各加 `recover_count`、`HOME_TIMEOUT` 常數行註解、`BackTitle`（`@@ -325,27`）與其末端回 True 處（`@@ -379`）、`ExitAPP`（`@@ -951`）、`handle_home`（`@@ -971`）、`handle_exit` 兩處註解（`@@ -1149`）。皆在 Contract O2(1)-(8) 允許範圍內。`grep -c "^def "`：修改前 43、修改後 **43**。四個 `EnterGame()` 呼叫點仍為無參（修改後行號 335／1192／1275／1283），`EnterGame`／`DetectWindows`／`WaitWindows`、`handle_exit` 邏輯、`find_games`、`RunningCheck`、各 `*_TIMEOUT` 數值皆未改。

```diff
--- <USER-HOME>/AppData/Local/Temp/claude/C--ClaudeCode/56592815-b5d6-4e47-a174-05c253a296e0/scratchpad/PokeCard_pre-edit2_workspace.py	2026-10-04 09:14:58.039253100 +0800
+++ <DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py	2026-10-04 09:18:01.429432100 +0800
@@ -78,6 +78,7 @@
         "pool_team_select": pool_team_select,
         "self_pvp_win": True,  # True False
         "reboot_count": 0,
+        "recover_count": 0,
         "secondary_timeout": False,
         "daily_reward_claimed": False,
         "home_since": None,
@@ -98,6 +99,7 @@
         "pool_team_select": pool_team_select,
         "self_pvp_win": False,  # True False
         "reboot_count": 0,
+        "recover_count": 0,
         "secondary_timeout": False,
         "daily_reward_claimed": False,
         "home_since": None,
@@ -126,7 +128,7 @@
 BATTLE_FORCE_TIMEOUT = 30 * 60  # 30 分鐘（秒數）
 Battle_Return_TIMEOUT = 15 * 60             # 15 分鐘（秒數）
 
-HOME_TIMEOUT = 20 * 60  # 20 分鐘，home 狀態超時直接 EXIT；F7（2026-09-03, commit fdfcc59），詳見CODE-COMMENT-ARCHIVE.md
+HOME_TIMEOUT = 20 * 60  # 20 分鐘，home 狀態超時進 BackTitle(force) 階梯（關窗重開→重開機）；F7（2026-09-03, commit fdfcc59），詳見CODE-COMMENT-ARCHIVE.md
 
 
 # ----------------------------- base functions
@@ -325,27 +327,36 @@
 
     common.write_log('EnterGame fail')
 
-def BackTitle(acc):
+def BackTitle(acc, force=False):
     timeout = BACKTITLE_TIMEOUT
     region = acc["region"]
-    if not region:
+    if not region and not force:
         if not common.pic_click(Pattern("1785172034659.png").targetOffset(67,0), method="wait", delay=5):  # MUMU 的強制廣告
             EnterGame()
+            if acc["region"]:
+                acc["home_since"] = time.time()
+                if acc["status"] == STATUS_HOME:
+                    acc["status_time"] = time.time()
         else:
             common.write_log('Close MUMUADV')
         return False
-    if (region.exists("1778643797854.png",0)):
+    if region and region.exists("1778643797854.png",0):
+        acc["recover_count"] = 0
         return True
-    if time.time() - acc["status_time"] > timeout:
+    if force or time.time() - acc["status_time"] > timeout:
         common.CapturePic(str(time.strftime('%H%M%S'))+"_BackTitle_timeout")
         acc["status_time"] = time.time()      # 重設開始時間
-        if not RunningCheck():
+        if force or not RunningCheck():
+            # plans/pokecard-backtitle-home-recover-unify（2026-10-04）：home逾時先關窗重開，仍卡住才重開機
+            if force and acc.get("recover_count", 0) == 0 and ExitAPP(acc, strict=True):
+                common.write_log('BackTitle recover: close window')
+                acc["region"] = None
+                acc["recover_count"] = 1
+                acc["home_since"] = time.time()
+                return False
+            acc["recover_count"] = acc.get("recover_count", 0) + 1
             acc["reboot_count"] = acc.get("reboot_count", 0) + 1
             common.write_log('BackTitle WhileForceBreak_Reboot #{}'.format(acc["reboot_count"]))
-            if acc["reboot_count"] > 3:
-                common.write_log('BackTitle reboot_count>{} -> STATUS_EXIT'.format(3))
-                acc["status"] = STATUS_EXIT
-                return False
             acc["region"] = None  # 清掉 region，下一輪走 EnterGame 重啟遊戲
             acc["home_since"] = time.time()  # F7修復：給這次重開機全新HOME_TIMEOUT額度，詳見CODE-COMMENT-ARCHIVE.md
             utility.RebootRemote()
@@ -379,6 +390,7 @@
     PassClick(acc)
     # plans/pokecard-backtitle-no-reverify（2026-09-12）：補一次10秒有界重新驗證
     if region.exists("1778643797854.png", 10):
+        acc["recover_count"] = 0
         return True
     return False
 
@@ -951,9 +963,19 @@
         common.CapturePic("{}_{}MRDone".format(time.strftime('%H%M%S'), account_name))
     return result
 
-def ExitAPP(acc):
+def ExitAPP(acc, strict=False):
     region = acc["region"]
     common.write_log('ExitAPP start')
+    if strict:
+        clicks = 0
+        while region and clicks < 5:
+            if (common.pic_click(Pattern("1780566611497.png").targetOffset(264,0), region=region)):
+                common.write_log('ExitAPP closeMUMU')
+                clicks += 1
+            else:
+                common.write_log('ExitAPP finish')
+                return clicks > 0
+        return False
     while True:
         if (common.pic_click(Pattern("1780566611497.png").targetOffset(264,0), region=region)):
             common.write_log('ExitAPP closeMUMU')
@@ -971,15 +993,11 @@
     if acc.get("home_since") is None:
         acc["home_since"] = time.time()
 
-    if time.time() - acc["home_since"] > HOME_TIMEOUT:
-        common.write_log("{} home timeout -> STATUS_EXIT".format(account_name))
-        acc["status"] = STATUS_EXIT
-        acc["status_time"] = time.time()
-        acc["home_since"] = None
-        acc["secondary_timeout"] = True
-        return
+    timed_out = time.time() - acc["home_since"] > HOME_TIMEOUT
+    if timed_out:
+        common.write_log("{} home timeout -> recover".format(account_name))
 
-    if BackTitle(acc):
+    if BackTitle(acc, force=timed_out):
         acc["status_time"] = time.time()
         acc["home_since"] = None
         acc["status"] = STATUS_ENTER
@@ -1149,16 +1167,14 @@
 
 def handle_exit(account_name, acc):
     common.write_log(account_name + " exit")
-    acc["home_since"] = None  # 保險重置：不管這次是從哪條路徑走到 EXIT（包含 BackTitle 內部
-                               # reboot_count>3 直接設 STATUS_EXIT、繞過 handle_home 自己的重置），
-                               # 都確保下次重新進 home 狀態時 home_since 是乾淨的，不會用到舊值
+    acc["home_since"] = None  # 保險重置：不管從哪條路徑走到 EXIT，都確保下次進 home 狀態時 home_since 是乾淨的
 
     if acc.get("target") == "self_pvp":
         if acc["win_count"] >= acc["win_target"]:
             # self_pvp 正常打完（win_target 已達成）：保留 MuMu 視窗，RunPool 接著用
             acc["status"] = STATUS_IDLE
         elif acc.get("reboot_count", 0) > 3:
-            # reboot_count>3是不可恢復的刻意終點，不重試，避免無窮迴圈，詳見CODE-COMMENT-ARCHIVE.md
+            # BackTitle 已不再因 reboot_count>3 進 EXIT，此分支現為不可達的防呆，詳見CODE-COMMENT-ARCHIVE.md
             common.write_log("{} self_pvp EXIT with reboot_count>3 -> STATUS_IDLE (unrecoverable)".format(account_name))
             acc["status"] = STATUS_IDLE
         else:
```

## (b) `STATUS_EXIT` 於 `BackTitle` 與 `handle_home` 內不再出現

`awk` 擷取 `def BackTitle`…`def BattleSurrender` 與 `def handle_home`…`def handle_enter` 兩段，`grep -c STATUS_EXIT` 輸出：`0`、`0`。

## (c) 規則 9a：`grep -n "plans/\|commit [0-9a-f]\{7\}"` 實際輸出（限本次修改的函式範圍：`HOME_TIMEOUT` 常數行、`BackTitle`、`ExitAPP`～`handle_home`、`handle_exit`）

```
131:HOME_TIMEOUT = 20 * 60  # 20 分鐘，home 狀態超時進 BackTitle(force) 階梯（關窗重開→重開機）；F7（2026-09-03, commit fdfcc59），詳見CODE-COMMENT-ARCHIVE.md
350:            # plans/pokecard-backtitle-home-recover-unify（2026-10-04）：home逾時先關窗重開，仍卡住才重開機
387:    # plans/pokecard-enterbattle-stuck-tab-recovery（2026-09-29）：卡在「對戰」分頁時點回首頁tab
391:    # plans/pokecard-backtitle-no-reverify（2026-09-12）：補一次10秒有界重新驗證
```

其中 131 行（`HOME_TIMEOUT`，既有 F7 指標沿用、單行）與 350 行（本次新增指標註解，單行）為本次新增／修改；387、391 行為既有的單行指標註解（非本次改動）。本次新增／修改的註解共 4 行，皆為獨立單行（無連續多行區塊）：131 行、350 行、`handle_exit` 的 `home_since` 重置行內註解（原 3 行區塊收斂為 1 行）、`handle_exit` 內 `reboot_count>3` 分支註解（改為 1 行）。每個連續註解區塊 ≤1 行。

## (d)(e) 語法檢查與離線 stub 測試輸出

指令：`java -cp sikulix.jar org.python.util.jython <腳本>`（Jython 2.7b3，不開螢幕、不需 semaphore；`compile()` 只編譯、不載入執行；stub 以 `sys.modules` 放入 `sikuli`／`common`／`utility`，只 `exec` 最後一個 col-0 `try:` 之前的片段，exec 後把 `time` 換成假模組；`BackTitle` 與 `handle_home` 一律使用真實程式碼，`BackTitle` 以 spy 包住真實版轉呼叫；`ExitAPP` 於需要時換成記錄參數的 stub、測試 5 與 9 使用真實版；`RunningCheck`、`EnterGame`、`RebootRemote`、`CapturePic` 為記錄呼叫的 stub；account1 與 account2 輪流作呼叫者）。說明：測試 1 把 `ExitAPP` 換成 spy，因此「`BackTitle` → 真實 strict `ExitAPP`」沒有串接測試，由測試 5（真實版、`region` 為 None）與測試 9（單獨測 `ExitAPP`）拼接，屬單元級覆蓋。

```
SYNTAX compile() OK
PASS 1[account1] force BackTitle, ExitAPP strict on caller [True]
PASS 1[account1] region None, recover 0->1, no reboot, no EXIT, secondary False 
PASS 1[account1] home_since/status_time reset, CapturePic 1, logs 
PASS 2[account1] recover 1: no ExitAPP, reboot 1, recover 2, reboot_count+1, no EXIT 
PASS 2[account1] reboot path: home_since and status_time reset (old values were stale) 
PASS 3[account1] strict False -> reboot, recover 0->1, CapturePic, status_time and home_since reset 
PASS 4a[account1] non-force RunningCheck False: no ExitAPP, reboot 1, recover+1, reboot_count 4->5, no EXIT 
PASS 4a[account1] non-force reboot path: home_since and status_time reset 
PASS 4b[account1] RunningCheck True: no ExitAPP/reboot, returns False 
PASS 4b2[account1] RunningCheck True continues to final re-verify (returns True, recover reset) 
PASS 4c[account1] force + RunningCheck True: still tier1, RunningCheck not called 
PASS 4c2[account1] force + recover>=1 + RunningCheck True: still reboot, RunningCheck not called 
PASS 5[account1] force + region None: EnterGame 0, reboot 1, recover 0->1, CapturePic, status_time and home_since reset 
PASS 6[account1] force + HOME marker: True, recover->0, no ExitAPP/reboot, status ENTER, home_since None 
PASS 7a[account1] early-return True resets recover 
PASS 7b[account1] final re-verify True resets recover 
PASS 8a[account1] region set after EnterGame: home_since & status_time(HOME) reset 
PASS 8a2[account1] non-HOME status: status_time unchanged, home_since reset 
PASS 8b[account1] region still None: timers unchanged 
PASS 10[account1] not timed out: force False; BackTitle True -> ENTER, home_since None 
PASS 1[account2] force BackTitle, ExitAPP strict on caller [True]
PASS 1[account2] region None, recover 0->1, no reboot, no EXIT, secondary False 
PASS 1[account2] home_since/status_time reset, CapturePic 1, logs 
PASS 2[account2] recover 1: no ExitAPP, reboot 1, recover 2, reboot_count+1, no EXIT 
PASS 2[account2] reboot path: home_since and status_time reset (old values were stale) 
PASS 3[account2] strict False -> reboot, recover 0->1, CapturePic, status_time and home_since reset 
PASS 4a[account2] non-force RunningCheck False: no ExitAPP, reboot 1, recover+1, reboot_count 4->5, no EXIT 
PASS 4a[account2] non-force reboot path: home_since and status_time reset 
PASS 4b[account2] RunningCheck True: no ExitAPP/reboot, returns False 
PASS 4b2[account2] RunningCheck True continues to final re-verify (returns True, recover reset) 
PASS 4c[account2] force + RunningCheck True: still tier1, RunningCheck not called 
PASS 4c2[account2] force + recover>=1 + RunningCheck True: still reboot, RunningCheck not called 
PASS 5[account2] force + region None: EnterGame 0, reboot 1, recover 0->1, CapturePic, status_time and home_since reset 
PASS 6[account2] force + HOME marker: True, recover->0, no ExitAPP/reboot, status ENTER, home_since None 
PASS 7a[account2] early-return True resets recover 
PASS 7b[account2] final re-verify True resets recover 
PASS 8a[account2] region set after EnterGame: home_since & status_time(HOME) reset 
PASS 8a2[account2] non-HOME status: status_time unchanged, home_since reset 
PASS 8b[account2] region still None: timers unchanged 
PASS 10[account2] not timed out: force False; BackTitle True -> ENTER, home_since None 
PASS 9a region None: False, no pic_click 
PASS 9b always present: exactly 5 clicks then False 5
PASS 9c 4 clicks then gone -> True 
PASS 9d zero clicks -> False 
PASS 9e strict=False zero iteration -> True (old) 
PASS 9f strict=False click then gone -> True (old) 
PASS 9g strict=False region None still searches (old behavior unchanged) 
RESULT: ALL PASS
```

## 變異測試（QA 的 mut_driver.py：在 scratchpad 的副本上對 PokeCard.py 套用單點變異，重跑上述 stub 測試）

基線（M0，未變異）0 FAIL；M1–M32 共 32 個變異全數被抓到（CAUGHT 32 / 32，其中 0 個倖存）。涵蓋：恢復 handle_home 的 STATUS_EXIT、force 不繞過 not-region、移除兩處 recover_count 歸零、strict 上限 4／6、達上限回 True、第一階拿掉 recover_count==0、非 force 路徑呼叫 ExitAPP、HOME 檢查拿掉 region 保護、重開機路徑少 recover_count++／region=None／home_since 重設、not-region 無條件重設 home_since、恢復 reboot_count>3 EXIT、force 漏 status_time 重設、force 不跳過 RunningCheck、非 force 且 RunningCheck 通過提前 return、tier1 回傳值或 recover_count 錯誤、strict 零點擊回 True、非 strict 行為改變等。輸出摘要（每行為變異名稱與結果）：

```
M0 baseline (no mutation)                                    SURVIVED  fails=0 exc=None
M1 restore handle_home STATUS_EXIT branch                    CAUGHT  fails=20 exc=None
M2 force does not bypass not-region                          CAUGHT  fails=2 exc=None
M3a no recover reset at HOME early-return                    CAUGHT  fails=4 exc=None
M3b no recover reset at final reverify                       CAUGHT  fails=4 exc=None
M4 strict cap 6                                              CAUGHT  fails=1 exc=None
M4b strict cap 4                                             CAUGHT  fails=2 exc=None
M5 strict at cap returns True                                CAUGHT  fails=4 exc=None
M6 tier1 without recover_count==0                            CAUGHT  fails=4 exc=None
M7 non-force also calls ExitAPP                              CAUGHT  fails=2 exc=None
M8 HOME check without region guard                           CAUGHT  fails=0 exc=AttributeError("'NoneType' ob
M9 reboot path no recover++                                  CAUGHT  fails=8 exc=None
M10 not-region resets home_since unconditionally             CAUGHT  fails=2 exc=None
M11 restore reboot_count>3 EXIT                              CAUGHT  fails=2 exc=None
M12 force skips status_time reset                            CAUGHT  fails=10 exc=None
M13 tier1 no home_since reset                                CAUGHT  fails=2 exc=None
M14 strict zero clicks returns True                          CAUGHT  fails=1 exc=None
M15 non-strict zero iteration returns False                  CAUGHT  fails=3 exc=None
M16 handle_home force always True                            CAUGHT  fails=2 exc=None
M17 handle_home no timeout log                               CAUGHT  fails=2 exc=None
M18 not-region status_time reset regardless of status        CAUGHT  fails=2 exc=None
M19 strict ignores region None                               CAUGHT  fails=1 exc=None
M20 force does not skip RunningCheck                         CAUGHT  fails=4 exc=None
M21 force does not skip status_time test                     CAUGHT  fails=8 exc=AttributeError("'NoneType' ob
M22 tier1 ExitAPP non-strict                                 CAUGHT  fails=4 exc=None
M23 tier1 does not return False (falls through)              CAUGHT  fails=4 exc=None
M24 non-force RunningCheck True returns early False          CAUGHT  fails=2 exc=None
M25 tier1 sets recover_count 2                               CAUGHT  fails=4 exc=None
M26 reboot path no region None                               CAUGHT  fails=4 exc=None
M27 reboot path no home_since reset                          CAUGHT  fails=8 exc=None
M28 strict clicks counted wrongly (no increment => infinite guard) CAUGHT  fails=2 exc=None
M29 handle_home success keeps home_since                     CAUGHT  fails=4 exc=None
M30 handle_home sets secondary_timeout on timeout            CAUGHT  fails=2 exc=None
```

## 一次性腳本來源（已於 QA 最終確認後從 scratchpad 清除，清除後 `ls` 見本檔末段與 O1 Evidence 末段；此處僅留文字）

```python
# -*- coding: utf-8 -*-
import sys, types, codecs, time as _realtime
PC = r"<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCard.sikuli\PokeCard.py"
src = codecs.open(PC, 'r', 'utf-8').read()
compile(src.replace(u"\r\n", u"\n").encode('utf-8'), "PokeCard.py", "exec")
print "SYNTAX compile() OK"

clock = [100000.0]
logs = []; captures = []; reboots = []; exit_calls = []; enter_calls = []; pic_calls = []
exit_seq = []
class FindFailed(Exception): pass
class Pat(object):
    def __init__(s, name): s.name = name
    def similar(s, x): return s
    def targetOffset(s, x, y): return s
class Reg(object):
    def __init__(s, *a): s.a = a
class FakeRegion(object):
    def __init__(s, m=None): s.map = m or {}
    def exists(s, img, wait=0):
        name = img.name if isinstance(img, Pat) else img
        return s.map.get((name, wait), False)
def sleep(s): clock[0] += s
sk = types.ModuleType('sikuli')
sk.Pattern = Pat; sk.Region = Reg; sk.FindFailed = FindFailed; sk.sleep = sleep; sk.wait = sleep
sk.findAll = lambda img: []; sk.SCREEN = object()
sys.modules['sikuli'] = sk
cm = types.ModuleType('common')
cm.init_paths = lambda *a, **k: None
cm.LogPath = 'C:\\tmp'; cm.LogFile = 'x'
cm.write_log = lambda m, *a: logs.append(m)
cm.CapturePic = lambda n, *a, **k: captures.append(n)
def pic_click(pic, *a, **k):
    name = pic.name if isinstance(pic, Pat) else pic
    pic_calls.append(name)
    if name == '1780566611497.png':
        return exit_seq.pop(0) if exit_seq else False
    return False
cm.pic_click = pic_click
for n in ['CheckDailyFinish', 'Semaphore']:
    setattr(cm, n, lambda *a, **k: None)
sys.modules['common'] = cm
ut = types.ModuleType('utility')
ut.RunCMD = lambda c, i: None
ut.OpenRemote = lambda: None
ut.RebootRemote = lambda: reboots.append(1)
sys.modules['utility'] = ut

idx = src.rfind(u"\ntry:\n")
g = {'__name__': 'x'}
exec compile(src[:idx + 1].encode('utf-8'), 'PokeCard.py', 'exec') in g
ft = types.ModuleType("time"); ft.time = lambda: clock[0]; ft.strftime = _realtime.strftime; ft.sleep = sleep
g['time'] = ft
REAL_BT = g['BackTitle']; REAL_EXIT = g['ExitAPP']; accounts = g['accounts']
HT = g['HOME_TIMEOUT']; BT = g['BACKTITLE_TIMEOUT']

fails = []
def check(name, cond, extra=""):
    print ("PASS " if cond else "FAIL ") + name, extra
    if not cond: fails.append(name)
def has(sub): return any(sub in l for l in logs)

bt_force_calls = []
def spy_bt(acc, force=False):
    bt_force_calls.append(force)
    return REAL_BT(acc, force=force)
def reset(name, region_map=None, recover=0, reboot=0, region=True):
    del logs[:]; del captures[:]; del reboots[:]; del exit_calls[:]; del enter_calls[:]; del pic_calls[:]; del exit_seq[:]; del bt_force_calls[:]
    clock[0] = 100000.0
    g['BackTitle'] = spy_bt; g['ExitAPP'] = REAL_EXIT
    g['RunningCheck'] = lambda *a, **k: False
    def enter_stub(acc=None): enter_calls.append(acc)
    g['EnterGame'] = enter_stub
    acc = accounts[name]
    acc['region'] = FakeRegion(region_map) if region else None
    acc['status'] = g['STATUS_HOME']; acc['status_time'] = clock[0] - 777
    acc['recover_count'] = recover; acc['reboot_count'] = reboot
    acc['secondary_timeout'] = False; acc['home_since'] = None
    return acc
def spy_exit(result):
    def f(a, strict=False):
        exit_calls.append((a, strict)); return result
    g['ExitAPP'] = f

for name in ['account1', 'account2']:
    # 1
    acc = reset(name); acc['home_since'] = clock[0] - HT - 10; spy_exit(True)
    g['handle_home'](name, acc)
    check("1[%s] force BackTitle, ExitAPP strict on caller" % name, bt_force_calls == [True] and len(exit_calls) == 1 and exit_calls[0][0] is acc and exit_calls[0][1] is True, str(bt_force_calls))
    check("1[%s] region None, recover 0->1, no reboot, no EXIT, secondary False" % name, acc['region'] is None and acc['recover_count'] == 1 and reboots == [] and acc['status'] == g['STATUS_HOME'] and acc['secondary_timeout'] is False)
    check("1[%s] home_since/status_time reset, CapturePic 1, logs" % name, acc['home_since'] == clock[0] and acc['status_time'] == clock[0] and len(captures) == 1 and captures[0].endswith('_BackTitle_timeout') and has('home timeout -> recover') and has('BackTitle recover: close window'))
    # 2
    acc = reset(name, recover=1); acc['home_since'] = clock[0] - HT - 10; spy_exit(True)
    g['handle_home'](name, acc)
    check("2[%s] recover 1: no ExitAPP, reboot 1, recover 2, reboot_count+1, no EXIT" % name, exit_calls == [] and len(reboots) == 1 and acc['region'] is None and acc['recover_count'] == 2 and acc['reboot_count'] == 1 and acc['status'] == g['STATUS_HOME'])
    check("2[%s] reboot path: home_since and status_time reset (old values were stale)" % name, acc['home_since'] == clock[0] and acc['status_time'] == clock[0] and len(captures) == 1)
    # 3
    acc = reset(name); acc['home_since'] = clock[0] - HT - 10; spy_exit(False)
    g['handle_home'](name, acc)
    check("3[%s] strict False -> reboot, recover 0->1, CapturePic, status_time and home_since reset" % name, len(reboots) == 1 and acc['recover_count'] == 1 and acc['region'] is None and len(captures) == 1 and acc['status_time'] == clock[0] and acc['home_since'] == clock[0])
    # 4a
    acc = reset(name, reboot=4); acc['status_time'] = clock[0] - BT - 10; acc['home_since'] = clock[0] - 500; spy_exit(True)
    r = g['BackTitle'](acc)
    check("4a[%s] non-force RunningCheck False: no ExitAPP, reboot 1, recover+1, reboot_count 4->5, no EXIT" % name, r is False and exit_calls == [] and len(reboots) == 1 and acc['recover_count'] == 1 and acc['reboot_count'] == 5 and acc['status'] != g['STATUS_EXIT'])
    check("4a[%s] non-force reboot path: home_since and status_time reset" % name, acc['home_since'] == clock[0] and acc['status_time'] == clock[0] and len(captures) == 1)
    # 4b
    acc = reset(name); acc['status_time'] = clock[0] - BT - 10; spy_exit(True); g['RunningCheck'] = lambda *a, **k: True
    r = g['BackTitle'](acc)
    check("4b[%s] RunningCheck True: no ExitAPP/reboot, returns False" % name, r is False and exit_calls == [] and reboots == [])
    # 4b2: RunningCheck True must still continue to the later flow (not return early)
    acc = reset(name, region_map={('1778643797854.png', 0): False, ('1778643797854.png', 10): True}, recover=2); acc['status_time'] = clock[0] - BT - 10; spy_exit(True); g['RunningCheck'] = lambda *a, **k: True
    r = g['BackTitle'](acc)
    check("4b2[%s] RunningCheck True continues to final re-verify (returns True, recover reset)" % name, r is True and acc['recover_count'] == 0 and exit_calls == [] and reboots == [])
    # 4c: force must not consult RunningCheck, even when it would return True
    rc_calls = []
    acc = reset(name); acc['home_since'] = clock[0] - HT - 10; spy_exit(True)
    g['RunningCheck'] = lambda *a, **k: (rc_calls.append(1), True)[1]
    g['handle_home'](name, acc)
    check("4c[%s] force + RunningCheck True: still tier1, RunningCheck not called" % name, rc_calls == [] and len(exit_calls) == 1 and acc['recover_count'] == 1 and reboots == [])
    del rc_calls[:]
    acc = reset(name, recover=1); acc['home_since'] = clock[0] - HT - 10; spy_exit(True)
    g['RunningCheck'] = lambda *a, **k: (rc_calls.append(1), True)[1]
    g['handle_home'](name, acc)
    check("4c2[%s] force + recover>=1 + RunningCheck True: still reboot, RunningCheck not called" % name, rc_calls == [] and exit_calls == [] and len(reboots) == 1)
    # 5
    acc = reset(name, region=False); acc['home_since'] = clock[0] - HT - 10
    g['handle_home'](name, acc)
    check("5[%s] force + region None: EnterGame 0, reboot 1, recover 0->1, CapturePic, status_time and home_since reset" % name, enter_calls == [] and len(reboots) == 1 and acc['recover_count'] == 1 and len(captures) == 1 and acc['status_time'] == clock[0] and acc['home_since'] == clock[0] and acc['region'] is None)
    # 6
    acc = reset(name, region_map={('1778643797854.png', 0): True}, recover=1); acc['home_since'] = clock[0] - HT - 10; spy_exit(True)
    g['handle_home'](name, acc)
    check("6[%s] force + HOME marker: True, recover->0, no ExitAPP/reboot, status ENTER, home_since None" % name, acc['recover_count'] == 0 and exit_calls == [] and reboots == [] and acc['status'] == g['STATUS_ENTER'] and acc['home_since'] is None and captures == [])
    # 7
    acc = reset(name, region_map={('1778643797854.png', 0): True}, recover=3)
    r = g['BackTitle'](acc)
    check("7a[%s] early-return True resets recover" % name, r is True and acc['recover_count'] == 0)
    acc = reset(name, region_map={('1778643797854.png', 0): False, ('1778643797854.png', 10): True}, recover=3)
    r = g['BackTitle'](acc)
    check("7b[%s] final re-verify True resets recover" % name, r is True and acc['recover_count'] == 0)
    # 8a
    acc = reset(name, region=False); acc['home_since'] = clock[0] - 500; acc['status_time'] = clock[0] - 500
    def enter_ok(a=None, _acc=acc):
        enter_calls.append(a); _acc['region'] = FakeRegion()
    g['EnterGame'] = enter_ok
    r = g['BackTitle'](acc)
    check("8a[%s] region set after EnterGame: home_since & status_time(HOME) reset" % name, r is False and len(enter_calls) == 1 and acc['home_since'] == clock[0] and acc['status_time'] == clock[0])
    acc = reset(name, region=False); acc['status'] = g['STATUS_ENTER']; acc['home_since'] = clock[0] - 500; acc['status_time'] = clock[0] - 500
    def enter_ok2(a=None, _acc=acc):
        enter_calls.append(a); _acc['region'] = FakeRegion()
    g['EnterGame'] = enter_ok2
    g['BackTitle'](acc)
    check("8a2[%s] non-HOME status: status_time unchanged, home_since reset" % name, acc['home_since'] == clock[0] and acc['status_time'] == clock[0] - 500)
    # 8b
    acc = reset(name, region=False); acc['home_since'] = clock[0] - 500; acc['status_time'] = clock[0] - 500
    g['BackTitle'](acc)
    check("8b[%s] region still None: timers unchanged" % name, len(enter_calls) == 1 and acc['home_since'] == clock[0] - 500 and acc['status_time'] == clock[0] - 500)
    # 10
    acc = reset(name); acc['home_since'] = clock[0] - 10
    g['BackTitle'] = lambda a, force=False: (bt_force_calls.append(force), True)[1]
    g['handle_home'](name, acc)
    check("10[%s] not timed out: force False; BackTitle True -> ENTER, home_since None" % name, bt_force_calls == [False] and acc['status'] == g['STATUS_ENTER'] and acc['home_since'] is None)

# 9 ExitAPP
acc = reset('account1', region=False)
r = REAL_EXIT(acc, strict=True)
check("9a region None: False, no pic_click", r is False and pic_calls == [])
acc = reset('account1'); exit_seq.extend([True] * 20)
r = REAL_EXIT(acc, strict=True)
check("9b always present: exactly 5 clicks then False", r is False and pic_calls.count('1780566611497.png') == 5, str(pic_calls.count('1780566611497.png')))
acc = reset('account1'); exit_seq.extend([True, True, True, True, False])
r = REAL_EXIT(acc, strict=True)
check("9c 4 clicks then gone -> True", r is True and pic_calls.count('1780566611497.png') == 5)
acc = reset('account1'); exit_seq.extend([False])
r = REAL_EXIT(acc, strict=True)
check("9d zero clicks -> False", r is False)
acc = reset('account1'); exit_seq.extend([False])
check("9e strict=False zero iteration -> True (old)", REAL_EXIT(acc) is True)
acc = reset('account1'); exit_seq.extend([True, False])
check("9f strict=False click then gone -> True (old)", REAL_EXIT(acc) is True)
acc = reset('account1', region=False); exit_seq.extend([False])
check("9g strict=False region None still searches (old behavior unchanged)", REAL_EXIT(acc) is True and pic_calls.count('1780566611497.png') == 1)
print "RESULT:", ("ALL PASS" if not fails else "FAILURES: %s" % fails)
```

## 清除（O2(e) 一次性腳本 `o2b_stub_test.py`、`o2b_stub_test_v1.py`、`o2b_stub_output.txt`、`o2b_diff.txt`、`mut_target.py`、`qa_mut\`）

stub 測試腳本、變異測試驅動與其輸出檔已於 QA 最終確認後實際刪除（腳本全文與輸出已貼於上方 Evidence）。清除後 `ls`（session scratchpad，2026-10-04 09:30）：

```
-rw-r--r-- 1 <HOME-MACHINE> 197121 55558 Oct  4 03:03 PokeCard_HEAD.py
-rw-r--r-- 1 <HOME-MACHINE> 197121 55423 Oct  4 09:14 PokeCard_pre-edit2_workspace.py
-rw-r--r-- 1 <HOME-MACHINE> 197121 54606 Oct  4 03:03 PokeCard_pre-edit_workspace.py
```

說明：`PokeCard_pre-edit2_workspace.py` 是 O2(a)(g) 的 diff 基準（修改前工作區備份，sha256 `c0238d5f…e375`），其餘兩份屬前一個 Contract 的證據，三份均暫留至兩個 game-automation commit 與 `git diff -U0` 比對完成後再清除。

## (g) game-automation repo 的 HEAD 快照隔離 commit（2026-10-04，使用者授權 commit 並 push）

前置確認：commit 前 HEAD 尚無 `EnterGame` 程式碼，故先 commit `plans/pokecard-entergame-detect-per-account` 那份（`eb38844`），再於其上 commit 本份。

```
cbdda75 pokecard: BackTitle/home recovery ladder -- close the window and restart first, reboot only if still stuck
eb38844 pokecard: EnterGame(acc=None) detects account1/2 windows and launches only missing target accounts
6f132ef pokecard: close CRD window between RunSelfPVP(5) and RunPool(limit) phases
```

commit `cbdda75`（父 `eb38844`）`git diff-tree --stat`／`--name-only`：

```
 .../Sikulix-new/PokeCard.sikuli/PokeCard.py        | 62 ++++++++++++++--------
 1 file changed, 39 insertions(+), 23 deletions(-)
Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py
```

做法同上（HEAD blob → 套用本 Contract 的 8 處變更 → `hash-object --no-filters`（LF）→ 暫用 index → `commit-tree` → `update-ref` compare-and-swap（`eb38844`→`cbdda75` 之前的舊值為 `6f132ef`，兩個 commit 一次移動）→ 僅對該路徑 `reset`）。所有字串替換皆以「出現次數恰為 1（accounts 欄位為 2）」斷言，否則中止。

逐行比對：`diff -U0`（`eb38844` blob → 修改前工作區 `PokeCard_pre-edit2_workspace.py`）的 `+`／`-` 內容行 147 行；`diff -U0`（commit `cbdda75` blob → 最終工作區）的 `+`／`-` 內容行 147 行；`cmp` 輸出 `B IDENTICAL`——即使用者原有 WIP 逐字未變。commit blob `compile()`：`COMPILE_OK cB.py`。push 後 `git diff -U0 --ignore-cr-at-eol -- PokeCard.py`（工作區對新 HEAD）`+`／`-` 內容行為 147 行，與 push 前（工作區對舊 HEAD）的 WIP 行數相同。

push：`git push origin main` 與 `git push nas main`（皆 `6f132ef..cbdda75`）；`ls-remote` 三方一致：origin=cbdda753900f nas=cbdda753900f local=cbdda753900f。

## 最終清除（全部審核與 commit 完成後，2026-10-04）

見 `evidence/o1-audit.md` 末段「最終清除」：scratchpad 已清空（`ls -la` 僅剩 `.`、`..`）；O2(a)(g) 需要的基準副本已在 commit 與 `diff -U0` 逐行比對完成後刪除。
