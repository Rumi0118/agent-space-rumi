---
kind: project-spec
name: ankulua-gf-project
updated: 2026-10-01
verified_against: 源碼 grep（函式定義行號）＋ GirlsFrontline.lua:522-602 / Auto1.lua 通讀
---

# ankulua-gf — CODE INDEX

> 2026-10-01 依 `D:\Dropbox\ImageShare\Dropbox\Game\Ankulua\` 實際內容建立。行號會漂移；動手前先 `grep -n "function 名稱"`。
> 本表只索引「函式在哪個檔、做什麼（依命名＋少量上下文推得）」。標 *(推)* 者未逐行讀內文，僅依命名推斷。

## 1. 路徑與執行環境

| 項目 | 值 |
|---|---|
| 根 | `D:\Dropbox\ImageShare\Dropbox\Game\Ankulua\`（Dropbox 活資料夾，git 僅有 `d835f5c Initial backup`） |
| 專案資料夾 | `GirlsFrontline\`（10 支 `.lua` ＋ `image\` 1192 個項目 ＋ `AllVersion\`） |
| 引擎 | Ankulua（Android 端），跑在**本機夜神 Nox 模擬器** |
| 解析度設定 | `Settings:setCompareDimension/ScriptDimension(true, 1280)`、`MinSimilarity 0.85`（Auto1.lua:2-4） |
| log | `0AutoLog\GirlsFrontline_<Mon>_<DD>.txt`（例 `GirlsFrontline_Oct_01.txt`；**新紀錄在最前面**；命名與其他遊戲的 `yyyy-MM-dd` 不同）。`LogPath = rootPath.."0AutoLog/"` |
| 查 log 工具 | `work-script/game-log-query`（`-Project GirlsFrontline`） |
| 截圖 | `Snapshot()` / `SnapshotAlert()`，如 log 內 `Snapshot Alert: GFTitleGFExitGame` |

## 2. 載入鏈

```
Auto1.lua（入口；Auto2.lua 是較舊副本，內容相近）
 ├─ require("GeneralFunction")          根目錄共用函式
 ├─ MainInterface()                     勾選 UI：GirlsFrontlineGo / GirlsFrontlineReset / ADProGo / ArknightsGo / SevenKnightsGo
 ├─ ProjectSetting("GirlsFrontline")    setImagePath(根/GirlsFrontline/image/)、package.path 加專案資料夾、require(Project)
 │    └─ GirlsFrontline.lua  ── require ──► Factory / ChangeTeam / MissionFunction / Mission / Moni / LivingRoom / InfoRoom / Initial / Resource
 └─ while(1) 主迴圈：依勾選項呼叫 ADPro() / Arknights() / GirlsFrontline() …
Maintain.lua   另一個入口（有自己的 MainInterface/ProjectSetting/test1），用途未讀 *(推：維護/重設用)*
```

- `Auto1.lua` 內 `Test=nil`；`Test` 為真時走 `debugtest()`（內含大量註解掉的單步測試呼叫），否則 `GirlsFrontlineGo=true; ArknightsGo=false`。
- 錯誤處理：`GlobalErrorHandler` 以 `xpcall` 包 `debugtest`，寫 `Runtime Error` + traceback 進 log（僅 debug 路徑）。
- `ADPro`／`Arknights`／`SevenKnights` 專案資料夾**不在**本機（`Ankulua\` 下只有 `GirlsFrontline`），Auto1 引用但實際可能不存在；未驗證。

## 3. `GirlsFrontline()` 主流程（GirlsFrontline.lua:522 起）

1. `GFInitialFinish` 否 → （`GirlsFrontlineReset` 則 `GFInterface()` 設定 UI）→ `GFInitial()`
2. 寫 `Script Start`；若 `TimeLimit` 且在 `LimitStartTime~LimitEndTime` 時段：一次性做完 資源／製造／模擬戰／裝備強化／寮舍／技能／領獎／隊伍檢查 → `GFTitle()`+`GFExitGame()` → `wait(1740)`（30 分）return
3. 非時限：`GFResourceCount()` → `HelpModeGo` 手動協助模式（無限迴圈 `GFHelpMode()`）
4. `GFGunMade`／`GFEquipMade`（受 `Gunautomade`／`Equipautomade`）→ `GFSkillUp` → `GFFairyMade` → `GFLivingRoomGo(20)`（`LogFileCount(0,"LivingRoomGo")<1` 才跑）
5. `for i=1,MissionRun`：`GFMoniCombat`+`GFCombineIn`（`MoniCombatGo`）→ `GFGetReward`（`GetRewardReceive`）→ `GFMasterSpe(MTeam,STeam)`+`GFMissionRunningCheck(0)`+`GFGunRestore(QuickRestore)`（`AutoMissionGo`）；`CheckFileAndRenme("Stop")` 存在 Stop 檔 → `GFExitGame()`+`scriptExit`
6. 收尾：`GFLivingRoomGo(20)`、`GFEquipPowerup(0)`、`GFCancelCount()`、`GFTeamStatusCheck()`、`LogElapsed("Round finish")`
7. `AutoPlay`：`ExitGameRe` 時 1/3 機率 `GFExitGame()`；`RandomWait` 以 `repeattime±5` 分鐘隨機等待（每 5 秒 `toast` 倒數）。非 AutoPlay：`GFExitGame()` 或 `keyevent(3)` 後 `scriptExit("Stop")`
- **停止機制**：根目錄放名為 `Stop` 的檔（`CheckFileAndRenme("Stop")`，會 rename 掉）。

> 各 flag（`TimeLimit`、`MissionRun`、`MTeam`…）在 `GirlsFrontlineInitial.lua`（`GFInterface`／`GFInitial`）設定／讀取，未逐一列出。

## 4. 各檔函式索引

### GirlsFrontline.lua（602 行）— 主入口＋通用導航
`GFExitGame`:21 · `GFCancelSet`:31／`GFCancelCount`:66（取消/重試計數）· `GFHelpMode`:73 · **`GFTitle`:124（回標題/主畫面，各處的救援出口）** · `GFTitleScheduleOpen`:226 · `GFIntoPage`:235 · `GFPosiCheck`:244 · `GFLimitCheck`:260 · `GFGunRestore`:288（人形修復）· `GFChooseMission`:335 · `GFTeamStatusCheckOld`:348／`GFTeamStatusCheck`:378 · `GFFriendFilter`:484 · **`GirlsFrontline`:522（主流程）**

### GirlsFrontlineInitial.lua（541 行）— 設定與初始化
`GFInterface`:4（設定 UI）· `GFInitial`:244（含內部 `TimesInitial`:398）· `GFItemSave`:426

### GirlsFrontlineMission.lua（961 行，最大）— 戰役
`GFCombatMissionEnter`:6 · `GFSpeMissionWhiteEnter`:13 · `GFCombatEnter`:26 · `GFCombatMissionAuto`:169 · `GFMissionPosiRun`:198（各關起始座標表）· `GFMissionStepFind`:436 · 專用關卡：`GFMissionAutoGo52e`:454／`66`:491／`81n`:511 · 活動白圖：`GFSpeMissionWhiteStep`:543／`GFSpeMissionWhite`:735 · `GFMissionLimitForceEnd`:748／`GFMissionLimit`:753 · `GFMissionGary`:774 · `GFMissionAutorun`:821／`GFMissionRepeat`:830 · **`GFMasterSpe`:846（主流程呼叫的戰役入口）**· `GFSpeMission`:880

### GirlsFrontlineMissionFunction.lua（482 行）— 戰役共用元件
`GFMissionStepCheck`:6 · `GFMissionStepGFLimitCheck`:32 · `GFBattleEnd`:46 · `GFMissionRunningClose`:59（1=關 2=重開）· `GFMissionRunningCheck`:76 · `GFMissionDiff`:98 · `GFMissionPage`:110／`GFMissionClick`:133 · `GFZoomMap`:140 · `GFBattleFriendHelp`:162 · `GFMissionGetRound`:203 · `GFMissionRemainCheck`:218（戰鬥中輪詢，回傳碼如 88=完成、1/4=排程）· `MissionAutoCount`:311 · `GFCombatResult`:315 · `GFMissionLongClick`:335（長按解決）· `GFMissionTeamClick`:351／`TeamOut`:367／`TeamIn`:376 · `GFFillBattleTeam`:424 · `GFMissionTeamSchedule`:437 · `GFMissionClearTeamSelect`:453 · `GFMissionScheduleStep`:457／`ScheduleRun`:471

### GirlsFrontlineFactory.lua（535 行）— 製造／強化／出售
`GFMissionGunFull`:7（滿倉處理）· `GFFactoryStartAndCount`:27 · `GFMadePage`:39 · `GFMadeFinish`:44 · `GFMadeStartCheck`:64 · `GFGunMadeFavotateUse`:76 · 資源輸入：`SplitDigits`:82、`waitFindAll`:91、`GetResourceAddGrid`:124、`InputResourceAmount`:218、`ApplyResourceUsage`:279 · **`GFGunMadeUsageWeighted`:296、`GFGunMade`:318、`GFEquipMade`:341、`GFFairyMade`:356** · `GFGunSell`:372 · `GFGunPowerup`:405 · `GFEquipPowerup`:443 · `GFSkillUp`:498

### GirlsFrontlineChangeTeam.lua（307 行）— 換隊
`GFGFChangeInTypeCheck`:6 · `GFChangeIn`:72 · `GFChangeInSpeGun`:96 · `GFChangeInZasM21`:116 · `GFChangeTeamPosi`:139 · `GFCheckAttGunEmpty`:150 · `GFChangeTeamPOS`:175（:161-174 另有一份被 `--[[ ]]` 註解掉的舊版，**不是**重複定義）· `GFChangeChooseTeam`:196 · `GFChange2`:213／`GFChangeQuick`:223／`GFChange3`:240 · `GFChangeReset`:267 · `GFCheckGunGet`:290

### GirlsFrontlineInfoRoom.lua（278 行）— 情報室／領獎
`GFGetRewardLimitQuest`:6 · `GFGoInfoRoom`:39 · `GFGetRewardPage`:51 · `GFGoSearchBase`:68 · `GFGetReward`:78

### GirlsFrontlineLivingRoom.lua（約 185 行）— 寮舍
`GFLivingRoomEnter`:7 · `GFLivingRoomEnterNew`:17（state flow）· `GFLivingRoomRecoverNew`:35 · `GFLivingRoomVisitFriendNew`:44 · `GFLivingRoomOpenVisitPanelNew`:70 · `GFLivingRoomGo`:86（2026-12-06 起友人／點讚迴圈改呼叫後三者，觀察中）。`FlowFunction.lua`：`DetectStage`／`RunFlow`（state flow 引擎）

### GirlsFrontlineMoni.lua（108 行）— 模擬戰／技能書
`GFMoniSkillBookCheck`:6 · `GFMoniQuick`:55 · `GFMoniCombat`:68 · `GFCombineIn`:93

### GirlsFrontlineResource.lua（127 行）— 資源計數
`GFResourceCheck`:10 · `GFResourceCount`:28／`GFResourceCountold`:41 · `GetResource`:51 · `CalculateUsageWeighted`:55

### 根目錄 GeneralFunction.lua（共用，與其他專案共用）
點擊：`ExistClickRandom`／`ExistClickRandomGo`／`ExistClickAway`／`WhileClickRandom`／`WaitClickRandom`／`ExistclickPicAll`／`wait_click`／`ClickAll` · 滑動：`SwipeRandom`／`SwipeFind` · 比對：`CountPicNum`／`GetmatchScore`／`FindPicSet`／`ShowRegion`／`RegionOCR` · log：`LogFile`／`LogFileDetail`／`LogFileName`／`LogFileCount(Func,Type)`／`LogElapsed` · 截圖：`SnapshotCore`／`Snapshot` · 狀態檔：`DataRead`／`DataFile`／`MissionEndcheck`／`CheckFileAndRenme`／`FileRename` · 其他：`WeekdayGet`／`EndTimeCount`／`RunCheck`／`split`／`loadCsvFile`／`saveCsvFile`／`CloseAllApp`／`FuctionTest`
- ⚠ 這份是 **Ankulua 版的 `pic_click` 前身**（`ExistClickRandom`/`WaitClickRandom`）；SikuliX 側已於 2026-07-20 全數遷到 `pic_click`，兩邊**不是同一份程式**，勿混用規則。

## 5. 資料夾

| 路徑 | 內容 |
|---|---|
| `GirlsFrontline\image\` | 1192 個項目（樣板圖；含 `-MissionEnterFail` 這類診斷用前綴） |
| `GirlsFrontline\AllVersion\` | `GirlsFrontline240217\` 與 `GirlsFrontline250813.zip` 舊版備份 |
| `0ld Store\`、`captured_images\` | 根目錄舊檔／截圖，未深入 |
| `0AutoLog\` | 本專案與其他遊戲的 log 同一資料夾（`GirlsFrontline_*.txt`；另有零星 `GirlsFrontlineGFTitleGFExitGame.png` 這類截圖） |

## 6. 已知陷阱／待查

各項已拆成 `../items/todo-*.md`（索引見 `../STATE.md`）。這裡只留改碼時會直接踩到的事實：

1. **`GirlsFrontline()` 內 `GFSpeMission(12,9,2)` 等舊呼叫已註解**，`debugtest()` 內也有大量註解的單步測試；`GFChangeTeamPOS` 舊版也以 `--[[ ]]` 保留。改碼時別當成死碼誤刪。
2. **設定 flag 由 `DataFile("Set_r", ...)` 從狀態檔讀入**（`GirlsFrontlineInitial.lua:298` 附近：`AutoPlay`／`RandomWait`／`ExitGameRe` 等），不是寫死在 Lua；看 log 行為（如 ExitGame 頻率）要先知道當時設定值。
3. 部署狀態：Lua 在 Dropbox 活資料夾內存檔即生效；repo 只有 `d835f5c`（2026-07-20 Initial backup）一個 commit，之後 Lua 無變更；**沒有 `.skl` 打包流程**（SikuliX 才有）。
4. 診斷截圖命名：`Snapshot(Name,Alert,Time)` 先存 `image\00<Name>.png`，再 rename 到 `0AutoLog\<LogName><Name>.png`（Alert）或 `0AutoLog\Detail\...`；`<LogName>` 與 `<Name>` 之間**無分隔符是設計**（如 `GirlsFrontlineGFTitleGFExitGame.png`），不是 bug。
5. **梯隊頁籤點擊會偏一格（9→10，疑似 10→11）**：`GFChangeChooseTeam(N)` 以 `Team N.png`（只含數字的小樣板）找頁籤後點擊；10-02 01:13、10-03 00:16、10-04 13:19 三次剛點 `Team9` 卻選到 10（頁籤灰底為證）。選到梯隊 2／10（預期只有隊長）會讓 `GFChange3` 的 `ChooseGunIn.png` 空格檢查誤判為失敗並無條件進 `GFChangeReset()`；Reset 最後一步若同樣偏到 11 隊，`GFChangeTeamPOS(1)` 會點到 11 隊隊長。**log 只記樣板檔名，看不出實際選中哪一隊——要判斷選了哪隊，必須看截圖左側頁籤列（灰底＝選中）。** 細節見 `items/done-team-tab-click-selects-neighbor.md`。

## 7. 領域知識（使用者說明；log／代碼另行核對者會標註）

> 來源：`USER-PROMPT.md` 2026-10-04。這一節記**遊戲端與編隊的設計意圖**，與源碼事實分開寫。

| 項目 | 內容 | 來源／核對 |
|---|---|---|
| 梯隊 10 的預期編成 | **只有隊長一人**（Zas M21），其餘 4 格空是**正常** | 使用者；與 `0016`／`0113` 兩張截圖一致 |
| 梯隊 2 的預期編成 | **只有隊長一人** | 使用者；`GFChangeReset()`（`GirlsFrontlineChangeTeam.lua:274-277`）把梯隊 2 第 1 格（隊長位）設為 G11 |
| 梯隊 9 | Reset 以 `GFChangeInZasM21(1)` 設第 5 格 | 源碼（`:278-281`）；使用者未說明預期編成 |
| 梯隊 1 | Reset 將第 5 格設為 HK416 | 源碼（`:270-273`）；使用者未說明 |
| 梯隊 11 | **預期上不會變動；被改到＝某個步驟點錯**（使用者，2026-10-04）。使用者回報 09-30、10-03 缺隊長；`GFChangeReset()` 本來**不動**梯隊 11 | 使用者；調查見 `items/done-team-tab-click-selects-neighbor.md`。**使用者 2026-10-05 說明：11 隊隊長是「代理人」；劊子手-血魔獵狂不在任何一隊（只是選人清單裡的一張卡）；11 隊隊長空時 12、13 隊沒被動**；11、12、13 隊都有人（「選擇梯隊」彈窗只列有人的梯隊）；`TeamLeaderItem` 只有 1~10，無 11 以上的隊長卡樣板；選人頁有「人形」「融合勢力」兩個分頁（代理人、劊子手皆融合勢力單位）；`RetireOnlyShow.png`＝「顯示種類 FILTER BY」按鈕、`RetireOnlyShowReset.png`＝「重置」、`RetireOnlyShowCheck.png`＝「確認」 |

**含意（由上面推得，非使用者原話）**：對「只有隊長」的梯隊（2、10），「＋選擇角色」空格樣板 `ChooseGunIn.png` 在**正常狀態**下就存在；`GFChange3`（`:259`）的 `exists("ChooseGunIn.png")` 檢查在這類梯隊上**無法區分成功與失敗**。遊戲彈窗「第N梯隊沒有分配隊長」代表該隊**連隊長位也是空的**（即整隊沒有人）。

## 8. 動手規範（使用者）

- 改 Lua 的許可照 `AGENT.md` 規則 8、11。
