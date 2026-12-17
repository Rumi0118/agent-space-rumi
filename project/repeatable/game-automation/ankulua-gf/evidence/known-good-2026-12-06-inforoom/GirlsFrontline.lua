-- ========================== Settings

GirlsFrontlinePath = scriptPath()
package.path = package.path .. ";" .. GirlsFrontlinePath .. '?.lua'
LogFile("==============================Script Load=============================="); RoundTimeStart=os.time()
require("GirlsFrontlineFactory")
require("GirlsFrontlineChangeTeam")
require("GirlsFrontlineMissionFunction")
require("GirlsFrontlineMission")
require("GirlsFrontlineMoni")
require("GirlsFrontlineLivingRoom")
require("GirlsFrontlineInfoRoom")
require("GirlsFrontlineInitial")
require("GirlsFrontlineResource")
LogFile("==============================Script Load End==============================")

-- ========================== User Interface
-- ========================== Initial
-- ========================== function

function GFExitGame()
	LogFile("ExitGame Start"); local tmp=0;
	while (not exists("Desktop.png") and not exists("Desktop2.png"))do
		CloseAllApp(); wait(3); keyevent(3);
        tmp=tmp+1; if (tmp>3)then Snapshot("ExitGameFail",true,false); break; end
	end
	if (exists("Desktop.png") or exists("Desktop2.png"))then LogFile("ExitGame end") end
end

-- GFCancelSet：檢查取消按鈕並選擇點擊方式
function GFCancelSet(Fun)
    LogFileDetail("CancelSet Start")
    local returnnum = false
    local firstsnap = true

    for i, m in ipairs(CancelList) do
        if exists(m, 0) then
            returnnum = m
            LogFileCount(99, "CancelSet" .. i)
            LogFileDetail("CancelSet" .. i)
        end

        if firstsnap then
            usePreviousSnap(true)
            firstsnap = false
        end

        if Fun == 1 then
            ExistClickRandom(m, 0)
        elseif Fun == 2 then
            ExistClickAway(m, 0, 219, 0)
        end
    end

    if returnnum then
        LogFileDetail("CancelSet return: " .. returnnum)
    else
        LogFileDetail("CancelSet End")
    end

    usePreviousSnap(false)
    return returnnum
end

-- GFCancelCount：檢查取消按鈕點擊次數，只在需要時呼叫
function GFCancelCount()
    for j, m in ipairs(CancelList) do
        LogFile("CancelSetFun,Pic"..j..": "..LogFileCount(0,"CancelSet"..j))
    end
end

-- GFHelpMode：處理戰鬥或一般過程中的彈窗或提示
function GFHelpMode()
    LogFileDetail("GFHelpMode Start")

    local PicList = {
        {"FacebookShare.png", false, 0},
        {"GunGet.png", true, 0},
        {"MissionFinish_Take.png", true, 0},
        {"MissionBattleNews.png", true, 0},
        {"MissionBattleEnd.png", true, 0},
        {"MissionBattleEndG.png", true, 0},
        {"Close.png", true, 0},
        {"GetReward.png", true, 0},
        {"MissionBattleReward.png", false, 0},
        {"MissionCompleteGoAgain.png", true, 0},
        {"LoginServerMaintain.png", false, 0},
        {"LoginInBattle.png", false, 0}
    }

    local PicFound = ExistclickPicAll(PicList)

    if PicFound == "MissionBattleReward.png" then
        ExistClickAway("MissionBattleReward.png", 0, 0, -100)

    elseif PicFound == "MissionCompleteGoAgain.png" then
        wait(5)
        GFCancelSet(2)
        if ExistClickRandom("MissionFullGunLeave.png", 0) then
            LogFile("GFTitle gun or item need sell")
            GFExitGame()
        end

    elseif PicFound == "LoginServerMaintain.png" then
        while exists("LoginServerMaintain.png", 0) do
            LogFile("Login Server Maintain, Wait 5 min")
            wait(300)
            WaitClickRandom("LoginServerMaintainClose.png", 0)
            wait(10)
        end

    elseif PicFound == "LoginInBattle.png" then
        WaitClickRandom("LoginInBattleClose.png", 0)

    elseif PicFound == "FacebookShare.png" then
        WaitClickRandom("FacebookShareExit.png", 0)
    end

    LogFileDetail("GFHelpMode End")
    return PicFound
end

-- GFTitle：回到遊戲主畫面並處理過程中的各種彈窗
function GFTitle()
    local tmp = 0
    local TimeStartBackToTitle = os.time()
    LogFileDetail("GFTitle Start")
    local Desktop = false

    local PicList = {
        {"MissionBack.png", true, 0},
        {"BackGet.png", true, 0},
        {"BackWhite.png", true, 0},
        {"Back.png", true, 0},
        {"BackSpe1.png", true, 0},
        {"MemberLoginIcon.png", false, 0},
        {"MemberLogin.png", true, 0},
        {"MemberLoginIcon.png", false, 0},
        {"Desktop.png", false, 0},
        {"NeedUpdate.png", false, 0},
        {"UpdateData.png", false, 0},
        {"Login.png", true, 0},
        {"LoginChangeAccount.png", false, 0},
        {"Apphang.png", false, 0},
        {"TitleDaily.png", false, 0},
        {"TitleExitCancel.png", true, 0},
        {"MissionFullGunLeave.png", true, 0},
        {"MissionFullItemLeave.png", true, 0},
        {"GetFrontlineBoxOpenCancel.png", true, 0},
        {"AnkuluaPage.png", false, 0},
    }

    while not exists("CombatIcon.png", 0) do
        local PicFound = ExistclickPicAll(PicList)

        if PicFound == "Desktop.png" then
            ExistClickAway("Desktop.png", 0, 0, -61)
            ExistClickAway("LoginChangeAccount.png", 45, 219, -74)
            Desktop = true

        elseif PicFound == "NeedUpdate.png" then
            WaitClickRandom("NeedUpdateOk.png", 0)

        elseif PicFound == "UpdateData.png" then
            ExistClickRandom("UpdateDataCheck.png", 0)

        elseif PicFound == "LoginChangeAccount.png" then
            ExistClickAway("LoginChangeAccount.png", 45, 0, 50)

        elseif PicFound == "MemberLogin.png" or PicFound == "MemberLoginIcon.png" then
            if ADProGo then
                ExistClickRandom("MemberLoginGoogle.png", 0)
                ExistClickRandom("MemberLoginGoogleSelect.png", 3)
                if exists("MemberLoginGoogleAccept.png", 14) then
                    for i = 1, 5 do
                        SwipeRandom(Location(700, 460), Location(700, 260))
                        wait(3)
                    end
                    ExistClickRandom("MemberLoginGoogleAcceptOK.png", 3)
                end
                ExistClickRandom("MemberLoginGoogleOk.png", 1)
            else
                ExistClickRandom("MemberLogin.png", 0)
                ExistClickRandom("MemberLoginPasword.png", 2)
                ExistClickRandom("MemberLoginPasword2.png", 2)
                type(DataRead("Keep/-GunNoxData"))
                ExistClickRandom("MemberLoginPaswordEnter.png", 2)
                ExistClickRandom("MemberLoginPaswordEnter2.png", 2)
            end
            Desktop = false

        elseif PicFound == "Apphang.png" then
            WaitClickRandom("ApphangCheck.png", 0)

        elseif PicFound == "TitleDaily.png" then
            ExistClickAway("TitleDaily.png", 5, -100, 100)
        elseif PicFound == "AnkuluaPage.png" then
			keyevent(3)  -- Home
        end

        if not Desktop and tmp > 5 then
            LogFileDetail("GFTitle LV4")
            ExistClickRandom("Formation.png", 0)
            for i = 1, math.random(2, 10) do keyevent(4) end
            GFCancelSet(1)
            wait(5)
        end
        GFHelpMode()
		GFCancelSet(1)

        tmp = tmp + 1
        if tmp > 25 then
            if ExitGameRe then
                Snapshot("GFTitleGFExitGame", true, true)
                GFExitGame()
                Snapshot("GFTitleAfterExit", false, true)
            end
            tmp = 0
        end
        if tmp == 10 then Snapshot("GFTitleLoop10", false, true) end

        LogFileDetail("GFTitle Round " .. tmp)
    end

    LogElapsed("x--- BackToTitle", TimeStartBackToTitle, "detail")
end

function GFTitleScheduleOpen()
	local tmp=0;
	while (not exists("LivingRoomIconSchedule.png",5) or not exists("GFTitleScheduleOpenCheck.png",0))do
		tmp=tmp+1; if (tmp>4)then Snapshot("GFTitleScheduleOpenFail",false,false); break end;
		GFTitle();
		ExistClickRandom("TeamSchedule.png",0); wait(3);
	end
end

function GFIntoPage(Click,check)
	local k=0
	while (not exists(check,14)) do
		k=k+1; if (k>5)then Snapshot("CombatPageFail:"..check,false,false); if (ExitGameRe)then GFExitGame(); end; k=0; end;
		GFTitle()
		WaitClickRandom(Click ,3)
	end
end

function GFPosiCheck(x,y)
	local ReturnNum=0
	if (y<380 and x<230 and x> 50)then ReturnNum=1 end
	if (y<380 and x<410 and x>230)then ReturnNum=2 end
	if (y<380 and x<590 and x>410)then ReturnNum=3 end
	if (y<380 and x<760 and x>590)then ReturnNum=4 end
	if (y<380 and x<930 and x>760)then ReturnNum=5 end
	if (y>380 and x< 50 and x>  1)then ReturnNum=6 end
	if (y>380 and x<230 and x> 50)then ReturnNum=7 end
	if (y>380 and x<410 and x>230)then ReturnNum=8 end
	if (y>380 and x<590 and x>410)then ReturnNum=9 end
	if (y>380 and x<760 and x>590)then ReturnNum=10 end
	if (y>380 and x<930 and x>760)then ReturnNum=11 end
	return ReturnNum
end

function GFLimitCheck(limitInFront,limitInEnd,x,y)
	local ReturnNum=1
	if (limitInFront== 1)then if (y<380 and x< 50)then ReturnNum=nil end end
	if (limitInFront== 2)then if (y<380 and x<230)then ReturnNum=nil end end
	if (limitInFront== 3)then if (y<380 and x<410)then ReturnNum=nil end end
	if (limitInFront== 4)then if (y<380 and x<590)then ReturnNum=nil end end
	if (limitInFront== 5)then if (y<380 and x<760)then ReturnNum=nil end end
	if (limitInFront== 6)then if (y<380 or  x< 30)then ReturnNum=nil end end
	if (limitInFront== 7)then if (y<380 or  x< 50)then ReturnNum=nil end end
	if (limitInFront== 8)then if (y<380 or  x<230)then ReturnNum=nil end end
	if (limitInFront== 9)then if (y<380 or  x<410)then ReturnNum=nil end end
	if (limitInFront==10)then if (y<380 or  x<590)then ReturnNum=nil end end
	if (limitInFront==11)then if (y<380 or  x<760)then ReturnNum=nil end end
	
	if (limitInEnd== 1)then if (y>380  or x>230)then ReturnNum=nil end end
	if (limitInEnd== 2)then if (y>380  or x>410)then ReturnNum=nil end end
	if (limitInEnd== 3)then if (y>380  or x>590)then ReturnNum=nil end end
	if (limitInEnd== 4)then if (y>380  or x>760)then ReturnNum=nil end end
	if (limitInEnd== 5)then if (y>380  or x>940)then ReturnNum=nil end end
	if (limitInEnd== 6)then if (y>380 and x> 50)then ReturnNum=nil end end
	if (limitInEnd== 7)then if (y>380 and x>230)then ReturnNum=nil end end
	if (limitInEnd== 8)then if (y>380 and x>410)then ReturnNum=nil end end
	if (limitInEnd== 9)then if (y>380 and x>590)then ReturnNum=nil end end
	if (limitInEnd==10)then if (y>380 and x>760)then ReturnNum=nil end end
	if (limitInEnd==11)then if (y>380 and x>940)then ReturnNum=nil end end
	return ReturnNum
end

function GFGunRestore(QuickRestoreGo)
	LogFile("==============================GunRestoreGo Start"); local TimeStart=os.time()
	local tmp=0; 
	if (RestoreHeavyOnly)then RestoreChoose="RestoreMemberHeavy.png"
	else RestoreChoose="RestoreMember.png" end
	GFTitle()
	if (ExistClickRandom("RestoreIcon.png",2))then 
		while (ExistClickRandom("RestoreIcon.png",0))do ExistClickRandom("TeamScheduleClose.png",0) end
	else LogFile("RestoreNotNeed"); return 0; end
	if (QuickRestoreGo)then	
		while(ExistClickRandom("RestoreQuick.png",3))do
			GFCancelSet(2)
		end 
		WaitClickRandom("MissionTeamFixQuickButton.png",10)
		WaitClickRandom("MissionTeamFixQuick.png",25)
		GFCancelSet(2)
	else
		while (1) do
	--		GFIntoPage("RestoreIcon.png","RestoreCheck.png")
			WaitClickRandom("RestoreChoose.png",10)
			if (exists("RestoreClose.png", 2)) then LogFile("RestoreClose"); break end
	--		if (exists("RestoreNoNeed.png", 2)) then break end
			if (exists(RestoreChoose,5)) then 
				SellGunGo = findAllNoFindException(RestoreChoose)
				for i, m in ipairs(SellGunGo) do ExistClickRandomGo(m) end
				WaitClickRandom("RestoreStart.png",1); waitTime=math.random(1, 3); wait(waitTime);
				if (QuickRestoreGo) then GFMissionStepGFLimitCheck("RestoreQuickStart.png",1) end
				WaitClickRandom("RestoreStartStart.png" , 2); waitTime=math.random(3,5); wait(waitTime);
				LogFile("RestoreChoose"); break
			end
			if (exists("RestoreStart.png", 2) and not exists(RestoreChoose, 2))then LogFile("RestoreStart"); break end
			if (exists("RestoreInbattle.png", 2)) then LogFile("RestoreInbattle"); break end
			if (exists("RestoreCheck.png", 0)) then 
				if (not exists("RestoreChoose.png", 0)) then 
					if (not exists("RestoreStart.png", 0)) then 
						LogFile("RestoreCheck"); break
					end
				end
			end
			tmp=tmp+1; if (tmp>4)then LogFile("Restore Loop Overflow break"); break; end
		end
	end
	ExistClickRandom("RestoreClose.png" , 1)
	GFTitle()
	LogElapsed("GunRestoreGo", TimeStart)
end

function GFChooseMission(team,missionchoose)
	local teamchoose=ChooseTeam[team]
	GFCombatEnter("Backup",missionchoose,0)
	if (not exists(teamchoose, 3)) then
		GFCancelSet(1)
	else
		WaitClickRandom(teamchoose , 3)
		for i = 1,6 do WaitClickRandom("CombatSupportTimesAdd.png",2) end
--		Snapshot("BackupMission"..missionchoose,true,false)
		WaitClickRandom("Check.png" , 3)
	end
end

function GFTeamStatusCheckOld()
	LogFile("==============================BackupMissionGo Start"); local TimeStart=os.time() 
	local tmp=0;
	local TeamScheduleCheckTeamNum={"TeamScheduleCheckTeam1.png","TeamScheduleCheckTeam2.png","TeamScheduleCheckTeam3.png",
	"TeamScheduleCheckTeam4.png","TeamScheduleCheckTeam5.png","TeamScheduleCheckTeam6.png","TeamScheduleCheckTeam7.png",
	"TeamScheduleCheckTeam8.png","TeamScheduleCheckTeam9.png","TeamScheduleCheckTeam10.png"}
--** check mission run **--
	GFMissionRunningCheck(0); GFTitle();
--** check backup mission run **--
	GFTitleScheduleOpen(); Snapshot("TeamStatus",false,false);
	tmp=0; for i = 1,10 do tmp=tmp+1; Gotmp[tmp]=TeamMissionGoSetting[tmp]; end
	AutoBackupMissionGo=AutoBackupMissionGoSet
	TeamStatus={true,true,true,true,true,true,true,true}
	for i = 1,4 do SwipeRandom(Location(234,360),Location(234,460)) end waitTime=math.random(1, 2); wait(waitTime);
	tmp=0; for i = 1,10 do tmp=tmp+1; if (GetmatchScore(TeamScheduleCheckTeamNum[tmp])>0.86)then LogFile("Team :"..tmp.." Running Disable"); Gotmp[tmp]=false; TeamStatus[tmp]=false; end end
	for i = 1,4 do SwipeRandom(Location(234,460),Location(234,360)) end waitTime=math.random(1, 2); wait(waitTime);
	tmp=0; for i = 1,10 do tmp=tmp+1; if (Gotmp[tmp])then if (GetmatchScore(TeamScheduleCheckTeamNum[tmp])>0.86)then LogFile("Team :"..tmp.." Running Disable"); Gotmp[tmp]=false; TeamStatus[tmp]=false; end end end
--** Run auto mission if check fail **--
	if (TeamStatus[AutoBackupMissionGoTeam1]==false or TeamStatus[AutoBackupMissionGoTeam2]==false)then 
		LogFile("AutoBackupMission Running Disable"); AutoBackupMissionGo=false end
	if  (AutoBackupMissionGo) then GFCombatMissionAuto(AutoBackupMissionGoTeam1,AutoBackupMissionGoTeam2,AutoBackupMissionGoSelect,AutoBackupMissionGoSelectDiff) end
--** Run not exists backup mission **--
	tmp=0; 
	for i = 1,10 do 
		tmp=tmp+1; 
		if (Gotmp[tmp])then LogFile("Team :"..tmp.." Run Mission: "..TeamMissionGoSettingNum[tmp]); GFChooseMission(tmp,TeamMissionGoSettingNum[tmp]) end; 
	end
	LogElapsed("BackupMissionGo", TimeStart)
end

function GFTeamStatusCheck()

    LogFile("==============================BackupMissionGo Start")
    local TimeStart = os.time()

    local tmp = 0

    local TeamScheduleCheckTeamNum = {
        "TeamScheduleCheckTeam1.png",
        "TeamScheduleCheckTeam2.png",
        "TeamScheduleCheckTeam3.png",
        "TeamScheduleCheckTeam4.png",
        "TeamScheduleCheckTeam5.png",
        "TeamScheduleCheckTeam6.png",
        "TeamScheduleCheckTeam7.png",
        "TeamScheduleCheckTeam8.png",
        "TeamScheduleCheckTeam9.png",
        "TeamScheduleCheckTeam10.png"
    }

    --** check mission run **--
    GFMissionRunningCheck(0)
    GFTitle()

    --** check backup mission run **--
    GFTitleScheduleOpen()
    Snapshot("TeamStatus", false, false)

    tmp = 0
    for i = 1, 10 do
        tmp = tmp + 1
        Gotmp[tmp] = TeamMissionGoSetting[tmp]
    end

    AutoBackupMissionGo = AutoBackupMissionGoSet
    TeamStatus = {true, true, true, true, true, true, true, true}

    for i = 1, 4 do
        SwipeRandom(Location(234,360), Location(234,460))
    end

    waitTime = math.random(1, 2)
    wait(waitTime)

    tmp = 0
    for i = 1, 10 do
        tmp = tmp + 1
        if (GetmatchScore(TeamScheduleCheckTeamNum[tmp]) > 0.86) then
            LogFile("Team :" .. tmp .. " Running Disable")
            Gotmp[tmp] = false
            TeamStatus[tmp] = false
        end
    end

    for i = 1, 4 do
        SwipeRandom(Location(234,460), Location(234,360))
    end

    waitTime = math.random(1, 2)
    wait(waitTime)

    tmp = 0
    for i = 1, 10 do
        tmp = tmp + 1
        if (Gotmp[tmp]) then
            if (GetmatchScore(TeamScheduleCheckTeamNum[tmp]) > 0.86) then
                LogFile("Team :" .. tmp .. " Running Disable")
                Gotmp[tmp] = false
                TeamStatus[tmp] = false
            end
        end
    end

    --** Run auto mission if check fail **--
    if (TeamStatus[AutoBackupMissionGoTeam1] == false or
        TeamStatus[AutoBackupMissionGoTeam2] == false) then

        LogFile("AutoBackupMission Running Disable")
        AutoBackupMissionGo = false
    end

    if (AutoBackupMissionGo) then
        GFCombatMissionAuto(
            AutoBackupMissionGoTeam1,
            AutoBackupMissionGoTeam2,
            AutoBackupMissionGoSelect,
            AutoBackupMissionGoSelectDiff
        )
    end

    --** Run not exists backup mission **--
    tmp = 0

    for i = 1, 10 do
        tmp = tmp + 1

        if (Gotmp[tmp]) then
            LogFile("Team :" .. tmp .. " Run Mission: " .. TeamMissionGoSettingNum[tmp])
            GFChooseMission(tmp, TeamMissionGoSettingNum[tmp])
        end
    end

    LogElapsed("BackupMissionGo", TimeStart)

end

function GFFriendFilter()
	if (LogFileCount(0,"FriendFilter")<1)then
		GFIntoPage("FriendPage.png","FriendAdd.png")
		if(exists("FriendOrderBy.png",5))then
			ExistClickAway("FriendOrderBy.png",5,167,3)
			WaitClickRandom("FriendLogin.png",5)
			for i = 1,25 do SwipeRandom(Location(600,500), Location(300,200)) end;
			Snapshot("FriendDelete",false,false)
			ExistClickAway("FriendOrderBy.png",5,-520,68)
			ExistClickRandom("FriendDelete.png",10)
			GFCancelSet(2)
			LogFileCount(99,"FriendFilter")
--			Snapshot("FriendDeleteCheck",false,false)
			GFTitle()
	--		ExistClickRandom("FriendMorethanOneDay.png" , 5)
		end
	end
	while (LogFileCount(0,"FriendFilter")<3)do
		GFIntoPage("FriendPage.png","FriendAdd.png")
		WaitClickRandom("FriendAdd.png",5); wait(5);
		SellBoatGo = findAllNoFindException("FriendAddRequest.png");
		for i, m in ipairs(SellBoatGo) do 
			ExistClickRandomGo(m); wait(0.5);
		end
		GFIntoPage("FriendPage.png","FriendAdd.png")
		ExistClickRandom("FriendAdd.png",5); wait(5);
		WaitClickRandom("FriendRequest.png",5); wait(5);
		SellBoatGo = findAllNoFindException("FriendAccept.png");
		for i, m in ipairs(SellBoatGo) do 
			ExistClickRandomGo(m); wait(0.5);
		end; wait(5);
		GFTitle()
		LogFileCount(99,"FriendFilter")
	end
end

-- ========================== Main Program

function GirlsFrontline()
	if (GFInitialFinish)then LogFile("GFInitial Finish skip") else if (GirlsFrontlineReset)then GFInterface() end; GFInitial(); end
--	while (GFSpeMission(12,9,2)>0)do LogFile("SpeMission Run") end
	LogFile("==============================Script Start=============================="); RoundTimeStart=os.time()
	if (TimeLimit) then 
		t=0
		if(tonumber(os.date("%H"))>=tonumber(LimitStartTime) and tonumber(os.date("%H"))<tonumber(LimitEndTime))then
			if (LogFileCount(0,"TimeLimit")<1)then
				GFResourceCount()
				if (Gunautomade) then GFGunMade() end
				if (Equipautomade) then GFEquipMade() end
				if (MoniCombatGo) then GFMoniCombat(MTeam,STeam); GFCombineIn(); end
				if (EquipPowerupGo) then GFEquipPowerupNew(0) end 
				if (LivingRoom) then GFLivingRoomGo(20) end
				GFSkillUp()
				if (GetRewardReceive) then GFGetReward() end
				GFTeamStatusCheck(); LogFileCount(99,"TimeLimit");
				GFTitle(); GFExitGame(); t=1; 
			end; LogFile("TimeLimit Wait 30 min");
			wait(1740); LogFile("TimeLimit Wait Finish"); do return end;
		end
	end
	GFResourceCount()
	if (HelpModeGo) then
		LogFile("手動協助模式")
		print ("手動協助模式")
		while(1) do GFHelpMode() end
	end
	if (Gunautomade) then GFGunMade() end
	if (Equipautomade) then GFEquipMade() end
	GFSkillUp()
	GFFairyMade()
	if (LogFileCount(0,"LivingRoomGo")<1)then if (LivingRoom) then GFLivingRoomGo(20) end end
	for i = 1,MissionRun do
		LogFile("xxxxx- Mission Run: " .. i .."/"..MissionRun)
		if (MoniCombatGo) then GFMoniCombat(MTeam,STeam); GFCombineIn(); end
		if (GetRewardReceive) then GFGetReward() end
		if (AutoMissionGo) then 
			GFMasterSpe(MTeam,STeam)
			GFMissionRunningCheck(0)
			GFGunRestore(QuickRestore)
		end
		if (CheckFileAndRenme("Stop"))then GFExitGame(); scriptExit("Stop"); end
		if (tonumber(os.date("%H"))>=tonumber(LimitStartTime) and tonumber(os.date("%H"))<tonumber(LimitEndTime))then break end
	end
	LogFile("xxxxx- Mission Run End")
	if (LivingRoom) then GFLivingRoomGo(20) end
	if (EquipPowerupGo) then GFEquipPowerupNew(0) end
--	if (BattleFriendHelpGo) then GFFriendFilter() end
	GFCancelCount()
	GFTeamStatusCheck()
	LogElapsed("XXXXXXXX ----- Round finish", RoundTimeStart)
	if (CheckFileAndRenme("Stop"))then GFExitGame(); scriptExit("Stop"); end
	if (AutoPlay) then
		if (ExitGameRe)then
			if (math.random(1,3)==1)then
				GFExitGame()
			end
		end
		if(RandomWait) then 
			if (repeattime>5)then
				WaitTime=(math.random(repeattime-5,repeattime+5)) 
			else
				WaitTime=(math.random(0,5))
			end
			LogFile("Wait: " .. WaitTime .. "min"); t=0;
			while(t<WaitTime) do
				t=t+1
				mm=0
				while(mm<12)do
					toast((WaitTime-t) .. "min")
					wait(5)
					mm=mm+1
				end
			end
		end
	else
		if (ExitGameRe)then GFExitGame() 
		else keyevent(3) end
		scriptExit("Stop")
	end
end