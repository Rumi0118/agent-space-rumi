try:
    import random
    import datetime
    import os,time
    import shutil
    import re
    from java.awt import Toolkit
    from java.awt.datatransfer import DataFlavor
    from java.lang import Runtime, ProcessBuilder
    # 先加上公用函式資料夾路徑然後 import 裡面的 common.py
    import sys
    sys.path.append(r"<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\libs")
    import common
    sys.path.append(r"<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\libs\utility.sikuli")
    import utility
    from sikuli import *

except Exception as e:
    import traceback
    err_msg = "Import Error: " + str(e)
    print(err_msg)  # 記錄詳細錯誤訊息 (0=>存檔並記log ,1=>只記log)
    traceback.print_exc()  # 印出完整 stack trace

day = datetime.date.today()
BasePath = r"<DROPBOX-ROOT>\Game"
reset_hour=4

common.init_paths(BasePath, "Nikke", reset_hour=reset_hour)

LogPath = common.LogPath
LogFile = common.LogFile

# 設定 semaphore 檔案的路徑 RemoteRun_lock
semaphore_file = os.path.join(LogPath, "RemoteRun_lock.txt")

MissionSpeEndDate = datetime.date(2026,10,29)
MissionSpe = True # True, False
MissionSpeIcon = "1792068300001.png"
MissionSpeEnterPage = "MissionSpeEnterPage.png"  # 大活動才有入口 Enter
MissionSpeMission = Pattern("1792068300002.png").similar(0.90)
MissionSpeMissionEnter = "1792068300003.png"
MissionSpeMissionRepeat = Pattern("1792068300004.png").similar(0.90)
MissionSpeChallenge = "MissionSpeChallenge.png"
MissionSpeDailyGet = "1789883403393.png"  # 大活動才有簽到
MissionSpeDailyGetCheck = "1789883437649.png"  # 大活動才有簽到

# ----------------------------- base functions

def IsTuesday():
    return datetime.datetime.today().weekday() == 1

def savelog(check,item,message): #check (0=>存檔並記log ,1=>只記log)
#    (str(fileName))
#    print(str(LogFile))
    try:
        if (check<1):
            f = open(fileName, 'a')
            f.write(time.strftime("%H:%M:%S")+str(message)+"\n")
            f.close()
        if (check<2):
            if (os.path.exists(LogFile)==0):
                f = open(LogFile, 'a')
                f.write(time.strftime("%H:%M:%S")+"_"+str(item)+"_"+str(message)+"\n")
                f.close()
            else:
                f = file(LogFile)
                s = f.read()
                a = s.split('\n')
                a.insert(0, time.strftime("%H:%M:%S")+"_"+str(item)+"_"+str(message)) # 在第二行插入
                s = '\n'.join(a)
                f = file(LogFile, 'w')
                f.write(s)
                f.close()
        print str(message)
    except:
        print str(time.strftime('%X'))+"_savelog_fail"

# ----------------------------- game functions

def LoginCheck():
    if (common.pic_click("1775786110784.png", sec=0, method="exist", delay=2, click_away=True)):
        return True
    if (common.pic_click("1775786137845.png", sec=0, method="exist", delay=2, click_away=True)):
        return True
    if (common.pic_click("1722239680008.png", sec=0, method="exist", delay=2, click_away=True)):
        return True
    return False

def EnterGame():
#    savelog(1,'EnterGame','Start')
    utility.OpenRemote()
    tmp=0
    if (not exists("1722238017424.png")):
        savelog(1,'EnterGame','StartNikkeLauncher')
        while (1>0):
#            if (not exists("1758330804617.png")):
#                utility.RebootRemote()
#                utility.OpenRemote()
#            doubleClick("1758330804617.png")
            utility.RunCMD(r"C:\NIKKE_HMT\Launcher\nikke_launcher_hmt.exe",10)
            if (common.pic_click("1722237985536.png", sec=10, method="exist", delay=2, click_away=True)):
                break
            tmp=tmp+1
            if tmp>12:
                savelog(1,'StartNikkeLauncher','WhileForceBreak')
                break
        if (exists("1722238042816.png",30)):
            savelog(1,'EnterGame','StartNikkeLauncherEnter')
        elif common.pic_click("1782985532182.png", sec=0, delay=3):
            common.write_log('EnterGame Launcher Upgrade')
            if (exists("1782985912175.png",120)):
                common.pic_click("1782985532182.png", method="wait", sec=0, delay=3)
                common.write_log('EnterGame Launcher Upgrade Finish')
        else:
            utility.RebootRemoteByChrome()
    if (common.pic_click("1722238042816.png", sec=0, method="exist", delay=3)):
        savelog(1,'EnterGame','StartGame')
        # project/repeatable/game-automation/nikke/items/done-counter-threshold-time-conversion-f14.md（2026-09-28）：F14殘留，tmp>360改時間制
        start_time = time.time()      # 記錄開始時間
        timeout = 126 * 60           # 126 分鐘（秒數）
        while (1>0):
            common.pic_click("1722239436497.png", sec=0, method="exist", delay=2, click_away=True)
            common.pic_click("1722266522757.png", sec=0, method="exist", delay=2, click_away=True)
            common.pic_click("1723004924927.png", sec=0, method="exist", delay=2, click_away=True) # 檔案下載
            common.pic_click(Pattern("1784810316316.png").targetOffset(71,-29), sec=0, method="exist", delay=2, click_away=True)
            if (exists("1779938121402.png",0)):
                common.pic_click("1779938223119.png", method="wait")
                common.write_log('Launcher detacted')
            if (LoginCheck()):
                break
            if (exists("1773153628191.png",0)):
                if (exists("1722240300991.png",0)):
                    break
            if time.time() - start_time > timeout:
#                if (exists(Pattern("1722238497440.png").targetOffset(56,1))):
#                    click(Pattern("1722238497440.png").targetOffset(56,1))
#                common.pic_click("1723256245377.png", sec=1, method="exist", delay=2, click_away=True)
                common.savelog(1,'Start Game','over time')
                ExitAPP()
                break
            if (common.pic_click("1722238042816.png", sec=0, method="exist", delay=3)):
                sleep(1)
                start_time = time.time()

def GetRewardClick():
    common.pic_click(Pattern("1722239994580.png").similar(0.80), sec=14, method="exist", delay=2, click_away=True)

def BackTitle():
    start_time = time.time()      # 記錄開始時間
    timeout = 15 * 60             # 15 分鐘（秒數）
    while (1>0):
        if time.time() - start_time > timeout:
            # plans/nikke-backtitle-timeout-capturepic（2026-10-07）：timeout 前補診斷截圖
            common.CapturePic(str(time.strftime('%H%M%S'))+"_BackTitleBreak")
            ExitAPP()
            start_time = time.time()      # 重設開始時間
            common.savelog(1,'BackTitle','WhileForceBreak')
        if (exists("1773153628191.png",0)):
            if (exists(Pattern("1722240300991.png").targetOffset(-328,61),0)):
                common.pic_click(Pattern("1722240300991.png").targetOffset(-328,61), sec=0, method="wait", random_click=False)
                break
        EnterGame()
        common.pic_click("Enter_chrome_BX303.png", sec=0, method="exist", delay=2, click_away=True)
        # Login Get
        if (common.pic_click(Pattern("1722239898793.png").similar(0.90), sec=0, method="exist", delay=2, click_away=True)):
            GetRewardClick()
            common.pic_click("1722239961798.png", sec=14, method="exist", delay=2, click_away=True)
        if (common.pic_click(Pattern("1722240072317.png").similar(0.80), sec=0, method="exist", delay=2, click_away=True)):
            GetRewardClick()
            common.pic_click("1722240113492.png", sec=14, method="exist", delay=2, click_away=True)
        if (common.pic_click("1743225034086.png", sec=0, method="exist", delay=2, click_away=True)):
            GetRewardClick()
            common.pic_click("1722240113492.png", sec=14, method="exist", delay=2, click_away=True)
        # Normal Check
        common.pic_click("1722257704285.png", sec=0, method="exist", delay=2, click_away=True)
        common.pic_click("1722239436497.png", sec=0, method="exist", delay=2, click_away=True)
        common.pic_click(Pattern("1722241671321.png").similar(0.80), sec=0, method="exist", delay=2, click_away=True) # 派遣公告欄
        common.pic_click("1745540840596.png", sec=0, method="exist", delay=2, click_away=True)
        common.pic_click("1755663207856.png", sec=0, method="exist", delay=2, click_away=True) # 個人資訊
        common.pic_click(Pattern("1734404568608.png").similar(0.80), sec=5, method="exist", delay=2, click_away=True) # InfinitePass
        common.pic_click(Pattern("1734404597138.png").similar(0.90), sec=5, method="exist", delay=2, click_away=True) # InfinitePass
        common.pic_click("1722240531432.png", sec=0, method="exist", delay=2, click_away=True)
        common.pic_click(Pattern("1722240545412.png").similar(0.80), sec=0, method="exist", delay=2, click_away=True)
        common.pic_click(Pattern("1722241572375.png").similar(0.80), sec=0, method="exist", delay=2, click_away=True)
        common.pic_click(Pattern("1730859087358.png").similar(0.80), sec=0, method="exist", delay=2, click_away=True) # 指揮中心
        if (common.pic_click("1730607207757.png", sec=0, method="exist", delay=2, click_away=True)): # 露西
            common.pic_click("1722857162228.png", sec=10, method="exist", delay=2, click_away=True)
        common.pic_click("1734405368431.png", sec=0, method="exist", delay=2, click_away=True)
        GetRewardClick()
        CloseLevelUpBuy()
    useTime = time.time() - start_time
    #common.savelog(1,'BackTitle','use: ' + str(useTime))

def CloseLevelUpBuy():
    if (common.pic_click(Pattern("1722857068434.png").similar(0.80), sec=0, method="exist", delay=2, click_away=True)):
        common.pic_click("1722857162228.png", sec=10, method="exist", delay=2, click_away=True)

def MoneyBuyStep(Pic):
    if not exists(Pattern("1722240339630.png").similar(0.90), 0):
        BackTitle()
        common.pic_click("1722240300991.png", sec=5, method="wait", delay=2, click_away=True)
        common.pic_click(Pattern("1722240339630.png").similar(0.90), sec=10, method="wait", delay=2, click_away=True)
    common.pic_click(Pic, sec=5, method="wait", delay=2, click_away=True)
    common.pic_click("1722240471701.png", sec=5, method="exist", delay=2, click_away=True)
    GetRewardClick()

def MoneyBuy():
    savelog(1,'MoneyBuy','StartDaily')
    MoneyBuyStep(Pattern("1722240365459.png").similar(0.90))
    savelog(1,'MoneyBuy','StartWeekly')
    MoneyBuyStep(Pattern("1722240395442.png").similar(0.90))
    savelog(1,'MoneyBuy','StartMouthly')
    MoneyBuyStep(Pattern("1722240415519.png").similar(0.90))
    BackTitle()

def CloseRemoteChrome():
    wait(14)
    while not exists("1780493586634.png"):
        matches = common.pic_click(Pattern("1780491282640.png").similar(0.80), method="find_all")
        for match in matches:
            click(match)
            wait(1)
        common.pic_click(Pattern("1782040338310.png").targetOffset(54,0))
#    common.pic_click(Pattern("chrome_close.png").targetOffset(1611,-163), method="wait", sec=5)

def InfiniteEnter():
    tmp=0
    while (not exists("1734404442516.png",10)):
        common.write_log('Infinite Enter')
        BackTitle()
        common.pic_click(Pattern("1780481418063.png").targetOffset(38,-5), method="wait", sec=5)
        common.pic_click("1734403825996.png", sec=10, method="wait", delay=2, click_away=True)
        common.pic_click(Pattern("1734403843576.png").similar(0.80), sec=5, method="wait", delay=2, click_away=True)
        common.pic_click("1743134065643.png", sec=14, method="wait", delay=2, click_away=True)
        common.pic_click("1780481669791.png", method="wait", sec=5)
        exists("1734404442516.png",30)
        tmp=tmp+1
        if tmp>10:
            savelog(1,'InfinitePass','enter fail')
            break
    if (exists("1734404442516.png",0)):
        savelog(1,'InfinitePass','enter check')

def InfinitePass():
    savelog(1,'InfinitePass','Start')
    InfiniteEnter()
    tmp=0
    while (not exists("1734404442516.png",5)):
        InfinitePassGetCheck()
        if (exists("1734404442516.png",50)):
            savelog(1,'InfinitePass','check login')
        else:
            savelog(1,'InfinitePass','login not found')
        tmp=tmp+1
        if tmp>10:
            savelog(1,'InfinitePass','check fail')
            break
    common.pic_click("1741307898266.png", sec=14, method="exist", delay=2, click_away=True)
    common.pic_click("1734404442516.png", sec=5, method="wait", delay=2, click_away=True)
    CloseRemoteChrome()
    savelog(1,'InfinitePass','check sign')
    InfiniteEnter()
    common.pic_click("1738975929836.png", method="wait", sec=5)
    common.pic_click("1780491886915.png", sec=25)
    if (exists(Pattern("1738976375315.png").similar(0.90),5)):
        common.pic_click("1738976375315.png", method="click_all")
    if (exists("1738976445944.png",5)):
        common.pic_click("1738976445944.png", method="click_all")
    CloseRemoteChrome()
    BackTitle()

def BuyCheck(): # 有點危險，要檢查
    common.pic_click("1753634314360.png", sec=5, method="wait", delay=2, click_away=True)
    if (exists(Pattern("1788792084895.png").similar(0.90),5)):
        common.pic_click("1753634630892.png", sec=5, method="wait", delay=2, click_away=True)
        GetRewardClick()

def BuyNormalStep(): # 有點危險，先手動
    common.pic_click("1753634225781.png", sec=5, method="wait", delay=2, click_away=True)
    if (exists("1774064840997.png",5)):
        click(Pattern("1774064840997.png").targetOffset(6,169),5)
        click(Pattern("1774064840997.png").targetOffset(534,157),5)
    else:
        common.savelog(1,'Buy','no item fail')
    BuyCheck()

def BuyNormal(): # 有點危險，要檢查
    BackTitle()
    common.pic_click("1722240592716.png", sec=5, method="wait", delay=2, click_away=True)
    if (not exists("1753858151233.png",14)):
        common.savelog(1,'Buy','BuyNormal')
        BuyNormalStep()
        common.savelog(1,'Buy','BuyNormal again')
        common.pic_click("1753634500802.png", sec=5, method="wait", delay=2, click_away=True)
#        if (exists(Pattern("1774065321910.png").similar(0.90),5)):
        if (exists(Pattern("1788792214474.png").similar(0.90),5)):
            common.pic_click("1774065342735.png", sec=5, method="wait", delay=2, click_away=True)
            sleep(5)
            common.savelog(1,'Buy','BuyNormal skip')
        else:
            common.pic_click("1753635008968.png", sec=5, method="wait", delay=2, click_away=True)
            sleep(5)
            BuyNormalStep()
    BackTitle()

def BuyPVP(): # 有點危險，要檢查
    BackTitle()
    common.pic_click("1722240592716.png", sec=5, method="wait", delay=2, click_away=True)
    common.pic_click("1753857714334.png", sec=5, method="wait", delay=2, click_away=True)
    if (not exists("1753858151233.png",14)):
        savelog(1,'Buy','BuyPVP')
        common.pic_click("1753634225781.png", sec=5, method="wait", delay=2, click_away=True)
        if (exists("1774064902679.png",5)):
            click(Pattern("1774064902679.png").targetOffset(-18,166),5)
            click(Pattern("1774064902679.png").targetOffset(101,171),5)
            click(Pattern("1774064902679.png").targetOffset(238,162),5)
            click(Pattern("1774064902679.png").targetOffset(516,168),5)
        else:
            common.savelog(1,'Buy','BuyPVP skip')
        common.pic_click("1753634314360.png", sec=5, method="wait", delay=2, click_away=True)
        if (exists(Pattern("1788792297259.png").similar(0.90),5)):
            common.pic_click("1753634630892.png", sec=5, method="wait", delay=2, click_away=True)
            GetRewardClick()
        else:
            common.savelog(1,'Buy','Buy check fail')
    BackTitle()

def BuyDiamond(): # 有點危險，要檢查
    BackTitle()
    common.pic_click("1722240592716.png", sec=5, method="wait", delay=2, click_away=True)
    common.pic_click(Pattern("1753935268583.png").similar(0.90), sec=5, method="wait", delay=2, click_away=True)
    if (not exists("1753858151233.png",14)):
        savelog(1,'Buy','BuyDiamond')
        common.pic_click(Pattern("1759308049291.png").similar(0.90), sec=5, method="wait", delay=2, click_away=True)
        common.pic_click(Pattern("1753935353906.png").similar(0.90), sec=5, method="wait", delay=2, click_away=True)
        common.pic_click("1753935392620.png", sec=5, method="wait", delay=2, click_away=True)
        GetRewardClick()
    else:
        common.savelog(1,'Buy','BuyDiamond skip')
    BackTitle()

def BuyJunk(): # 有點危險，要檢查
    BackTitle()
    common.pic_click("1722240592716.png", sec=5, method="wait", delay=2, click_away=True)
    common.pic_click(Pattern("1753935656123.png").similar(0.80), sec=5, method="wait", delay=2, click_away=True)
    if (not exists("1753858151233.png",14)):
        savelog(1,'Buy','BuyJunk')
        common.pic_click("1753634225781.png", sec=5, method="wait", delay=2, click_away=True)
        if (exists("1774065006777.png",5)):
            click(Pattern("1774065006777.png").targetOffset(96,179),5)
            click(Pattern("1774065006777.png").targetOffset(218,155),5)
            click(Pattern("1774065006777.png").targetOffset(354,179),5)
            click(Pattern("1774065006777.png").targetOffset(1281,170),5)
            click(Pattern("1774065006777.png").targetOffset(-42,350),5)
            click(Pattern("1774065006777.png").targetOffset(80,355),5)
            click(Pattern("1774065006777.png").targetOffset(221,355),5)
            click(Pattern("1774065006777.png").targetOffset(357,360),5)
            click(Pattern("1774065006777.png").targetOffset(471,360),5)
            click(Pattern("1774065006777.png").targetOffset(624,355),5)
        else:
            common.savelog(1,'Buy','BuyJunk no item skip')
        common.pic_click("1753634314360.png", sec=5, method="wait", delay=2, click_away=True)
        if (exists(Pattern("1754356718710.png").similar(0.90),5)):
            common.pic_click("1753634630892.png", sec=5, method="wait", delay=2, click_away=True)
            GetRewardClick()
        else:
            common.savelog(1,'Buy','Buy check fail')
    else:
        common.savelog(1,'Buy','BuyJunk skip')
    BackTitle()

def Buy(): # 有點危險，要檢查
    savelog(1,'Buy','Start')
    BuyNormal()
    BuyDiamond()
    BuyPVP()
    BuyJunk()

def GetRewardOpen():
    # project/repeatable/game-automation/nikke/items/done-counter-threshold-time-conversion-f14.md（2026-09-28）：F14殘留，tmp>10改時間制
    start_time = time.time()      # 記錄開始時間
    timeout = 5 * 60             # 5 分鐘（秒數）
    while (not exists("1722241833191.png",14)):
        BackTitle()
        common.pic_click("1722241268872.png", sec=14, method="wait", delay=2, click_away=True)
        if time.time() - start_time > timeout:
            common.CapturePic(str(time.strftime('%H%M%S'))+"_GetRewardOpenFail")
            break

def GetRewardQuick():
    savelog(1,'GetRewardDefense','GetResourceQuick')
    GetRewardOpen()
    common.pic_click("1722241301137.png", sec=5, method="wait", delay=2, click_away=True)
    if (not exists("1722241512259.png",5)):
        common.pic_click("1722241404268.png", sec=5, method="wait", delay=2, click_away=True)
        GetRewardClick()
    else:
        savelog(1,'GetRewardDefense','GetResourceQuick skip')
        common.CapturePic(str(time.strftime('%H%M%S'))+"_GetResourceQuickSkip")

def GetRewardDefense():
    savelog(1,'GetRewardDefense','Start')
    GetRewardOpen()
    common.pic_click("1722241833191.png", sec=5, method="wait", delay=2, click_away=True)
    GetRewardClick()
    GetRewardClick()

def FrontlineBaseEnterBase():
    tmp=0
    while (not exists("1734404723933.png",45)):
        BackTitle()
        common.pic_click("1722240917696.png", sec=5, method="wait", delay=2, click_away=True)
        tmp=tmp+1
        if tmp>10:
            savelog(1,'FrontlineBase','EnterBase fail')
            break
    return True

def FrontlineBaseMissionComplete():
    if (common.CheckDailyFinish('NikkeBaseMission', "exists")):
        common.savelog(1,'NikkeBaseMission','NikkeBaseMission finish')
    else:
        FrontlineBaseEnterBase()
        common.pic_click("1722240981599.png", sec=25, method="wait", delay=2, click_away=True)
        if (common.pic_click("1778775109767.png", sec=5, method="exist", delay=2, click_away=True)):
            GetRewardClick()
        else:
            common.CheckDailyFinish('NikkeBaseMission', "Complete not found")
        if (exists("1775808291132.png",5)):
            common.CheckDailyFinish('NikkeBaseMission', "lock")

def FrontlineBaseMissionSetOff():
    if (common.CheckDailyFinish('NikkeBaseMission', "exists")):
        common.savelog(1,'NikkeBaseMission','NikkeBaseMission finish')
    else:
        FrontlineBaseEnterBase()
        common.pic_click("1722240981599.png", sec=25, method="wait", delay=2, click_away=True)
        if (common.pic_click("1722241011030.png", sec=14, method="exist", delay=2, click_away=True)):
            common.pic_click("1722241043796.png", sec=5, method="exist", delay=2, click_away=True)
        else:
            common.CheckDailyFinish('NikkeBaseMission', "SetOff not found")
        if (exists("1775808291132.png",5)):
            common.CheckDailyFinish('NikkeBaseMission', "lock")

def FrontlineBaseGetHeartPeopleAsk():
        if (exists(Pattern("1741590913591.png").targetOffset(74,112),5)):
            common.pic_click("1776240407447.png", sec=5, method="wait", delay=2, click_away=True)
        else:
            savelog(1,'FrontlineBase','GetHeartAutoFail')
            return False
        start_time = time.time()      # 記錄開始時間
        timeout = 5 * 60             # 5 分鐘（秒數）
        while (exists(Pattern("1741590913591.png").targetOffset(74,112),5)):
            sleep(2)
            if (exists(Pattern("1734405269388.png").similar(0.80),5)):
                common.pic_click(Pattern("1734405269388.png").similar(0.80), sec=5, method="exist", delay=2, click_away=True)
            else:
                common.pic_click(Pattern("1734406939128.png").similar(0.80), sec=0, method="exist", delay=2, click_away=True)
                if (exists("1776300765257.png",5)):
                    common.pic_click(Pattern("1776300765257.png").targetOffset(178,-1), sec=0, method="wait", random_click=False)
            if time.time() - start_time > timeout:
                savelog(1,'FrontlineBaseGetHeartPeopleAsk','WhileForceBreak')
                break

def FrontlineBaseGetHeartStep():
    if (not exists("1734404996833.png",5)):
        savelog(1,'FrontlineBase','GetHeartEnter')
        FrontlineBaseEnterBase()
        common.pic_click("1734404723933.png", method="wait", sec=14, delay=14, click_away=True)
        common.pic_click("1734404745632.png", method="wait", sec=14, delay=14, click_away=True)
        common.pic_click(Pattern("1734404826139.png").similar(0.90), method="wait", sec=14, delay=14, click_away=True)
        common.pic_click(Pattern("1778765419601.png").targetOffset(-455,183), method="wait", sec=14, delay=14, click_away=True)
#        common.pic_click("1734404723933.png", sec=5, method="wait", delay=2, click_away=True)
#        common.pic_click("1734404745632.png", sec=10, method="wait", delay=2, click_away=True)
#        common.pic_click(Pattern("1734404826139.png").similar(0.90), sec=25, method="wait", delay=2, click_away=True) 
#        if (exists("1778765419601.png",5)):
#            common.pic_click(Pattern("1778765419601.png").targetOffset(-455,183), sec=1, method="wait", random_click=False)
#            sleep(2)
#            click(Location(100,100))
    savelog(1,'FrontlineBase','GetHeartStep')
    common.pic_click("1734404996833.png", sec=5, method="wait", delay=2, click_away=True)
    if (exists("1734405028432.png",5)):
        savelog(1,'FrontlineBase','PeopleCheck')
        common.pic_click("1734405028432.png", sec=5, method="wait", delay=2, click_away=True)
        if not FrontlineBaseGetHeartPeopleAsk():
            return False
        return True
    else:
        savelog(1,'FrontlineBase','PeopleCheck fail')
        return False
    
def FrontlineBaseGetHeart():
    finish = 0
    runtime = 0
    if common.CheckDailyFinish('FrontlineBaseGetHeart', "exists"):
        common.write_log("FrontlineBaseGetHeart finished")
        BackTitle()
        return
    while (1>0):
        if FrontlineBaseGetHeartStep():
            finish + 1
        common.pic_click("1734405466597.png", sec=5, method="wait", delay=2, click_away=True)
        runtime = runtime + 1
        if (finish >= 10):
            common.CheckDailyFinish('FrontlineBaseGetHeart', "lock")
        if (runtime > 12):
            savelog(1,'FrontlineBaseGetHeartStep','WhileForceBreak')
            break
    BackTitle()

# ---- GetHeart New（2026-10-18 已接到 FrontlineBase()，原三個函式保留未刪、待確認新版正常後再移除，見 nikke/items/todo-frontlinebasegetheart-finish-never-increments-loop-exhausts-cap.md）
def FrontlineBaseGetHeartPeopleAskNew():
        # 回傳 True＝彈窗正常處理完（確認成功）；False＝AutoFail 或 5 分鐘 timeout
        if (exists(Pattern("1741590913591.png").targetOffset(74,112),5)):
            common.pic_click("1776240407447.png", sec=5, method="wait", delay=2, click_away=True)
        else:
            savelog(1,'FrontlineBase','GetHeartAutoFail')
            return False
        start_time = time.time()      # 記錄開始時間
        timeout = 5 * 60             # 5 分鐘（秒數）
        while (exists(Pattern("1741590913591.png").targetOffset(74,112),5)):
            sleep(2)
            if (exists(Pattern("1734405269388.png").similar(0.80),5)):
                common.pic_click(Pattern("1734405269388.png").similar(0.80), sec=5, method="exist", delay=2, click_away=True)
            else:
                common.pic_click(Pattern("1734406939128.png").similar(0.80), sec=0, method="exist", delay=2, click_away=True)
                if (exists("1776300765257.png",5)):
                    common.pic_click(Pattern("1776300765257.png").targetOffset(178,-1), sec=0, method="wait", random_click=False)
            if time.time() - start_time > timeout:
                savelog(1,'FrontlineBaseGetHeartPeopleAsk','WhileForceBreak')
                return False
        return True

def FrontlineBaseGetHeartEnterList():
    savelog(1,'FrontlineBase','GetHeartEnter')
    FrontlineBaseEnterBase()
    common.pic_click("1734404723933.png", method="wait", sec=14, delay=14, click_away=True)
    common.pic_click("1734404745632.png", method="wait", sec=14, delay=14, click_away=True)
    common.pic_click(Pattern("1734404826139.png").similar(0.90), method="wait", sec=14, delay=14, click_away=True)
    common.pic_click(Pattern("1778765419601.png").targetOffset(-455,183), method="wait", sec=14, delay=14, click_away=True)
    return True

def FrontlineBaseGetHeartClickCounsel():
    savelog(1,'FrontlineBase','GetHeartStep')
    common.pic_click("1734404996833.png", sec=5, method="wait", delay=2, click_away=True)
    return True

def FrontlineBaseGetHeartClickConfirm():
    if (exists("1734405028432.png",5)):
        savelog(1,'FrontlineBase','PeopleCheck')
        common.pic_click("1734405028432.png", sec=5, method="wait", delay=2, click_away=True)
        return True
    savelog(1,'FrontlineBase','PeopleCheck fail')
    return False

def FrontlineBaseGetHeartStepNew():
    # state flow：check＝「這一步做完的畫面是否就是現在這張」，detect_stage 由最後一步往前找
    # ClickConfirm / PeopleAsk 的 check 固定 False：這兩步不從中途接續，避免卡住的彈窗被當成可接續狀態
    FLOW = [
        {"name": "EnterCounselList",
         "check": lambda: exists("1734404996833.png", 0),
         "action": FrontlineBaseGetHeartEnterList},
        {"name": "ClickCounsel",
         "check": lambda: exists("1734405028432.png", 0),
         "action": FrontlineBaseGetHeartClickCounsel},
        {"name": "ClickConfirm",
         "check": lambda: False,
         "action": FrontlineBaseGetHeartClickConfirm},
        {"name": "PeopleAsk",
         "check": lambda: False,
         "action": FrontlineBaseGetHeartPeopleAskNew},
    ]
    return common.run_flow(FLOW, lambda: None)

def FrontlineBaseGetHeartNew():
    # 日計數器（CheckDailyFinish get/increase，04:00 換日）只在 PeopleAsk 確認處理完才 +1；
    # 達 10 → lock 當日 FrontlineBaseGetHeart；連續 fail 超過上限 → 提早收手
    # 每次進入名單都從第 1 位開始，已諮詢過的妮姬（諮詢鈕灰）會排前面逐一 fail，
    # 所以上限必須隨「今日已完成數」增加：finish + 3（容忍 timeout 未計數造成的少算）。
    # 10-18 12:2x 實測：固定上限 8 時，前 8 位都已諮詢過，剛好在第 9 位（可諮詢）之前收手。
    finish_title = 'FrontlineBaseGetHeartCount'
    fail_streak = 0
    runtime = 0
    if common.CheckDailyFinish('FrontlineBaseGetHeart', "exists"):
        common.write_log("FrontlineBaseGetHeart finished")
        BackTitle()
        return
    finish = common.CheckDailyFinish(finish_title, "get")
    if finish >= 10:
        common.CheckDailyFinish('FrontlineBaseGetHeart', "lock")
        BackTitle()
        return
    while (1>0):
        if FrontlineBaseGetHeartStepNew():
            finish = common.CheckDailyFinish(finish_title, "increase")
            fail_streak = 0
        else:
            fail_streak = fail_streak + 1
        common.pic_click("1734405466597.png", sec=5, method="wait", delay=2, click_away=True)
        runtime = runtime + 1
        if (finish >= 10):
            common.CheckDailyFinish('FrontlineBaseGetHeart', "lock")
            savelog(1,'FrontlineBaseGetHeartStep','CountReached')
            break
        fail_limit = finish + 3
        if (fail_streak >= fail_limit):
            savelog(1,'FrontlineBaseGetHeartStep','FailStreakBreak')
            break
        if (runtime > 12):
            savelog(1,'FrontlineBaseGetHeartStep','WhileForceBreak')
            break
    BackTitle()

def FrontlineBaseGetHeartNew2():
    # 試驗用（2026-10-25）：同 FrontlineBaseGetHeartNew，只改總圈數上限＝「進場已完成數 + 12」。
    # 原因：每次進名單都從第 1 位開始，已諮詢（灰）的逐一 fail，進場已完成 N 位就要先吃 N 圈；
    # 固定 12 圈在 10-25 04:33／04:44 於第 10 次前耗盡（見 nikke/items/todo-frontlinebasegetheart-finish-never-increments-loop-exhausts-cap.md）
    finish_title = 'FrontlineBaseGetHeartCount'
    fail_streak = 0
    runtime = 0
    if common.CheckDailyFinish('FrontlineBaseGetHeart', "exists"):
        common.write_log("FrontlineBaseGetHeart finished")
        BackTitle()
        return
    finish = common.CheckDailyFinish(finish_title, "get")
    if finish >= 10:
        common.CheckDailyFinish('FrontlineBaseGetHeart', "lock")
        BackTitle()
        return
    runtime_limit = finish + 12
    while (1>0):
        if FrontlineBaseGetHeartStepNew():
            finish = common.CheckDailyFinish(finish_title, "increase")
            fail_streak = 0
        else:
            fail_streak = fail_streak + 1
        common.pic_click("1734405466597.png", sec=5, method="wait", delay=2, click_away=True)
        runtime = runtime + 1
        if (finish >= 10):
            common.CheckDailyFinish('FrontlineBaseGetHeart', "lock")
            savelog(1,'FrontlineBaseGetHeartStep','CountReached')
            break
        fail_limit = finish + 3
        if (fail_streak >= fail_limit):
            savelog(1,'FrontlineBaseGetHeartStep','FailStreakBreak')
            break
        if (runtime > runtime_limit):
            savelog(1,'FrontlineBaseGetHeartStep','WhileForceBreak')
            break
    BackTitle()

def FrontlineBaseRecycleRoomUpdateEnter(Item):
    if exists(Item,5):
        return True
    # Each per-stage picture must only appear on its own screen so detect_stage
    # tail-to-head probes can tell them apart -- Update() own steps below still
    # reuse Item for two different screens, so they stay on StepsRun for now.
    FLOW = [
        {"name": "Enter_recycle_room",
         "action": lambda: common.pic_click("1753454475275.png", sec=25, method="wait", delay=2, click_away=True)},
        {"name": "Enter_upgrade_tab",
         "action": lambda: common.pic_click("1753454523555.png", sec=25, method="wait", delay=2, click_away=True)},
        {"name": "Select_category",
         "action": lambda: common.pic_click(Item, sec=25, method="wait", delay=2, click_away=True)},
    ]
    common.run_flow(FLOW, lambda: FrontlineBaseEnterBase())
    return exists(Item,5)
    
def FrontlineBaseRecycleRoomUpdate(Item):
    steps = [
        lambda: FrontlineBaseRecycleRoomUpdateEnter(Item),
        lambda: common.pic_click(Item, sec=25, method="wait", delay=2, click_away=True),
        lambda: common.pic_click(Pattern("1773938865658.png").similar(0.85), sec=25, method="wait", delay=2, click_away=True),
        lambda: common.pic_click("1773938873653.png", sec=25, method="wait", delay=2, click_away=True),
    ]
    common.StepsRun(steps, "FrontlineBaseRecycleRoomUpdate")
    common.pic_click("1753454736219.png", sec=10, method="exist", delay=2, click_away=True)
    common.pic_click("1754740118338.png", sec=25, method="wait", delay=2, click_away=True)
    
#    tmp = 0
#    while True:
#        tmp += 1
#        if tmp>5:
#            savelog(1,'FrontlineBaseRecycleRoomUpdate','WhileForceBreak')
#            break
#        FrontlineBaseEnterBase()
#        if (not common.pic_click("1753454475275.png", sec=25, method="exist", delay=2, click_away=True)):
#            continue
#        if (not common.pic_click("1753454523555.png", sec=25, method="exist", delay=2, click_away=True)):
#            continue
#        if (not common.pic_click(Item, sec=25, method="exist", delay=2, click_away=True)):
#            continue
#        if (not common.pic_click(Pattern("1773938865658.png").similar(0.85), sec=25, method="exist", delay=2, click_away=True)):
#            continue
#        if (not common.pic_click("1773938873653.png", sec=25, method="exist", delay=2, click_away=True)):
#            continue
#        common.pic_click("1753454736219.png", sec=10, method="exist", delay=2, click_away=True)
#        if (not common.pic_click("1754740118338.png", sec=25, method="exist", delay=2, click_away=True)):
#            continue
#        break
    sleep(10)

def FrontlineBaseRecycleRoom():
    savelog(1,'FrontlineBaseRecycleRoom','Start')
    savelog(1,'FrontlineBaseRecycleRoom','Elysion start')
    FrontlineBaseRecycleRoomUpdate("1753454920453.png")
    savelog(1,'FrontlineBaseRecycleRoom','Missilis start')
    FrontlineBaseRecycleRoomUpdate("1753454853886.png")
    savelog(1,'FrontlineBaseRecycleRoom','Tetra start')
    FrontlineBaseRecycleRoomUpdate("1753454862074.png")
    savelog(1,'FrontlineBaseRecycleRoom','Pilgirm start')
    FrontlineBaseRecycleRoomUpdate("1753454871134.png")
    savelog(1,'FrontlineBaseRecycleRoom','Abnormal start')
    FrontlineBaseRecycleRoomUpdate("1753454881496.png")
    savelog(1,'FrontlineBaseRecycleRoom','Att start')
    FrontlineBaseRecycleRoomUpdate("1753454892221.png")
    savelog(1,'FrontlineBaseRecycleRoom','Def start')
    FrontlineBaseRecycleRoomUpdate("1753454901048.png")
    savelog(1,'FrontlineBaseRecycleRoom','Sup start')
    FrontlineBaseRecycleRoomUpdate("1753454909757.png")

def FrontlineBaseLevelUp():
    savelog(1,'FrontlineBaseLevelUp','start')
    FrontlineBaseEnterBase()
    common.pic_click("1777956425943.png", method="wait", sec=14, delay=14, click_away=True)
    common.pic_click("1753454523555.png", method="wait", sec=14, delay=14, click_away=True)
    common.pic_click("1777959787193.png", method="wait", sec=14, delay=14, click_away=True)
    common.pic_click(Pattern("1777959815126.png").targetOffset(38,-1), method="wait", sec=14, delay=14, click_away=True)
    common.pic_click("1777960092026.png", method="wait", sec=14, delay=14, click_away=True)
    common.pic_click("1777960070810.png", method="wait", sec=14, delay=14, click_away=True)
#    common.pic_click("1777956425943.png", sec=14, method="wait", delay=2, click_away=True)
#    common.pic_click("1753454523555.png", sec=25, method="wait", delay=2, click_away=True)
#    sleep(14)
#    common.pic_click("1777959787193.png", sec=25, method="wait", delay=2, click_away=True)
#    common.pic_click(Pattern("1777959815126.png").targetOffset(38,-1), sec=25, method="wait", random_click=False)
#    common.pic_click("1777960092026.png", sec=14, method="wait", delay=2, click_away=True)
#    common.pic_click("1777960070810.png", sec=25, method="wait", delay=2, click_away=True)
    GetRewardClick()
    common.pic_click("1778781917040.png", sec=25, method="exist", delay=2, click_away=True)
    BackTitle()

def FrontlineBase():
    # 派遣收"1761013446875.png""1761013453992.png"
    savelog(1,'FrontlineBase','MissionComplete')
    FrontlineBaseMissionCompleteNew()
    # 派遣
    savelog(1,'FrontlineBase','Mission-Set-off')
    FrontlineBaseMissionSetOff()
    FrontlineBaseMissionSetOff()
    # 友好度
    savelog(1,'FrontlineBaseGetHeart','Start')
    FrontlineBaseGetHeartNew2()
    FrontlineBaseGetHeartNew2()
    # 一舉殲滅
    GetRewardQuick()
    # 收菜
    GetRewardDefense()
    sleep(10)
    GetRewardDefense()
    BackTitle()
    # 送禮
    savelog(1,'Friend','SendGift')
    tmp=0
    while (not exists("1754357589056.png")):
        tmp=tmp+1
        if tmp>10:
            savelog(1,'FriendSendGift','WhileForceBreak')
            common.CapturePic(str(time.strftime('%H%M%S'))+"_FriendSendGiftWhileForceBreak")
            break
        BackTitle()
        common.pic_click("1722257265289.png", sec=14, method="wait", delay=2, click_away=True)
    if (common.pic_click("1722257287285.png", sec=5, method="exist", delay=2, click_away=True)):
        common.pic_click("1722257307673.png", sec=5, method="wait", delay=2, click_away=True)
    else:
        savelog(1,'FriendSendGift','sand not found')
    # 循環室升級
    FrontlineBaseRecycleRoom()
    BackTitle()

def EnterArk(force=False):
    if not force and exists("1754626062761.png", 0):
        return
    BackTitle()
    common.pic_click("1722242228573.png", sec=14, method="wait", delay=2, click_away=True)
    sleep(14)

def PVP():
    savelog(1,'PVP','GetReward')
    EnterArk()
    common.pic_click("1754626062761.png", sec=14, method="wait", delay=2, click_away=True)
    common.pic_click("1722242287861.png", sec=14, method="wait", delay=2, click_away=True)
    common.pic_click("1722242359668.png", sec=14, method="exist", delay=2, click_away=True)
    common.pic_click("1749126183607.png", sec=5, method="exist", delay=2, click_away=True)
    GetRewardClick()
    BackTitle()

def PVProokie():
    savelog(1,'PVP','Rookie')
    EnterArk()
    common.pic_click("1754626062761.png", sec=14, method="wait", delay=2, click_away=True)
    common.pic_click("1749126293768.png", sec=14, method="wait", delay=2, click_away=True)
    tmp=0
    while (1>0):
        if (exists(Pattern("1749126323940.png").similar(0.94).targetOffset(-4,136),14)):
            click(Pattern("1749126323940.png").targetOffset(-4,136),14)
        else:
            break
        common.pic_click("1749126410445.png", sec=5, method="exist", delay=2, click_away=True)
        FinishBattle("1749126451819.png")
        tmp=tmp+1
        if tmp>4:
            savelog(1,'PVProokie','WhileForceBreak')
            break
        common.pic_click("1749126183607.png", sec=5, method="exist", delay=2, click_away=True)
    BackTitle()


def PVPchampionCheck(level):
    EnterArk()
    common.pic_click("1754626062761.png", method="wait", sec=14, delay=3, click_away=True)
    common.pic_click("1755568851442.png", method="wait", sec=14, delay=3, click_away=True)
    common.pic_click(level, method="wait", sec=14, delay=14, click_away=True)
#    common.pic_click("1754626062761.png", sec=14, method="wait", delay=2, click_away=True)
#    common.pic_click("1755568851442.png", sec=14, method="wait", delay=2, click_away=True)
#    common.pic_click(level, sec=14, method="wait", delay=2, click_away=True)
#    sleep(14)
    GetRewardClick()
    # 再重新進頁面一次避免收東西擋住
    EnterArk(force=True)
    common.pic_click("1754626062761.png", sec=14, method="wait", delay=2, click_away=True)
    common.pic_click("1755568851442.png", sec=14, method="wait", delay=2, click_away=True)
    common.pic_click(level, sec=14, method="wait", delay=2, click_away=True)
    if (common.pic_click(Pattern("1754296496001.png").similar(0.90), sec=28, method="exist", delay=2, click_away=True)):
        common.pic_click(Pattern("1754296515619.png").similar(0.90), sec=28, method="wait", delay=2, click_away=True)
        common.pic_click(Pattern("1754296537554.png").similar(0.90), sec=28, method="wait", delay=2, click_away=True)
        savelog(1,'PVPchampion','Complete')
    else:
        common.CapturePic(str(time.strftime('%H%M%S'))+"_PVPchampion Fail")
    BackTitle()

def PVPchampion():
    savelog(1,'PVP','Champion')
    PVPchampionCheck(Pattern("1782454331501.png").targetOffset(4,62))  # 晉級賽
    PVPchampionCheck(Pattern("1782454331501.png").targetOffset(169,77))  #冠軍爭霸賽
    BackTitle()
#    savelog(1,'PVP','Champion again')
#    PVPchampionCheck("1755568884421.png")
#    PVPchampionCheck("1755568897516.png")
#    BackTitle()

def FinishBattle(EnterPic):
    common.pic_click(EnterPic, sec=10, method="exist", delay=2, click_away=True)
    tmp=0
    while (1>0):
        tmp=tmp+1
        if tmp>100:
            # plans/nikke-finishbattle-cap-capturepic（2026-10-08）：撞上限前補診斷截圖
            common.CapturePic(str(time.strftime('%H%M%S'))+"_FinishBattleCap")
            savelog(1,'FinishBattle','WhileForceBreak')
            break
        common.pic_click("1722244380656.png", sec=0, method="exist", delay=2, click_away=True)
        CloseLevelUpBuy()
        if (common.pic_click("1722243109526.png", sec=0, method="exist", delay=2, click_away=True)):
            sleep(5)
            return False
        if (common.pic_click("1722255763597.png", sec=0, method="exist", delay=2, click_away=True)):
            sleep(14)
            return True
        if (common.pic_click("1749126561682.png", sec=0, method="exist", delay=2, click_away=True)):
            sleep(14)
            return True
        if (exists(EnterPic,0)):
            break
        if (exists("1722240531432.png",0) and exists("1739067732540.png",0)):
            break

def TribeTower():
    savelog(1,'TribeTower','Start')
    RunPage=2
    tmp=0
    EnterArk()
    common.pic_click("1754626237839.png", sec=14, method="wait", delay=2, click_away=True)
    if (exists("1723005173670.png",5)): # 等撈禮拜三的
        RunPage=3
    if (exists("1725759927136.png",5)): # 等撈禮拜天的
        RunPage=4
    common.pic_click("1722242766381.png", sec=5, method="wait", delay=2, click_away=True)
    while tmp<RunPage:
        savelog(1,'TribeTower','Enter: '+str(tmp))
        if (exists(Pattern("1722243773037.png").targetOffset(94,0),5)):
            common.pic_click("1722243559195.png", sec=14, method="wait", delay=2, click_away=True)
            click(Pattern("1722243773037.png").targetOffset(94,0))
            sleep(2)
            click(Location(100,100))
            sleep(10)
        common.pic_click("1722242925650.png", sec=0, method="exist", delay=2, click_away=True)
        if (not FinishBattle("1722242925650.png")):
            FinishBattle("1722242925650.png")
            tmp=tmp+1
    BackTitle()

def SimulationRoomBattle():
    # savelog(1,'SimulationRoomBattle','Start')
    # 防呆
    if (common.pic_click("1722255834773.png", sec=0, method="exist", delay=2, click_away=True)):
        common.pic_click(Pattern("1722255858286.png").similar(0.80), sec=5, method="wait", delay=2, click_away=True)
    if (common.pic_click("1722242925650.png", sec=0, method="exist", delay=2, click_away=True)):
        FinishBattle("1722242925650.png")
    if (common.pic_click("1722256692273.png", sec=0, method="exist", delay=2, click_away=True)):
        savelog(1,'SimulationRoom','FinishFind')
        common.pic_click("1722256709772.png", sec=5, method="wait", delay=2, click_away=True)
        common.pic_click("1722256743875.png", sec=5, method="wait", delay=2, click_away=True)
        common.pic_click("1722256763891.png", sec=5, method="wait", delay=2, click_away=True)
        common.pic_click("1722256789294.png", sec=5, method="wait", delay=2, click_away=True)
    #進入三種關卡
    if (common.pic_click(Pattern("1722245348499.png").similar(0.95), sec=5, method="exist", delay=2, click_away=True)):
        savelog(1,'SimulationRoom','EnterBattle')
        FinishBattle("1722242925650.png")
        common.pic_click("1722255834773.png", sec=14, method="wait", delay=2, click_away=True)
        common.pic_click(Pattern("1722255858286.png").similar(0.80), sec=5, method="wait", delay=2, click_away=True)
    elif (common.pic_click(Pattern("1722256570802.png").similar(0.80), sec=5, method="exist", delay=2, click_away=True)):
        savelog(1,'SimulationRoom','EnterBOSS')
        FinishBattle("1722242925650.png")
        common.pic_click("1722256692273.png", sec=14, method="wait", delay=2, click_away=True)
        common.pic_click("1722256709772.png", sec=5, method="wait", delay=2, click_away=True)
        common.pic_click("1722256743875.png", sec=5, method="wait", delay=2, click_away=True)
        common.pic_click("1722256763891.png", sec=5, method="wait", delay=2, click_away=True)
        common.pic_click("1722256789294.png", sec=5, method="wait", delay=2, click_away=True)
    elif (common.pic_click("1722256466128.png", sec=5, method="exist", delay=2, click_away=True) or exists(Pattern("1722256489353.png").similar(0.90),0)):
        savelog(1,'SimulationRoom','EnterHeal')
        common.pic_click(Pattern("1722256489353.png").similar(0.90), sec=5, method="wait", delay=2, click_away=True)
        common.pic_click("1722256513543.png", sec=5, method="wait", delay=2, click_away=True)
        common.pic_click("1722256535070.png", sec=5, method="wait", delay=2, click_away=True)
    # 檢查結束了沒
    if (exists("1737086901988.png",5) or exists("1722245109236.png",5)):
        return True
    return False

def SimulationRoom():
    savelog(1,'SimulationRoom','Start')
    EnterArk()
    common.pic_click("1754626255897.png", sec=14, method="wait", delay=2, click_away=True)
    common.pic_click("1722245109236.png", sec=5, method="wait", delay=2, click_away=True)
    common.pic_click(Pattern("1722245140600.png").similar(0.80), sec=5, method="wait", delay=2, click_away=True)
    common.pic_click(Pattern("1722245174015.png").similar(0.80), sec=5, method="wait", delay=2, click_away=True)
    common.pic_click("1737086901988.png", sec=5, method="wait", delay=2, click_away=True)
    tmp=0
    while (1>0):
        tmp=tmp+1
        if tmp>50:
            savelog(1,'SimulationRoom','WhileForceBreak')
            break
        ret=SimulationRoomBattle()
        if ret:
            break

def SimulationRoomQuick():
    savelog(1,'SimulationRoomQuick','Start')
    EnterArk()
    common.pic_click("1754626255897.png", sec=14, method="wait", delay=2, click_away=True)
#    if (exists("1722245109236.png",5)):
#        savelog(1,'SimulationRoomQuick','Check enter')
#    else: 
#        savelog(1,'SimulationRoomQuick','Reset')
#        EnterArk()
#        common.pic_click("1754626255897.png", sec=14, method="wait", delay=2, click_away=True)
    if (exists("1774354692715.png",10)):
        savelog(1,'SimulationRoomQuick','BIOS update reset')
    else:
        common.pic_click("1722245109236.png", sec=5, method="wait", delay=2, click_away=True)
        common.pic_click(Pattern("1762249482858.png").similar(0.80), sec=5, method="wait", delay=2, click_away=True)
        common.pic_click(Pattern("1762249493677.png").similar(0.90), sec=5, method="wait", delay=2, click_away=True)
        common.pic_click("1749690751102.png", sec=5, method="wait", delay=2, click_away=True)
        common.pic_click("1749690839314.png", sec=5, method="exist", delay=2, click_away=True)
        common.pic_click("1749690867047.png", sec=10, method="wait", delay=2, click_away=True)
        FinishBattle("1722242925650.png")
        common.pic_click("1749691022536.png", sec=5, method="wait", delay=2, click_away=True)
        common.pic_click("1749691040762.png", sec=5, method="wait", delay=2, click_away=True)
    BackTitle()

# ---- SimulationRoomQuickNew（state flow 版；2026-10-23 使用者裁示另建並存函式，已接進主流程，舊 SimulationRoomQuick 保留供回退，見 nikke/items/todo-2026-10-23-simulationroom-buff-select-dialog-stuck.md）
# check＝「這一步做完的畫面是否就是現在這張」（下一步要點的圖已出現），detect_stage 由最後一步往前找；
# 每步 action 做完會確認下一張畫面真的出現，沒出現就回 False（不再空轉 FinishBattle 100 圈＋BackTitle 15 分鐘）。
def SimulationRoomQuickNewRecover():
    EnterArk()
    common.pic_click("1754626255897.png", sec=14, method="wait", delay=2, click_away=True)

# 每個回 False 的路徑都留截圖（檔名 HHMMSS_SimNew<步驟>Fail），失敗當下才有畫面證據
def SimulationRoomQuickNewSeen(img, sec, tag):
    r = exists(img, sec)
    if not r:
        savelog(1,'SimulationRoomQuickNew',tag+' fail')
        common.CapturePic(str(time.strftime('%H%M%S'))+"_SimNew"+tag+"Fail")
    return r

def SimulationRoomQuickNewStart():
    if (exists("1774354692715.png",10)):
        savelog(1,'SimulationRoomQuickNew','BIOS update reset')
        common.CapturePic(str(time.strftime('%H%M%S'))+"_SimNewStartBIOS")
        return False
    common.pic_click("1722245109236.png", sec=5, method="wait", delay=2, click_away=True)
    return SimulationRoomQuickNewSeen(Pattern("1762249482858.png").similar(0.80),5,"Start")

def SimulationRoomQuickNewPick5():
    common.pic_click(Pattern("1762249482858.png").similar(0.80), sec=5, method="wait", delay=2, click_away=True)
    return SimulationRoomQuickNewSeen(Pattern("1762249493677.png").similar(0.90),5,"Pick5")

def SimulationRoomQuickNewPickC():
    common.pic_click(Pattern("1762249493677.png").similar(0.90), sec=5, method="wait", delay=2, click_away=True)
    return SimulationRoomQuickNewSeen("1749690751102.png",5,"PickC")

def SimulationRoomQuickNewQuick():
    common.pic_click("1749690751102.png", sec=5, method="wait", delay=2, click_away=True)
    return SimulationRoomQuickNewSeen("1749690839314.png",5,"Quick")

def SimulationRoomQuickNewConfirm():
    common.pic_click("1749690839314.png", sec=5, method="exist", delay=2, click_away=True)
    return SimulationRoomQuickNewSeen("1749690867047.png",10,"Confirm")

def SimulationRoomQuickNewSkipBuff():
    # 10-23 兩輪都卡在這個「請選擇增益效果 1/3」彈窗：skip 圖 Found 並點擊後彈窗仍在
    # → 點完確認彈窗真的消失，沒消失就留截圖並回 False
    common.pic_click("1749690867047.png", sec=10, method="wait", delay=2, click_away=True)
    tmp=0
    while (exists("1749690867047.png",0)):
        tmp=tmp+1
        if tmp>10:
            savelog(1,'SimulationRoomQuickNew','SkipBuff still shown')
            common.CapturePic(str(time.strftime('%H%M%S'))+"_SimNewSkipBuffStuck")
            return False
        sleep(1)
    return True

def SimulationRoomQuickNewBattle():
    FinishBattle("1722242925650")
    return SimulationRoomQuickNewSeen("1749691022536.png",10,"Battle")

def SimulationRoomQuickNewEnd():
    common.pic_click("1749691022536.png", sec=5, method="wait", delay=2, click_away=True)
    return SimulationRoomQuickNewSeen("1749691040762.png",5,"End")

def SimulationRoomQuickNewFinish():
    common.pic_click("1749691040762.png", sec=5, method="wait", delay=2, click_away=True)
    return True

def SimulationRoomQuickNew():
    savelog(1,'SimulationRoomQuickNew','Start')
    FLOW = [
        {"name": "Start",
         "check": lambda: exists(Pattern("1762249482858.png").similar(0.80), 0),
         "action": SimulationRoomQuickNewStart},
        {"name": "Pick5",
         "check": lambda: exists(Pattern("1762249493677.png").similar(0.90), 0),
         "action": SimulationRoomQuickNewPick5},
        {"name": "PickC",
         "check": lambda: exists("1749690751102.png", 0),
         "action": SimulationRoomQuickNewPickC},
        {"name": "Quick",
         "check": lambda: exists("1749690839314.png", 0),
         "action": SimulationRoomQuickNewQuick},
        {"name": "Confirm",
         "check": lambda: exists("1749690867047.png", 0),
         "action": SimulationRoomQuickNewConfirm},
        {"name": "SkipBuff",
         "check": lambda: exists("1722242925650.png", 0),
         "action": SimulationRoomQuickNewSkipBuff},
        {"name": "Battle",
         "check": lambda: exists("1749691022536.png", 0),
         "action": SimulationRoomQuickNewBattle},
        {"name": "End",
         "check": lambda: exists("1749691040762.png", 0),
         "action": SimulationRoomQuickNewEnd},
        {"name": "Finish",
         "check": lambda: False,
         "action": SimulationRoomQuickNewFinish},
    ]
    result = common.run_flow(FLOW, SimulationRoomQuickNewRecover)
    savelog(1,'SimulationRoomQuickNew','Result ' + str(result))
    BackTitle()
    return result

def GetDailyMission():
    # 收信
    savelog(1,'GetReward','GetMail')
    EnterArk()
    common.pic_click(Pattern("1722394610642.png").similar(0.90), sec=14, method="wait", delay=2, click_away=True)
    common.pic_click("1722394646559.png", sec=5, method="wait", delay=2, click_away=True)
    GetRewardClick()
    sleep(4)
    common.pic_click("1722394646559.png", sec=5, method="wait", delay=2, click_away=True)
    GetRewardClick()
    sleep(4)
    common.pic_click("1722394646559.png", sec=5, method="wait", delay=2, click_away=True)
    GetRewardClick()
    # 收獎勵
    savelog(1,'GetReward','GetAchievement')
    EnterArk()
    common.pic_click(Pattern("1762249843561.png").similar(0.90), sec=14, method="wait", delay=2, click_away=True)
    common.pic_click("1722408019183.png", sec=5, method="wait", delay=2, click_away=True)
    EnterArk()
    common.pic_click(Pattern("1722407987892.png").similar(0.90), sec=14, method="wait", delay=2, click_away=True)
    common.pic_click("1722408019183.png", sec=5, method="wait", delay=2, click_away=True)
    BackTitle()

def InterceptionBOSSin(name):
    OPTIONS = {
        "module": {
            "click": "1778831422925.png",
            "check": "1729577201270.png"
        },
    
        "hand": {
            "click": "1778831498485.png",
            "check": "1778831603723.png"
        },
    
        "body": {
            "click": "1778831512749.png",
            "check": "1778831587197.png"
        },
    
        "head": {
            "click": "1778831528584.png",
            "check": "1778831572582.png"
        },
    
        "feet": {
            "click": "1778831541146.png",
            "check": "1778831559818.png"
        }
    }
    option = OPTIONS[name]

    if (not exists(option["check"], 10)):
        common.savelog(1, 'InterceptionBOSS', 'switch to:' + str(name))
        common.pic_click(option["click"], sec=14, method="wait", delay=2, click_away=True)
        wait(3)
    if (exists(option["check"], 10)):
        common.savelog(1, 'InterceptionBOSS', 'check')
        return True
    else:
        common.savelog(1, 'InterceptionBOSS', 'check fail skip')
        return False
 
def InterceptionBOSS(target): 
    if IsTuesday():
        common.savelog(1, 'InterceptionBOSS', 'Tuesday Skip')
        return 0
    else:
        savelog(1,'InterceptionBOSS','Start')
    EnterArk()
    common.pic_click("1754626286606.png", sec=14, method="wait", delay=2, click_away=True)
    if InterceptionBOSSin(target):
        common.pic_click("1729577218663.png", sec=14, method="wait", delay=2, click_away=True)
        if (exists("1729577307006.png",10)):
#        common.pic_click("1756705156745.png", sec=14, method="wait", delay=2, click_away=True)
#        exit(0)
#        FinishBattle("1729577307006.png")
            FinishBattle("1729577685063.png")
            FinishBattle("1729577685063.png")
            FinishBattle("1729577685063.png")
        else:
            common.write_log('InterceptionBOSS not enter')
    BackTitle()

def MissionSpeEnter():
    start_time = time.time()      # 記錄開始時間
    timeout = 5 * 60             # 15 分鐘（秒數）
    while not exists(MissionSpeMission):
        BackTitle()
        common.pic_click(MissionSpeIcon, sec=25, method="wait", delay=2, click_away=True)
        common.pic_click(MissionSpeEnterPage, sec=14, method="exist", delay=2, click_away=True)
        wait(10)
        if time.time() - start_time > timeout:
            common.write_log('MissionSpeEnter timeout')
            break

def MissionSpeChallengeNew():
    # 試驗用（2026-10-25）：MissionSpe() 挑戰段原樣搬出，只加診斷截圖（#DBG 查明後依 SOP 7.5 拔除）：
    # 10-16/18/20/24/25 反覆 clear stage not found 卻沒有挑戰頁畫面證據，見 nikke/items/todo-missionspe-enddate-f6.md
    common.savelog(1, "MissionSpe", "challenge")
    MissionSpeEnter()
    common.pic_click(MissionSpeChallenge, sec=25, method="wait", delay=2, click_away=True)
    wait(10)
    common.CapturePic(str(time.strftime('%H%M%S'))+"_MissionSpeChalPage") #DBG
    if common.pic_click("ChallengeStageNew.png", sec=5, method="exist", delay=2, click_away=True): # 有新關卡：紅色「CHALLENGE STAGE」字幅（2026-07-26 PROJECT MATIS 改版重抓）
        common.savelog(1, "MissionSpe", "new challenge")
        common.pic_click("1778204322415.png", sec=10, method="wait", delay=2, click_away=True)
        common.pic_click("1778985410326.png", sec=10, method="wait", delay=2, click_away=True)
        wait(10)
    else:
        # 沒有新關卡：找最下面那個已通關關卡（紅色「WARNING」字幅=可重複快速通關，2026-07-26 PROJECT MATIS 改版重抓）
        matches = common.pic_click("ChallengeStageCleared.png", method="find_all")
        if matches:
            bottom_match = max(matches, key=lambda m: m.y)
            bottom_match.highlight(2)
            click(bottom_match)
            common.pic_click("1778204300605.png", sec=5, method="wait", delay=2, click_away=True)
            common.pic_click("1778204322415.png", sec=5, method="wait", delay=2, click_away=True)
            wait(10)
            common.pic_click("1778206621858.png", sec=5, method="exist", delay=2, click_away=True)
        else:
            common.savelog(1, "MissionSpe", "clear stage not found")
            common.CapturePic(str(time.strftime('%H%M%S'))+"_MissionSpeChalNone")

def MissionSpe():  # 限時活動；"挑戰"步驟見下方 savelog(...,"challenge")
    game_day = common.get_game_day(reset_hour)
    if MissionSpe and game_day < MissionSpeEndDate:
        common.savelog(1, "MissionSpe", "Start mission")
        MissionSpeEnter()
        common.pic_click(MissionSpeMission, method="wait", sec=14, delay=14, click_away=True)
        common.pic_click(MissionSpeMissionEnter, method="wait", sec=30, delay=14, click_away=True)
        common.pic_click(MissionSpeMissionRepeat, method="wait", sec=5, delay=10, click_away=True)
        common.pic_click("1778204300605.png", sec=5, method="wait", delay=2, click_away=True)
        if common.pic_click(Pattern("1778204311964.png").similar(0.80), sec=5, method="exist", delay=2, click_away=True):
            common.pic_click("1778204322415.png", sec=5, method="wait", delay=2, click_away=True)
        else:
            common.savelog(1, "MissionSpe", "mission not run")
        wait(10)
        common.pic_click("1778206621858.png", sec=5, method="exist", delay=2, click_away=True)
        BackTitle()
        MissionSpeChallengeNew()  # 2026-10-25 試驗：原挑戰段搬到此函式並加診斷截圖（舊內聯段已移除）
        BackTitle()
        common.savelog(1, "MissionSpe", "dailyget")
        MissionSpeEnter()
        common.pic_click(MissionSpeDailyGet, method="wait", sec=14, delay=14, click_away=True)
        common.pic_click(MissionSpeDailyGetCheck, method="wait", sec=14, delay=14, click_away=True)
        BackTitle()
    else:
        common.savelog(1, "MissionSpe", "skip")

def OpenBoxEnter():
    if exists("1779258062428.png", 0):
        wait(1)
        return True
    BackTitle()
    if not common.pic_click("1776656992520.png", sec=25, method="exist", delay=2, click_away=True):
        return False
    # 確認 page 真正 ready（不只是點了按鈕）才回傳 True
    return bool(exists("1779258062428.png", 10))

def OpenBoxItem2(Item, ItemCheck, ItemSelect):
    for _ in range(5):
        if OpenBoxEnter():
            break
    else:
        common.savelog(1, "OpenBox", "WhileForceBreak")
        return False
    # OpenBoxEnter 已確認 page ready，item list 可見，1 秒足夠
    if not exists(Item, 1):
        common.savelog(1, "OpenBox", "item not found")
        return False
    common.pic_click(Item, sec=14, method="wait", delay=2, click_away=True)
    if not exists(ItemCheck, 10):
        common.pic_click("1776998612284.png", sec=14, method="while", delay=2, click_away=True, max_click=11)
        common.savelog(1, "OpenBox", "item check fail")
        return False
    common.savelog(1, "OpenBox", "item check")
    if ItemSelect:
        common.pic_click(ItemSelect, sec=1, method="wait", random_click=False)
        common.savelog(1, "OpenBox", "multi select item use max")
    else:
        common.savelog(1, "OpenBox", "Not multi select")
    common.pic_click(Pattern("1776657593272.png").similar(0.90), sec=14, method="exist", delay=2, click_away=True)
    recycle_item_select = Pattern("1779260224771.png").targetOffset(32,57)
    if exists(recycle_item_select):
        for _ in range(3):
            common.pic_click(recycle_item_select, sec=0, method="wait", random_click=False)
            wait(1)
    skill_book_select = Pattern("1779256395535.png").targetOffset(148,56)
    if exists(skill_book_select):
        for _ in range(10):
            common.pic_click(skill_book_select, sec=0, method="wait", random_click=False)
            wait(1)
    if common.pic_click("1776657626120.png", sec=14, method="exist", delay=2, click_away=True):
        common.savelog(1, "OpenBox", "Check")
    if common.pic_click("1776657854226.png", sec=14, method="exist", delay=2, click_away=True):
        common.savelog(1, "OpenBox", "Use")
    GetRewardClick()
    if common.pic_click("1787230959260.png", sec=3, method="exist", delay=1, click_away=True):
        common.savelog(1, "OpenBox", "SSR confirm")
    return True

def OpenBox2():
    BOX_ITEMS = [
        ("item box red ball",  Pattern("1776657198406.png").similar(0.90), Pattern("1776657232574.png").similar(0.90), Pattern("1776657527643.png").targetOffset(1,57)),
        ("item box red box",   Pattern("1776657198406.png").similar(0.90), "1776832958166.png",                        Pattern("1776832944056.png").targetOffset(1,49)),
        ("Recycle item II",    Pattern("1779260129878.png").similar(0.90), Pattern("1779260153241.png").similar(0.90), False),
        ("battery",            Pattern("1786372516601.png").similar(0.90), Pattern("1786372546130.png").similar(0.90), False),
        ("module",             Pattern("1787329530054.png").similar(0.80), Pattern("1787329560676.png").similar(0.80), False),
        ("company weapon",     Pattern("1776657748141.png").similar(0.90), Pattern("1776658111514.png").similar(0.90), False),
        ("skill box 1",        Pattern("1776999358104.png").similar(0.90), Pattern("1776999378528.png").similar(0.90), False),
        ("skill box 2",        Pattern("1776999450663.png").similar(0.90), Pattern("1776999478254.png").similar(0.90), False),
        ("skill box 1 select", Pattern("1779256060099.png").similar(0.90), Pattern("1779256128039.png").similar(0.90), False),
        ("skill box 2 select", Pattern("1779256074946.png").similar(0.91), Pattern("1779256178501.png").similar(0.90), False),
        ("skill box 3",        Pattern("1776999546331.png").similar(0.90), Pattern("1776999572348.png").similar(0.90), False),
        ("maintainance box 1", Pattern("1776658299478.png").similar(0.90), Pattern("1776658328165.png").similar(0.90), False),
        ("maintainance box 2", Pattern("1776999252696.png").similar(0.90), Pattern("1776658328165.png").similar(0.90), False),
        ("collectibles box",   Pattern("1776658359707.png").similar(0.90), Pattern("1776658390225.png").similar(0.90), False),
        ("sticker box 1",      Pattern("1786372737915.png").similar(0.90), Pattern("1786372783380.png").similar(0.90), False),
        ("sticker box 2",      Pattern("1786372749052.png").similar(0.90), Pattern("1786372827136.png").similar(0.90), False),
        ("sticker draw",       Pattern("1776658656229.png").similar(0.90), Pattern("1776658686646.png").similar(0.90), False),
    ]
    for label, item, check, select in BOX_ITEMS:
        common.savelog(1, "OpenBox", label)
        OpenBoxItem2(item, check, select)

# --- 優化版本結束 ---

def PersonalChallenge():
    common.savelog(1, "PersonalChallenge", "Start")
    BackTitle()
    if common.pic_click("1777952328863.png", sec=14, method="exist", delay=2, click_away=True):
        common.savelog(1, "PersonalChallenge", "detact")
        common.pic_click("1777952882582.png", sec=14, method="wait", delay=2, click_away=True)
        if (exists("1777952939562.png")): 
            common.pic_click(Pattern("1776657593272.png").similar(0.90), sec=14, method="wait", delay=2, click_away=True)
            common.pic_click("1777952939562.png", sec=14, method="wait", delay=2, click_away=True)
            GetRewardClick()
            common.savelog(1, "PersonalChallenge", "end")
        else:
            common.savelog(1, "PersonalChallenge", "not enter")
    else:
        common.savelog(1, "PersonalChallenge", "not detact")
    BackTitle()

def ChromeOpen(target):
    # 開啟特定網站
    if target == "levelinfinite":
        common.savelog(1, "Balalink", "Start")
        chrome_path = r"C:\Program Files\Google\Chrome\Application\chrome.exe"
        url = "https://pass.levelinfinite.com/rewards"
    elif target == "Balalink":
        common.savelog(1, "Balalink", "Start")
        chrome_path = r"C:\Program Files\Google\Chrome\Application\chrome.exe"
        url = "https://www.blablalink.com/"
    
    # 開啟 Chrome
    pb = ProcessBuilder([chrome_path])
    pb.start()
    wait(10) 

    # 開新分頁
    pb = ProcessBuilder([chrome_path, url])
    pb.start()

    # 等待網頁加載
    wait(10)
    App.focus("Chrome")
    wait(0.5)
    keyDown(Key.WIN)
    type(Key.UP)
    keyUp(Key.WIN)
    wait(5)
    #common.CapturePic(str(time.strftime('%H%M%S'))+"_BalalinkOpen")

def ChromeClose():
    # 關閉瀏覽器
    App.focus("Chrome")
    type("w", Key.CTRL)
    wait(1) 
    type(Key.F4, Key.ALT)  # ALT+F4 關閉當前視窗

def is_valid_post_url(url):
    if not url:
        return False
    return ("/post/detail" in url) and ("post_uuid=" in url)

def BalalinkPostClick():
    # ===== 設定 =====
    TARGET_COUNT = 5
    visited = set()

    # 點擊偏移（從 icon 往左）
    CLICK_OFFSET_X = -200
    CLICK_OFFSET_Y = 50
    
    # 滑動設定
    SCROLL_STEP = 6
    WAIT_TIME = 1.5
    
    # ===== 工具：取得剪貼簿 =====
    def get_clipboard():
        clipboard = Toolkit.getDefaultToolkit().getSystemClipboard()
        data = clipboard.getData(DataFlavor.stringFlavor)
        return data
    
    # ===== 工具：取得目前網址 =====
    def get_current_url():
        App.focus("Chrome")
        type("l", KEY_CTRL)
        wait(0.3)
        type("c", KEY_CTRL)
        wait(0.3)
        type(Key.ESC)
        return get_clipboard()
    
    # ===== 工具：返回上一頁 =====
    def go_back():
        common.pic_click("1778037886190.png", sec=1, method="wait", delay=3)
        wait(1.5)
    
    # ===== 主流程 =====
    start_time = time.time()      # 記錄開始時間
    timeout = 15 * 60             # 15 分鐘（秒數）
    while len(visited) < TARGET_COUNT:    
        if time.time() - start_time > timeout:
            break
        common.savelog(1, "BalalinkPostClick", "visited: "+ str(len(visited)))
    
        # 找到畫面上所有 icon
        matches = []
        matches.extend(common.pic_click("1786173502321.png", method="find_all"))
        matches.extend(common.pic_click("1785030509305.png", method="find_all"))
        matches.extend(common.pic_click("1785030511836.png", method="find_all"))
    
        # 如果沒找到 → 滑動
        if not matches:
            wheel(WHEEL_DOWN, SCROLL_STEP)
            wait(WAIT_TIME)
            continue
    
        # 逐一處理貼文
        for m in matches:
    
            if len(visited) >= TARGET_COUNT:
                break
    
            # 計算點擊位置（往左偏移）
            target = m.getTarget().offset(CLICK_OFFSET_X, CLICK_OFFSET_Y)
            r = Region(target.x - 5, target.y - 5, 10, 10)
            r.highlight(2)
#            popup("check")
    
            click(target)
            # project/repeatable/game-automation/nikke/items/done-balalinkpostclick-sec0-risk-f15.md（2026-09-28）：改真的等待/重試
            common.pic_click("1778040700414.png", sec=10, method="wait")
            wait(5)
#            popup("check")
    
            # ===== 下層：取得網址 =====
            try:
                url = get_current_url()
            except:
                common.savelog(1, "BalalinkPostClick", "get_current_url fail")
                print("get_current_url fail")
                go_back()
                continue
    
            common.savelog(1, "BalalinkPostClick", "URL: "+ url)
    
            # ===== 判斷是否已處理 =====
            if not is_valid_post_url(url):
                print("Not a valid post page, skip")
                go_back()
                continue
            
            if url in visited:
                print("Already visited")
                go_back()
                continue
    
            # ===== 新貼文 =====
            common.savelog(1, "BalalinkPostClick", "New post, adding")
            visited.add(url)
    
            # 👉 在這裡做你的「任務操作」
            # 例如：停留幾秒、點讚、等等
            wait(2)
    
            # 返回列表
            go_back()
    
        # 每輪滑動
        wheel(WHEEL_DOWN, SCROLL_STEP)
        wait(WAIT_TIME)
    
    common.savelog(1, "BalalinkPostClick", "End")

def BalalinkLoginNew():
    # 試驗用（2026-10-24）：未登入 → 點預設頭像 → 點 Facebook 圖示 → 點「以○○的身分繼續」確認；失敗才留截圖
    # 單跑測試：NikkeBalalinkLoginTest.sikuli；已由 Balalink() 的「take Balalink x5」呼叫（排程實跑尚未驗證）
    if (not common.pic_click("1792850302986.png", sec=5, method="exist", delay=3, random_click=False)):
        common.savelog(1, "BalalinkLoginNew", "avatar not found (maybe logged in)")
        return False
    common.savelog(1, "BalalinkLoginNew", "click avatar")
    if (not common.pic_click(Pattern("1792850900001.png").similar(0.92), sec=10, method="wait", delay=5, random_click=False)):
        common.savelog(1, "BalalinkLoginNew", "facebook icon Failed")
        return False
    common.savelog(1, "BalalinkLoginNew", "click facebook")
    # Facebook 授權小視窗「以○○的身分繼續」→ 點確認
    if (not common.pic_click("1792850900002.png", sec=15, method="wait", delay=5, random_click=False)):
        common.savelog(1, "BalalinkLoginNew", "facebook confirm Failed")
        return False
    common.savelog(1, "BalalinkLoginNew", "click confirm")
    wait(10)
    # 登入成功後右上角不再是預設頭像
    if (exists("1792850302986.png", 5)):
        common.savelog(1, "BalalinkLoginNew", "still default avatar, login Failed")
        common.CapturePic(str(time.strftime('%H%M%S'))+"_BalalinkLoginNewFail")
        return False
    common.savelog(1, "BalalinkLoginNew", "login OK")
    return True

def Balalink():
    common.savelog(1, "Balalink", "take daily")
    ChromeOpen("levelinfinite")
    common.pic_click("1777976172798.png", sec=14, method="wait", delay=3)
    wait(10) 
    ChromeClose()

    common.savelog(1, "Balalink", "take mouthly")
    ChromeOpen("levelinfinite")
    common.pic_click("1777976182280.png", sec=14, method="wait", delay=3)
    wait(10)
    common.pic_click("1777975767541.png", sec=14, method="wait", delay=3)
    wait(10)
    common.pic_click("1777975943691.png", sec=10, method="exist", delay=3)
    common.pic_click("1778033764465.png", sec=0, method="exist", delay=3)
    common.pic_click("1778123765897.png", sec=0, method="exist", delay=3)
    common.pic_click("1792846311244.png", sec=0, method="exist", delay=3)
    wait(10) 
    ChromeClose()

    common.savelog(1, "Balalink", "take Balalink x5")
    ChromeOpen("Balalink")
    # 未登入時右上角是預設頭像（登入後是使用者自己的圖）→ Facebook 登入；已登入則函式直接回 False 不動作
    BalalinkLoginNew()
    common.pic_click("1778550144057.png", sec=5, method="wait", delay=3)
    BalalinkPostClick()
    wait(10) 
    common.pic_click("1778550144057.png", sec=5, method="wait", delay=3)
    if (common.pic_click("1780019536919.png", sec=10)):
        common.savelog(1, "Balalink", "take Balalink daily, check levelinfinite login")
    wait(10) 
    ChromeClose()

def ExitAPP():
    common.savelog(1,'ExitAPP','Start')
    tmp = 0
    while True:
        if (exists(Pattern("1729579032719.png").targetOffset(13,-2))):
            rightClick(Pattern("1729579032719.png").targetOffset(13,-2))
            if (common.pic_click("1729579070985.png", sec=5, method="exist", delay=2, click_away=True)):
                break
            else:
                tmp += 1
                common.savelog(1, "ExitAPP", "right click fail")
                if tmp > 10:
                    common.savelog(1, "ExitAPP", "right click WhileForceBreak")
                    utility.RebootRemote()
                    break
        else:
            common.savelog(1,'ExitAPP','Fail')
            utility.RebootRemote()
            break
    utility.CloseRemote()

# 2026-10-26 FrontlineBase 派遣收／派遣 state flow 版（plans/nikke-20261026-frontlinebase-mission-stateflow）
# 舊 FrontlineBaseMissionComplete／SetOff 保留不動；每個功能各只跑一次（原本連跑兩次是因為以前不穩定）
def FrontlineBaseMissionNewSeen(img, sec, tag):
    r = exists(img, sec)
    if not r:
        savelog(1,'FrontlineBaseMission',tag+' fail')
        common.CapturePic(str(time.strftime('%H%M%S'))+"_BaseMission"+tag+"Fail")
    return r

def FrontlineBaseMissionNewEnter():
    FrontlineBaseEnterBase()
    return FrontlineBaseMissionNewSeen("1734404723933.png",5,"Enter")

def FrontlineBaseMissionNewOpen():
    common.pic_click("1722240981599.png", sec=25, method="wait", delay=2, click_away=True)
    if (exists("1778775109767.png",5) or exists("1722241011030.png",0)):
        return True
    # 無可領／無可派遣是每日正常路徑，不截圖
    savelog(1,'FrontlineBaseMission','Open: no claim/setoff button')
    return True

def FrontlineBaseMissionNewRecover():
    FrontlineBaseEnterBase()

def FrontlineBaseMissionNewLock():
    if (exists("1775808291132.png",5)):
        common.CheckDailyFinish('NikkeBaseMission', "lock")

def FrontlineBaseMissionCompleteNewClaim():
    if (common.pic_click("1778775109767.png", sec=5, method="exist", delay=2, click_away=True)):
        GetRewardClick()
    else:
        savelog(1,'FrontlineBaseMission','Complete not found')
    return True

def FrontlineBaseMissionCompleteNew():
    if (common.CheckDailyFinish('NikkeBaseMission', "exists")):
        common.savelog(1,'NikkeBaseMission','NikkeBaseMission finish')
        return True
    savelog(1,'FrontlineBaseMissionCompleteNew','Start')
    FLOW = [
        {"name": "Enter",
         "check": lambda: exists("1734404723933.png", 0),
         "action": FrontlineBaseMissionNewEnter},
        {"name": "Open",
         "check": lambda: exists("1778775109767.png", 0) or exists("1722241011030.png", 0),
         "action": FrontlineBaseMissionNewOpen},
        {"name": "Claim",
         "check": lambda: False,
         "action": FrontlineBaseMissionCompleteNewClaim},
    ]
    result = common.run_flow(FLOW, FrontlineBaseMissionNewRecover)
    FrontlineBaseMissionNewLock()
    savelog(1,'FrontlineBaseMissionCompleteNew','Result ' + str(result))
    return result

def FrontlineBaseMissionSetOffNewAll():
    if (common.pic_click("1722241011030.png", sec=14, method="exist", delay=2, click_away=True)):
        return FrontlineBaseMissionNewSeen("1722241043796.png",5,"SetOffAll")
    savelog(1,'FrontlineBaseMission','SetOff not found')
    return True

def FrontlineBaseMissionSetOffNewConfirm():
    common.pic_click("1722241043796.png", sec=5, method="exist", delay=2, click_away=True)
    return True

def FrontlineBaseMissionSetOffNew():
    if (common.CheckDailyFinish('NikkeBaseMission', "exists")):
        common.savelog(1,'NikkeBaseMission','NikkeBaseMission finish')
        return True
    savelog(1,'FrontlineBaseMissionSetOffNew','Start')
    FLOW = [
        {"name": "Enter",
         "check": lambda: exists("1734404723933.png", 0),
         "action": FrontlineBaseMissionNewEnter},
        {"name": "Open",
         "check": lambda: exists("1778775109767.png", 0) or exists("1722241011030.png", 0),
         "action": FrontlineBaseMissionNewOpen},
        {"name": "SetOffAll",
         "check": lambda: exists("1722241043796.png", 0),
         "action": FrontlineBaseMissionSetOffNewAll},
        {"name": "Confirm",
         "check": lambda: False,
         "action": FrontlineBaseMissionSetOffNewConfirm},
    ]
    result = common.run_flow(FLOW, FrontlineBaseMissionNewRecover)
    FrontlineBaseMissionNewLock()
    savelog(1,'FrontlineBaseMissionSetOffNew','Result ' + str(result))
    return result

# plans/nikke-20261026-evening-launcher-stall O2（2026-10-27）：診斷用，未接進主流程。
# 送一次 launcher 指令，記錄指令前後遠端畫面（各一張）。零迴圈、零重試。
def LauncherStartProbeNew():
    if exists("1722238017424.png") or exists("1722237985536.png", 0):
        savelog(1,'LauncherProbe','PreExisting')
        return "pre"
    common.CapturePic(str(time.strftime('%H%M%S'))+"_LauncherProbeBefore")
    utility.RunCMD(r"C:\NIKKE_HMT\Launcher\nikke_launcher_hmt.exe",10)
    found = exists("1722237985536.png", 10)
    common.CapturePic(str(time.strftime('%H%M%S'))+"_LauncherProbeAfter")
    if found:
        savelog(1,'LauncherProbe','Found')
        return "found"
    savelog(1,'LauncherProbe','NotFound')
    return "notfound"
# plans/nikke-20261026-evening-launcher-stall O4（2026-10-27）：卡住診斷，使用者授權「做b」接進主流程一行。
# daemon 執行緒定期看兩個 log 檔的 mtime，靜默超過 stall_sec 就把各執行緒堆疊寫進 Detail\<HHMMSS>_StallDump.txt。
# 只寫自己的傾印檔，不碰共用 log、不操作遊戲。
def StallWatchdogNew(stall_sec=900, poll_sec=30):
    import threading
    import traceback
    from java.lang import Thread as JThread

    def _dump_stall(age, nth):
        path = os.path.join(common.LogDetailPath, time.strftime('%H%M%S') + "_StallDump.txt")
        f = open(path, 'w')
        try:
            f.write("StallDump %d age_sec=%d stall_sec=%d now=%s\n" % (nth, age, stall_sec, time.strftime('%Y-%m-%d %H:%M:%S')))
            f.write("==== Java threads ====\n")
            for ent in JThread.getAllStackTraces().entrySet():
                th = ent.getKey()
                f.write("--- %s daemon=%s state=%s\n" % (th.getName(), th.isDaemon(), th.getState()))
                for el in ent.getValue():
                    f.write("    at %s\n" % el)
            f.write("==== Python frames ====\n")
            if hasattr(sys, '_current_frames'):
                for tid, fr in sys._current_frames().items():
                    f.write("--- thread %s\n" % tid)
                    f.write("".join(traceback.format_stack(fr)))
            else:
                f.write("sys._current_frames unavailable\n")
        finally:
            f.close()

    def _body():
        try:
            last = None
            dumped = 0
            while True:
                time.sleep(poll_sec)
                newest = None
                for nm in ('LogFile', 'LogDetailFile'):
                    p = getattr(common, nm, None)
                    if not p:
                        continue
                    try:
                        m = os.stat(p).st_mtime
                    except Exception:
                        continue
                    if newest is None or m > newest:
                        newest = m
                if newest is None:
                    continue
                if last is None or newest > last:
                    last = newest
                    dumped = 0
                age = time.time() - newest
                if dumped < 2 and age > stall_sec * (dumped + 1):
                    dumped += 1
                    _dump_stall(age, dumped)
        except Exception as e:
            try:
                f2 = open(os.path.join(common.LogDetailPath, time.strftime('%H%M%S') + "_StallDump.txt"), 'w')
                f2.write("watchdog error: %s\n" % str(e))
                f2.close()
            except Exception:
                pass

    t = threading.Thread(target=_body)
    t.setDaemon(True)
    t.start()
    return t
# ----------------------------- game run

try:
    # 等待 semaphore 檔案消失（代表其他程序已完成）
    common.Semaphore(semaphore_file, "wait")
    # 建立 semaphore 檔案，表示這個程序正在執行
    common.Semaphore(semaphore_file, "lock")
    StallWatchdogNew()

    #PVPchampion()
    #common.CheckDailyFinish('Nikke', "lock")
    #BackTitle()
    #InfinitePass()
    #PersonalChallenge()
    #FrontlineBaseGetHeart()
    #SimulationRoomQuick()
    #FrontlineBaseRecycleRoom()
    #GetDailyMission()
    #InterceptionBOSS("hand")  #"module""hand""body""head""feet"
    #Balalink()
    #MissionSpe()
    #OpenBox2()
    #exit(0)

    savelog(1,'Nikke','Start.xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx')
    FrontlineBase()
    PVP()
    PVProokie()
    PVPchampion()
    MoneyBuy()
    Buy()
    #SimulationRoom()
    SimulationRoomQuickNew()
    InterceptionBOSS("module")  #"module""hand""body""head""feet"
    TribeTower()
    GetDailyMission()
    PersonalChallenge()
    MissionSpe()
    OpenBox2()
    FrontlineBaseLevelUp()
    InfinitePass()
    ExitAPP()
    Balalink()
    common.CheckDailyFinish('Nikke', "lock")
    savelog(1,'Nikke','End')

except Exception as e:
    import traceback
    err_msg = "Exception Error: " + str(e)
    common.savelog(1, "Exception", err_msg)  # 記錄詳細錯誤訊息 (0=>存檔並記log ,1=>只記log)
    traceback.print_exc()  # 印出完整 stack trace

finally:
    # 無論發生什麼狀況，都確保移除 semaphore 檔
    common.Semaphore(semaphore_file, "release")