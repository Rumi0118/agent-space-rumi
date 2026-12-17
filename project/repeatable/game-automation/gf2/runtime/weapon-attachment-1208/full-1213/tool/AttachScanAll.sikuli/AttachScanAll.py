try:
    import random
    import datetime
    import os,time
    import shutil
    import re
    from java.lang import Runtime, ProcessBuilder
    # 先加上公用函式資料夾路徑然後 import 裡面的 common.py
    import sys
    sys.path.append(r"D:\Dropbox\ImageShare\Dropbox\Game\Sikulix.dota.v1.4\Sikulix-new\libs")
    import common
    sys.path.append(r"D:\Dropbox\ImageShare\Dropbox\Game\Sikulix.dota.v1.4\Sikulix-new\libs\utility.sikuli")
    import utility
    from sikuli import *

except Exception as e:
    import traceback
    err_msg = "Import Error: " + str(e)
    print(err_msg)  # 記錄詳細錯誤訊息 (0=>存檔並記log ,1=>只記log)
    traceback.print_exc()  # 印出完整 stack trace

# ----------------------------- Initial Items
day = datetime.date.today()
BasePath = r"D:\Dropbox\ImageShare\Dropbox\Game"
reset_hour=5

common.init_paths(BasePath, "GF2", reset_hour=reset_hour)

LogPath = common.LogPath
LogFile = common.LogFile

# 設定 semaphore 檔案的路徑 RemoteRun_lock
semaphore_file = os.path.join(LogPath, "RemoteRun_lock.txt")

# 活動一進入
MissionSpeEndDate1 = datetime.date(2026,12,30) # 伊利昂之圍·中篇 物資 12.10-12.30（此區塊用 <=）；items/todo-f3-iliad-event-1120
MissionSpeEnter1_run = True # True, False
MissionSpeEnter1 = Pattern("SpecialCard_Iliad.png").similar(0.90)
MissionSpeEnter2Enable = True
MissionSpeEnter2 = Pattern("SpecialLayer_IliadZhong.png").similar(0.90)
MissionSpeRepeatPage = Pattern("SpecialSupply_Iliad.png").similar(0.90)
MissionSpeRepeatEnter = Pattern("SpecialStage_AF15.png").similar(0.97)
# 活動二進入
MissionSpeStartDate2 = datetime.date(2026,12,18) # 下篇約 12/17 09:00 開，保險從 12/18 遊戲日起打
MissionSpeEndDate2 = datetime.date(2027,1,7) # 伊利昂之圍 活動結束 2027-01-06 18:59（此區塊用 <，1/6 當天仍執行）
MissionSpeEnter2_run = False # True, False（12/18 起要打下篇：先抓下篇物資關卡樣板、填好 MissionSpeRepeatEnter_2 與下列 Start 日期再改 True）
MissionSpeEnter1_2 = Pattern("SpecialCard_Iliad.png").similar(0.90) # 下篇與上篇同一張活動卡；下一層用 MissionSpeEnter2_2
MissionSpeEnter2Enable_2 = True
MissionSpeEnter2_2 = Pattern("SpecialLayer_IliadXia.png").similar(0.90) # 下篇入口（活動頁右下）
MissionSpeRepeatPage_2 = Pattern("SpecialSupply_Iliad.png").similar(0.90) # 下篇物資分頁是否同圖待 12/17 後實機確認
MissionSpeRepeatEnter_2 = Pattern("SpecialStage_FF15.png").similar(0.90) # XXX 舊永無島圖，下篇開後須換成下篇物資關卡樣板

# ----------------------------- base functions

# ----------------------------- game functions

def LoginCheck():
    if (common.pic_click("1753836949990.png", sec=0, method="exist", delay=3)):
        return True
    if (common.pic_click(Pattern("1753836960206.png").similar(0.80), sec=0, method="exist", delay=3)):
        return True
    if (common.pic_click("1753836972243.png", sec=0, method="exist", delay=3)):
        return True
    return False

def EnterGame(): # items/todo-entergame-startgame-click-loop-launcher-stuck-1122；2026-12-11 由 EnterGameNew2 晉升正名
    utility.OpenRemote()
    tmp=0
    if (exists(Pattern("1734311968999.png").similar(0.80))):
        common.savelog(1,'EnterGame','StartGF2Launcher')
        while (1>0):
            if (exists("1753836463116.png",10)):
                break
            if (not exists("1758330873564.png")):
                common.CapturePic(str(time.strftime('%H%M%S'))+"_EnterGameNoIcon")
                utility.RebootRemoteByChrome()
                utility.OpenRemote()
            else:
                doubleClick("1758330873564.png")
            if (exists("1722237985536.png",10)):
                click("1722237985536.png")
                break
            tmp=tmp+1
            if tmp>12:
                common.write_log("doubleClick game icon error")
                utility.RebootRemoteByChrome()
                break
        wait("1753836463116.png",30)
        sleep(3)
        tmp=0
        laps=0
        while (1>0):
            if (exists("1753836463116.png")):
                common.savelog(1,'EnterGame','StartGame')
                click("1753836463116.png")
                sleep(1)
                tmp=0
            common.pic_click("1753836816430.png", sec=0, method="exist", delay=3)
            common.pic_click("1722237985536.png", sec=0, method="exist", delay=3)
            common.pic_click("gf2-update-restart-confirm.png", sec=0, method="exist", delay=3) # 「資源更新完畢，需要重新啟動遊戲」提示的確認鈕（12-09 卡 8 分鐘）
            if (LoginCheck()):
                common.savelog(1,'EnterGame','LoginOk laps='+str(laps)) # 記錄正常登入的圈數，作為門檻調整依據
                break
            laps=laps+1
            if laps>=30: # 門檻無來源（使用者 2026-11-22 只裁示「一定次數」），依 LoginOk laps 與卡住截圖再調
                common.savelog(1,'EnterGame','StartGame stuck, restart launcher')
                common.CapturePic(str(time.strftime('%H%M%S'))+"_EnterGameStartLoop")
                common.pic_click("1753847720061.png", sec=10, method="exist", delay=3) # 關閉啟動器（同 ExitAPP）
                sleep(3)
                return EnterGame()
            tmp=tmp+1
            if tmp>360:
                type(Key.F4, Key.ALT)  # ALT+F4 關閉當前視窗

def GetRewardClick():
    common.pic_click("1753837175128.png", sec=14, method="exist", delay=3)
    common.pic_click("1753840890885.png", sec=0, method="exist", delay=3)
    common.pic_click("1754361946024.png", sec=0, method="exist", delay=3)
    common.pic_click("1765280699141.png", sec=0, method="exist", delay=3)

def DispatchPopupClose(stage, do_close=True):
    # plans/gf2-dispatch-milestone-state-flow（2026-10-17）：偵測物品詳情彈窗並記下是在哪個階段發現的；do_close=True 才點彈窗自己的 X
    if exists(Pattern("gf2-itemdetail-title.png").similar(0.90), 1):
        common.write_log("[LivingRoom] dispatch popup found at " + stage, "detail")
        common.CapturePic(str(time.strftime('%H%M%S'))+"_DispatchPopup")
        if do_close:
            common.pic_click(Pattern("gf2-itemdetail-title.png").similar(0.90).targetOffset(883,0), sec=10, method="wait", random_click=False)
            sleep(1)
            if exists(Pattern("gf2-itemdetail-title.png").similar(0.90), 0):
                common.write_log("[LivingRoom] dispatch popup still present after close at " + stage, "detail")
    return True

def DispatchScrollDiag():
    # plans/gf2-dispatch-scroll-diagnostic-frame（2026-10-16）：捲動後存證（原樣搬入 FLOW）
    hover(Location(960, 560))
    wheel(WHEEL_DOWN, 3)
    sleep(1)
    common.CapturePic(str(time.strftime('%H%M%S'))+"_DispatchScroll")
    return True

def DispatchDialogLoop():
    # plans/gf2-dispatch-milestone-state-flow（2026-10-18）：本週派遣收益對話框依畫面狀態轉移（彈窗→關閉；領取獎勵畫面→GetRewardClick；領取鈕→領取；都沒有→捲一次再看；最多 6 輪）
    if not exists(Pattern("gf2-dispatch-dialog-title.png").similar(0.90), 5):
        if exists("1753837175128.png", 3): # items/todo-livingroom-dispatch-confirm-optional-wait（2026-11-09）：點里程碑直接跳獲得道具畫面（無對話框）時先領掉
            common.write_log("[LivingRoom] dispatch state: reward without dialog", "detail")
            GetRewardClick()
            return True
        common.write_log("[LivingRoom] dispatch dialog not shown", "detail")
        return True
    scrolled = False
    for _i in range(6):
        if exists(Pattern("gf2-itemdetail-title.png").similar(0.90), 0):
            common.write_log("[LivingRoom] dispatch state: popup", "detail")
            DispatchPopupClose("state")
        elif exists("1753837175128.png", 0):
            common.write_log("[LivingRoom] dispatch state: reward", "detail")
            GetRewardClick()
        elif exists("1764694778770.png", 3 if _i == 0 else 0):
            common.write_log("[LivingRoom] dispatch state: claim", "detail")
            common.pic_click("1764694778770.png", sec=10, method="exist", delay=3)
            GetRewardClick()
        elif not scrolled:
            common.write_log("[LivingRoom] dispatch state: scroll", "detail")
            scrolled = True
            DispatchScrollDiag()
        else:
            common.write_log("[LivingRoom] dispatch state: settled", "detail")
            break
    return True

def FinishMission():
    if (common.pic_click("1753838850004.png", sec=0, method="exist", delay=3)):
        common.savelog(1,'FinishMission','Mission complete')
        GetRewardClick()
        common.pic_click("1753838966706.png", sec=10, method="wait", delay=3)
        return True
    return False

def FinishBattle(EnterPic):
    common.pic_click(EnterPic, sec=10, method="wait", delay=3)
    sleep(25)
    if (not common.pic_click("1753838636249.png", sec=10, method="exist", delay=3)):
        return "NoEnter"
    sleep(14)
#    common.pic_click("1753838678033.png", sec=10, method="wait", delay=3)
    tmp=0
    common.savelog(1,'FinishBattle','Wait mission complete')
    while (1>0):
        tmp=tmp+1
        if tmp>150:
            common.savelog(1,'FinishBattle','WhileForceBreak')
            break
        if (FinishMission()):
            common.savelog(1,'FinishBattle','Mission complete')
            return "Win"
#        if (exists(EnterPic,0)):
#            break
    common.CapturePic(str(time.strftime('%H%M%S'))+"_FinishBattle Fail")
    return "Lose"

def BackTitle():
    start_time = time.time()      # 記錄開始時間
    timeout = 15 * 60             # 15 分鐘（秒數）
    leave_try = 0
    dbg_shot = False #DBG
    if (common.pic_click("1758791257304.png", sec=0, method="exist", delay=3)):
        sleep(3)
    while (1>0):
        common.pic_click(Pattern("1763977167769.png").similar(0.90), sec=0, method="exist", delay=3) # 避免滑鼠移動讓按鈕變大
        # check title
        if (exists("1753837251289.png",0) or exists("1753847651417.png",0)):
            if (exists("1764217243900.png",0)):
                break
        # Login Get
        if (not dbg_shot and time.time() - start_time > 120): #DBG
            dbg_shot = True #DBG
            common.CapturePic(str(time.strftime('%H%M%S'))+"_BackTitleStuck2min") #DBG
        if time.time() - start_time > timeout:
            common.CapturePic(str(time.strftime('%H%M%S'))+"_BackTitleBeforeReboot") #DBG
            utility.RebootRemoteByChrome()
            start_time = time.time()      # 重設開始時間
            common.savelog(1,'BackTitle','WhileForceBreak_Reboot')
        EnterGame()
        LoginCheck()
        GetRewardClick()
        # 休息室 3D 場景離開：Esc 鍵 → 「是否離開活動層?」→ 確認
        # 保護：Esc+P+M 三圖示同時在才按 ESC；跳出的必須是該標題才點確認；每次 BackTitle 最多 3 次
        if (leave_try < 3 and exists(Pattern("1762055000003.png").similar(0.75),0)):
            leave_try = leave_try + 1
            type(Key.ESC)
            if (exists("1762055000004.png",5)):
                common.pic_click("1762055000002.png", sec=5, method="exist", delay=3)
                common.savelog(1,'BackTitle','LeaveLivingRoom')
            else:
                common.savelog(1,'BackTitle','LeaveLivingRoom NoDialog')
        # Normal Check
        common.pic_click("1758791257304.png", sec=0, method="exist", delay=3)
        common.pic_click("1753837333869.png", sec=0, method="exist", delay=3)
        common.pic_click("1753947942083.png", sec=0, method="exist", delay=3)
        common.pic_click(Pattern("1755150371864.png").similar(0.85), sec=0, method="exist", delay=3)
        common.pic_click("1753837222969.png", sec=0, method="exist", delay=3) # 活動公告 X
        common.pic_click("1753839090102.png", sec=0, method="exist", delay=3) # 每日要務 X
        common.pic_click("1766018300684.png", sec=0, method="exist", delay=3) # 每日要務 X
        # Battle Check
        FinishMission()

def EnterPage(checkIcon, enterPic):
    tmp=0
    while (not exists(checkIcon,10)):
        tmp=tmp+1
        if tmp>10:
            common.savelog(1,'EnterPage','WhileForceBreak')
            common.CapturePic(str(time.strftime('%H%M%S'))+"_EnterPageError")
            return False
        BackTitle()
        common.pic_click(enterPic, sec=10, method="exist", delay=3)
        sleep(5)
    return True

def EnterRewardPage():
    EnterPage("1754359550951.png", "1754359428680.png")

def EnterOperationsRoomPage():
    EnterRewardPage()
    common.pic_click(Pattern("1764308797771.png").targetOffset(141,266), sec=10, method="wait", random_click=False)

def RebootIfStuck(start_time):
    # 沿用 BackTitle 的 15 分鐘重開機
    if time.time() - start_time > 15 * 60:
        utility.RebootRemoteByChrome()
        return time.time()
    return start_time

def OpsClaimNew():
    # items/todo-livingroom-operations-claim-notfound-no-send-rerun-1128
    claim_pic = "1753837787588.png"
    state = {"countdown": False}
    def _Enter():
        EnterOperationsRoomPage()
        sleep(5)
        if exists(claim_pic, 10):
            return True
        if exists(Pattern("gf2-dispatch-countdown-bar.png").similar(0.97), 0):
            state["countdown"] = True
            common.savelog(1,'LivingRoom','Ops claim countdown running, retry before exit')
            return False
        common.CapturePic(str(time.strftime('%H%M%S'))+"_OpsClaimNotFound")
        return False
    def _Claim():
        common.pic_click(claim_pic, sec=10, method="wait", delay=3)
        sleep(5)
        return True
    def _Confirm():
        if exists("1753837863116.png", 10):
            common.pic_click("1753837863116.png", sec=10, method="wait", delay=3)
            common.CheckDailyFinish('GF2Send', "lock")
            common.savelog(1,'LivingRoom','Get operations room reawrd')
            return True
        return False
    FLOW = [
        {"name": "OpsRoom", "check": lambda: exists(claim_pic, 0), "action": _Enter},
        {"name": "Claim", "check": lambda: exists("1753837863116.png", 0), "action": _Claim},
        {"name": "Confirm", "check": lambda: False, "action": _Confirm},
    ]
    start_time = time.time()
    while True: # 規則10：失敗就復原重試
        if common.CheckDailyFinish('GF2Send', "exists"):
            return True
        if common.run_flow(FLOW, lambda: None):
            return True
        if state["countdown"]:
            return "countdown"
        common.savelog(1,'LivingRoom','Ops claim not done, BackTitle and retry')
        start_time = RebootIfStuck(start_time)
        BackTitle()
def LivingRoom():
    common.savelog(1,'LivingRoom','Start (New)')
    # 每日任務 "進去休息室一次"
    LivingRoomDailyEnterNew()
    common.savelog(1,'LivingRoom','Room end')
    # 收資源任務（規則 10／19：找不到不再 force break 讓整輪重跑，改 OpsClaimNew 逐級升級）
    ops_claim = OpsClaimNew()
    # 收生產資源
    EnterRewardPage()
    common.pic_click(Pattern("1764308797771.png").targetOffset(243,126), sec=10, method="wait", random_click=False)
    GetRewardClick()
    # 收過剩點數
    EnterRewardPage()
    common.pic_click(Pattern("1764308797771.png").targetOffset(242,68), sec=10, method="wait", random_click=False)
    common.pic_click("1764433355552.png", sec=10, method="wait", delay=3)
    common.pic_click("1764433372881.png", sec=10, method="wait", delay=3)
    common.savelog(1,'LivingRoom','Get dispatch revenue reawrd')
    # 收派遣次數獎勵
    if not exists(Pattern("1764308797771.png"), 0):
        BackTitle()
    EnterRewardPage()
    # plans/gf2-livingroom-dispatch-weekly-claim（2026-10-09）：進頁重試＋里程碑領取
    entered = False
    for _try in range(2):
        if _try == 1 and not exists(Pattern("1764308797771.png"), 0):
            entered = exists(Pattern("1764309017387.png"), 5)
            break
        common.pic_click(Pattern("1764308797771.png").targetOffset(141,245), sec=10, method="wait", random_click=False)
        if exists(Pattern("1764309017387.png"), 5):
            entered = True
            break
    if entered:
        common.CapturePic(str(time.strftime('%H%M%S'))+"_DispatchPageIn")
        for dx in (31, 139, 247, 355):
            # plans/gf2-dispatch-milestone-state-flow（2026-10-18）：對話框已開（標題在畫面上）就不再點里程碑；對話框內的狀態轉移見 DispatchDialogLoop
            FLOW = [
                {
                    "name": "OpenDialog",
                    "check": lambda: exists(Pattern("gf2-dispatch-dialog-title.png").similar(0.90), 0),
                    "action": lambda:
                        common.pic_click(Pattern("1764309017387.png").targetOffset(dx,49), sec=10, method="wait", random_click=False)
                        and (common.CapturePic(str(time.strftime('%H%M%S'))+"_DispatchM%d" % dx) or True), # plans/gf2-dispatch-click-frame-and-capturepic-path（2026-10-15）：點擊後存證
                },
                {"name": "DialogLoop", "check": lambda: False, "action": lambda: DispatchDialogLoop()},  # 迴圈內每輪重看畫面，沒有「做完了」的單一正向標記
            ]
            # items/todo-livingroom-dispatch-confirm-optional-wait（2026-11-14 依 11-09 裁示「看到哪個畫面就處理哪個」＋規則10逾時只重試）：每次嘗試前先看有沒有領取畫面擋著，有就先領；失敗重試最多 3 次
            # 2026-11-16 規則10：3 次失敗不得放棄整段；升級＝BackTitle 重進派遣頁再試，第 3 輪起先重開遠端機（沿用 BackTitle 同一升級手段），最多 4 輪
            _ok = False
            for _round in range(4):
                if _round > 0:
                    common.savelog(1,'LivingRoom','Dispatch M%d round %d failed, BackTitle and re-enter' % (dx, _round))
                    if _round == 3:
                        utility.RebootRemoteByChrome()
                    BackTitle()
                    EnterRewardPage()
                    common.pic_click(Pattern("1764308797771.png").targetOffset(141,245), sec=10, method="wait", random_click=False)
                    exists(Pattern("1764309017387.png"), 5)
                for _try in range(3):
                    if exists("1753837175128.png", 0):
                        common.write_log("[LivingRoom] dispatch state: reward before open M%d try %d" % (dx, _try + 1), "detail")
                        GetRewardClick()
                    if common.run_flow(FLOW, lambda: None):
                        _ok = True
                        break
                    common.write_log("[LivingRoom] dispatch milestone M%d failed try %d, retry" % (dx, _try + 1), "detail")
                if _ok:
                    break
            if not _ok:
                common.savelog(1,'LivingRoom','Dispatch M%d FAILED after 4 rounds incl. reboot' % dx) # 終點：升級用盡，記 log 後繼續下一個里程碑
                break
        common.CapturePic(str(time.strftime('%H%M%S'))+"_DispatchClaimed")
    else:
        common.write_log("[LivingRoom] dispatch confirm guard: not found after 2 tries, skip", "detail")
        common.CapturePic(str(time.strftime('%H%M%S'))+"_DispatchGuardFalse") # items/todo-livingroom-dispatch-confirm-optional-wait（2026-10-08）：else 分支存證
    BackTitle()
    common.savelog(1,'LivingRoom','Operations room end')
    # 收休息室好感度
    if (LivingRoomEnter()):
        # 澆水（state flow，含領種植獎勵與關面板）# items/todo-livingroom-water-tab-template-1101
        LivingRoomWater()
        common.savelog(1,'LivingRoom','Water end')
        type(Key.F3)
        sleep(5)
        if not exists("1767585456836.png", 0):
            common.CapturePic(str(time.strftime('%H%M%S'))+"_LivingRoomF3NotOpen") # items/todo-livingroom-f3-leave-activity-dialog-1105（2026-11-08）：F3後面板沒開才存證
        common.pic_click("1767585456836.png", sec=10, method="wait", delay=3)
        GetRewardClick()
        common.pic_click("1767585524934.png", sec=10, method="wait", delay=3)
        start_time = time.time()      # 記錄開始時間
        timeout = 15 * 60             # 15 分鐘（秒數）
        while (not exists("1768746358394.png")):
            if time.time() - start_time > timeout:
                common.savelog(1,'LivingRoom','Break room timeout')
                break
            common.pic_click(Pattern("1767586701821.png").targetOffset(-144,64))
            type(Key.ESC)
            sleep(8)
        common.pic_click("1767585566999.png", sec=10, method="wait", delay=3)
        common.savelog(1,'LivingRoom','Break room end')
    else:
        common.savelog(1,'LivingRoom','Break room not enter')
    BackTitle()
    return ops_claim


def LivingRoomDailyEnterNew():
    # 每日任務「進入休息室1次」state flow 版 # items/todo-livingroom-daily-enter-click-silent-skip-1107
    _name = Pattern("1764308585107.png").similar(0.80)
    def _openList():
        EnterRewardPage()
        wheel(Location(1150,600), Button.WHEEL_DOWN, 60)
        sleep(2)
        return exists(_name, 10)
    def _rowDone():
        _row = exists(_name, 0)
        if not _row:
            return False
        _c = _row.getCenter()
        _chk = Region(int(_c.x) + 1031 - 40, int(_c.y) - 16 - 40, 80, 80)
        return bool(_chk.exists("LRDailyDone.png", 0) or _chk.exists(Pattern("LRDailyClaim.png").similar(0.90), 0)) # 「領取」樣板用預設 0.7 會認到「前往」(0.704)
    def _click():
        common.pic_click(_name.targetOffset(1031,-16), sec=10, method="wait", random_click=False)
        common.CapturePic(str(time.strftime('%H%M%S'))+"_LRDailyClicked")
        sleep(8)
        common.CapturePic(str(time.strftime('%H%M%S'))+"_LRDaily8s")
        if exists("1753837175128.png", 0):
            GetRewardClick()
        if _rowDone():
            common.savelog(1,'LivingRoom','Daily enter row done after click')
            return True
        if not exists(_name, 0):
            common.savelog(1,'LivingRoom','Daily enter left list')
            return True
        return False
    FLOW = [{"name": "DailyEnter", "check": _rowDone, "action": _click}]
    start_time = time.time()
    first = True
    while True: # 規則10：做到有完成證據為止
        if _openList():
            if first and _rowDone():
                common.savelog(1,'LivingRoom','Daily enter already done, skip')
                break
            if common.run_flow(FLOW, lambda: None):
                break
            common.savelog(1,'LivingRoom','Daily enter still on list, retry')
        else:
            common.savelog(1,'LivingRoom','Daily enter row not found, retry')
            common.CapturePic(str(time.strftime('%H%M%S'))+"_LRDailyNoRow")
        first = False
        start_time = RebootIfStuck(start_time)
        BackTitle()
    BackTitle()


def LivingRoomEnter():
    # items/todo-livingroom-break-room-not-enter-120s-wait（2026-11-03）：活動層鈕點了沒生效、畫面仍在首頁，舊版白等 120 秒；
    # 改成標記沒出現且活動層鈕還在就再點，最多 3 次（正常 20~29 秒出現，每次等 45 秒）
    for _i in range(3):
        if _i == 0:
            common.pic_click("1767585021413.png", sec=10, method="wait", delay=3)
        elif exists("1767586701821.png", 0):
            return True
        elif exists("1767585021413.png", 0):
            common.savelog(1,'LivingRoom','Break room enter retry %d' % _i)
            common.pic_click("1767585021413.png", sec=10, method="wait", delay=3)
        if exists("1767586701821.png", 45):
            return True
    return False

def LivingRoomWater():
    # items/todo-livingroom-water-tab-template-1101；2026-12-11 由 LivingRoomWaterNew5 晉升正名
    state = {"already": False, "harvest": False}
    def _OpenPanel():
        for _i in range(4):
            if exists("gf2-water-panel-close.png", 0):
                break
            type(Key.F2)
            exists("gf2-water-panel-close.png", 20)
        return bool(exists("gf2-water-panel-close.png", 2))
    def _TabPlant():
        for _i in range(3):
            if exists("gf2-water-tab-selected.png", 0):
                break
            common.pic_click("1793420300001.png", sec=10, method="wait", delay=3)
            exists("gf2-water-tab-selected.png", 3)
        return bool(exists("gf2-water-tab-selected.png", 2))
    def _Go():
        if not exists("gf2-water-not-yet.png", 3):
            state["already"] = True
        common.pic_click("1793420300002.png", sec=10, method="wait", delay=3)
        for _i in range(18):
            if exists("1793420300003.png", 0) or exists("1793600000003.png", 0):
                return True
            if exists(Pattern("gf2-water-harvest-ready.png").similar(0.85), 0):
                state["harvest"] = True
                common.CapturePic(str(time.strftime('%H%M%S'))+"_WaterHarvestReady")
                common.savelog(1,'LivingRoom','Water harvest-ready, skip (user ruling 2026-11-15)')
                return True
            sleep(5)
        common.CapturePic(str(time.strftime('%H%M%S'))+"_WaterGoFail")
        return False
    def _CloseReward():
        # 收掉「獲得道具」彈窗與「種植獎勵」面板，回到澆水面板
        for _i in range(5):
            if exists("1753837175128.png", 1):
                GetRewardClick()
            elif exists(Pattern("gf2-plantreward-title.png").similar(0.85), 1):
                type(Key.ESC)
                sleep(3)
            else:
                return
        common.CapturePic(str(time.strftime('%H%M%S'))+"_RewardNotClosed")
    def _Reward():
        _CloseReward()
        if not exists(Pattern("1793600000002.png").similar(0.80), 3):
            common.savelog(1,'LivingRoom','Reward no gift icon')
            return
        for _i in range(3):
            common.pic_click(Pattern("1793600000002.png").similar(0.80), sec=3, method="exist", delay=2)
            if exists(Pattern("gf2-plantreward-title.png").similar(0.85), 10):
                break
        if not exists(Pattern("gf2-plantreward-title.png").similar(0.85), 0):
            common.CapturePic(str(time.strftime('%H%M%S'))+"_RewardPanelNotOpen")
            common.savelog(1,'LivingRoom','Reward panel not open')
            return
        if exists(Pattern("1793420300005.png").similar(0.90), 3):
            common.CapturePic(str(time.strftime('%H%M%S'))+"_RewardClaimable")
            common.pic_click(Pattern("1793420300005.png").similar(0.90), sec=10, method="wait", delay=3)
            if exists("1753837175128.png", 14):
                common.savelog(1,'LivingRoom','Reward claimed')
            else:
                common.CapturePic(str(time.strftime('%H%M%S'))+"_RewardNoItemPopup")
                common.savelog(1,'LivingRoom','Reward claim clicked, no item popup')
        else:
            common.savelog(1,'LivingRoom','Reward nothing to claim')
        _CloseReward()
    def _Invite():
        if not exists("1793600000003.png", 3):
            common.CapturePic(str(time.strftime('%H%M%S'))+"_InviteNoButton")
            common.savelog(1,'LivingRoom','Invite button not found')
            return
        if exists(Pattern("gf2-invite-locked.png").similar(0.90), 0):
            common.savelog(1,'LivingRoom','Invite locked')
            return
        for _i in range(3):
            common.pic_click("1793600000003.png", sec=3, method="exist", delay=2)
            if exists("1793600000004.png", 8):
                break
        if exists("1793600000004.png", 0):
            common.pic_click("1793600000007.png", sec=10, method="wait", delay=3)
            if not exists("1793600000004.png", 5):
                for _i in range(3):
                    if exists(Pattern("gf2-story-skip.png").similar(0.75), 10):  # 2026-11-19 舊 …006 對今天劇情背景僅 0.66
                        common.pic_click(Pattern("gf2-story-skip.png").similar(0.75), sec=3, method="exist", delay=3)
                    else:
                        break
                common.savelog(1,'LivingRoom','Invite confirmed')
            else:
                common.savelog(1,'LivingRoom','Invite pick screen still open')
        else:
            common.savelog(1,'LivingRoom','Invite pick screen not open')
    def _Verify():
        sleep(2)
        poured = bool(exists(Pattern("gf2-water-count-done.png").similar(0.92), 5))
        common.CapturePic(str(time.strftime('%H%M%S'))+("_WaterVerifyOk" if poured else "_WaterVerifyNotYet"))
        return poured
    def _Pour():
        if state["harvest"]:
            return True
        sleep(3)
        _Reward()
        _Invite()
        for _try in range(5):
            if not state["already"]:
                if common.pic_click("1793420300003.png", sec=10, method="wait", delay=3):
                    GetRewardClick()
                else:
                    common.savelog(1,'LivingRoom','Water pour button not clicked try %d' % (_try + 1))
            if _Verify():
                common.savelog(1,'LivingRoom','Water verified try %d' % (_try + 1))
                _Reward()
                return True
            common.savelog(1,'LivingRoom','Water verify failed try %d, retry' % (_try + 1))
            state["already"] = False
        return False
    FLOW = [
        {"name": "OpenPanel", "check": lambda: exists("gf2-water-panel-close.png", 0), "action": _OpenPanel},
        {"name": "TabPlant", "check": lambda: exists("gf2-water-tab-selected.png", 0), "action": _TabPlant},
        {"name": "Go", "check": lambda: exists("1793420300003.png", 0), "action": _Go},
        {"name": "Pour", "check": lambda: False, "action": _Pour},
    ]
    start_time = time.time()
    while True: # 規則10：失敗就復原重試
        state.update(already=False, harvest=False)
        ok = common.run_flow(FLOW, lambda: None)
        common.savelog(1,'LivingRoom','WaterNew5_Result ok=%s already=%s harvest=%s' % (ok, state["already"], state["harvest"]))
        if ok:
            break
        common.savelog(1,'LivingRoom','Water not done, retry')
        start_time = RebootIfStuck(start_time)
        BackTitle()
        LivingRoomEnter()
    def _OnPlantPage():
        return bool(exists("1793420300003.png", 0) or exists("1793600000003.png", 0) or exists(Pattern("gf2-water-count-done.png").similar(0.92), 0))
    for _i in range(3):
        type(Key.ESC)
        sleep(3)
        if not _OnPlantPage():
            break
    if _OnPlantPage():
        common.CapturePic(str(time.strftime('%H%M%S'))+"_WaterStillOnPlantPage")
        common.savelog(1,'LivingRoom','Water still on plant page after ESC')
    return ok or state["already"]

def Guild():
    # 2026-11-17 試作（items/todo-guild-daily-mission-noenter-silent-skip-1117.md）：
    # 舊 Guild() 在 FinishBattle 回 "NoEnter" 時靜默略過還印「完成」；這裡改成 NoEnter 就 BackTitle 重進重試（規則 10），舊函式原封保留。
    common.savelog(1,'GuildNew','Start')
    BackTitle()
    common.pic_click("1753838441447.png", sec=10, method="wait", delay=3)
    sleep(5)
    common.pic_click("1753838479564.png", sec=10, method="wait", delay=3)
    if (exists("1753838496194.png",10)):
        common.savelog(1,'GuildNew','Guild reward get')
        common.pic_click("1753838496194.png", sec=10, method="wait", delay=3)
        GetRewardClick()
    common.savelog(1,'GuildNew','Get guild reward')
    # 2026-11-17 使用者裁示：找不到入口就一直重試到成功（不設次數上限）；每 15 分鐘仍失敗就重開遠端機（與 BackTitle 同一套升級）
    attempt = 0
    retry_start = time.time()
    while True:
        attempt = attempt + 1
        if not exists("1753838567117.png", 0):
            BackTitle()
            common.pic_click("1753838441447.png", sec=10, method="wait", delay=3)
            sleep(5)
        common.pic_click("1753838567117.png", sec=10, method="wait", delay=3)
        if (exists("1753934759544.png",10)):
            common.savelog(1,'GuildNew','Guild daily mission finished already.')
            break
        result = FinishBattle("1753838602480.png")
        if result != "NoEnter":
            common.savelog(1,'GuildNew','FinishBattle ' + result + ' attempt ' + str(attempt))
            break
        common.CapturePic(str(time.strftime('%H%M%S'))+"_GuildNoEnter") # 保留：留下「找不到入口」當下畫面（11-17 早輪沒有畫面證據）
        common.savelog(1,'GuildNew','NoEnter retry ' + str(attempt))
        if time.time() - retry_start > 15 * 60:
            utility.RebootRemoteByChrome()
            retry_start = time.time()
            common.savelog(1,'GuildNew','NoEnter retry 15min_Reboot')
        BackTitle()
        common.pic_click("1753838441447.png", sec=10, method="wait", delay=3)
        sleep(5)
    common.savelog(1,'GuildNew','Complete guild daily mission')
    common.savelog(1,'GuildNew','Guild end')

def MarketEnter():
    EnterPage(Pattern("1754298548412.png").similar(0.80), "1753839239791.png")
    if (not exists("1753839324111.png",14)):
        common.pic_click("1753839349276.png", sec=14, method="wait", delay=3)
    else:
        common.pic_click("1753839324111.png", sec=10, method="wait", delay=3)

def MarketEnterFree(Item, Selected=None, TabRegion=None):
    # gf2/items/done-market-weekfree-flow-check-regression-fix.md（2026-09-18）：FLOW/STATE設計
    FLOW = [
        {
            "name": "Enter_ItemTab",
            # plans/gf2-market-freeitem-flow-check-fix（2026-09-19）：分頁列常駐，check 會誤判
            "check": lambda: False,
            # plans/gf2-market-weekfree-tier-selected-check（2026-10-07）：臻品已選中先探測
            "action": lambda:
                (Selected and TabRegion.exists(Pattern(Selected).similar(0.967), 3))
                or (common.pic_click(Item, sec=14, method="wait", delay=3, region=TabRegion) if TabRegion
                    else common.pic_click(Item, sec=14, method="wait", delay=3)),
        },
        {
            "name": "ClaimFree",
            "check": lambda: False,  # 沒有「今天已領過」的正向畫面標記，每次都真的驗證一次
            "action": lambda:
                common.pic_click(Pattern("1753839451945.png").similar(0.90), sec=10, method="find")
                and common.pic_click(Pattern("1753839451945.png").similar(0.90), sec=10, method="wait", delay=3)
                and common.pic_click("1753839474180.png", sec=10, method="wait", delay=3)
                and (GetRewardClick() or True),  # GetRewardClick() 沒有 return，恆強制視為成功
        },
    ]
    if common.run_flow(FLOW, lambda: MarketEnter()):
        common.savelog(1,'Market','Complete market daily buy')
    else:
        common.savelog(1,'Market','No free items found.')

def BuyResult():
        if (exists(Pattern("1763974410656.png").similar(0.90),10)):
            common.pic_click("1763974398599.png", sec=10, method="wait", delay=3)
            common.pic_click(Pattern("1763974410656.png").similar(0.90), sec=10, method="wait", delay=3)
            GetRewardClick()
            sleep(5)
            common.savelog(1,'Market','Market Buy.')
            return True
        elif (exists(Pattern("1763975344476.png").similar(0.80),10)):
            common.savelog(1,'Market','Market Buy empty.')
            return False
        else:
            common.savelog(1,'Market','Market Buy fail skip.')
            return False

def MarketLivingRoom(): 
    tmp=0
    while True:
        tmp=tmp+1
        if tmp>14:
            common.savelog(1,'MarketLivingRoom','over')
            break
        MarketEnter()
        common.pic_click("1763974073123.png", sec=10, method="wait", delay=3)
        common.pic_click(Pattern("1763974096551.png").similar(0.90), sec=10, method="wait", delay=3)
        common.pic_click(Pattern("1763974170519.png").similar(0.90).targetOffset(318,74), sec=10, method="wait", random_click=False)
        if (not BuyResult()):
            break

def MarketSingleBuy(Page, Item):
    MarketEnter()
    common.pic_click("1763974073123.png", sec=10, method="wait", delay=3)
    common.pic_click(Page, sec=10, method="wait", delay=3)
    sleep(5)
    hover("1763979559273.png")
    common.pic_click(Item, sec=10, method="wait", delay=3)
    BuyResult()

def MarketListBuyAll():
    items = [("1773072126197.png", "Furniture"), ("1773072302284.png", "Guild"), ("1773072313530.png", "Scheduling"),
             ("1773072322892.png", "Info"), ("1773072332639.png", "Mind"), ("1773072342778.png", "Prople")]
    entered = False
    for Page, Item in items:
        if (not entered) or (not exists(Page, 10)):
            MarketEnter()
            common.pic_click("1773071857741.png", sec=10, method="wait", delay=3)
            entered = True
        common.pic_click(Page, sec=10, method="wait", delay=3)
        sleep(5)
        hover("1763979559273.png")
        if (exists("1773071952285.png",10)):
            common.pic_click("1773071952285.png", sec=10, method="wait", delay=3)
            common.pic_click("1773071984984.png", sec=10, method="wait", delay=3)
            common.savelog(1,'Market',Item + 'buy success')
            entered = False
        else:
            common.savelog(1,'Market',Item + 'buy not found')

def Market():
    common.savelog(1,'Market','Start')
    common.savelog(1,'Market','Week free') # 每周獎勵
#    MarketEnterFree("1754298782335.png")
    MarketEnterFree("1783304109419.png", "1791303854742.png", Region(612,130,250,60))
    common.savelog(1,'Market','Daily free') # 每日獎勵
    MarketEnterFree("1753839431793.png")
    common.savelog(1,'Market','Buy List') # 每周班組商店
    MarketListBuyAll()

def EventCoinSpendNew():
    # state flow 版；規格見 gf2/runtime/OPERATION-DETAILS.md「EventCoinSpend」
    common.savelog(1,'EventCoinSpend','Start')
    st = {"spent": 0, "pressed": False}
    def _openDialog():
        click(Location(493,277)) # 左上角第一張卡
        return bool(exists("gf2-evshop-buy-btn.png", 5))
    def _buy():
        common.pic_click("gf2-evshop-max-btn.png", sec=5, method="exist", delay=1)
        common.pic_click("gf2-evshop-buy-btn.png", sec=5, method="wait", delay=2)
        st["pressed"] = True
        return bool(exists("gf2-evshop-got-title.png", 10))
    def _closeReward():
        click(Location(960,1000)) # 點擊空白處關閉獲得道具
        sleep(3)
        st["spent"] += 1
        common.savelog(1,'EventCoinSpend','Bought first item')
        return True
    FLOW = [{"name": "OpenDialog", "check": lambda: exists("gf2-evshop-buy-btn.png", 0), "action": _openDialog},
            {"name": "Buy", "check": lambda: exists("gf2-evshop-got-title.png", 0), "action": _buy},
            {"name": "CloseReward", "check": lambda: False, "action": _closeReward}]
    def _spendTab():
        # True = 這一頁有證據確定買不了；False = 畫面認不出來，要重進商店
        while True:
            st["pressed"] = False
            if common.run_flow(FLOW, lambda: None):
                continue
            if exists("gf2-evshop-buy-btn.png", 2):
                if not st["pressed"]:
                    continue
                common.CapturePic(str(time.strftime('%H%M%S'))+"_EventCoinNotEnough")
                common.pic_click("gf2-evshop-cancel-btn.png", sec=5, method="wait", delay=2)
                common.savelog(1,'EventCoinSpend','Tab done: coin not enough')
                return True
            if exists("gf2-evshop-got-title.png", 0):
                continue
            if exists("gf2-evshop-screen.png", 3):
                if st["pressed"]:
                    continue
                common.CapturePic(str(time.strftime('%H%M%S'))+"_EventCoinNoDialog")
                common.savelog(1,'EventCoinSpend','Tab done: first item cannot open (sold out)')
                return True
            return False
    idx = -1
    while True: # 一間一間做到沒有下一個「限時」徽章
        idx += 1
        done = False
        while not done: # 規則10：認不出畫面只重進不跳過
            MarketEnter()
            if not common.pic_click("gf2-market-barter-rail.png", sec=10, method="exist", delay=3):
                common.savelog(1,'EventCoinSpend','Barter rail not found, retry')
                common.CapturePic(str(time.strftime('%H%M%S'))+"_EventCoinNoBarterRail")
                BackTitle()
                continue
            sleep(3)
            badges = []
            try:
                for m in findAll(Pattern("gf2-barter-limited-badge.png").similar(0.85)):
                    badges.append((m.getY(), m.getX(), m))
            except:
                badges = []
            badges.sort(key=lambda t: (t[0] // 40, t[1]))
            if idx >= len(badges):
                common.savelog(1,'EventCoinSpend','No more event shop, shops=' + str(len(badges)))
                BackTitle()
                break
            click(badges[idx][2])
            sleep(5)
            done = True
            for tab_y in (193, 290): # 上篇、下篇頁籤；只有一頁的活動點第二格沒有作用
                click(Location(212, tab_y))
                sleep(3)
                common.savelog(1,'EventCoinSpend','Shop=' + str(idx+1) + ' tab_y=' + str(tab_y))
                if not _spendTab():
                    common.savelog(1,'EventCoinSpend','Unknown screen, re-enter shop')
                    common.CapturePic(str(time.strftime('%H%M%S'))+"_EventCoinUnknown")
                    done = False
                    break
            BackTitle()
        if not done:
            break
    common.savelog(1,'EventCoinSpend','End, purchases=' + str(st["spent"]))
    return st["spent"]

def MissionSpe():
    common.savelog(1,'MissionSpe','Start')
    EnterPage("1753839932534.png", "1753839789616.png")
    common.pic_click("1753839932534.png", sec=10, method="wait", delay=3)
    wait(10)
    common.pic_click("1753840012312.png", sec=10, method="wait", delay=3)
    if (not exists("1753840102959.png",10)):
        if (exists(Pattern("1753840033170.png").similar(0.80),10)):
            common.pic_click("1753840033170.png", sec=10, method="wait", delay=3)
            GetRewardClick()
            common.savelog(1,'MissionSpe','Get frontline pushing reward')
        else:
            common.savelog(1,'MissionSpe','No reward')
    else:
        common.pic_click("1753840102959.png", sec=10, method="wait", delay=3)
        common.savelog(1,'MissionSpe','Frontline pushing deployment')
    # 活動每天三場資源 
    game_day = common.get_game_day(reset_hour)
    if MissionSpeEnter1_run and game_day <= MissionSpeEndDate1: # 到期日當天仍執行（items/todo-f3-special-event-dates 2026-10-07）
        EnterPage("1753839932534.png", "1753839789616.png")
        if (common.pic_click(MissionSpeEnter1, sec=10, method="exist", delay=3)): # 每次新活動要重抓
            if MissionSpeEnter2Enable:
                common.pic_click(MissionSpeEnter2, sec=10, method="wait", delay=3) # 沒有這一層的話再註解掉
            common.pic_click(MissionSpeRepeatPage, sec=10, method="wait", delay=3) # 物資全完成後再重抓圖
            if (common.pic_click(MissionSpeRepeatEnter, sec=10, method="exist", delay=3)): # 物資全完成後再重抓圖
                common.pic_click("1753840552895.png", sec=10, method="wait", delay=3)
                common.pic_click("1753840575956.png", sec=10, method="wait", delay=3)
                common.pic_click("1753840575956.png", sec=10, method="wait", delay=3)
                common.pic_click("1753840599708.png", sec=10, method="wait", delay=3)
                sleep(14)
                GetRewardClick()
        common.savelog(1,'MissionSpe','Complete MissionSpe daily mission')
        BackTitle()
        common.savelog(1,'MissionSpe','Guild end')
    # 活動同時來兩個每天三場資源 
    if MissionSpeEnter2_run and MissionSpeStartDate2 <= game_day < MissionSpeEndDate2:
        EnterPage("1753839932534.png", "1753839789616.png")
        if (common.pic_click(MissionSpeEnter1_2, sec=10, method="exist", delay=3)): # 每次新活動要重抓
            if MissionSpeEnter2Enable_2:
                common.pic_click(MissionSpeEnter2_2, sec=10, method="wait", delay=3) # 沒有這一層的話再註解掉
            common.pic_click(MissionSpeRepeatPage_2, sec=10, method="wait", delay=3) # 物資全完成後再重抓圖
            if (common.pic_click(MissionSpeRepeatEnter_2, sec=10, method="exist", delay=3)): # 物資全完成後再重抓圖
                common.pic_click("1753840552895.png", sec=10, method="wait", delay=3)
                common.pic_click("1753840575956.png", sec=10, method="wait", delay=3)
                common.pic_click("1753840575956.png", sec=10, method="wait", delay=3)
                common.pic_click("1753840599708.png", sec=10, method="wait", delay=3)
                sleep(14)
                GetRewardClick()
        common.savelog(1,'MissionSpe_2','Complete MissionSpe daily mission')
        BackTitle()
        common.savelog(1,'MissionSpe','Guild end')

def read_number_by_image_matching(region):
#    從 Region 中比對所有 digit_0.png ~ digit_9.png
#    根據 X 座標排序，組合成完整數字，回傳 int
    # 初始化
    digit_0 = "1753843072199.png"
    digit_1 = "1753843088511.png"
    digit_2 = "1753843137561.png"
    digit_3 = "1753843150452.png"
    digit_4 = "1753843164556.png"
    digit_5 = "1753843174830.png"
    digit_6 = "1753843192448.png"
    digit_7 = "1753843206325.png"
    digit_8 = "1753843223293.png"
    digit_9 = "1753843361407.png"
    matches = []

    region.highlight(1)  # 顯示掃描區域

    # 數字圖片對應的變數名與數字值
    digit_images = {
        0: digit_0,
        1: digit_1,
        2: digit_2,
        3: digit_3,
        4: digit_4,
        5: digit_5,
        6: digit_6,
        7: digit_7,
        8: digit_8,
        9: digit_9
    }

    for digit, image_path in digit_images.items():
        pattern = Pattern(image_path).similar(0.85)
        try:
            found = region.findAll(pattern)
            for m in found:
                matches.append((m.getX(), digit))
        except FindFailed:
            # No match for this digit, skip
            continue

    if not matches:
        common.write_log("Failed to recognize any number")
        return None

    # 根據 X 軸排序
    matches.sort(key=lambda x: x[0])

    # 組合數字字串並轉 int
    number_str = ''.join(str(d) for x, d in matches)
    common.savelog(1,'NumberOCR',number_str)
    return int(number_str)

PVP_SLOT_X = [290, 570]  # 左邊數來第一位、第二位的卡片 X（卡片間距 280）

def PVP_SlotDone(x0):
    # 該位置卡片已「挑戰成功」（灰階、不能再打）
    return Region(x0-20,480,260,70).exists(Pattern("1793600000001.png").similar(0.85), 1) is not None

def PVP_PickSlot():
    # 依序看第一位、第二位：已打過的跳過，戰力 <=20000 的回傳 ("less", x0)，否則 ("greater"/"none", None)
    any_greater = False
    for x0 in PVP_SLOT_X:
        if PVP_SlotDone(x0):
            common.savelog(1,'PVP_PickSlot','slot x=' + str(x0) + ' already done')
            continue
        result = PVP_NumberOCR(x0)
        if result == "less":
            common.savelog(1,'PVP_PickSlot','pick slot x=' + str(x0))
            return "less", x0
        if result == "greater":
            any_greater = True
    if any_greater:
        return "greater", None
    return "none", None

def PVP_NumberOCR(x0=290):
    # 定義 OCR 區域，這裡你可以用 Region(x, y, w, h)
    region = Region(x0,580,100,30)
    region.highlight(2)
    number = read_number_by_image_matching(region)
    
    if number is not None:
        common.write_log("Recognized number:", number)
        # 你現在可以比較大小
        if number > 20000:
            common.write_log("number more then 20000")
            #popup("greater: "+ str(number))
            return "greater"
        else:
            common.write_log("number less then 20000")
            #popup("less: "+ str(number))
            return "less"
    else:
        common.write_log("Failed to recognize any number.")
        #popup("no number")
        return "none"

def MissionPVPEnter():
    BackTitle()
    common.pic_click("1753837251289.png", sec=10, method="wait", delay=3)
    sleep(5)
    common.pic_click("1753840793977.png", sec=10, method="wait", delay=3)
    sleep(5)
    common.pic_click("1753840816713.png", sec=10, method="wait", delay=3)
    GetRewardClick()
    if (exists("gf2-pvp-newcycle-continue.png",3)):
        common.savelog(1,'MissionPVP','NewCycleOverlay clicked')
        common.pic_click("gf2-pvp-newcycle-continue.png", sec=5, method="wait", delay=3)
    if (exists(Pattern("1753949595368.png").similar(0.90),5)):
        common.savelog(1,'MissionPVP','Already complete')
        return True
    return False

def MissionPVPreflashList(): 
    common.pic_click("1753845447163.png", sec=10, method="wait", delay=3)
    if (exists("1753949149123.png",14)):
        common.pic_click("1753949163433.png", sec=10, method="wait", delay=3)
        common.savelog(1,'Mission',"Free reflash limit reached.")
        return False
    else:
        common.savelog(1,'Mission',"Mission success reflash list")
        return True

def MissionPVP():
    battle_count = 0
    reflash_count = 0
    success_count = 0
    max_success = 3
    try_count = 0
    max_try = 10  # 最大嘗試次數
    
#    MissionPVPEnter()
#    common.pic_click("1764434043302.png", sec=10, method="wait", delay=3)
    
    while success_count < max_success and try_count < max_try:
        if (not exists("1753845447163.png",10)):
            if MissionPVPEnter():
                common.savelog(1,'Mission',"PVP daily progress complete, skip battles")
                break
            common.pic_click("1753840933456.png", sec=10, method="wait", delay=3)
        if (exists("1753845387440.png",10)):
            if MissionPVPreflashList():
                reflash_count += 1
            else:
                break
        else:
            result, slot_x = PVP_PickSlot()

            if result == "greater":
                if MissionPVPreflashList():
                    reflash_count += 1
                else:
                    break
            elif result == "less":
                tmp = 0
                while (not exists("1753844625145.png",10)):
                    tmp += 1
                    if tmp>10:
                        common.savelog(1,'EnterPVPBattle','WhileForceBreak')
                        common.CapturePic(str(time.strftime('%H%M%S'))+"_EnterEnterPVPBattle")
                        break
                    if (not exists("1753845447163.png",10)):
                        MissionPVPEnter()
                        common.pic_click("1753840933456.png", sec=10, method="wait", delay=3)
                    region = Region(slot_x,380,100,230)
                    region.highlight(2)
                    if region.exists("1753844501937.png", 5):
                        common.write_log("Button found in the specified region!")
                        region.click("1753844501937.png")
                    else:
                        common.write_log("Button not found in the specified region.")
                fb_result = FinishBattle("1753844625145.png")
                if (fb_result == "Win"):
                    success_count += 1
                    common.savelog(1,'Mission',"FinishBattle success count: " + str(success_count))
                elif (fb_result == "Lose"):
                    common.savelog(1,'Mission',"FinishBattle Fail")
                elif (fb_result == "NoEnter"):
                    common.savelog(1,'Mission',"MissionPVP battle limit reached.")
                    break
                battle_count += 1
            else:
                common.savelog(1,'Mission',"PVP OCS fail")
                common.CapturePic(str(time.strftime('%H%M%S'))+"_OCSfail")
            try_count += 1
            wait(1)  # 等待1秒，避免頻繁執行
    MissionPVPTail()

def MissionPVPNew():
    # items/todo-missionpvp-limit-reached-mid-run-button-found-idle-loop-1211（state flow 版）
    state = {"success": 0, "slot": None, "end": None, "since": time.time()}
    def _reflash():
        if not MissionPVPreflashList():
            state["end"] = "reflash limit"
    def _List():
        if exists("1753845447163.png",10):
            return True
        if MissionPVPEnter():
            common.savelog(1,'Mission',"PVP daily progress complete, skip battles")
            state["end"] = "complete"
            return False
        common.pic_click("1753840933456.png", sec=10, method="wait", delay=3)
        return True
    def _Pick():
        if Region(1650,45,200,55).exists(Pattern("gf2-pvp-ticket-0of3.png").similar(0.95), 2):
            common.savelog(1,'Mission',"MissionPVP ticket 0/3, stop")
            state["end"] = "no ticket"
            return False
        if exists("1753845387440.png",10):
            _reflash()
            return False
        result, slot_x = PVP_PickSlot()
        if result == "greater":
            _reflash()
            return False
        if result != "less":
            common.savelog(1,'Mission',"PVP OCS fail")
            common.CapturePic(str(time.strftime('%H%M%S'))+"_OCSfail")
            return False
        state["slot"] = slot_x
        return True
    def _Prep():
        for _i in range(10):  # 沿用舊版圈數
            if exists("1753844625145.png",10):
                return True
            if not exists("1753845447163.png",10):
                return False
            # 剛打贏的卡片「挑戰成功」有時較晚出現，選卡當下看不到；出現了就回列表重選
            if PVP_SlotDone(state["slot"]):
                common.savelog(1,'Mission',"PVP picked slot already done, pick again")
                return False
            region = Region(state["slot"],380,100,230)
            region.highlight(2)
            if region.exists("1753844501937.png", 5):
                common.write_log("Button found in the specified region!")
                region.click("1753844501937.png")
            else:
                common.write_log("Button not found in the specified region.")
        common.savelog(1,'EnterPVPBattle','WhileForceBreak')
        common.CapturePic(str(time.strftime('%H%M%S'))+"_EnterEnterPVPBattle")
        return False
    def _Battle():
        fb_result = FinishBattle("1753844625145.png")
        if fb_result == "Win":
            state["success"] += 1
            common.savelog(1,'Mission',"FinishBattle success count: " + str(state["success"]))
        elif fb_result == "Lose":
            common.savelog(1,'Mission',"FinishBattle Fail")
        else:
            common.savelog(1,'Mission',"MissionPVP FinishBattle NoEnter, retry")
            return False
        state["since"] = time.time()
        return True
    FLOW = [
        {"name": "List", "check": lambda: exists("1753845447163.png",0), "action": _List},
        {"name": "Pick", "check": lambda: False, "action": _Pick},
        {"name": "Prep", "check": lambda: exists("1753844625145.png",0) and state["slot"] is not None, "action": _Prep},
        {"name": "Battle", "check": lambda: False, "action": _Battle},
    ]
    while state["end"] is None: # 結束依據：三勾／門票 0/3／刷新用完
        common.run_flow(FLOW, lambda: None)
        if state["end"] is None and RebootIfStuck(state["since"]) != state["since"]:
            BackTitle()
            state["since"] = time.time()
        wait(1)
    MissionPVPTail()

def MissionPVPTail():
    MissionPVPEnter()
    if (common.pic_click(Pattern("1753949450759.png").similar(0.90), sec=10, method="exist", delay=3)):
        GetRewardClick()
        common.savelog(1,'Mission',"PVP get reward")
    if exists("1764694874713.png", 3):
        common.savelog(1,'MissionPVPTail','already on schedule tab screen, skip enter')
    else:
        MissionPVPEnter()
    common.pic_click("1764694874713.png", sec=10, method="wait", delay=3)
    if (common.pic_click("1764694900601.png", sec=10, method="exist", delay=3)):
        GetRewardClick()
        common.savelog(1,'Mission',"PVP get schedule reward")

def Mission():
    common.savelog(1,'Mission','Start')
    # 每日 PVP 三場
    MissionPVPNew()
    BackTitle()
    common.savelog(1,'Mission','Market end')

def GetRewardFar():
    if (EnterPage("1764309635022.png", "1754359440904.png")):
        common.pic_click("1754359773529.png", sec=10, method="wait", delay=3)
        if (exists("1754359793174.png",5)):
            common.pic_click("1754359793174.png", sec=10, method="wait", delay=3)
            common.savelog(1,'GetRewardFar','Get Action')
        common.pic_click("1754359833504.png", sec=10, method="wait", delay=3)
        if (common.pic_click("1754359851211.png", sec=5, method="exist", delay=3) or common.pic_click("1778046278143.png", sec=5, method="exist", delay=3)):
            common.pic_click("1754359936237.png", sec=10, method="wait", delay=3)
            tmp = 0
            while common.pic_click("1755574967376.png", sec=10, similarity=0.88):
                if exists("1781015492220.png", 3):
                    common.pic_click("1781015492220.png", sec=10, method="wait", delay=3)
                common.pic_click("1755575009965.png", sec=10, method="wait", delay=3)
                tmp += 1
                if tmp > 10:
                    common.write_log('GetRewardFar force break')
                    break
            GetRewardClick()
            common.savelog(1,'GetRewardFar','Get All')

def GetReward():
    common.savelog(1,'GetReward','Start')
    EnterRewardPage()
    if (exists("1754359611421.png",5)):
        common.pic_click("1754359611421.png", sec=10, method="wait", delay=3)
        if (exists("1754359655007.png", 10)): # items/todo-getreward-daily-claimall-not-found（2026-11-08）：先看有沒有領取全部再點
            common.pic_click("1754359655007.png", sec=10, method="wait", delay=3)
        GetRewardClick()
        common.savelog(1,'GetRewardDaily','Complete')
    GetRewardFar()
    if (EnterPage("1755243738857.png","1753847651417.png")):
        common.pic_click("1778046663197.png", sec=10, method="exist", delay=3)
        common.pic_click("1755244030359.png", sec=5, method="exist", delay=3) # 2026-11-16 使用者裁示例外：無物可領時每輪白等約 19 秒，改成看到才點（原 wait）
        GetRewardClick()
        common.savelog(1,'GetRewardFriendHelp','Complete')
    if (EnterPage("1755769118446.png","1755769033765.png")):
        FLOW = [
            {"name":"BlessAll","check":lambda: exists(Pattern("gf2-bless-limit.png").similar(0.95),1),
             "action":lambda: common.pic_click("1755769139373.png", sec=10, method="wait", delay=3)},
            {"name":"BlessClaim","check":lambda: False,
             "action":lambda: (GetRewardClick() or True) and (common.savelog(1,'GetRewardFriendHelp','Complete') or True)},
        ]
        common.run_flow(FLOW, lambda: common.pic_click("1755769090766.png", sec=10, method="wait", delay=3))
    BackTitle()

def GetSpeEnergy():
    # 2026-12-07 使用者：情報補給有活動才有、活動結束就沒有，也可能排在活動清單下面要往下滑才找得到
    common.write_log('GetSpeEnergy start')
    BackTitle()
    common.pic_click("1779464266084.png", delay=8)
    found = common.pic_click(Pattern("1779464594427.png").similar(0.90), sec=5, delay=3)
    scrolls = 0
    listReg = Region(120,290,345,550)
    atBottom = False
    while (not found) and (not atBottom) and scrolls < 40: # 40 只是防無窮迴圈；正常以「滑完畫面不再變」判斷到底
        before = capture(listReg)
        wheel(Location(290,600), Button.WHEEL_DOWN, 12)
        sleep(1)
        scrolls += 1
        if listReg.exists(Pattern("1779464594427.png").similar(0.90), 1): # 失敗路徑的 pic_click 很慢，先用區域 exists 快判，找到才點
            found = common.pic_click(Pattern("1779464594427.png").similar(0.90), sec=3, delay=3)
        if (not found) and listReg.exists(Pattern(before).similar(0.97), 0):
            atBottom = True
    if found:
        common.write_log('GetSpeEnergy detectd (scrolls=' + str(scrolls) + ')')
        if (common.pic_click(Pattern("1779464379854.png").similar(0.90), sec=3, delay=1)):
            common.write_log('GetSpeEnergy get!!!!')
            GetRewardClick()
        if (common.pic_click(Pattern("1779464379854.png").similar(0.90), sec=3, delay=1)):
            common.write_log('GetSpeEnergy get!!!!')
            GetRewardClick()
    else:
        common.CapturePic(str(time.strftime('%H%M%S'))+"_SpeEnergyNotFound") # 滑到底仍無：存證，確認是活動結束而非漏找
        common.write_log('GetSpeEnergy not found (no event, scrolled=' + str(scrolls) + ')')
def BossWeekly():
    common.savelog(1,'BossWeekly','Start')
    BackTitle()
    common.pic_click("1753837251289.png", method="wait", sec=10, delay=5)
    common.pic_click("1753840793977.png", method="wait", sec=10, delay=5)
    common.pic_click("1763973330239.png", method="wait", sec=10, delay=5)
    common.pic_click("1763973432188.png", sec=10)
    common.pic_click("1763973459722.png", method="wait", sec=10)
    if (common.pic_click("1763973499652.png", sec=10, method="exist", delay=3)):
        common.pic_click("1763973510280.png", sec=10, method="wait", delay=3)
        GetRewardClick()
        common.savelog(1,'BossWeekly','Finish')
    else:
        common.savelog(1,'BossWeekly','NoClaimButton') # items/todo-bossweekly-monday-finish-missing-1026（2026-11-09）：與 Finish 區分；畫面看是否「已完成全部挑戰」
    BackTitle()

def PeakWeeklyEnter():
    BackTitle()
    common.pic_click("1753837251289.png", sec=10, method="wait", delay=3)
    sleep(5)
    common.pic_click("1753840793977.png", sec=10, method="wait", delay=3)
    sleep(5)
    common.pic_click("1763973675474.png", sec=10, method="wait", delay=3)

def PeakWeekly():
    common.savelog(1,'PeakWeekly','Start')
    PeakWeeklyEnter()
    PeakWeeklyEnter()
    sleep(5)
    if (exists("1763973764265.png",5)):
        common.pic_click("1763973764265.png", sec=10, method="wait", delay=3)
        common.pic_click("1763973793598.png", sec=10, method="wait", delay=3)
        GetRewardClick()
    else:
        common.savelog(1,'PeakWeekly','skip')

def PeakWeeklyEnterNew(): # items/todo-peakweekly-new-cycle-overlay-reconnect-loop-1013：進頁後遇「新週期開啟」覆蓋層就點掉（覆蓋層分支未 live 驗證）
    PeakWeeklyEnter()
    if (exists("gf2-peak-newcycle-title.png",5)):
        common.savelog(1,'PeakWeekly','NewCycleOverlay clicked')
        common.CapturePic(str(time.strftime('%H%M%S'))+"_PeakNewCycleBefore")
        common.pic_click("gf2-peak-newcycle-title.png", sec=5, method="wait", delay=3)
        sleep(3)
        common.CapturePic(str(time.strftime('%H%M%S'))+"_PeakNewCycleAfter")

def PeakWeeklyNew2(): # 同 PeakWeekly，第一次進頁改用 PeakWeeklyEnterNew
    common.savelog(1,'PeakWeekly','Start')
    PeakWeeklyEnterNew()
    PeakWeeklyEnter()
    sleep(5)
    if (exists("1763973764265.png",5)):
        common.pic_click("1763973764265.png", sec=10, method="wait", delay=3)
        common.pic_click("1763973793598.png", sec=10, method="wait", delay=3)
        GetRewardClick()
    else:
        common.savelog(1,'PeakWeekly','skip')
    BackTitle()

def PeakWeeklyNew():
    # items/todo-2026-10-22-speedup-run-duration-plan 候選1（2026-11-09 裁示，新函式；尚未接進主流程）：做完回首頁，Market 開頭少繞 BackTitle
    PeakWeekly()
    BackTitle()

def ExitAPP():
    common.savelog(1,'ExitAPP','Start')
    tmp=0
    # 跳出遊戲
    while (not exists("1734311968999.png")):
        tmp=tmp+1
        if tmp>10:
            common.savelog(1,'ExitAPP','WhileForceBreak')
            break
        BackTitle()
        common.pic_click("1753847651417.png", sec=10, method="wait", delay=3)
        common.pic_click("1753847669792.png", sec=10, method="wait", delay=3)
        common.pic_click("1753847686627.png", sec=10, method="wait", delay=3)
        common.pic_click("1753847699925.png", sec=10, method="wait", delay=3)
    # 關閉啟動器
    common.pic_click("1753847720061.png", sec=10, method="wait", delay=3)
    if (exists("1764209475305.png",5)):
        hover("1764209475305.png")
    utility.CloseRemote()

# ----------------------------- full inventory (read only: select cells and capture)
import codecs
from javax.imageio import ImageIO
from java.io import File
LIB = r"C:\Users\Rumi_v4\AppData\Local\Temp\claude\s\387411549505\scratchpad\scanlib.py"
CMD = r"C:\Users\Rumi_v4\AppData\Local\Temp\claude\s\387411549505\scratchpad\cmd.txt"
OUT = r"C:\Users\Rumi_v4\AppData\Local\Temp\claude\s\387411549505\scratchpad\scan"
XS = [273,392,511,631,750,869,989,1108,1228]
GTOP, GBOT = 178, 942
TICKS = [16]

def grab():
    return Screen().capture(0, 0, 1920, 1080).getImage()

def save(img, name):
    ImageIO.write(img, "png", File(os.path.join(OUT, name + ".png")))

def bright(img, x, y):
    v = img.getRGB(x, y)
    return (((v >> 16) & 255) + ((v >> 8) & 255) + (v & 255)) // 3

def rows(img):
    # cell centres: runs of bright pixels down the left margin of column 1
    res, start = [], None
    for y in range(GTOP, GBOT + 1):
        on = y < GBOT and max(bright(img, XS[0]-48, y), bright(img, XS[0]-44, y)) > 120
        if on and start is None:
            start = y
        if not on and start is not None:
            if y - start >= 96:
                res.append((start + y - 1) // 2)
            start = None
    return res

def signature(img):
    return [[bright(img, x + dx, y) for x in XS for dx in (-30, -10, 10, 30)] for y in range(GTOP, GBOT)]

def shift(a, b, lo, hi):
    best, bd = 1e9, 0
    n = len(a)
    for d in range(max(lo, 0), min(hi, n - 130) + 1):
        s, c = 0, 0
        for y in range(0, n - d, 3):
            ra, rb = a[y + d], b[y]
            for k in range(0, len(ra), 2):
                s += abs(ra[k] - rb[k])
                c += 1
        s = float(s) / c
        if s < best:
            best, bd = s, d
    return bd, best

def selected(img, cx, cy):
    hit = 0
    for dx in range(-64, -54):
        v = img.getRGB(cx + dx, cy)
        r, g, b = (v >> 16) & 255, (v >> 8) & 255, v & 255
        if r > 180 and 60 < g < 160 and b < 100:
            hit += 1
    return hit >= 2

def has_cell(img, cx, cy):
    s = 0
    for dx in (-44, -20, 0, 20, 44):
        if bright(img, cx + dx, cy + 40) > 110:
            s += 1
    return s >= 3

def take(cx, cy, tag):
    for t in range(4):
        click(Location(cx, cy))
        sleep(0.45 + 0.4 * t)
        img = grab()
        if selected(img, cx, cy):
            save(img.getSubimage(1340, 150, 460, 560), tag + "_p")
            save(img.getSubimage(cx - 57, cy - 54, 114, 108), tag + "_c")
            return True
    save(img, "fail_" + tag)
    return False

def scan(maxrows):
    Settings.MoveMouseDelay = 0.05
    prev_sig, pos, done_rows, total, pitch, y0, page = None, 0, set(), 0, 119.6, None, 0
    log = codecs.open(os.path.join(OUT, "scan.log"), "w", "utf-8")
    while True:
        hover(Location(1500, 850))
        sleep(0.8)
        img = grab()
        sig = signature(img)
        if prev_sig is not None:
            exp = TICKS[0] * 22
            d, err = shift(prev_sig, sig, exp - 55, exp + 55)
            if err > 6:
                d, err = shift(prev_sig, sig, 0, exp + 120)
            log.write("page %d shift=%d err=%.2f\n" % (page, d, err))
            if d < 3:
                log.write("bottom reached\n")
                break
            if err > 12:
                log.write("ABORT shift unreliable\n")
                save(img, "fail_shift%d" % page)
                break
            pos += d
        rs = rows(img)
        if y0 is None:
            y0 = rs[0]
        for cy in rs:
            idx = int(round((cy + pos - y0) / pitch))
            if idx in done_rows or len(done_rows) >= maxrows:
                continue
            if idx > 0:
                pitch = 0.7 * pitch + 0.3 * (float(cy + pos - y0) / idx)
            for col, cx in enumerate(XS):
                if not has_cell(img, cx, cy):
                    break
                if not take(cx, cy, "r%03dc%d" % (idx, col)):
                    log.write("ABORT select failed r%d c%d\n" % (idx, col))
                    log.close()
                    return
                total += 1
            done_rows.add(idx)
        missing = [i for i in range(max(done_rows) + 1) if i not in done_rows]
        log.write("page %d rows=%s done=%d total=%d pitch=%.2f missing=%s\n" % (page, rs, len(done_rows), total, pitch, missing))
        log.flush()
        if len(done_rows) >= maxrows:
            break
        hover(Location(750, 500))
        prev_sig = signature(grab())
        wheel(Location(750, 500), WHEEL_DOWN, TICKS[0])
        page += 1
    log.write("END rows=%d total=%d\n" % (len(done_rows), total))
    log.close()

def enter():
    BackTitle()
    click(Location(163,832))
    sleep(4)
    click(Location(627,442))
    sleep(4)
    click(Location(134,380))
    sleep(4)

try:
    common.Semaphore(semaphore_file, "wait")
    common.Semaphore(semaphore_file, "lock")
    common.savelog(1,'AttachScan','Start')
    EnterGame()
    enter()
    execfile(LIB, globals())
    save(grab(), "ready")
    last = time.time()
    done = False
    while not done and time.time() - last < 900:
        if not os.path.exists(CMD):
            sleep(2)
            continue
        with open(CMD) as fh:
            lines = fh.read().split("\n")
        os.remove(CMD)
        for ln in lines:
            p = ln.strip().split()
            if not p:
                continue
            if p[0] in ("scan", "shot"):
                execfile(LIB, globals())
            if p[0] == "shot":
                save(grab(), p[1])
            elif p[0] == "scan":
                scan(int(p[1]))
                save(grab(), "after_scan")
            elif p[0] == "enter":
                enter()
            elif p[0] == "end":
                done = True
        last = time.time()
    BackTitle()
    ExitAPP()
    common.savelog(1,'AttachScan','End')
except Exception as e:
    import traceback
    common.savelog(1, "Exception", "AttachScan: " + str(e))
    traceback.print_exc()
    ExitAPP()
finally:
    common.Semaphore(semaphore_file, "release")