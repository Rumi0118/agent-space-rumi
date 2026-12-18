try:
    import random
    import datetime
    import os,time
    import shutil
    import re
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

# ----------------------------- Initial Items
day = datetime.date.today()
BasePath = r"<DROPBOX-ROOT>\Game"

common.init_paths(BasePath, "PokeCard", reset_hour=14)

LogPath = common.LogPath
LogFile = common.LogFile

semaphore_file = os.path.join(LogPath, "RemoteRun_lock.txt")

## pool 等級
#pool_target_obj = Pattern("1779961701291.png").similar(0.90)
#pool_target_obj = Pattern("1779961725912.png").similar(0.90)
#pool_target_obj = Pattern("1780985052888.png").similar(0.96) # 高級
pool_target_obj = Pattern("1778118866917.png").similar(0.80)
## pool 關卡
pool_target = "1792378726491.png"
#pool_target = "1792118152445.png"
## 選隊伍
pool_team_check = Pattern("1789014749258.png").similar(0.90)
pool_team_select = Pattern("1789014725802.png").similar(0.90)
#pool_team_check = Pattern("1790302304527.png").similar(0.90)
#pool_team_select = Pattern("1790302281737.png").similar(0.90)
#pool_team_check = Pattern("pool_team_check.png").similar(0.90)
#pool_team_select = Pattern("pool_team_select.png").similar(0.90)
#pool_team_check = Pattern("1779962022150.png").similar(0.90)
#pool_team_select = Pattern("1779961998151.png").similar(0.90)
#pool_team_check = Pattern("1781165154830.png").similar(0.90)
#pool_team_select = Pattern("1781165124543.png").similar(0.90)
#pool_team_check = Pattern("1781250739602.png").similar(0.80)
#pool_team_select = Pattern("1781250716107.png").similar(0.80)
#pool_team_check = Pattern("1781269088894.png").similar(0.90)
#pool_team_select = Pattern("1781269111882.png").similar(0.90)
#pool_team_check = Pattern("pool_team_check.png").similar(0.80)
#pool_team_select = Pattern("pool_team_select.png").similar(0.80)
#pool_team_check = Pattern("1787717724555.png").similar(0.90)
#pool_team_select = Pattern("1787717698946.png").similar(0.90)
#pool_team_check = Pattern("1790219841948.png").similar(0.90)
#pool_team_select = Pattern("1790219818340.png").similar(0.90)
#pool_team_check = Pattern("1792378835037.png").similar(0.90)
#pool_team_select = Pattern("1792378806686.png").similar(0.90)
#pool_team_check = Pattern("pool_new_card_task_check.png").similar(0.90)
#pool_team_select = Pattern("pool_new_card_task_select.png").similar(0.90)

accounts = {
    "account1": {
        "enable": True,  # True,False
        "path": r'"C:\Program Files\Netease\MuMuPlayer\nx_main\MuMuNxMain.exe" -p jp.pokemon.pokemontcgp -v 0',
        "status": "idle",
        "status_time": None,
        "region": None,
        "target": None,
        "win_count": 0,
        "win_target": 1,
        "pool_target_obj": pool_target_obj,
        "pool_target": pool_target,
        "pool_team_check": pool_team_check,
        "pool_team_select": pool_team_select,
        "self_pvp_win": True,  # True False
        "reboot_count": 0,
        "recover_count": 0,
        "secondary_timeout": False,
        "daily_reward_claimed": False,
        "home_since": None,
    },

    "account2": {
        "enable": True,
        "path": r'"C:\Program Files\Netease\MuMuPlayer\nx_main\MuMuNxMain.exe" -p jp.pokemon.pokemontcgp -v 1',
        "status": "idle",
        "status_time": None,
        "region": None,
        "target": None,
        "win_count": 0,
        "win_target": 2,
        "pool_target_obj": pool_target_obj,
        "pool_target": pool_target,
        "pool_team_check": pool_team_check,
        "pool_team_select": pool_team_select,
        "self_pvp_win": False,  # True False
        "reboot_count": 0,
        "recover_count": 0,
        "secondary_timeout": False,
        "daily_reward_claimed": False,
        "home_since": None,
    }
}

STATUS_IDLE = "idle"
STATUS_HOME = "home"
STATUS_ENTER = "enter"
STATUS_BATTLE = "battle"
STATUS_BATTLE_END = "battle_end"
STATUS_BATTLE_SELF_READY= "battle_self_ready"
#STATUS_BATTLE_SELF = "battle_self"
STATUS_FRIEND_CLICK = "friend_click"
STATUS_DAILY_GET = "daily_get"
STATUS_DAILY_REWARD = "daily_reward"
STATUS_MAIL_RECEIVE = "mail_receive"
STATUS_EXIT = "exit"

SECONDARY_TIMEOUT = 14 * 60  # 14 分鐘；必須嚴格小於 BACKTITLE_TIMEOUT，plans/pokecard-timeout-inflation-revert（09-17）還原過+600秒異動

BACKTITLE_TIMEOUT = 15 * 60  # 15 分鐘（秒數），BackTitle() 內部 escalation

BATTLE_RESULT_TIMEOUT = 20 * 60
BATTLE_FORCE_TIMEOUT = 30 * 60  # 30 分鐘（秒數）
Battle_Return_TIMEOUT = 15 * 60             # 15 分鐘（秒數）

HOME_TIMEOUT = 20 * 60  # 20 分鐘，home 狀態超時進 BackTitle(force) 階梯（關窗重開→重開機）；F7（2026-09-03, commit fdfcc59），詳見CODE-COMMENT-ARCHIVE.md


# ----------------------------- base functions

# ----------------------------- game functions

def find_games(anchor_img, expected_count, timeout=300):
    start = time.time()
    count = -1
    while True:
        # =================================================
        # timeout
        # =================================================
        if time.time() - start > timeout:
            common.write_log(
                "find_games TIMEOUT: expected {} but got {}".format(
                    expected_count,
                    count
                )
            )
            return None

        # =================================================
        # findAll anchor_img
        # =================================================
        try:
            matches = list(findAll(anchor_img))
        except FindFailed:
            print("Not found:", anchor_img)
            sleep(1)
            continue
        count = len(matches)
        common.write_log(
            "find_games, found =" + str(count), "detail"
        )

        # =================================================
        # 找到正確數量
        # =================================================

        if count >= expected_count:
            # 依 X 排序（左到右）
            matches = sorted(
                matches,
                key=lambda m: m.getX()
            )
            # initialize
            account_keys = sorted(accounts.keys())
            # 建立 region map
            for idx, m in enumerate(matches):
                if idx >= len(account_keys):
                    break

                #acc_name = account_keys[idx]
                #直接暴力解
                if m.getX() < 800:
                    acc_name = "account1"
                else:
                    acc_name = "account2"

                # 直接存 Match（因為 Match 就是 Region）
                r = Region(
                    m.getX() - 3,
                    m.getY() - 3,
                    516,
                    965
                )
                accounts[acc_name]["region"] = r

                common.write_log(
                    "[find_games] Save Region {} ({},{},{},{})".format(
                        acc_name,
                        r.getX(),
                        r.getY(),
                        516,
                        965
                    ), "detail"
                )

                # debug
                m.highlight(1)

            # 確認所有啟用的 account 都有 region（防止 account2 殘留誤判）
            missing = [n for n, a in accounts.items() if a["enable"] and accounts[n]["region"] is None]
            if not missing:
                return accounts
            common.write_log("find_games: enabled accounts missing window: {}".format(missing), "detail")
            for n in missing:
                accounts[n]["region"] = None
        sleep(1)

def get_emulator_region(match):
    if not match:
        return None

    try:
        # 用中心點最穩
        center = match.getCenter()
        for name, acc in accounts.items():
            reg = acc.get("region")
            if reg and reg.contains(center):
                common.write_log(
                    "[get_emulator_region] {} -> {}".format(
                        center,
                        name
                    ),
                    "detail"
                )
                return name
        common.write_log(
            "[get_emulator_region] No region matched",
            "detail"
        )
        return None

    except Exception as e:
        common.write_log(
            "[get_emulator_region] Error: {}".format(e)
        )
        return None

def RunningCheck(timeout=20):
    utility.OpenRemote()
    # 算出要開的有幾個
    enable_count = sum(1 for acc in accounts.values() if acc["enable"])
#    if not find_games("1780566611497.png", enable_count, timeout=timeout):
    if not find_games("1783245393016.png", enable_count, timeout=timeout):
        return False
    return True

# plans/pokecard-entergame-detect-per-account（2026-10-04）：偵測各帳號視窗，只啟動缺窗的目標帳號
def DetectWindows():
    try:
        matches = list(findAll("1783245393016.png"))
    except:
        matches = []
    running = set()
    for m in matches:
        name = "account1" if m.getX() < 800 else "account2"
        accounts[name]["region"] = Region(m.getX() - 3, m.getY() - 3, 516, 965)
        running.add(name)
        common.write_log("[DetectWindows] Save Region {} ({},{},516,965)".format(name, m.getX() - 3, m.getY() - 3), "detail")
    return running

def WaitWindows(names, timeout):
    utility.OpenRemote()
    start = time.time()
    while True:
        running = DetectWindows()
        if set(names) <= running:
            return True
        if time.time() - start > timeout:
            return False
        sleep(1)

def EnterGame(acc=None):
    if acc is None:
        targets = [n for n in sorted(accounts) if accounts[n]["enable"]]
    else:
        targets = [n for n in sorted(accounts) if accounts[n] is acc]
    if not targets:
        common.write_log('EnterGame: no target account')
        return

    if WaitWindows(targets, 20):
        return

    start = time.time()
    running = DetectWindows()
    missing = [n for n in targets if n not in running]
    if not missing:
        return

    # Sequential launch with 50s gap (prevent laptop overload)
    for name in missing:
        common.write_log('EnterGame launching {}'.format(name))
        utility.RunCMD(accounts[name]["path"], 50)

    if WaitWindows(targets, 600):
        common.write_log('EnterGame OPEN {}s'.format(int(time.time() - start)))
        return

    running = DetectWindows()
    missing = [n for n in targets if n not in running]
    if not missing:
        return

    # Retry only the missing account
    common.write_log('EnterGame retry missing: {}'.format(missing))
    for name in missing:
        utility.RunCMD(accounts[name]["path"], 50)

    if WaitWindows(targets, 300):
        common.write_log('EnterGame retry OK')
        return

    common.write_log('EnterGame fail')

def BackTitle(acc, force=False, diag_label=None):
    timeout = BACKTITLE_TIMEOUT
    region = acc["region"]
    if not region and not force:
        if not common.pic_click(Pattern("1785172034659.png").targetOffset(67,0), method="wait", delay=5):  # MUMU 的強制廣告
            EnterGame()
            if acc["region"]:
                acc["home_since"] = time.time()
                if acc["status"] == STATUS_HOME:
                    acc["status_time"] = time.time()
        else:
            common.write_log('Close MUMUADV')
        return False
    if region and region.exists("1778643797854.png",0):
        acc["recover_count"] = 0
        return True
    if force or time.time() - acc["status_time"] > timeout:
        common.CapturePic(str(time.strftime('%H%M%S'))+"_BackTitle_timeout")
        acc["status_time"] = time.time()      # 重設開始時間
        if force or not RunningCheck():
            # plans/pokecard-backtitle-home-recover-unify（2026-10-04）：home逾時先關窗重開，仍卡住才重開機
            if force and acc.get("recover_count", 0) == 0 and ExitAPP(acc, strict=True):
                common.write_log('BackTitle recover: close window')
                acc["region"] = None
                acc["recover_count"] = 1
                acc["home_since"] = time.time()
                return False
            acc["recover_count"] = acc.get("recover_count", 0) + 1
            acc["reboot_count"] = acc.get("reboot_count", 0) + 1
            common.write_log('BackTitle WhileForceBreak_Reboot #{}'.format(acc["reboot_count"]))
            acc["region"] = None  # 清掉 region，下一輪走 EnterGame 重啟遊戲
            acc["home_since"] = time.time()  # F7修復：給這次重開機全新HOME_TIMEOUT額度，詳見CODE-COMMENT-ARCHIVE.md
            utility.RebootRemote()
            return False
    if diag_label:  # 純診斷截圖（pokecard/items/todo-enterbattle-fail-step-classification-20261017.md），不影響流程
        common.CapturePic("{}_{}BTpre".format(time.strftime('%H%M%S'), diag_label))
    if common.pic_click(Pattern("1790755161824.png").similar(0.85).targetOffset(-216,394), region=region):  # MUMU 的強制廣告
        if not common.pic_click("1790755102280.png", region=region):  # MUMU 的強制廣告
            common.write_log('BackTitle ad found')
    common.pic_click("1778643843124.png", region=region)
    #    common.pic_click("1778061107345.png", region=region)
    if (region.exists(Pattern("1780391987468.png").similar(0.80),0)):
        common.pic_click("1780392001403.png", method="wait", delay=10, region=region)
    if (region.exists(Pattern("1780897946996.png").similar(0.80),0)):
        common.pic_click("1780392001403.png", method="wait", delay=10, region=region)
    if (region.exists(Pattern("1779956013586.png").similar(0.80),0)):
        common.pic_click("1779956027163.png", method="wait", delay=10, region=region)
    if (region.exists(Pattern("1779956094016.png").similar(0.80),0)):
        common.pic_click("1779956027163.png", method="wait", delay=10, region=region)
    if (region.exists(Pattern("1789792800262.png").similar(0.80),0)):
        common.pic_click("1779956027163.png", method="wait", delay=10, region=region)
    if (region.exists("1788267355729.png",0)):
        common.pic_click("1779956027163.png", method="wait", delay=10, region=region)
    if (region.exists("1789178531343.png",0)):
        common.pic_click("1779956027163.png", method="wait", delay=10, region=region)
    if (region.exists("1780476935204.png",0)):
        common.pic_click("1780476946452.png", method="wait", delay=10, region=region)
    if (region.exists("1782186046130.png",0)):
        common.pic_click("1782186057673.png", method="wait", delay=10, region=region)
    # plans/pokecard-enterbattle-stuck-tab-recovery（2026-09-29）：卡在「對戰」分頁時點回首頁tab
    if (region.exists("1790500001001.png",0)):
        if diag_label:
            common.write_log("BackTitle diag: stuck-tab rule hit")
        common.pic_click("1790500001002.png", method="wait", delay=10, region=region)
    PassClick(acc)
    # plans/pokecard-backtitle-no-reverify（2026-09-12）：補一次10秒有界重新驗證
    home_ok = region.exists("1778643797854.png", 10)
    if diag_label:
        common.write_log("BackTitle diag: home verify={}".format(bool(home_ok)))
        common.CapturePic("{}_{}BTpost".format(time.strftime('%H%M%S'), diag_label))
    if home_ok:
        acc["recover_count"] = 0
        return True
    return False

def BattleSurrender(acc):
    region = acc["region"]

    # items/todo-selfpvp-surrender-menu-left-open-stall（2026-10-07）：投降改 FLOW，選單/確認頁各自可偵測續跑
    def _open_menu():
        if common.pic_click("1778133451268.png", region=region):
            return True
        common.CapturePic("{}_{}".format(time.strftime('%H%M%S'), "battle_not_found"))
        common.write_log('BattleResult fail, battle not found', "detail")
        return False

    def _confirm():
        if common.pic_click(Pattern("1778138448632.png").similar(0.80), sec=5, region=region):
            common.write_log('BattleResult surrender')
            region.exists("1778060669371.png", 20)
            return True
        common.write_log('BattleResult surrender not found')
        return False

    FLOW = [
        {
            "name": "Battle_menu",
            "check": lambda: bool(region.exists("1778133489782.png", 0)),
            "action": _open_menu,
        },
        {
            "name": "Battle_surrender_item",
            "check": lambda: bool(region.exists(Pattern("1778138448632.png").similar(0.80), 0)),
            "action": lambda: common.pic_click("1778133489782.png", method="wait", sec=5, region=region),
        },
        {
            "name": "Battle_surrender_confirm",
            "check": lambda: bool(region.exists("1778060669371.png", 0)),
            "action": _confirm,
        },
    ]
    return common.run_flow(FLOW, lambda: None)

def BattleResult(acc):
    timeout = BATTLE_RESULT_TIMEOUT
    force_timeout = BATTLE_FORCE_TIMEOUT
    win = None
    region = acc["region"]
    battle_started = False

    if (region.exists(Pattern("1778060103485.png").similar(0.85),0)):
        common.pic_click(Pattern("1778060103485.png").similar(0.85), method="wait", sec=25, region=region)
        common.write_log('BattleResult battle start')
        battle_started = True
    if (region.exists(Pattern("1778146795009.png").similar(0.90),0)):
        common.write_log('BattleResult energy use out')
        acc["win_count"] = 99
        win = "useout"

    if time.time() - acc["status_time"] > timeout:
        BattleSurrender(acc)
#    if time.time() - acc["status_time"] > timeout:
#        acc["status"] = STATUS_HOME
#        common.write_log('BattleResult timeout BackTitle')
    if (common.pic_click("1778062207441.png", delay=10, region=region) or common.pic_click(Pattern("1778143464557.png").similar(0.80), region=region)):
#    if (region.exists("1778062207441.png")):
        common.write_log('Battle win')
        win = "win"
        acc["win_count"] = acc["win_count"] + 1
        if acc["target"] == "self_pvp":
            common.CheckDailyFinish('daily_win_count', "increase")
            for account_name, acc in accounts.items():
                acc["win_count"] = common.CheckDailyFinish('daily_win_count', "get")
        common.write_log('win count: ' + str(acc["win_count"]) + '/' + str(acc["win_target"]))
    if (common.pic_click("1778060669371.png", region=region)):
        common.write_log('Battle defeated')
        win = "lose"
    if (common.pic_click("1778648527681.png", region=region)):
        common.write_log('Battle draw')
        win = "lose"
    # items/todo-limit-review-layout-20261030：剛點完對戰！時準備畫面的 X 還沒消失，會被誤判成結算關閉鈕而提早判 lose，同一次呼叫不檢查
    if (not battle_started and common.pic_click("1778061107345.png", region=region)):
        common.write_log('Battle close')
        # items/todo-selfpvp-surrender-battle-end-stall-13min（2026-10-07）：self_pvp 須偵測到戰敗才退出
        if acc["target"] != "self_pvp":
            win = "lose"
    if win:
        common.write_log("BattleResult: " + str(win))
    return win

def BattleReturn(acc):
    timeout = Battle_Return_TIMEOUT
    region = acc["region"]

    if time.time() - acc["status_time"] > timeout:
        acc["status"] = STATUS_HOME
        common.write_log('BattleReturn timeout BackTitle')
    PassClick(acc)
    if (region.exists(Pattern("1779454087100.png").similar(0.80),0)):
        return True
    if (region.exists("1780300945077.png",0)):
        return True
    return False

def PassClick(acc):
    region = acc["region"]
    if common.pic_click("1780456418811.png", region=region):
        common.write_log('BattleReturn PassClick thanks')
        common.pic_click("1778061107345.png", region=region)
    else:
        common.pic_click("1778061107345.png", region=region)
        common.pic_click("1778062207441.png", region=region)
        common.pic_click(Pattern("1778060997333.png").similar(0.80), region=region)
        common.pic_click("1778143464557.png", region=region)
        common.pic_click("1778060669371.png", region=region)
        common.pic_click("1778648527681.png", region=region)
        # F7事故（2026-09-03）：這兩張裁得緊，收緊到0.96避免跨畫面誤點，詳見CODE-COMMENT-ARCHIVE.md
        common.pic_click(Pattern("1788410216887.png").similar(0.96), region=region)  # 卡片詳細畫面關閉鈕
        common.pic_click(Pattern("1788410217108.png").similar(0.96), region=region)  # 「火箭隊的野心」活動畫面關閉鈕
        if (region.exists(Pattern("1781287933598.png").similar(0.80),0)):
            common.pic_click("1779956027163.png", method="wait", delay=10, region=region)

def Enter_battle(acc, sec=0, clear_ad=False, stuck_capture_label=None):
    region = acc["region"]
    if region.exists("pvp_s1_ready_wanfa.png", 0):  # 已在 PVP tab，不需導航
        return True
    # plans/pokecard-personalenterlimit-enterbattle-zerowait（2026-09-15）：新增可選參數，預設值等同修復前行為
    if clear_ad:
        if common.pic_click(Pattern("1787822134780.png").targetOffset(219,-416), region=region):  # MUMU 的強制廣告
            common.write_log('Enter_battle ad found')
    if (common.pic_click(Pattern("1778119210457.png").similar(0.80), region=region, sec=sec)):
        ready = common.pic_click("pvp_s1_ready_wanfa.png", region=region, sec=10, method="find")
        # plans/pokecard-enterbattle-fail-20261021-step2-reclick（2026-10-22）：步驟②失敗盲重點導覽圖示最多2次，圖示找不到即放棄
        for n in (1, 2):
            if ready:
                break
            common.write_log('Enter_battle: step2 re-click {}'.format(n))
            if not common.pic_click(Pattern("1778119210457.png").similar(0.80), region=region, sec=sec):
                break
            ready = common.pic_click("pvp_s1_ready_wanfa.png", region=region, sec=10, method="find")
        if (ready and common.pic_click("pvp_others_battle_btn.png", region=region, sec=14, method="find")):
            wait(10)  # 因為 UI 會 delay，圖出來點了沒反應，硬等十秒實測安全
            return True
    if stuck_capture_label:
        common.CapturePic("{}_{}".format(time.strftime('%H%M%S'), stuck_capture_label))
    return False

def Enter_personal(acc):
    region = acc["region"]
    if (common.pic_click("1778119232320.png", region=region)):
        if (region.exists("1778140915508.png", 90)):
            pass
        return True
    return False

def PersonalEnter(acc):
    region = acc["region"]
    if common.pic_click("1778119124512.png", region=region) or common.pic_click("1778119210457.png", region=region):
        common.pic_click("1778119232320.png", method="wait", sec=25, region=region)
        return True
    return False

def ListSnap(region):
    import java.awt.Robot as AwtRobot
    import java.awt.Rectangle as AwtRect
    # 只取清單列區域，避開上緣會動的活動橫幅與底部會閃動的浮動按鈕（牌組／兌換處／任務），否則靜止的清單也會被判成有捲動
    return AwtRobot().createScreenCapture(AwtRect(region.x + 30, region.y + 400, region.w - 60, 340))

def ListMoved(a, b):
    # 抽樣比對兩張清單截圖，差異點超過 1% 視為清單有捲動
    diff = 0
    total = 0
    for x in range(0, a.getWidth(), 8):
        for y in range(0, a.getHeight(), 8):
            pa = a.getRGB(x, y)
            pb = b.getRGB(x, y)
            d = abs(((pa >> 16) & 255) - ((pb >> 16) & 255)) + abs(((pa >> 8) & 255) - ((pb >> 8) & 255)) + abs((pa & 255) - (pb & 255))
            total += 1
            if d > 40:
                diff += 1
    return diff * 100 > total

def WheelToTarget(acc, target, clickCheck, hoverPic, delay=5, click_check_sec=None, stuck_capture_label=None, end_fallback=None):
    region = acc["region"]
    # 滑動設定
    SCROLL_STEP = 1
    WAIT_TIME = 2
    # timeout 設定
    start_time = time.time()      # 記錄開始時間
    timeout = 3 * 60             # 3 分鐘（秒數）
    # plans/pokecard-personalenterlimit-wheeltarget-timeout（2026-09-14）：新增可選參數，預設None時行為不變
    if click_check_sec is not None:
        clickCheckFound = region.exists(clickCheck, click_check_sec)
    else:
        clickCheckFound = region.exists(clickCheck)
    # 要先點擊視窗確認 focus 在目標視窗
    if (clickCheckFound):
        common.write_log('WheelToTarget find: '+ str(clickCheck), "detail")
        common.pic_click(clickCheck, method="wait", region=region)
        still = 0
        while (not region.exists(target)):
            if time.time() - start_time > timeout:
                return False
            common.write_log('BattleRepeat wheel target')
            m = region.exists(hoverPic, 2)  # 等 2 秒
            # 要移到可以滑動的位置再滾滾輪才會有作用
            if m:
                hover(m)
            else:
                common.write_log('WheelToTarget hoverPic fail break')
                return False
            before = ListSnap(region) if end_fallback else None
            wheel(WHEEL_DOWN, SCROLL_STEP)
            wait(WAIT_TIME)
            # items/todo-limit-review-layout-20261030：清單連續兩次沒捲動且仍沒有目標 = 到底，交給 end_fallback
            if end_fallback and not region.exists(target, 0):
                if ListMoved(before, ListSnap(region)):
                    still = 0
                else:
                    still += 1
                    if still >= 2:
                        common.write_log('WheelToTarget list end without target')
                        return end_fallback()
    else:
        common.write_log('WheelToTarget clickCheck fail break')
        if stuck_capture_label:
            common.CapturePic("{}_{}".format(time.strftime('%H%M%S'), stuck_capture_label))
        return False
    if (region.exists(target)):
        common.pic_click(target, method="wait", region=region, delay=delay)
        common.write_log('WheelToTarget finish')
        return True
    return False

def BattleTeam(acc, team_check, team_select):
    region = acc["region"]
    if (region.exists("1778060092404.png", 0)):
        if (region.exists(team_check, 0)):
            return True
        common.pic_click(Pattern("1778060092404.png").targetOffset(-141,-218), method="wait", region=region)
        wait(10)
        WheelToTarget(acc, team_select, "1779249432141.png", Pattern("1779249432141.png").targetOffset(0,286))
        common.pic_click("1779249847991.png", method="wait", region=region)

def BattleEnter(acc, team_check, team_select):
    region = acc["region"]
    if (region.exists("1778060092404.png",0)):
        BattleTeam(acc, team_check, team_select)
        if (common.pic_click("1778060092404.png", method="wait", region=region, sec=25)):
            return True
    return False

def PersonalEnterPool(acc):
    region = acc["region"]
    FLOW = [
        {
            "name": "Enter_battle",
            "action": lambda:
                Enter_battle(acc),
        },
        {
            "name": "Enter_personal",
            "action": lambda:
                Enter_personal(acc),
        },
        {
            "name": "Enter_battie_pool",
            "action": lambda:
                common.pic_click("1778140915508.png", region=region, delay=14),
        },
        {
            "name": "WheelToTarget_level",
            "action": lambda:
                WheelToTarget(acc, acc["pool_target_obj"], Pattern("1778119333277.png").targetOffset(-15,-223), Pattern("1778119333277.png").similar(0.85), delay=5),
        },
        {
            "name": "WheelToTarget_target",
            "action": lambda:
                WheelToTarget(acc, acc["pool_target"], Pattern("1778061725943.png").similar(0.80).targetOffset(-170,0), "1778061575402.png", delay=25),
        },
        {
            "name": "BattleEnter",
            "action": lambda:
                BattleEnter(acc, acc["pool_team_check"], acc["pool_team_select"]),
        }
    ]
#    return common.run_flow(FLOW, BackTitle)
    return common.run_flow(
        FLOW,
        lambda: BackTitle(acc)
    )

# items/todo-limit-review-layout-20261030：限時活動有「常態版」(清單有精英、有活動限時特攻隊伍)與「特別回顧版」(清單只有高級、無精英、無租借隊伍)兩種版面
LIMIT_LAYOUT = {"review": None}

def LimitPickReviewDeck(acc):
    region = acc["region"]
    LIMIT_LAYOUT["review"] = True
    common.write_log("LimitPickReviewDeck: review layout -> click deck pill")
    if not common.pic_click("limit_review_deck_pill.png", method="wait", region=region):
        return False
    return bool(region.exists("1778060092404.png", 90))  # 準備畫面載入慢，等自動 OFF 出現

def LimitPick(acc, check_offset, click_check_sec=None, label=None):
    LIMIT_LAYOUT["review"] = False
    return WheelToTarget(acc, Pattern("1779246395840.png").similar(0.90), Pattern("1789386974332.png").targetOffset(check_offset[0], check_offset[1]), "1778140628893.png", delay=25, click_check_sec=click_check_sec, stuck_capture_label=label, end_fallback=lambda: LimitPickReviewDeck(acc))

def LimitBattleEnter(acc):
    region = acc["region"]
    if LIMIT_LAYOUT["review"]:  # 回顧版沒有活動限時特攻隊伍可選，跳過選隊直接點自動 OFF
        if region.exists("1778060092404.png", 0):
            return bool(common.pic_click("1778060092404.png", method="wait", region=region, sec=25))
        return False
    return BattleEnter(acc, "1782055866399.png", "1782055851790.png")

def PersonalEnterLimit(acc, account_name=None):
    region = acc["region"]

    if not Enter_battle(acc, sec=15, clear_ad=True, stuck_capture_label="{}EBStuck".format(account_name or "unknown")):
        common.write_log("PersonalEnterLimit: Enter_battle FAIL -> BackTitle")
        BackTitle(acc, diag_label=account_name or "unknown")
        return False
    common.write_log("PersonalEnterLimit: Enter_battle OK")

    if not Enter_personal(acc):
        common.write_log("PersonalEnterLimit: Enter_personal FAIL -> BackTitle")
        BackTitle(acc)
        return False
    common.write_log("PersonalEnterLimit: Enter_personal OK")

    if region.exists("1778140915508.png", 15) and not region.exists("1778135768612.png", 0):
        common.write_log("PersonalEnterLimit: CRD gone -> STATUS_EXIT")
        acc["status"] = STATUS_EXIT
        BackTitle(acc)
        return False
    common.write_log("PersonalEnterLimit: CRD found -> FLOW start")

    FLOW = [
        {
            "name": "Enter_battie_limit",
            "action": lambda:
                common.pic_click("1778135768612.png", region=region)
                and region.exists("1789386974332.png", 90),
        },
        {
            # plans/pokecard-personalenterlimit-wheeltarget-timeout（2026-09-14）：check沿用短等待，action才加長等待
            "name": "WheelToTarget_level",
            "check": lambda:
                LimitPick(acc, (-94, -1)),
            "action": lambda:
                LimitPick(acc, (-96, -2), click_check_sec=30, label="{}ELStuck".format(account_name or "unknown")),
        },
        {
            "name": "BattleEnter",
            "action": lambda:
                LimitBattleEnter(acc),
        }
    ]
    result = common.run_flow(
        FLOW,
        lambda: BackTitle(acc)
    )
    if result:
        common.write_log("PersonalEnterLimit: GREEN LIGHT - FLOW complete")
    else:
        common.write_log("PersonalEnterLimit: RED LIGHT - FLOW failed")
    return result

def PersonalEnterRandom(acc):
    region = acc["region"]
    FLOW = [
        {
            "name": "Enter_battle",
            "action": lambda:
                Enter_battle(acc),
        },
        {
            "name": "Enter_personal",
            "action": lambda:
                Enter_personal(acc),
        },
        {
            "name": "Enter_battie_pool",
            "action": lambda:
                common.pic_click("1783008636712.png", region=region, delay=14),
        },
        {
            "name": "WheelToTarget_level",
            "action": lambda:
                WheelToTarget(acc, Pattern("1779246395840.png").similar(0.90), "1783008707463.png", "1778140628893.png", delay=5),
        },
        {
            "name": "BattleEnter",
            "action": lambda:
                BattleEnter(acc, Pattern("1789014749258.png").similar(0.90), Pattern("1789014725802.png").similar(0.90)),
#                BattleEnter(acc, "1782055866399.png", "1782055851790.png"),
#                BattleEnter(acc, Pattern("pool_new_card_task_check.png").similar(0.90), Pattern("pool_new_card_task_select.png").similar(0.90)),
        }
    ]
#    return common.run_flow(FLOW, BackTitle)
    return common.run_flow(
        FLOW,
        lambda: BackTitle(acc)
    )

def PersonalEnterSelfPVP(acc, account_name=None):
    region = acc["region"]
    # pokecard/items/todo-selfpvp-private-room-newui-20261029.md（2026-10-29）：改版後兩個帳號都「參加→密語」輸入同一組密碼，無房間時第一個參加者會直接進房，第二個進同一組配對（2026-10-30 實測）
    def room_ready():
        return bool(region.exists("pvp_private_room_header.png", 0))
    # 密碼對話框標題與輸入框內容無關；輸入框可能已預填舊密碼，故不用空欄位佔位圖
    pwd_title = "pvp_password_dialog_title.png"
    def type_password_and_ok():
        m = region.exists(Pattern(pwd_title).similar(0.95), 10)
        if not m:
            return False
        click(m.getCenter().offset(0, 150))  # 輸入框位於標題正下方 150px（實測），以標題為錨點
        wait(1)
        for i in range(12):  # 密語上限10字；Key.DELETE 經遠端會被打成 "." 字元，只能用 BACKSPACE（實測）
            type(Key.BACKSPACE)
            wait(0.2)
        common.slow_type("zxcvbnml")
        wait(3)
        return bool(common.pic_click("pvp_password_ok_btn.png", method="wait", sec=10, delay=3, region=region))
    FLOW = [
        {
            "name": "Enter_battle",
            "check": lambda: bool(region.exists("pvp_s1_ready_wanfa.png", 0)),
            # 純診斷截圖（pokecard/items/todo-run-time-breakdown-20261018-selfpvp-friendclick.md）
            # Enter_battle 失敗時對戰分頁常仍在渲染（失敗截圖按鈕未出現、之後才出現），改補等「玩法」鈕最多90秒（pokecard/items/todo-selfpvp-private-room-newui-20261029.md，2026-10-30）
            "action": lambda: Enter_battle(acc, stuck_capture_label="{}EBSP".format(account_name or "unknown"))
                or bool(region.exists("pvp_s1_ready_wanfa.png", 90)),
        },
        {
            "name": "Enter_PVP",
            "check": lambda: bool(region.exists("pvp_private_pvp_btn.png", 0)),
            "action": lambda:
                common.pic_click("pvp_others_battle_btn.png", region=region)
                and common.pic_click("pvp_private_pvp_btn.png", region=region, sec=90, method="find"),
        },
        {
            "name": "Enter_private_pvp",
            "check": lambda: bool(region.exists(Pattern("pvp_invite_btn.png").similar(0.90), 0)),
            "action": lambda:
                common.pic_click("pvp_private_pvp_btn.png", region=region)
                and common.pic_click("pvp_invite_btn.png", region=region, sec=90, method="find", similarity=0.90),
        },
    ]
    FLOW += [
        {
            "name": "Enter_join_page",
            "check": lambda: bool(region.exists(Pattern("pvp_join_header.png").similar(0.90), 0)),
            "action": lambda:
                common.pic_click("pvp_join_btn.png", region=region)
                and common.pic_click("pvp_join_header.png", region=region, sec=90, method="find", similarity=0.90),
        },
        {
            "name": "Open_join_password_dialog",
            "check": lambda: bool(region.exists(Pattern(pwd_title).similar(0.95), 0)),
            "action": lambda:
                common.pic_click("pvp_join_pwd_row.png", region=region)
                and common.pic_click(pwd_title, region=region, sec=10, method="find", similarity=0.95),
        },
        {
            "name": "Join_room",
            "check": room_ready,
            "action": lambda:
                type_password_and_ok()
                and common.pic_click("pvp_private_room_header.png", region=region, sec=300, method="find")
                and common.pic_click("pvp_password_ready_marker.png", region=region, sec=10, method="find"),
        },
    ]
#    return common.run_flow(FLOW, BackTitle)
    return common.run_flow(
        FLOW,
        lambda: BackTitle(acc)
    )

def friend_click(account_name, acc):
    region = acc["region"]

    def _dropdown_page():
        m = region.exists("1780562135525.png", 30)
        if not m:
            return False
        hover(m)
        wheel(WHEEL_UP, 40)
        wait(1)
        wheel(WHEEL_DOWN, 30)
        wait(5)
    
    def _process_friend_queue():
        m = region.exists("1780562135525.png", 30)
        if not m:
            return False
        loop_start_time = time.time()  # plans/pokecard-friendclick-cross-account-starvation-root-fix（09-14）：純監控用計時
        for _ in range(3):
            # plans/pokecard-friendclick-check-region-scope（2026-10-08）：搜尋限定本帳號視窗
            common.pic_click("1780562428575.png", method="click_all", region=region)
            if region.exists(Pattern("1780562135525.png").targetOffset(344,403), 3):
                hover(m)
                wheel(WHEEL_DOWN, 10)
                wait(5)
                dragDrop(Pattern("1780562135525.png").targetOffset(344,403), Pattern("1780562135525.png").targetOffset(75,402))
                acc["fc_dragged_total"] = acc.get("fc_dragged_total", 0) + 1
                if acc["fc_dragged_total"] > 40:
                    return True
            else:
                return False
            wait(2)
        if time.time() - loop_start_time > 500:
            common.write_log("{} friend_click chunk long duration: {:.0f}s".format(account_name, time.time() - loop_start_time))
        return False

    FLOW = [
        {
            "name": "EnterFriendListEntry",
            "check": lambda: bool(region.exists("1780840242900.png", 0)),
            "action": lambda:
                common.pic_click("1780562075422.png", region=region, sec=30)
                and common.pic_click("1780840242900.png", region=region, sec=90, method="find"),
        },
        {
            "name": "EnterOthersCollectionPage",
            "check": lambda: bool(region.exists("1780562135525.png", 0)),
            "action": lambda:
                common.pic_click("1780562096236.png", region=region, sec=30)
                and common.pic_click("1780562135525.png", region=region, sec=90, method="find"),
        },
        {
            "name": "ProcessFriendQueue",
            "check": lambda: bool(common.pic_click("1780562428575.png", method="find_all", region=region, return_count=True) > 2),
            "action": _dropdown_page,
        },
        {
            "name": "ProcessFriendQueue",
            "check": lambda: False,
            "action": _process_friend_queue,
        },
    ]
    return common.run_flow(
        FLOW,
        lambda: BackTitle(acc)
    )

def daily_get(account_name, acc):
    region = acc["region"]

    def _enter_shop_redeem_panel():
        # plans/pokecard-friendclick-dailyget-state-precision-redesign（2026-09-19）：商店卡錯誤分頁主動偵測+回收
        if region.exists(Pattern("1789823221157.png").similar(0.85), 0):
            common.write_log("{} daily_get shop stuck at wrong panel -> recover".format(account_name))
            common.CapturePic("{}_{}DGWrongPanel".format(time.strftime('%H%M%S'), account_name))
            BackTitle(acc)
            return False
        return common.pic_click("1778643797854.png", region=region)

    def _claim_free_gift():
        if not common.pic_click(Pattern("1780569059301.png").similar(0.80), sec=10, delay=3, region=region):
            return False
        step2 = common.pic_click("1780563002355.png", method="wait", sec=10, delay=3, region=region)
        step3 = common.pic_click("1780563024597.png", method="wait", sec=10, delay=3, region=region)
        # plans/pokecard-dailyget-claim-gift-confirm-guard（2026-10-11）：step2/3失敗不報完成
        if not (step2 and step3): return False
        BackTitle(acc)
        common.write_log('daily_get done')
        return True

    FLOW = [
        {
            "name": "EnterShopRedeemPanel",
            "check": lambda: bool(region.exists("1780569123868.png", 0)),
            "action": _enter_shop_redeem_panel,
        },
        {
            "name": "ClaimFreeDailyGift",
            "check": lambda: bool(region.exists(Pattern("1780563047420.png").similar(0.80), 0)),
            "action": _claim_free_gift,
        },
    ]
    flow_done = common.run_flow(FLOW, lambda: BackTitle(acc))
    # plans/pokecard-completion-screenshot-reliability（2026-09-14）：DGDone拍照點用零等待被動核對，涵蓋兩種完成路徑
    if region.exists(Pattern("1780563047420.png").similar(0.80), 0):
        common.CapturePic("{}_{}DGDone".format(time.strftime('%H%M%S'), account_name))
    # 2026-09-23：改採信flow_done，避免BackTitle()已離開商店畫面後的再次核對常態性撲空，詳見pokecard/items/todo-dailyget-blank-screen-app-reload.md
    if flow_done or common.pic_click(Pattern("1780563047420.png").similar(0.80), sec=10, delay=3, region=region):
        return True
    return False

def daily_reward(account_name, acc):
    # plans/pokecard-daily-chain-state-refactor（2026-09-12）：四分頁獎勵軌道系統FLOW改寫

    region = acc["region"]

    def _open_reward_track_panel():
        common.pic_click(Pattern("1778643797854.png").targetOffset(90,128), region=region)
        if common.pic_click("1780563024597.png", region=region):
            common.write_log('daily_reward done')
        if common.pic_click("1780563265646.png", region=region):
            common.write_log('get_reward')
        return True  # 找不到不算失敗，原始碼語意——導覽動作本身不因單一按鈕沒找到而中斷

    def _claim_all_reward_tracks():
        if not region.exists("1778061107345.png", 0):  # F10續修v2：真的點到領取鍵前不呼叫BackTitle，詳見CODE-COMMENT-ARCHIVE.md
            return False
        # plans/pokecard-daily-reward-taskpage-nav-fix（commit 95e5ed9）：補上「不管分頁先點全部領取」步驟
        common.pic_click("1789211972755.png", delay=3, region=region)
        if not common.pic_click("1780563265646.png", region=region):
            common.pic_click(Pattern("1780675673359.png").similar(0.80), delay=3, region=region)  # 動章
            common.pic_click(Pattern("1780839949805.png").similar(0.80), delay=3, region=region)  # 社群週
            common.pic_click(Pattern("1780675583812.png").similar(0.90), delay=3, region=region)  # 牌組
            common.pic_click(Pattern("1780675733671.png").similar(0.80), delay=3, region=region)  # 每日
        if not common.pic_click("1780843837230.png", sec=10, delay=3, region=region):
            return False
        acc["daily_reward_claimed"] = True
        # plans/pokecard-completion-screenshot-reliability（2026-09-14）：旗標變True跟拍照是同一原子事件，daily_reward()明確排除在該Contract主修復範圍外，見其O1 item4
        common.CapturePic("{}_{}DRClaim".format(time.strftime('%H%M%S'), account_name))
        return True

    FLOW = [
        {
            "name": "OpenRewardTrackPanel",
            "check": lambda: bool(region.exists("1778061107345.png", 0)) or bool(acc.get("daily_reward_claimed")),
            "action": _open_reward_track_panel,
        },
        {
            "name": "ClaimAllRewardTracks",
            "check": lambda: bool(acc.get("daily_reward_claimed")),
            "action": _claim_all_reward_tracks,
        },
    ]
    if not common.run_flow(FLOW, lambda: BackTitle(acc)):
        return False
    # 對應原本結尾 863 行：同時滿足「真的領到」跟「真的回到標題」兩個條件才推進狀態。
    return BackTitle(acc)

def daily_reward_v2(account_name, acc):
    # items/todo-daily-reward-rerun-20261031（2026-11-01）：逐分頁以「全部領取」青綠字判完成；未接進主流程
    import java.awt.Robot as AwtRobot
    import java.awt.Rectangle as AwtRect
    region = acc["region"]
    ty = region.y + 834

    def snap_row():
        return AwtRobot().createScreenCapture(AwtRect(region.x + 5, region.y + 815, region.w - 10, 30))

    def snap_header():
        return AwtRobot().createScreenCapture(AwtRect(region.x + 30, region.y + 64, region.w - 60, 70))

    def btn_teal():
        img = AwtRobot().createScreenCapture(AwtRect(region.x + 340, region.y + 745, 140, 45))
        n = 0
        for x in range(img.getWidth()):
            for y in range(img.getHeight()):
                p = img.getRGB(x, y)
                if ((p >> 16) & 255) < 100 and ((p >> 8) & 255) > 140 and (p & 255) > 130:
                    n += 1
        return n

    def to_left():
        for _ in range(6):
            a = snap_row()
            dragDrop(Location(region.x + 47, ty), Location(region.x + 487, ty))
            time.sleep(2)
            if not ListMoved(a, snap_row()):
                return

    def click_tab(relx):
        click(Location(region.x + relx, ty))
        time.sleep(3)

    def claim_page(tag):
        n = btn_teal()
        if n < 30:
            return (0, True)
        done = 0
        for _ in range(3):
            click(Location(region.x + 407 + (done % 3), region.y + 767))
            t0 = time.time()
            ok = False
            while time.time() - t0 < 30:
                time.sleep(2)
                if region.exists("1780563024597.png", 0):
                    common.pic_click("1780563024597.png", region=region)
                if btn_teal() < 30:
                    ok = True
                    break
            common.write_log("DRv2 %s claim click teal %d -> %d ok=%s in %ds" % (tag, n, btn_teal(), ok, time.time() - t0))
            done += 1
            if ok:
                break
        common.CapturePic("{}_{}DRv2Claim{}".format(time.strftime('%H%M%S'), account_name, tag))
        return (done, btn_teal() < 30)

    def _open_reward_track_panel():
        common.pic_click(Pattern("1778643797854.png").targetOffset(90,128), region=region)
        if common.pic_click("1780563024597.png", region=region):
            common.write_log('daily_reward done')
        # 任務面板從大廳開啟實測 6~12 秒，等面板出現再往下
        opened = bool(region.exists("1778061107345.png", 25))
        common.write_log("DRv2 panel opened=%s" % opened)
        return opened

    def walk_pass(pass_no):
        # 回傳 (走訪分頁數, 領取次數, 沒領完的頁數)；橫向分頁不固定，每頁都判斷，只用標題截圖去重來終止
        to_left()
        visited = []
        claims = 0
        notdone = 0
        plan = [117, 304, 460]
        for k in range(14):
            relx = plan[k] if k < len(plan) else 428
            click_tab(relx)
            hdr = snap_header()
            seen = False
            for v in visited:
                if not ListMoved(hdr, v):
                    seen = True
            common.write_log("DRv2 pass%d step%d click relx=%d seen=%s teal=%d" % (pass_no, k, relx, seen, btn_teal()))
            if seen and k >= len(plan):
                break
            if not seen:
                visited.append(hdr)
            common.CapturePic("{}_{}DRv2p{}s{}".format(time.strftime('%H%M%S'), account_name, pass_no, k))
            c, done = claim_page("p%ds%d" % (pass_no, k))
            claims += c
            if not done:
                notdone += 1
        return (len(visited), claims, notdone)

    def _claim_tabs():
        if not region.exists("1778061107345.png", 0):
            return False
        total = 0
        final_ok = False
        for p in range(5):
            nv, claims, notdone = walk_pass(p)
            total += claims
            common.write_log("DRv2 pass%d visited=%d claims=%d notdone=%d" % (p, nv, claims, notdone))
            if claims == 0 and notdone == 0 and nv >= 2:
                final_ok = True
                break
        to_left()
        common.CapturePic("{}_{}DRv2End".format(time.strftime('%H%M%S'), account_name))
        common.write_log("DRv2 end total_claims=%d final_ok=%s" % (total, final_ok))
        if not final_ok:
            return False
        acc["daily_reward_claimed"] = True
        return True

    FLOW = [
        {
            "name": "OpenRewardTrackPanel",
            "check": lambda: bool(region.exists("1778061107345.png", 0)) or bool(acc.get("daily_reward_claimed")),
            "action": _open_reward_track_panel,
        },
        {
            "name": "ClaimAllTabs",
            "check": lambda: bool(acc.get("daily_reward_claimed")),
            "action": _claim_tabs,
        },
    ]
    if not common.run_flow(FLOW, lambda: BackTitle(acc)):
        return False
    return BackTitle(acc)

def mail_receive(account_name, acc):
    # plans/pokecard-daily-chain-state-refactor（2026-09-12）：FLOW改寫為真實空信箱提示文字check

    region = acc["region"]

    def _open_mail_panel():
        if common.pic_click(Pattern("1778643797854.png").targetOffset(81,-586), region=region):
            region.exists("1786292185924.png", 0)
            wait(5)
        common.pic_click("1782815831946.png", region=region)
        common.pic_click("1782815938424.png", region=region)
        common.pic_click(Pattern("1778060997333.png").similar(0.80), region=region)
        if common.pic_click("1782815708055.png", region=region):
            common.write_log('mail_receive get card')
        if common.pic_click("1780563024597.png", region=region):
            common.write_log('mail_receive done')
        return True

    def _claim_all_mail():
        if common.pic_click("1782815449048.png", region=region):
            common.write_log('mail_receive')
        if not region.exists("1778061107345.png", 0):
            return False
        if common.pic_click("1782816052356.png", sec=10, delay=3, region=region):
            return True  # plans/pokecard-completion-screenshot-reliability（09-14）：CapturePic移到函式結尾統一處理
        common.pic_click("1778061107345.png", delay=3, region=region)
        return False

    FLOW = [
        {
            "name": "OpenMailPanel",
            "check": lambda: bool(region.exists("1778061107345.png", 0)),
            "action": _open_mail_panel,
        },
        {
            "name": "ClaimAllMail",
            "check": lambda: bool(region.exists("1782816052356.png", 0)),
            "action": _claim_all_mail,
        },
    ]
    # plans/pokecard-completion-screenshot-reliability（2026-09-14）：MRDone截圖移到這裡涵蓋兩種完成路徑
    result = common.run_flow(FLOW, lambda: BackTitle(acc))
    if result:
        common.CapturePic("{}_{}MRDone".format(time.strftime('%H%M%S'), account_name))
    return result

def ExitAPP(acc, strict=False):
    region = acc["region"]
    common.write_log('ExitAPP start')
    if strict:
        clicks = 0
        while region and clicks < 5:
            if (common.pic_click(Pattern("1780566611497.png").targetOffset(264,0), region=region)):
                common.write_log('ExitAPP closeMUMU')
                clicks += 1
            else:
                common.write_log('ExitAPP finish')
                return clicks > 0
        return False
    while True:
        if (common.pic_click(Pattern("1780566611497.png").targetOffset(264,0), region=region)):
            common.write_log('ExitAPP closeMUMU')
        else:
            common.write_log('ExitAPP finish')
            return True
    return False

def handle_idle(account_name, acc):
    common.write_log(account_name + " idle")

def handle_home(account_name, acc):
    common.write_log(account_name + " home")

    if acc.get("home_since") is None:
        acc["home_since"] = time.time()

    timed_out = time.time() - acc["home_since"] > HOME_TIMEOUT
    if timed_out:
        common.write_log("{} home timeout -> recover".format(account_name))

    if BackTitle(acc, force=timed_out):
        acc["status_time"] = time.time()
        acc["home_since"] = None
        acc["status"] = STATUS_ENTER

def handle_enter(account_name, acc):
    common.write_log(account_name + " enter")

    if acc["win_count"] >= acc["win_target"]:
        common.write_log("{} WIN TARGET REACHED {}/{}".format(account_name, acc["win_count"], acc["win_target"]))
        if common.CheckDailyFinish('daily_reward', "exists"):
            acc["status"] = STATUS_EXIT
        else:
            # plans/pokecard-selfpvp-room-exit-missing（4deb2a2）：先離開私人房間，否則BackTitle守門等不到True
            if acc["target"] == "self_pvp":
                common.pic_click("1789122209416.png", sec=10, region=acc["region"])
            acc["status_time"] = time.time()
            acc["status"] = STATUS_FRIEND_CLICK
        return

    if acc["target"] == "pool":
        if PersonalEnterPool(acc):
            acc["status"] = STATUS_BATTLE
            acc["status_time"] = time.time()
    elif acc["target"] == "limit":
        if PersonalEnterLimit(acc, account_name):
            acc["status"] = STATUS_BATTLE
            acc["status_time"] = time.time()
    elif acc["target"] == "random":
        if PersonalEnterRandom(acc):
            acc["status"] = STATUS_BATTLE
            acc["status_time"] = time.time()
    elif acc["target"] == "self_pvp":
        if PersonalEnterSelfPVP(acc, account_name):
            acc["status"] = STATUS_BATTLE_SELF_READY
            acc["status_time"] = time.time()

def handle_battle(account_name, acc):
    win = None

    common.write_log(account_name + " battle")

    # plans/pokecard-battle-status-timeout-exit（2026-10-05）：battle 逾時轉 HOME，畫面離開對戰時不再空轉
    if time.time() - acc["status_time"] > BATTLE_FORCE_TIMEOUT:
        common.write_log("{} battle timeout -> STATUS_HOME".format(account_name))
        acc["status"] = STATUS_HOME
        acc["status_time"] = time.time()
        return
    if acc["target"] == "self_pvp":
        if not acc["self_pvp_win"]:
            common.write_log("battle self BattleSurrender")
            BattleSurrender(acc)
        else:
            common.write_log("battle self wait another BattleSurrender")
    
    win = BattleResult(acc)

    if win == "useout":
        acc["status"] = STATUS_IDLE
    if win in ("lose", "win"):
        acc["status"] = STATUS_BATTLE_END

def handle_battle_end(account_name, acc):
    common.write_log(account_name + " battle end")

    if BattleReturn(acc):
        common.write_log(account_name + ' Finish -> win count: ' + str(acc["win_count"]) + '/' + str(acc["win_target"]))
        acc["status_time"] = time.time()
        acc["status"] = STATUS_ENTER

def handle_battle_self_ready(account_name, acc):
    region = acc["region"]
    common.write_log(account_name + " battle self ready")

    if acc["win_count"] >= acc["win_target"]:
        acc["status"] = STATUS_ENTER

    if (region.exists(Pattern("pvp_password_ready_marker.png").similar(0.90),0)):
        common.write_log("battle self ready")
    else:
        acc["status"] = STATUS_ENTER
        
    if not accounts["account1"]["status"] == STATUS_BATTLE_SELF_READY:
        common.write_log("account1 not ready")
        return
    if not accounts["account2"]["status"] == STATUS_BATTLE_SELF_READY:
        common.write_log("account2 not ready")
        return

    if common.pic_click(Pattern("pvp_password_ready_marker.png").similar(0.90), method="find_all", return_count=True) == 2:
        common.CheckDailyFinish('battle_self_start', "lock")
        common.CheckDailyFinish('battle_self_end', "release")
        common.pic_click("1780300945077.png", method="click_all")
        common.write_log("battle self start")
        accounts["account1"]["status"] = STATUS_BATTLE
        accounts["account2"]["status"] = STATUS_BATTLE
        # plans/pokecard-battle-status-timeout-exit（2026-10-05）：開戰重設 status_time，避免等夥伴的時間算進 battle 逾時
        accounts["account1"]["status_time"] = time.time()
        accounts["account2"]["status_time"] = time.time()

def handle_friend_click(account_name, acc):
    common.write_log(account_name + " friend_click")

    if friend_click(account_name, acc):
        # plans/pokecard-friendclick-completion-timing+cross-account-starvation-root-fix：詳見CODE-COMMENT-ARCHIVE.md
        acc["status_time"] = time.time()
        backtitle_ok = False
        for _ in range(3):
            if BackTitle(acc):
                backtitle_ok = True
                break
            wait(3)
        if backtitle_ok:
            acc["status_time"] = time.time()
            acc["status"] = STATUS_DAILY_GET

def handle_daily_get(account_name, acc):
    common.write_log(account_name + " daily_get")

    if time.time() - acc["status_time"] > SECONDARY_TIMEOUT:
        common.write_log("{} daily_get timeout -> STATUS_EXIT".format(account_name))
        # F10（2026-09-09）：四個secondary phase同款自動截圖，見friend_click/daily_reward/mail_receive對應分支。
        common.CapturePic("{}_{}DGStuck".format(time.strftime('%H%M%S'), account_name))
        acc["status"] = STATUS_EXIT
        acc["status_time"] = time.time()
        acc["secondary_timeout"] = True
        return

    if daily_get(account_name, acc):
        # plans/pokecard-dailyget-completion-timing（2253264）：同款確認閘bug第二案例，同friend_click修法
        backtitle_ok = False
        for _ in range(3):
            if BackTitle(acc):
                backtitle_ok = True
                break
            wait(3)
        if backtitle_ok:
            acc["status_time"] = time.time()
            acc["status"] = STATUS_DAILY_REWARD

def handle_daily_reward(account_name, acc):
    common.write_log(account_name + " daily_reward")

    if time.time() - acc["status_time"] > SECONDARY_TIMEOUT:
        common.write_log("{} daily_reward timeout -> STATUS_EXIT".format(account_name))
        # F10 診斷用（2026-09-09），見 handle_daily_get 同款註解
        common.CapturePic("{}_{}DRStuck".format(time.strftime('%H%M%S'), account_name))
        acc["status"] = STATUS_EXIT
        acc["status_time"] = time.time()
        acc["secondary_timeout"] = True
        return

    if daily_reward_v2(account_name, acc):  # items/todo-daily-reward-rerun-20261031（2026-11-01）：改呼叫v2，舊daily_reward()保留
        acc["status_time"] = time.time()
        acc["status"] = STATUS_MAIL_RECEIVE

def handle_mail_receive(account_name, acc):
    common.write_log(account_name + " mail_receive")

    if time.time() - acc["status_time"] > SECONDARY_TIMEOUT:
        common.write_log("{} mail_receive timeout -> STATUS_EXIT".format(account_name))
        # F10 診斷用（2026-09-09），見 handle_daily_get 同款註解
        common.CapturePic("{}_{}MRStuck".format(time.strftime('%H%M%S'), account_name))
        acc["status"] = STATUS_EXIT
        acc["status_time"] = time.time()
        acc["secondary_timeout"] = True
        return

    if mail_receive(account_name, acc):
        acc["status"] = STATUS_EXIT

def handle_exit(account_name, acc):
    common.write_log(account_name + " exit")
    acc["home_since"] = None  # 保險重置：不管從哪條路徑走到 EXIT，都確保下次進 home 狀態時 home_since 是乾淨的

    if acc.get("target") == "self_pvp":
        if acc["win_count"] >= acc["win_target"]:
            # self_pvp 正常打完（win_target 已達成）：保留 MuMu 視窗，RunPool 接著用
            acc["status"] = STATUS_IDLE
        elif acc.get("reboot_count", 0) > 3:
            # BackTitle 已不再因 reboot_count>3 進 EXIT，此分支現為不可達的防呆，詳見CODE-COMMENT-ARCHIVE.md
            common.write_log("{} self_pvp EXIT with reboot_count>3 -> STATUS_IDLE (unrecoverable)".format(account_name))
            acc["status"] = STATUS_IDLE
        else:
            # 2026-09-06事故修復：回ENTER重試+重置secondary_timeout，避免誤判/拋棄夥伴，詳見CODE-COMMENT-ARCHIVE.md
            common.write_log("{} self_pvp EXIT before win_target -> retry ENTER".format(account_name))
            acc["status_time"] = time.time()
            acc["secondary_timeout"] = False
            acc["status"] = STATUS_ENTER
        return

    if ExitAPP(acc):
        acc["status"] = STATUS_IDLE

def Game_run():
    EnterGame()
    while True:
        for account_name, acc in accounts.items(): 
            common.write_log(account_name + " run. ########################################")
            if not acc["enable"]:
                continue
    
            status = acc["status"] 
            # plans/pokecard-morning-run-completion-regression（2026-10-06）：region 為 None 時不進需 region 的 handler，轉 HOME 交給 BackTitle→EnterGame
            if acc["region"] is None and status not in (STATUS_IDLE, STATUS_HOME, STATUS_EXIT):
                common.write_log("{} region missing in {} -> STATUS_HOME".format(account_name, status))
                acc["status"] = STATUS_HOME
                acc["status_time"] = time.time()
                continue
            handler = STATUS_HANDLER.get(status)
    
            if handler:
                common.write_log(
                    "Status: " + status
                ) 
                handler(account_name, acc) 
            else:
                common.write_log(
                    "Unknown status: " + status
                ) 
#            common.write_log(account_name + " run End. ########################################")
        # =================================================
        # 全部 idle -> 結束
        # =================================================
        all_idle = True
        for _acc in accounts.values():
            if _acc["enable"] and _acc["status"] != "idle":
                all_idle = False
                break

        if all_idle:
            common.write_log("All account idle, stop loop")
            break
        sleep(1)

def RunPool(target="pool", win_target=1, run_account1=True, run_account2=True):
    common.write_log("RunPool START target={} win_target={}".format(target, win_target))
    for account_name, acc in accounts.items():
        acc["enable"] = False
        acc["status"] = "home"
        acc["status_time"] = time.time()
        acc["target"] = target
        acc["win_target"] = win_target

    run_list = []

    if run_account1:
        run_list.append("account1")
    if run_account2:
        run_list.append("account2")
    for account in run_list:
        accounts[account]["enable"] = True
        common.write_log("RunPool account={} START".format(account))
        Game_run()
        accounts[account]["enable"] = False
        common.write_log("RunPool account={} DONE".format(account))
    common.write_log("RunPool COMPLETE target={}".format(target))

def RunSelfPVP(win_target):
    common.write_log("RunSelfPVP START win_target={}".format(win_target))
    common.CheckDailyFinish('battle_self_end', "release")
    common.CheckDailyFinish('battle_self_start', "release")
    for account_name, acc in accounts.items():
        acc["enable"] = True
        acc["status"] = "home"
        acc["status_time"] = time.time()
        acc["target"] = "self_pvp"
        acc["win_target"] = win_target
        acc["secondary_timeout"] = False
        acc["daily_reward_claimed"] = False
#        acc["win_count"] = 3
        acc["win_count"] = common.CheckDailyFinish('daily_win_count', "get")
        acc["fc_dragged_total"] = 0  # plans/pokecard-friendclick-dailyget-state-precision-redesign（09-19）：全新嘗試歸零
    Game_run()
    common.write_log("RunSelfPVP COMPLETE")
    timed_out = [name for name, acc in accounts.items() if acc.get("secondary_timeout")]
    if timed_out:
        common.write_log("RunSelfPVP: secondary phase timed out for {} -> daily_reward NOT locked".format(timed_out))
    else:
        common.CheckDailyFinish('daily_reward', "lock")

def OpenGame():
    for account_name, acc in accounts.items():
        acc["enable"] = True
    EnterGame()
    common.pic_click("1778230771505.png", method="click_all")
    exit(0)

def MaintainAccount(account="account1"):
    common.write_log("MaintainAccount START account={}".format(account))
    for name, acc in accounts.items():
        acc["enable"] = (name == account)
    EnterGame()
    acc = accounts[account]
    acc["status_time"] = time.time()
    while not BackTitle(acc):
        sleep(2)
    common.write_log("MaintainAccount DONE account={}".format(account))

# ----------------------------- game run

STATUS_HANDLER = {
    STATUS_IDLE: handle_idle,
    STATUS_HOME: handle_home,
    STATUS_ENTER: handle_enter,
    STATUS_BATTLE: handle_battle,
    STATUS_BATTLE_END: handle_battle_end,
    STATUS_BATTLE_SELF_READY: handle_battle_self_ready,
#    STATUS_BATTLE_SELF: handle_battle_self,
    STATUS_FRIEND_CLICK: handle_friend_click,
    STATUS_DAILY_GET: handle_daily_get,
    STATUS_DAILY_REWARD: handle_daily_reward,
    STATUS_MAIL_RECEIVE: handle_mail_receive,
    STATUS_EXIT: handle_exit
}

try:
    #common.pic_click(Pattern("1778119333277.png").targetOffset(-15,-223), method="wait")
    #common.pic_click("1778119210457.png")
#    OpenGame()
#    RunPool(run_account1=False)
#    RunPool()
#    RunSelfPVP(5)
#    utility.CloseRemote()
#    exit(0)

    common.write_log('PokeCard start. xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx')
    common.Semaphore(semaphore_file, "wait")
    common.Semaphore(semaphore_file, "lock")

#    OpenGame()
#    RunSelfPVP(5)
#    RunPool(run_account1=False)
#    RunPool()

    if not common.CheckDailyFinish('daily_reward', "exists"):
        common.write_log("MAIN: daily_reward NOT done -> RunSelfPVP(5) then RunPool(limit,50)")
        RunSelfPVP(5)
        utility.RebootRemote()
        utility.CloseRemote()
        common.write_log("MAIN: RunSelfPVP done -> RunPool(limit,50)")
        RunPool(target="limit", win_target=50)
        common.write_log("MAIN: RunPool(limit) done -> CloseRemote -> GREEN LIGHT complete run")
        utility.CloseRemote()
    else:
#        MaintainAccount("account1") 
#        RunSelfPVP(25)
        RunPool(target="limit", win_target=50)
#        RunPool(target="random", win_target=20)
#        RunPool(run_account1=False)
#        RunPool()
#        RunPool(target="limit", win_target=50)
#        RunPool(target="random", win_target=20)
#        RunPool(run_account1=False)
#        RunPool()

#    accounts["account1"]["enable"] = True
#    accounts["account2"]["enable"] = False
#    BackTitle()
#    BattleRepeatLimit(5)
#    ExitAPP()
#    BackTitle()
#    BattleRepeatPool(1)

except Exception as e:
    import traceback
    err_msg = "Exception Error: " + str(e)
    common.write_log("Exception" + err_msg)  # 記錄詳細錯誤訊息 (0=>存檔並記log ,1=>只記log)
    traceback.print_exc()  # 印出完整 stack trace
finally:
    common.Semaphore(semaphore_file, "release")
