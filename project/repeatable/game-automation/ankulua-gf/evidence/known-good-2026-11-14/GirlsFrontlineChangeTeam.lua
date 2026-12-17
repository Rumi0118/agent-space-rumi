-- ========== Settings ================
-- ==========  User Interface ===========
-- ==========  Initial ===========
-- ==========  function ===========

function GFGFChangeInTypeCheck(GunType)
	if (exists("RetireOnlyShow.png", 2))then
		if (GunType=="RetireAll.png")then
			WaitClickRandom("RetireOnlyShow.png", 3)
			WaitClickRandom("RetireOnlyShowReset.png", 3)
		else
			local returnnum=0; local tmp=1;
			while (returnnum==0)do
--				Snapshot("GFGFChangeInTypeCheck_Start",false,true)
				WaitClickRandom("RetireSearchName.png",3)  -- 先清掉，避免上次殘留
				WaitClickRandom("RetireSearchNameBlockClear.png",3)
				WaitClickRandom("RetireOnlyShow.png", 3)
				WaitClickRandom("RetireOnlyShowReset.png", 3)
				wait(3); --Snapshot("GFGFChangeInTypeCheck_Reset",false,true)
				WaitClickRandom("RetireOnlyShow.png", 3)
				wait(3); --Snapshot("GFGFChangeInTypeCheck_Reset2",false,true)
				if (GunType=="RetireATT.png")then
					WaitClickRandom("RetireAssRIFLE.png", 3); waitTime=math.random(2,3); wait(waitTime);
--					WaitClickRandom("RetireMG.png", 3)
--					WaitClickRandom("RetireRIFLE.png", 3)
--					WaitClickRandom("RetireLVnotFull.png", 3)
				elseif (GunType=="ChangeGunM16A1.png")then
					WaitClickRandom("RetireAssRIFLE.png", 3)
					WaitClickRandom("Retire4Star.png", 3)
				elseif (GunType=="ChangeGunZasM21.png")then
					WaitClickRandom("RetireAssRIFLE.png", 3)
					WaitClickRandom("RetireSearchName.png",3)
					WaitClickRandom("RetireSearchNameBlockClear.png",3)  -- 先清掉，避免上次殘留
					wait(3)
					WaitClickRandom("RetireSearchName.png",3)
					ExistClickAway("RetireSearchNameBlockClear.png",5,-300,0)
					wait(3)
					type("M21")
					WaitClickRandom("RetireSearchNameCheck.png",3)  -- 要點兩次，第一次會取消輸入視窗
					WaitClickRandom("RetireSearchNameCheck.png",3)
					WaitClickRandom("Retire5Star.png",3);
					--[[ 下面用排序的容易漏
					WaitClickRandom("RetireAssRIFLE.png",3); waitTime=math.random(2,3); wait(waitTime);
					WaitClickRandom("Retire5Star.png",3); waitTime=math.random(2,3); wait(waitTime);
--					WaitClickRandom("RetireLVFull.png",3); waitTime=math.random(2,3); wait(waitTime);
					WaitClickRandom("RetireSortDown.png",3)
					]]
				else WaitClickRandom(GunType, 3) end
				wait(3); --Snapshot("GFGFChangeInTypeCheck_Type",false,true)
				WaitClickRandom("RetireOnlyShowCheck.png", 3)
				wait(3); --Snapshot("GFGFChangeInTypeCheck_ShowCheck",false,true)
					--[[ 下面用排序的容易漏
				if (GunType=="ChangeGunZasM21.png")then
					WaitClickRandom("OrderBy.png",3); waitTime=math.random(2,3); wait(waitTime);
					WaitClickRandom("OrderByID.png",3); waitTime=math.random(2,3); wait(waitTime);
					--Snapshot("GFGFChangeInTypeCheck_M21",false,true)
				end
					]]
				if (exists("RetireFilterCheck.png"))then returnnum=1 end
				tmp=tmp+1; if (tmp>5)then break end
			end
		end
	else --WaitClickRandom("RetireOnlyShow.png", 2); LogFile("Type: "..GunType)
	end
	waitTime=math.random(1,2); wait(waitTime);
	if (not exists("GunChangeExitTeam.png", 2) and not exists("GunPowerup2StarAll.png", 0))then	
		for i = 1,11 do SwipeRandom(Location(234,360), Location(234,460)) end 
	end
	waitTime=math.random(1,2); wait(waitTime);
end

function GFChangeIn(GunType,limitInFront,limitInEnd)
	waitTime=math.random(3, 5); wait(waitTime);
	if (exists("RetireOnlyShow.png", 2))then
		GFGFChangeInTypeCheck(GunType)
		SellGunGo = findAllNoFindException("GunChangeNormalIcon.png")
	--	Snapshot(GunType,false,false)
		for i, m in ipairs(SellGunGo) do
			x=(m:getX()) -- 100
			y=(m:getY()) -- 200
	--		LogFile("33333("..x..","..y..")")
	--		m:highlight(1); 
			if (exists("RetireOnlyShow.png",0))then
				if (GFLimitCheck(limitInFront,limitInEnd,x,y))then
					z=GFPosiCheck(x,y)
					LogFile("ChangeIn: "..GunType.." ("..x..","..y.."),posi: "..z) 
					ExistClickRandomGo(m)
					waitTime=math.random(5,8); wait(waitTime);
				end
			else Snapshot("RetireOnlyShow1",false,false); break; end
		end
	else Snapshot("RetireOnlyShow2",false,false)
	end
end

function GFChangeInSpeGun(Type,Gun)
	local returnnnum=nil
	waitTime=math.random(3, 5); wait(waitTime);
	if (exists("RetireOnlyShow.png", 2))then
--		Snapshot("GFChangeInSpeGun_A",false,true)
		GFGFChangeInTypeCheck(Type); local tmp=0;
--		Snapshot("GFChangeInSpeGun_B",false,true)
		while (not exists(Gun, 3) and tmp<3 )do 
			SwipeRandom(Location(234,460),Location(234,360)); tmp=tmp+1;
		end
		if (GetmatchScore(Gun)<0.86)then
			LogFile("ChangeInSpe not find: "..Gun); Snapshot("GFChangeInSpeGun_"..Gun.."_fail",false,true);
--		if (not exists(Gun, 0))then LogFile("ChangeInSpe not find: "..Gun); Snapshot(Gun,false,false);
		else WaitClickRandom(Gun, 0); LogFile("ChangeInSpe: "..Gun); returnnnum=1; end
		waitTime=math.random(3, 5); wait(waitTime);
	else Snapshot("RetireOnlyShow",false,false)
	end
	return returnnnum
end

function GFChangeInZasM21(Posi)
	local returnnnum=nil
	waitTime=math.random(3, 5); wait(waitTime);
	if (exists("RetireOnlyShow.png", 2))then
--		Snapshot("GFChangeInSpeGun_A",false,true)
		GFGFChangeInTypeCheck("ChangeGunZasM21.png")
--		Snapshot("GFChangeInSpeGun_B",false,true)
		local pts = findAllNoFindException("ChangeGunZasM21in.png")

		-- 依照 X 座標由小到大排序
		table.sort(pts, function(a, b)
			return a:getX() < b:getX()
		end)

		-- 左邊的是 pts[1]，右邊的是 pts[2]
		ExistClickRandomGo(pts[Posi])

		waitTime=math.random(3, 5); wait(waitTime);
	else Snapshot("RetireOnlyShow",false,false)
	end
	return returnnnum
end

function GFChangeTeamPosi(ChangeX)
	local returnnnum=0
	if (ChangeX<300)then returnnnum=1
	elseif (ChangeX<450 and ChangeX>300)then returnnnum=2
	elseif (ChangeX<600 and ChangeX>450)then returnnnum=3
	elseif (ChangeX<800 and ChangeX>600)then returnnnum=4
	elseif (ChangeX>800)then returnnnum=5
	end
	return returnnnum
end

function GFCheckAttGunEmpty()
	local returnNum=nil
	if (exists("ChooseGunIn.png", 5))then
		SellGunGo = findAllNoFindException("ChooseGunIn.png")
		for i, m in ipairs(SellGunGo) do
			x=(m:getX()) -- 100
			if (x<300)then returnNum=1 end
		end
	end
	return returnNum
end
--[[
function GFChangeTeamPOS(num)
	local tmp=0
	while (not exists("OrderBy.png",5) and exists("ChangePosi.png",0))do
		if (num==1)then click(Location(187+math.random(40),260+math.random(40)))
		elseif (num==2)then click(Location(371+math.random(40),260+math.random(40)))
		elseif (num==3)then click(Location(556+math.random(40),260+math.random(40)))
		elseif (num==4)then click(Location(740+math.random(40),260+math.random(40)))
		elseif (num==5)then click(Location(918+math.random(40),485+math.random(40)))
		end
		tmp=tmp+1; if (tmp>3)then Snapshot("ChangeTeamPOSClickError",false,false); break; end;
	end; if (tmp==0)then Snapshot("ChangeTeamPOSError",false,false) end;
end
]]
function GFChangeTeamPOS(num,snapName)
	if(exists("ChangePosi.png",3))then
		if (num==1)then click(Location(187+math.random(40),260+math.random(40)))
		elseif (num==2)then click(Location(371+math.random(40),260+math.random(40)))
		elseif (num==3)then click(Location(556+math.random(40),260+math.random(40)))
		elseif (num==4)then click(Location(740+math.random(40),260+math.random(40)))
		elseif (num==5)then click(Location(918+math.random(40),485+math.random(40)))
		end
		if (snapName~=nil)then Snapshot(snapName,false,true) end
	else Snapshot("ChangeTeamPOSError",false,false)
	end	
	if (exists("RetireOnlyShow.png",10))then LogFileDetail("ChangeTeamPOS Click: "..num)
		if (num==1)then click(Location(42+math.random(100),612+math.random(90)))
		elseif (num==2)then click(Location(241+math.random(100),612+math.random(90)))
		elseif (num==3)then click(Location(441+math.random(100),612+math.random(90)))
		elseif (num==4)then click(Location(636+math.random(100),612+math.random(90)))
		elseif (num==5)then click(Location(831+math.random(100),612+math.random(90)))
		end
	else Snapshot("ChangeTeamPOSClickError",false,false)
	end	
end

function GFChangeChooseTeam(Team)
--	if (ExistClickRandom("GunChangeExitTeam.png",3))then waitTime=math.random(3, 5); wait(waitTime); end
	locA = Location(50,460); locB = Location(50,360); 
	local tmp=0
	while (not exists(ChooseTeam[Team],3))do
		if(exists("OrderBy.png",3))then WaitClickRandom("Back.png",0); exists("ChangePosi.png",10); end
		GFIntoPage("Formation.png","ChangePosi.png")
		for i = 1,10 do  SwipeRandom(locB, locA) end; wait(1);
		if (Team<6) then for i = 1,1 do  SwipeRandom(locB, locA) end end
		if (Team>6) then for i = 1,1 do  SwipeRandom(locA, locB) end end
		if (Team>9) then for i = 1,1 do  SwipeRandom(locA, locB) end end
		tmp=tmp+1; if (tmp>3) then break end;
	end
	WaitClickRandom(ChooseTeam[Team], 5)
	waitTime=math.random(2,4); wait(waitTime);
end

function GFChange2(Finish)
	GFIntoPage("Formation.png","ChangePosi.png")
	if (Finish==2)then
		LogFileDetail("Change ZasM21 Fill")
		MTeamChange=9; STeamChange=10;
		if (Finish==2)then GunType="ChangeGunZasM21.png" end
	else MTeamChange=MTeam; STeamChange=STeam; GunType="RetireATT.png"; end
	GFChange3(MTeamChange,STeamChange,GunType)
end

function GFChangeQuick(MTeamChange,STeamChange,GunType)
	LogFile("Change Team ChangeQuick"); local tmp=0;
	while (not exists("ChangePosi.png",0))do
		ExistClickRandom(ChooseTeam[MTeamChange],10); waitTime=math.random(3,5); wait(waitTime);
	--	ExistClickAway("MissionTeamEdit.png",5,571,-172)
		ExistClickRandom("MissionTeamEdit.png",10); waitTime=math.random(10,14); wait(waitTime);
		tmp=tmp+1; if tmp>5 then Snapshot("ChangeQuickError",false,false); break; end;
	end
	GFChange3(MTeamChange,STeamChange,GunType); tmp=0;
--	GFChangeTeamPOS(5); waitTime=math.random(3,5); wait(waitTime); 
--	GFChangeInSpeGun(GunType,TeamLeaderItem[STeamChange]); tmp=0;
	while (not exists("MissionStep.png",10))do
		ExistClickRandom("Back.png",0); waitTime=math.random(8,10); wait(waitTime); -- MissionTeamFixQuickButton
		tmp=tmp+1; if tmp>5 then Snapshot("ChangeQuickBackError",false,true); break; end;
	end
end

function GFChange3(MTeamChange,STeamChange,GunType)
	LogFile("Change Team"); local tmp=0; local SellGunGo=0; local returnNum=nil;
	if(exists("ChangePosi.png",3))then
--		GFChangeChooseTeam(MTeamChange)
		if(exists("ChooseGunIn.png"))then 
--			Snapshot("MTeamExistChooseGunIn",true,true); 
			GFChangeChooseTeam(MTeamChange); 
		end tmp=0
		GFChangeTeamPOS(5)
		if(exists("RetireOnlyShow.png",10))then
			if (GunType=="ChangeGunZasM21.png")then GFChangeInSpeGun("ChangeGunZasM21.png",TeamLeaderItem[STeamChange])
			else GFChangeInSpeGun("RetireATT.png",TeamLeaderItem[STeamChange]); tmp=0; end
		else Snapshot("ChangeRetireOnlyShowError",false,false); returnNum=1
		end
		WaitClickRandom("ChangeTeamCheck.png",0); waitTime=math.random(8,10); wait(waitTime);
--		if(exists("ChangePosi.png",10))then Snapshot("Change_team_"..MTeamChange,false,true)
--		else Snapshot("Change_team_Error"..MTeamChange,false,true) end
--		GFChangeChooseTeam(STeamChange)
		GFChangeChooseTeam(MTeamChange)
		if(exists("ChooseGunIn.png"))then 
			Snapshot("GFChange3Fail",true,true);
			GFChangeReset(); 
		end
	else Snapshot("ChangeChangePosiError",false,false); returnNum=1
	end
end

function GFChangeReset()
	if(exists("ChangePosi.png",3))then
		LogFile("Change Team Reset")
		GFChangeChooseTeam(7)
		Snapshot("ResetTeam7Before",false,true)
		GFChangeTeamPOS(5)
		GFChangeInSpeGun("RetireATT.png","ChangeGunHK416in.png")
		WaitClickRandom("ChangeTeamCheck.png",0); waitTime=math.random(8,10); wait(waitTime);
		Snapshot("ResetTeam7Done",false,true)
		GFChangeChooseTeam(8)
		GFChangeTeamPOS(1)
		GFChangeInSpeGun("RetireATT.png","ChangeGunG11in.png")
		WaitClickRandom("ChangeTeamCheck.png",0); waitTime=math.random(8,10); wait(waitTime);
		GFChangeChooseTeam(9)
		GFChangeTeamPOS(5)
		GFChangeInZasM21(1)
		WaitClickRandom("ChangeTeamCheck.png",0); waitTime=math.random(8,10); wait(waitTime);
		Snapshot("ResetTeam9Done",false,true)
		GFChangeChooseTeam(10)
		Snapshot("ResetTeam10Tab",false,true)
		GFChangeTeamPOS(1,"ResetTeam10PosClick")
		GFChangeInZasM21(2)
		WaitClickRandom("ChangeTeamCheck.png",0); waitTime=math.random(8,10); wait(waitTime);
	else Snapshot("GFChangeResetFail",false,false); returnNum=1
	end
end

function GFCheckGunGet(GunType)
	GFTitle(); local tmp=0;
	while(not exists("RetireOnlyShow.png", 2))do
		GFIntoPage("Formation.png","ChangePosi.png")
		GFChangeChooseTeam(8)
		GFChangeTeamPOS(5)
		tmp=tmp+1; if (tmp>3)then Snapshot("ChangeQuickError",false,false); break; end;
	end
	GFGFChangeInTypeCheck(GunType)
	WaitClickRandom("OrderBy.png",5)
	waitTime=math.random(3,4); wait(waitTime);
	WaitClickRandom("OrderByGet.png",5)
	waitTime=math.random(1,3); wait(waitTime);
	Snapshot(GunType,false,false)
	WaitClickRandom("Back.png",0)
	GFTitle()
end

-- ========================== Main Program