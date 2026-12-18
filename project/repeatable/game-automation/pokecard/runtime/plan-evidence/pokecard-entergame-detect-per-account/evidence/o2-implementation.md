# O2 Evidence — 實作與靜態驗證（2026-10-04；game-automation repo 的 commit 見主檔 Evidence）

修改檔：`<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCard.sikuli\PokeCard.py`（folder mode，下次程序重啟才生效）。修改前工作區備份 md5 `38f5bec700b8f2fe5e037a40f4dd6280`，修改後（含 QA 執行後審核 D1 修正）md5 `0cf133df880a16f149100b59d4ca4aad`。P1 檢查：`tasklist` 無 java 行程、`RemoteRun_lock.txt` 不存在（PokeCard 未在運行）。

## 執行後審核修正記錄

QA 執行後審核（第 1 次）指出 D1：初版 `missing = [n for n in targets if n not in DetectWindows()]` 會對每個目標各呼叫一次 `DetectWindows()`（Contract O2(3) 要求「呼叫一次」）。已改為先 `running = DetectWindows()` 再計算 `missing`；stub 測試新增斷言（雙目標情境下 `DetectWindows` 總呼叫次數＝2：啟動前 1 次、等待逾時後 1 次；舊寫法會是 3）、邊界 X=799／800、`launching` log 順序，以及測試 7／7b 無 `EnterGame fail`。

## (a) diff：修改前工作區備份 vs 修改後工作區

兩個 hunk 皆在 `EnterGame` 區段內（`@@ -257,37 +257,60 @@` 與 `@@ -296,7 +319,7 @@`，後者僅 `RunningCheck(300)` → `WaitWindows(targets, 300)`）。`grep -c "^def "`：修改前工作區 41、HEAD 41、修改後 **43**（+2：`DetectWindows`、`WaitWindows`）。四個 `EnterGame()` 呼叫點仍為無參、未修改（修改後行號 332／1175／1258／1266）。

```diff
--- <USER-HOME>/AppData/Local/Temp/claude/C--ClaudeCode/56592815-b5d6-4e47-a174-05c253a296e0/scratchpad/PokeCard_pre-edit_workspace.py	2026-10-04 03:03:59.848603600 +0800
+++ <DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py	2026-10-04 03:11:47.339364500 +0800
@@ -257,37 +257,60 @@
         return False
     return True
 
-def EnterGame():
-    if RunningCheck():
+# plans/pokecard-entergame-detect-per-account（2026-10-04）：偵測各帳號視窗，只啟動缺窗的目標帳號
+def DetectWindows():
+    try:
+        matches = list(findAll("1783245393016.png"))
+    except:
+        matches = []
+    running = set()
+    for m in matches:
+        name = "account1" if m.getX() < 800 else "account2"
+        accounts[name]["region"] = Region(m.getX() - 3, m.getY() - 3, 516, 965)
+        running.add(name)
+        common.write_log("[DetectWindows] Save Region {} ({},{},516,965)".format(name, m.getX() - 3, m.getY() - 3), "detail")
+    return running
+
+def WaitWindows(names, timeout):
+    utility.OpenRemote()
+    start = time.time()
+    while True:
+        running = DetectWindows()
+        if all(n in running for n in names):
+            return True
+        if time.time() - start > timeout:
+            return False
+        sleep(1)
+
+def EnterGame(acc=None):
+    if acc is None:
+        targets = [n for n in sorted(accounts) if accounts[n]["enable"]]
+    else:
+        targets = [n for n in sorted(accounts) if accounts[n] is acc]
+    if not targets:
+        common.write_log('EnterGame: no target account')
+        return
+
+    if WaitWindows(targets, 20):
         return
 
     start = time.time()
+    running = DetectWindows()
+    missing = [n for n in targets if n not in running]
+    if not missing:
+        return
 
     # Sequential launch with 50s gap (prevent laptop overload)
-    for name in sorted(accounts):
-        acc = accounts[name]
-        if not acc["enable"]:
-            continue
+    for name in missing:
         common.write_log('EnterGame launching {}'.format(name))
-        utility.RunCMD(acc["path"], 50)
+        utility.RunCMD(accounts[name]["path"], 50)
 
-    if RunningCheck(600):
+    if WaitWindows(targets, 600):
         common.write_log('EnterGame OPEN {}s'.format(int(time.time() - start)))
         return
 
-    # Detect partial state: which game is actually running?
-    try:
-        partial = list(findAll("1783245393016.png"))
-    except:
-        partial = []
-
-    running_names = set()
-    for m in partial:
-        acc_name = "account1" if m.getX() < 800 else "account2"
-        accounts[acc_name]["region"] = Region(m.getX() - 3, m.getY() - 3, 516, 965)
-        running_names.add(acc_name)
-
-    missing = [n for n in sorted(accounts) if accounts[n]["enable"] and n not in running_names]
+    running = DetectWindows()
+    missing = [n for n in targets if n not in running]
     if not missing:
         return
 
@@ -296,7 +319,7 @@
     for name in missing:
         utility.RunCMD(accounts[name]["path"], 50)
 
-    if RunningCheck(300):
+    if WaitWindows(targets, 300):
         common.write_log('EnterGame retry OK')
         return
 
```

## (b) 規則 9a：新增行內註解

`sed -n 255,320p ... | grep "plans/\|commit [0-9a-f]\{7\}"` 輸出：

```
6:# plans/pokecard-entergame-detect-per-account（2026-10-04）：偵測各帳號視窗，只啟動缺窗的目標帳號
```

本區段連續註解區塊：指標註解 1 行；`# Sequential launch with 50s gap (prevent laptop overload)` 1 行（沿用舊註解）；`# Retry only the missing account` 1 行（沿用舊註解）。每個區塊 ≤1 行。

## (c)(d) 語法檢查與離線 stub 測試輸出（修正 D1 後重跑）

指令：`java -cp sikulix.jar org.python.util.jython <腳本>`（Jython 2.7b3，不開螢幕、不需 semaphore；`compile()` 只編譯、不載入執行；stub 以 `sys.modules` 放入 `sikuli`／`common`／`utility`，只 `exec` 最後一個 col-0 `try:` 之前的片段，exec 後把 `time` 換成假模組，`RunCMD` stub 可編程並讓對應帳號視窗出現）。

```
SYNTAX compile() OK
defs in snippet: 46
PASS 1 none present, no-arg: RunCMD a1 then a2 ['account1', 'account2']
PASS 2 both present: RunCMD 0 []
PASS 3 a1 present: RunCMD only a2 ['account2']
PASS 4 EnterGame(acc2), none present: only a2 ['account2']
PASS 5 EnterGame(acc1), a1 present: RunCMD 0 []
PASS 6a retry missing a2 then fail ['account1', 'account2', 'account2']
PASS 6b retry missing a2 then retry OK ['account1', 'account2', 'account2']
PASS 7 WaitWindows stub False; second DetectWindows sees both: silent return ['account1', 'account2']
PASS 7b first wait False but DetectWindows no missing: return, RunCMD 0 []
PASS 8a DetectWindows returns only found set(['account2'])
PASS 8b stale region kept 
PASS 8c WaitWindows(['account1'], 3) False with stale region 
PASS 9 x<800 -> account1, geometry (x-3,y-3,516,965) (503, 26, 516, 965)
PASS 9 x>=800 -> account2, geometry (1114, 26, 516, 965)
PASS 9 detail log written 
PASS 10a EnterGame('account1') string: RunCMD 0, log []
PASS 10b EnterGame(copied dict): RunCMD 0, log []
PASS 10c no enabled account: RunCMD 0, immediate []
PASS WaitWindows([]) True 
PASS D1 DetectWindows called exactly 2x total (1 before launch + 1 after wait), both-target case 2
PASS R-1 boundary x=799 -> account1, x=800 -> account2 set(['account1']) set(['account2'])
PASS R-1 launching log order account1 then account2 ['EnterGame launching account1', 'EnterGame launching account2']
PASS R-2 test7 has no 'EnterGame fail' 
PASS R-2 test7b has no 'EnterGame fail' 
PASS R-2 6a launching logs for both accounts at start ['EnterGame launching account1', 'EnterGame launching account2']
RESULT: ALL PASS
```

## 一次性腳本來源（執行完畢後已從 scratchpad 清除，清除後 `ls` 見 O1 Evidence 末段與主檔；此處僅留文字）

```python
# -*- coding: utf-8 -*-
import sys, types, codecs, time as _realtime
PC = r"<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCard.sikuli\PokeCard.py"

# ---------- syntax check: compile only ----------
src = codecs.open(PC, 'r', 'utf-8').read()
compile(src.replace(u"\r\n", u"\n").encode('utf-8'), "PokeCard.py", "exec")
print "SYNTAX compile() OK"

# ---------- stubs ----------
state = {'present': set(), 'calls': [], 'callno': {}, 'appear': {}}
clock = [1000.0]
logs = []
class FindFailed(Exception): pass
class Pat(object):
    def __init__(s, *a): pass
    def similar(s, x): return s
    def targetOffset(s, x, y): return s
class Reg(object):
    def __init__(s, *a): s.a = a
    def getX(s): return s.a[0]
    def getY(s): return s.a[1]
class M(object):
    def __init__(s, x): s.x = x
    def getX(s): return s.x
    def getY(s): return 29
    def highlight(s, n): pass
def findAll(img):
    if not state['present']: raise FindFailed()
    return [M(x) for x in sorted(state['present'])]
def sleep(s): clock[0] += s
sk = types.ModuleType('sikuli')
sk.Pattern = Pat; sk.Region = Reg; sk.FindFailed = FindFailed; sk.findAll = findAll
sk.sleep = sleep; sk.wait = sleep; sk.SCREEN = object()
sys.modules['sikuli'] = sk
cm = types.ModuleType('common')
cm.init_paths = lambda *a, **k: None
cm.LogPath = 'C:\tmp'; cm.LogFile = 'x'
cm.write_log = lambda m, *a: logs.append(m)
for n in ['pic_click', 'CapturePic', 'CheckDailyFinish', 'Semaphore']:
    setattr(cm, n, lambda *a, **k: None)
sys.modules['common'] = cm
def run_cmd(cmd, idle):
    acc = 'account1' if '-v 0' in cmd else 'account2'
    state['calls'].append(acc)
    n = state['callno'].get(acc, 0) + 1
    state['callno'][acc] = n
    if state['appear'].get((acc, n), True):
        state['present'].add(506 if acc == 'account1' else 1117)
    clock[0] += idle
ut = types.ModuleType('utility')
ut.RunCMD = run_cmd
ut.OpenRemote = lambda: None
sys.modules['utility'] = ut

idx = src.rfind(u"\ntry:\n")
g = {'__name__': 'x'}
exec compile(src[:idx + 1].encode('utf-8'), 'PokeCard.py', 'exec') in g
ft = types.ModuleType("time"); ft.time = lambda: clock[0]; ft.strftime = _realtime.strftime; ft.sleep = sleep
g['time'] = ft
ORIG_WAIT = g['WaitWindows']
accounts = g['accounts']
print "defs in snippet:", len([k for k, v in g.items() if hasattr(v, 'func_name')])

fails = []
def reset(present=(), appear=None, enable=(True, True)):
    state['present'] = set(present); state['calls'] = []; state['callno'] = {}
    state['appear'] = appear or {}
    del logs[:]
    clock[0] = 1000.0
    g['WaitWindows'] = ORIG_WAIT
    accounts['account1']['enable'], accounts['account2']['enable'] = enable
    accounts['account1']['region'] = None; accounts['account2']['region'] = None
def check(name, cond, extra=""):
    print ("PASS " if cond else "FAIL ") + name, extra
    if not cond: fails.append(name)
def has(sub): return any(sub in l for l in logs)

# 1
reset([]); g['EnterGame']()
check("1 none present, no-arg: RunCMD a1 then a2", state['calls'] == ['account1', 'account2'] and has('EnterGame OPEN'), str(state['calls']))
# 2
reset([506, 1117]); g['EnterGame']()
check("2 both present: RunCMD 0", state['calls'] == [] and not has('EnterGame OPEN'), str(state['calls']))
# 3
reset([506]); g['EnterGame']()
check("3 a1 present: RunCMD only a2", state['calls'] == ['account2'], str(state['calls']))
# 4
reset([]); g['EnterGame'](accounts['account2'])
check("4 EnterGame(acc2), none present: only a2", state['calls'] == ['account2'], str(state['calls']))
# 5
reset([506]); g['EnterGame'](accounts['account1'])
check("5 EnterGame(acc1), a1 present: RunCMD 0", state['calls'] == [], str(state['calls']))
# 6a
reset([], appear={('account2', 1): False, ('account2', 2): False}); g['EnterGame']()
check("6a retry missing a2 then fail", state['calls'] == ['account1', 'account2', 'account2'] and has("retry missing: ['account2']") and has('EnterGame fail') and not has('retry OK'), str(state['calls']))
# 6b
reset([], appear={('account2', 1): False, ('account2', 2): True}); g['EnterGame']()
check("6b retry missing a2 then retry OK", state['calls'] == ['account1', 'account2', 'account2'] and has("retry missing: ['account2']") and has('retry OK') and not has('EnterGame fail'), str(state['calls']))
# 7
reset([]); g['WaitWindows'] = lambda names, timeout: False; g['EnterGame']()
check("7 WaitWindows stub False; second DetectWindows sees both: silent return", state['calls'] == ['account1', 'account2'] and not has('retry missing') and not has('EnterGame OPEN'), str(state['calls']))
# 7b
reset([506, 1117]); g['WaitWindows'] = lambda names, timeout: False; g['EnterGame']()
check("7b first wait False but DetectWindows no missing: return, RunCMD 0", state['calls'] == [] and not has('EnterGame OPEN'), str(state['calls']))
# 8
reset([1117]); accounts['account1']['region'] = 'OLD'
r = g['DetectWindows']()
check("8a DetectWindows returns only found", r == set(['account2']), str(r))
check("8b stale region kept", accounts['account1']['region'] == 'OLD')
check("8c WaitWindows(['account1'], 3) False with stale region", g['WaitWindows'](['account1'], 3) is False)
# 9
reset([506]); g['DetectWindows']()
a1 = accounts['account1']['region']
reset([1117]); g['DetectWindows']()
a2 = accounts['account2']['region']
check("9 x<800 -> account1, geometry (x-3,y-3,516,965)", a1 is not None and a1.a == (503, 26, 516, 965), str(a1.a if a1 else None))
check("9 x>=800 -> account2, geometry", a2 is not None and a2.a == (1114, 26, 516, 965), str(a2.a if a2 else None))
check("9 detail log written", has('[DetectWindows] Save Region account2 (1114,26,516,965)'))
# 10
reset([]); g['EnterGame']("account1")
check("10a EnterGame('account1') string: RunCMD 0, log", state['calls'] == [] and has('no target account'), str(state['calls']))
reset([]); g['EnterGame'](dict(accounts['account1']))
check("10b EnterGame(copied dict): RunCMD 0, log", state['calls'] == [] and has('no target account'), str(state['calls']))
reset([], enable=(False, False)); g['EnterGame']()
check("10c no enabled account: RunCMD 0, immediate", state['calls'] == [] and has('no target account'), str(state['calls']))
# empty names
check("WaitWindows([]) True", ORIG_WAIT([], 5) is True)
# ---- added after QA execution review (D1, R-1, R-2) ----
# D1: first stage calls DetectWindows exactly once (no per-target re-evaluation)
cnt = [0]
orig_detect = g['DetectWindows']
def counting_detect():
    cnt[0] += 1
    return orig_detect()
reset([]); g['DetectWindows'] = counting_detect
g['WaitWindows'] = lambda names, timeout: False
g['EnterGame']()
g['DetectWindows'] = orig_detect
check("D1 DetectWindows called exactly 2x total (1 before launch + 1 after wait), both-target case", cnt[0] == 2, str(cnt[0]))
# R-1: boundary x values (799 -> account1, 800 -> account2)
reset([799]); r799 = g['DetectWindows']()
reset([800]); r800 = g['DetectWindows']()
check("R-1 boundary x=799 -> account1, x=800 -> account2", r799 == set(['account1']) and r800 == set(['account2']), "%s %s" % (r799, r800))
# R-1/R-2: launching logs content and order; no 'EnterGame fail' in tests 7/7b
reset([]); g['EnterGame']()
launch = [l for l in logs if l.startswith('EnterGame launching')]
check("R-1 launching log order account1 then account2", launch == ['EnterGame launching account1', 'EnterGame launching account2'], str(launch))
reset([]); g['WaitWindows'] = lambda names, timeout: False; g['EnterGame']()
check("R-2 test7 has no 'EnterGame fail'", not has('EnterGame fail'))
reset([506, 1117]); g['WaitWindows'] = lambda names, timeout: False; g['EnterGame']()
check("R-2 test7b has no 'EnterGame fail'", not has('EnterGame fail'))
reset([], appear={('account2', 1): False, ('account2', 2): False}); g['EnterGame']()
launch = [l for l in logs if l.startswith('EnterGame launching')]
check("R-2 6a launching logs for both accounts at start", launch == ['EnterGame launching account1', 'EnterGame launching account2'], str(launch))
print "RESULT:", ("ALL PASS" if not fails else "FAILURES: %s" % fails)
```

## (f) game-automation repo 的 HEAD 快照隔離 commit（2026-10-04，使用者授權 commit 並 push）

```
cbdda75 pokecard: BackTitle/home recovery ladder -- close the window and restart first, reboot only if still stuck
eb38844 pokecard: EnterGame(acc=None) detects account1/2 windows and launches only missing target accounts
6f132ef pokecard: close CRD window between RunSelfPVP(5) and RunPool(limit) phases
```

commit `eb38844`（父 `6f132ef`）`git diff-tree --stat`／`--name-only`：

```
 .../Sikulix-new/PokeCard.sikuli/PokeCard.py        | 67 +++++++++++++++-------
 1 file changed, 45 insertions(+), 22 deletions(-)
Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py
```

做法：取 HEAD blob（`6f132ef`，倉庫內以 LF 儲存）→ 只把 `EnterGame` 區段換成新版 → `git hash-object -w --no-filters` 寫 blob（LF）→ 暫用 index（`GIT_INDEX_FILE`）`read-tree`＋`update-index --cacheinfo`＋`write-tree`＋`commit-tree` → `git update-ref refs/heads/main <commit> 6f132ef`（compare-and-swap）→ 僅對該路徑 `git reset -q -- <path>` 同步 index；commit 前 `git diff --cached` 為空（無他人暫存內容）。

逐行比對（修改前工作區 = `PokeCard_pre-edit_workspace.py`、含 EnterGame 的版本 = `PokeCard_pre-edit2_workspace.py`，忽略 CR）：`diff -U0`（HEAD blob → 修改前工作區）的 `+`／`-` 內容行 147 行；`diff -U0`（commit `eb38844` blob → `PokeCard_pre-edit2_workspace.py`）的 `+`／`-` 內容行 147 行；`cmp` 輸出 `A IDENTICAL`——即使用者原有 WIP 逐字未變。commit blob `compile()`：`COMPILE_OK cA.py`。

push：`git push origin main` 與 `git push nas main`（皆 `6f132ef..cbdda75`，`eb38844` 為 `cbdda75` 的祖先，隨 BackTitle 那份一併推上）；`ls-remote` 三方一致：origin=cbdda753900f nas=cbdda753900f local=cbdda753900f。

## 最終清除（全部審核與 commit 完成後，2026-10-04）

見 `evidence/o1-audit.md` 末段「最終清除」：scratchpad 已清空；O2(f) 需要的基準副本已在 commit 與 `diff -U0` 逐行比對完成後刪除。

## 事後更正（2026-10-04 09:35，第一次實跑失敗）

**事實**：使用者在 commit `eb38844`／`cbdda75` push 後手動啟動 PokeCard。`PokeCard_2026-10-03_Log.txt`（主 log）：`09:35:21 PokeCard start` → `09:35:22 RunSelfPVP START win_target=5` → `09:35:24–09:35:50 OpenRemote`（Chrome 圖示／裝置清單／ASUS-BX303U 皆找到）→ `09:35:54_ExceptionException Error: all(): expected 0 args; got 1` → `RemoteRun_lock.txt deleted`。整輪 33 秒終止，`EnterGame` 一次 `RunCMD` 都沒發出。

**根因**：`WaitWindows` 內 `if all(n in running for n in names):` 的 `all`，在 `runsikulix -r` 的腳本全域命名空間被 SikuliX 暴露的 0 參數函式蓋掉（呼叫 `all(<generator>)` 得「expected 0 args; got 1」）。`DetectWindows()`（用 `set()`、`list()`）在同一次呼叫前已正常執行，只有 `all` 出事。

**為何 Evidence 與 QA 沒抓到**：stub 測試的 `sikuli` 是自製的最小模組，不含這個全域覆蓋；Jython 單獨 `from sikuli import *` 也不覆蓋 `all`（用 `java -cp sikulix.jar org.python.util.jython` 實測）。靜態驗證與 QA 審核都無法觀察到「folder mode 實際執行時的全域命名空間」。這正是 AGENT.md 規則 4／8 的限制：離線測試不能取代真實執行；**先前 O2 標 GREEN 的靜態驗證結論仍成立（邏輯測試皆通過），但「改動可在實機執行」這點在此之前沒有被證明，此次失敗是第 1 個真實樣本，結果是失敗。**

**修復（工作區，尚未 commit）**：`WaitWindows` 改為 `if set(names) <= running:`（`set` 已有實跑證據：舊 `EnterGame` 與 `DetectWindows` 都用）。

**修復後驗證**：重用原 stub 測試腳本（本檔上方腳本全文）並在 `exec` 前往 namespace 注入 `all = 0 參數函式` 模擬覆蓋：修復後 25 項 PASS／0 FAIL；對修復前的 `cbdda75` blob 執行同一測試，立即得到 `TypeError: _shadow_all() takes no arguments (1 given)`，與實機錯誤同型，證明測試現在能抓到此類問題。

**O3 狀態**：第 1 個真實樣本為失敗（RED，原因如上）；修復後須等下一次實跑才有新樣本。
