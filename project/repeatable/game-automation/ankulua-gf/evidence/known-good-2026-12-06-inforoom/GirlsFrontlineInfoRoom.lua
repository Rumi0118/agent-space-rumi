-- ========== Settings ================
-- ==========  User Interface ===========
-- ==========  Initial ===========
-- ==========  function ===========

function GFGetRewardLimitQuest()
	GFIntoPage("FactoryIcon.png","FactoryPage.png")
	GFTitle()
	waitTime=(math.random(2,5)); wait(waitTime);
	if(ExistClickRandom("LimitQuest.png",1))then
		LogFile("LimitQuest GetReward")
		waitTime=(math.random(9,15)); wait(waitTime);
		ExistClickRandom("LimitQuestComplete.png",1)
		ExistClickRandom("LimitQuestGetMore.png",1)
		ExistClickRandom("LimitExclamation.png",1)
		waitTime=(math.random(2,4)); wait(waitTime);
		while(ExistClickRandom("LimitQuestGetReward.png",1) or ExistClickRandom("LimitQuestGetReward2.png",1))do
			LogFile("LimitQuest Get Reward Complete")
			GFTitle()
			waitTime=(math.random(2,4)); wait(waitTime);
			ExistClickRandom("LimitQuest.png",1)
			waitTime=(math.random(9,15)); wait(waitTime);
			ExistClickRandom("LimitQuestGetRewardClose.png",1)
			ExistClickRandom("LimitQuestGetMore.png",1)
			ExistClickRandom("LimitExclamation.png",1)
			waitTime=(math.random(2,4)); wait(waitTime);
		end
		Snapshot("LimitQuest",true,false)
	end
	GFTitle()
	if(ExistClickRandom("LimitQuest2.png",0))then
		LogFile("LimitQuest2 GetReward")
		waitTime=(math.random(9,15)); wait(waitTime);
		ExistClickRandom("LimitQuestGetAll.png",1)
		--Snapshot("LimitQuest2",true,false)
	end
end

function GFGoInfoRoom()
	local k=0; LogFileDetail("GoInfoRoom")
--	GFTitleScheduleOpen()
--	ExistClickAway("TeamScheduleCheckOpen2.png",5,-3,109)
	while (not exists("GetRewardPageInfoMission.png",25))do 
		GFTitleScheduleOpen()
		ExistClickAway("TeamScheduleCheckOpen2.png",5,-3,109)
		k=k+1; if (k>3)then Snapshot("GoInfoRoomFail",false,false); break; end
		if (k>1)then GFTitle() end
	end; LogFileDetail("GoInfoRoom Finish,"..k)
end

function GFGetRewardPage()
	GFTitle()
	WaitClickRandom("FactoryIcon.png" , 5)
	GFTitle()
	WaitClickRandom("GetRewardPage.png" , 5)
	local t=os.time()
	PicList = { --{Pic,Click,Wait}
		{"GetRewardRunning.png",false,0},
		{"GetRewardFinish.png",false,0}}
	while true do
		PicFound = ExistclickPicAll(PicList)
		if PicFound or os.time()-t>300 then break 
		else wait(math.random(1,3))
		end
	end
end

function GFGoSearchBase()
	local k=0; LogFileDetail("GFGoSearchBase")
	while (not exists("GetRewardSearchBase.png",5))do
		GFTitleScheduleOpen()
		WaitClickRandom("GetRewardSearchPage.png" , 5)
		wait(math.random(5,10));
		k=k+1; if (k>3)then Snapshot("GetRewardSearchBaseError",false,false); break; end
	end
end

function GFGetReward()
	LogFile("==============================GetReward Start"); local TimeRewardStart=os.time(); local TimeStart=os.time();
	local k=0; local tmp=0;
--	if (LogFileCount(0,"GetReward"..os.date("%H"))<1 and LogFileCount(0,"GetRewardDailyFinish")<1)then
--	if (1>0)then
--	if (MissionEndcheck("Check","CombatMoni",3600))then LogFile("Moni Combat Run")
--	else LogFile("Moni Combat no Energy 1HR Skip"); break; end --MissionEndcheck("Set","CombatMoni","NA");
	-- 每周分享拿鑽石
	if (MissionEndcheck("Check","GetShareD",28800))then
		GFTitle()
		WaitClickRandom("GetShareDPage.png" , 5); wait(2);
		WaitClickRandom("GetShareDButton.png" , 5); wait(2);
		WaitClickRandom("GetShareDFB.png" , 5); wait(2);
		WaitClickRandom("GetShareDFBPostClose.png" , 5); wait(2);
		WaitClickRandom("GetShareDFBPostCloseCheck.png" , 5); wait(2);
		GFExitGame()
		GFTitle()
	end
	-- 前線協議寶箱
	GFTitle()
--	while (ExistClickRandom("GetFrontlineBox.png",10))do
	while (1)do
		wait(5);
		if (ExistClickRandom("GetFrontlineBox.png",10))then LogFile("GetFrontlineBox Found")
		elseif (ExistClickRandom("GetFrontlineBox2.png",0))then LogFile("GetFrontlineBox2 Found")
		else break end
		WaitClickRandom("GetFrontlineBoxItemPage.png",5)
--		WaitClickRandom("GetFrontlineBoxDrop.png",5));
		-- 點箱子
		ExistClickRandom("GetFrontlineBoxIcon.png",45);
		ExistClickRandom("GetFrontlineBoxIcon2.png",0);
		-- 開箱子
		if (exists("GetFrontlineBoxOpen.png",5)) then
			WaitClickRandom("GetFrontlineBoxOpen.png",5); wait(1);
			for i = 1,5 do ExistClickRandom("GetFrontlineBoxOpenAdd.png",0); wait(1); end
			WaitClickRandom("GetFrontlineBoxOpen2.png",5)
		else Snapshot("GetFrontlineBoxEnd",false,false) break end
		tmp=tmp+1; if (tmp>5)then Snapshot("GetFrontlineBoxBreak",true,false); break; end
		GFTitle()
		LogElapsed("GetReward FrontlineBox", TimeStart); TimeStart=os.time();
	end
	-- 收任務獎勵 
	if (LogFileCount(0,"GetRewardDailyFinish")<1)then
--		GFIntoPage("FactoryIcon.png","FactoryPage.png") -- 隨便點一頁保證左邊部隊狀態是收起來的
		LogFile("GetRewardAll get finish") 
		GFGetRewardPage()
		if (ExistClickRandom("GetRewardAll.png",14)) then 
--			Snapshot("GetRewardAll",false,false)
			LogFile("GetRewardAll get finish success") 
		end
		LogFile("GetRewardAll change mission") 
		GFGetRewardPage()
		ExistClickAway("GetRewardDailyReflash.png",0,-224,17) -- gift
		ExistClickAway("GetRewardDailyReflash2.png",0,-278,15) -- 校準
		ExistClickAway("GetRewardDailyReflash3.png",0,-171,26) -- 收歸
		ExistClickAway("GetRewardDailyReflash4.png",0,-200,16) -- 組
		ExistClickAway("GetRewardWeeklyReflash.png",0,-133,20)
		GFTitle()
		LogFile("GetRewardAll get weekly") 
		local t=os.time()
		while true do
			GFGetRewardPage()
			wait(10)
			PicList = { --{Pic,Click,Wait}
				{"GetRewardDailyGet.png",true,0},
				{"GetRewardweeklyGet.png",true,0},
				{"GetRewardweeklyGet2.png",true,0},
				{"GetRewardweeklyGet3.png",true,0}}
			PicFound = ExistclickPicAll(PicList)
			if not PicFound or os.time()-t>300 then break end
		end
--		ExistClickRandom("GetRewardDailyGet.png",14)
--		ExistClickRandom("GetRewardweeklyGet.png",0)
--		ExistClickRandom("GetRewardweeklyGet2.png",0)
--		ExistClickRandom("GetRewardweeklyGet3.png",0)
		GFTitle()
		LogElapsed("GetReward Daily", TimeStart); TimeStart=os.time();
	else LogFile("GetRewardDaily Already Finish")
	end
	-- 收信
	if (MissionEndcheck("Check","GetMail",14400))then
		GFTitle()
		WaitClickRandom("GetMailPage.png",5); wait(2);
		WaitClickRandom("GetMailReceive.png",300); wait(2);
		-- ExistClickRandom("GetMailClear.png",0)
		GFTitle()
		WaitClickRandom("GetMailPage.png",5); wait(2);
		if (ExistClickRandom("GetMailReceiveSpe.png",10)) then
			wait(5);
			Snapshot("MailSpe",false,true); wait(2);
			WaitClickRandom("GetMailReceiveGet.png",5)
		end
		MissionEndcheck("Set","GetMail","NA");
		LogElapsed("GetReward Mail", TimeStart); TimeStart=os.time();
	end	
	-- 收愛心 
	if (MissionEndcheck("Check","GetHeart",28800))then
		GFTitle()
		WaitClickRandom("GetBuyPage.png" , 5); wait(2);
		local k=0
		while(ExistClickRandom("GetBuyHeart.png",14))do ExistClickRandom("GetBuyHeart.png" , 1) k=k+1; if (k>10)then break end end
		MissionEndcheck("Set","GetHeart","NA");
		LogElapsed("GetReward GetBuyHeart", TimeStart); TimeStart=os.time();
	end
	--檢查任務是否全完成
	if (LogFileCount(0,"GetRewardDailyFinish")<1)then
		GFGetRewardPage(); wait(5); Snapshot("GetRewardDailyCheck",true,false);
--		if (not exists("GetRewardDaily.png",5)) then  if (exists("GetRewardDailyCombine.png",5))then
		LogFile("GetRewardDaily Remain: "..CountPicNum("GetRewardDaily.png"))
		local GetRewardDailyFinish= false
		local IVnum = findAllNoFindException("GetRewardDailyFinish.png")
		if (IVnum)then
			for i, m in ipairs(IVnum)do 
				local x=(m:getX())
				local y=(m:getY())
				LogFileDetail("GetRewardDailyFinish Check Weekly: ("..x..","..y..")")
				LogFile("GetRewardDailyFinish Check Weekly: ("..x..","..y..")")
				if (y<160)then GetRewardDailyFinish=true end
			end
		end
		if (GetRewardDailyFinish)then
			LogFileCount(99,"GetRewardDailyFinish")
			LogFileCount(20,"MissionAutoCount02")
			LogFile("GetRewardDailyFinish")
		else
			LogFile("GetRewardDaily not Finish yet") 
		end --; Snapshot("GetRewardDailyCheck",false,false);
	else LogFile("GetRewardDaily Already Finish")
	end
	-- 收情報點數 -> 已爆滿
	if (MissionEndcheck("Check","GetInfoPoint",28800))then
		GFGoInfoRoom()
--		if(exists("GetRewardPageInfoMission.png",0))then LogFile("InfoMission Receive Finish")
--		else LogFile("InfoMission Receive Fail") end
		ExistClickAway("GetRewardPageInfoMission.png",0,-759,-315); GFTitle();
		MissionEndcheck("Set","GetInfoPoint","NA");
		LogElapsed("GetReward InfoPointReceive", TimeStart); TimeStart=os.time();
	end
	-- 收探索獎勵
	if (MissionEndcheck("Check","GetRewardSearch",14400))then
		if  (RewardSearch) then
			GFGoSearchBase()
			ExistClickAway("GetRewardSearchBase.png",5,-118,300); Snapshot("SearchStatus",false,false);
--			WaitClickRandom("GetRewardSearchGet.png" ,10)
			GFTitle()
			GFGoSearchBase()
			ExistClickAway("GetRewardSearchBase.png",5,168,455)
			if (not exists("GetRewardSearchGoing.png", 10))then
	--			WaitClickRandom("GetRewardSearchEdit.png" , 5)
				WaitClickRandom("GetRewardSearchEditAuto.png" , 5)
				GFCancelSet(2)
				WaitClickRandom("GetRewardSearchGo.png" , 5)
			end
			MissionEndcheck("Set","GetRewardSearch","NA");
			LogElapsed("GetReward Search", TimeStart); TimeStart=os.time();
		end
	end
	-- 寫報告書
	if (MissionEndcheck("Check","GetDataMade",3600))then
		if (LivingRoomReport)then 
			while (not exists("LivingRoomDataRoomDesk.png",5))do
				GFTitleScheduleOpen()
				ExistClickAway("LivingRoomIconSchedule.png",5,-3,109); waitTime=math.random(10,14); wait(waitTime);
				k=k+1; if (k>3)then Snapshot("LivingRoomDataRoomDeskError",false,false); break; end
			end; k=0;
			while (not exists("LivingRoomDataMade.png",5))do
				WhileClickRandom("LivingRoomDataRoomDesk.png",5); waitTime=math.random(2,3); wait(waitTime);
				k=k+1; if (k>3)then break end
			end; k=0;
			if (exists("LivingRoomDataMade.png",5))then
				WhileClickRandom("LivingRoomDataMade.png",5); waitTime=math.random(2,3); wait(waitTime);
				if (LivingRoomReportType==2)then ExistClickRandom("LivingRoomDataHeavy.png" , 5); end
		--			GFCancelSet(2)
				WaitClickRandom("LivingRoomDataMadeOK.png",5)
			else Snapshot("LivingRoomDataRoomNotMade",false,false)
			end
			MissionEndcheck("Set","GetDataMade","NA");
			LogElapsed("LivingRoom Data Made", TimeStart); TimeStart=os.time();
		end
	end
	-- 檢查收歸
	if (MissionEndcheck("Check","TakeBackSangvisFerri",14400))then
		GFTitle()
		GFGoSearchBase()
		WaitClickRandom("OpenQuickPath.png",14)
		WaitClickRandom("TakeBackSangvisFerri.png",14)
		if (exists("TakeBackSangvisFerriStore.png",25))then
			Snapshot("TakeBackSangvisFerri",true,false)
		else Snapshot("TakeBackSangvisFerriFail",false,false)
		end
		LogElapsed("GetReward TakeBackSangvisFerri", TimeStart); TimeStart=os.time();
	end
	-- 收活動限時獎勵
	if (MissionEndcheck("Check","GetLimitQuest",3600))then
		GFGetRewardLimitQuest()
		MissionEndcheck("Set","GetLimitQuest","NA");
		LogElapsed("GetReward LimitQuest", TimeStart); TimeStart=os.time();
	end
	LogElapsed("GetReward", TimeRewardStart)
end

-- ========================== Main Program