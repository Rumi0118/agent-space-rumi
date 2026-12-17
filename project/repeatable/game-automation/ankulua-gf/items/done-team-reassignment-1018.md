# 待處理：遊戲內隊伍編號調整，Lua 需跟進（2026-10-18 使用者通知）

## 使用者在遊戲內已做的調整（事實，使用者口述）
1. Mission 52 使用的 第1隊、第2隊 → 移到 **第7隊、第8隊**
2. 第3、4、5、6隊 的後勤任務 → 順移到 **第1、2、3、4隊**
3. 第7、8隊 的自動野戰 → 換成 **第5、6隊**

## Lua 待處理（尚未動手，未讀碼確認）
- Mission 52 流程裡寫死的 Team 1／Team 2（`RetireATT.png` 變體、`GunChangeTeam2Leader`、Reset 的 team1 pos5←HK416、team2 pos1←G11 等）需對應改為 7／8。
- 後勤任務流程裡使用的隊伍 3~6 → 1~4。
- 自動野戰（原 7、8）→ 5、6。
- 隊伍分頁樣板圖（`Team1.png`、`Team2.png`、`Team7.png`…）是否涵蓋 7、8、5、6；團隊分頁點擊位置（見 `done-team-tab-click-selects-neighbor.md`）是否因編號改變受影響。
- 與 `todo-change3fail-chain-precedes-leader-empty.md` 的症狀 B（Mission 52 隊1/隊2 鏈）相關：編號改後該段的 log 對照要換成 7／8。

## 狀態
- 使用者尚未授權修改 Lua；需先唯讀列出所有受影響位置，再由使用者裁示。
- 注意：遊戲內已改而 Lua 未改時，腳本會操作到錯的隊伍，運行結果在改完前不可信。

## 唯讀盤點（2026-10-18，已讀 Lua；行號為當日內容）
**A. 要改程式碼才會跟上（寫死）**
- `GirlsFrontlineChangeTeam.lua` `GFChangeReset()`（約 :269~:290）：寫死 `GFChangeChooseTeam(1)`／`(2)`（HK416、G11 兩步）→ 隊 1／2 要改成 7／8。9／10（Zas）不變。
- `GirlsFrontlineChangeTeam.lua` `GFChangeChooseTeam(Team)`（:197~:211）：找不到分頁時用 `Team<6`、`Team>6`、`Team>9` 決定滑動方向；7、8 落在 `>6` 分支，後勤改到 1~4、野戰 5、6 後需確認滑動後分頁真的可見（過去 team 分頁「點到隔壁」見 `done-team-tab-click-selects-neighbor.md`）。

**B. 只要改設定值（Lua 變數／存檔，不一定要改碼）**
- Mission 52 走 `GFMissionAutoGo52e(MTeam,STeam)`（`GirlsFrontlineMission.lua:938、956`），隊伍來自 UI 的 `MTeam`／`STeam`（`GirlsFrontlineInitial.lua:16、18`，存檔 `DataFile "Set_w"` :431）。預設值 1／4，實際以存檔為準；要改成 7／8。選單 `spinnerItemsTeamGoBattle` 含 1~10，可選。
- 後勤／野戰分派：`Team1~10MissionGo`／`Team1~10Mission`（Initial.lua:41~61，存檔 :442~461；`TeamMissionGoSetting[i]` :386~395）。需把 Team1~4 設為後勤、Team5/6 設為自動野戰（原 Auto 在 7/8）、Team7/8 的後勤勾選要關。
- 自律備援：`AutoBackupMissionGoTeam1／2`（預設 1、2；Initial.lua:33、35）→ 依「自動野戰換成 5、6」應改為 5、6（需使用者確認是不是這個用途）。
- `GFTeamStatusCheck` 用 `TeamStatus[AutoBackupMissionGoTeam1/2]` 判斷是否 Running（GirlsFrontline.lua:366、452）。

**C. 不受影響（確認過）**
- 9／10（Zas 對換）、11（Mission 66／white／limit 的主力）寫死的呼叫（`GFMissionAutoGo81n(9,10)`、`GFMissionAutoGo66(11,9)`、`GFSpeMissionWhite(11,9,…)`）。
- 隊伍樣板圖 `ChooseTeam`、`TeamLeaderItem`、`TeamScheduleCheckTeamN.png`、`MissionTrainTeamN.png` 皆有 1~10 全套，沒缺 7／8。

**D. 未確認**
- 實際存檔 Set 內容（檔案位置未查，不知道目前 MTeam/STeam、各隊 Mission 值是多少）。
- `GunChangeTeam7Leader.png`／`GunChangeTeam8Leader.png`、`ChangeGunHK416in`、`ChangeGunG11in` 的畫面內容是否仍適用（隊伍換位置後這些人是否還在同一隊的同一格）。
- Mission 52 的 `GFMissionLimit`／`Idle1~3` 等其它流程是否也引用隊 1~8（`GirlsFrontlineMission.lua:628~672`，註解寫 Idle 隊）。

## 更正與追加（2026-10-18 12:55，使用者通知已自行修改 `GFMissionAutorun`）
**更正前段盤點**：Mission 52 / 66 / 81n / white / Limit 實際走的是 `GirlsFrontlineMission.lua:821 GFMissionAutorun(mission)`，隊伍**寫死在這裡**（不是 `MTeam`／`STeam`；後者是 `GFMasterSpe` 舊路徑，:938/:956）。前段 B 的「Mission 52 隊伍來自 MTeam/STeam」不適用於目前的 Autorun 流程。前段盤點漏看這個函式。

**使用者貼出的新版（口述，非我改的）**：
- `52` → `GFMissionAutoGo52e(7,8)`（原 1,2）
- `white` → `GFSpeMissionWhite(11,9,7,12,13)`（Idle1 原 1 → 7）
- `Limit` → `GFMissionLimit(11,8)`（subteam 原 2 → 8）
- `66`、`81n` 不變。

**查核**：12:55 磁碟上的 `GirlsFrontlineMission.lua` 仍是舊內容（檔案時間 2026-03-04，`52`→`(1,2)`、white Idle1=1、Limit subteam=2）。使用者的修改尚未存進該檔（或 Dropbox 尚未同步），腳本若此刻重載仍會用舊值。

**仍需處理（未動手）**
1. `GFChangeReset()`（ChangeTeam.lua）仍寫死隊 1／2（HK416、G11）→ 要改 7／8，否則 Mission 52 的 Reset 會動到後勤隊。
2. 隊 7／8 的 `GFChangeChooseTeam` 滑動／分頁可見性。
3. 設定值：Team1~4 後勤、Team5/6 野戰、Team7/8 關閉勾選；`AutoBackupMissionGoTeam1/2`。
4. `GFMissionLimit(11,8)` 的 subteam 8 與 Mission 52 的 8 共用——若兩者在同一流程交錯使用（Limit 與 52），需確認不衝突（未查）。

## 2026-10-18 13:0x：Reset 隊 1/2→7/8（使用者授權「好」）＋自律夜戰位置
- 已改 `GirlsFrontlineChangeTeam.lua` `GFChangeReset()`：`GFChangeChooseTeam(1)`→`(7)`、`GFChangeChooseTeam(2)`→`(8)`，僅此 2 行。備份：scratchpad `GirlsFrontlineChangeTeam.lua.bak_1018`（12646 bytes）。**未跑過，未驗證**；腳本需重載才生效。
- 「自動夜戰 7/8 隊」的位置：UI 設定「自律作戰」勾選＋「自律1隊／自律2隊」（`GirlsFrontlineInitial.lua:28~36`，變數 `AutoBackupMissionGoTeam1／2`，預設 1／2，存檔 :260~261、:440~441）。**不是改程式碼，是腳本啟動設定視窗的下拉選單**，改成 5／6 即可（選單含 1~10）。使用 `GFCombatMissionAuto(team1,team2,…)`（Mission.lua:169；GirlsFrontline.lua:368、:461）。「自律」是否就是使用者說的「自動夜戰」未向使用者確認（推測）。
- 其餘待辦（分頁滑動、Team1~4 後勤等設定值、Limit subteam 8 與 52 共用）仍未處理。

## 更正：設定不是 UI，是讀檔（使用者 13:0x 告知；已用磁碟查證）
- 設定檔位置：`D:\Dropbox\ImageShare\Dropbox\Game\Ankulua\0AutoLog\Keep\GirlsFrontline<名稱>.txt`（`GeneralFunction.lua:274 DataFile`，`Set_r`／`Set_w` 路徑 = `LogPath.."Keep/"..LogName..Name..".txt"`；檔案不存在回傳 1）。前述「啟動視窗下拉選單」不適用，已更正。
- 13:0x 讀到的值：`AutoBackupMissionGoTeam1`=7、`Team2`=8（修改時間 09-02）、`AutoBackupMissionGo`=true、`Select`=74、`SelectDiff`=3；`MTeam`=1、`STeam`=2（09-02，舊路徑用）。→ 「自動夜戰 7/8」即 `AutoBackupMissionGoTeam1／2`，改 5／6 要改這兩個 txt（尚未改）。
- 使用者正在改的（12:56~13:01 修改時間）：`Team1MissionGo=true／Team1Mission=64`、`Team2MissionGo=true／Team2Mission=1`、`Team3Mission=2`、`Team5MissionGo=false`、`Team6MissionGo=false`；`Team7/8MissionGo=false`（09-02）。`Team4MissionGo=true／Team4Mission=64`。這些由使用者處理，我未動。

## 15:13 設定檔複查（唯讀）
- Team4Mission 仍是 `64`（檔案修改時間為舊的 11-10 02:53，今日沒被寫入）；使用者說應為 `81` → 尚未生效。`Team6Mission=81`（04-16）、`Team5Mission=2`（02-22）未動。
- Team1：MissionGo=true／Mission=64（12:56~12:57 改）；Team2：MissionGo=true／Mission=1（Mission 仍是 09-02 舊值，只有 Go 在 12:57 被寫）；Team3：Go=true（09-02）／Mission=2（13:01）；Team5/6 Go=false（12:58）；Team7/8 Go=false、`AutoBackupMissionGoTeam1/2` 仍 7/8（09-02）。
- 備註：Mission 值是編號（`GFCombatEnter("Backup",N)`：`GFMissionPage(N/10)`、位置 `N%10`），64＝6 頁第 4 格、81＝8 頁第 1 格，不是下拉選單索引。
- 使用者「想要的各隊值」只說了 Team4=81，其餘 Team1~3 的預期值未知，不能判定對錯。


## 2026-10-19 23:57 首次用 7/8 跑 Mission 52：第七隊未入場就按了開始戰鬥
- 腳本 22:47、23:04 重載（`DataFile read` 5/6 出現）。23:51:26 Mission 52 開始，`GFMissionAutoGo52e(7,8)`：23:56:33 `TeamIn: Team8.png`（Start=0）→ 23:57:11 `TeamIn: Team7.png`（Start=1）。
- 23:57:14 點 `Team7.png`、23:57:15 點 `MissionTeamFixQuickButton`；23:57:27 快照 `Team7.png`（`Detail\GirlsFrontlineTeam7.png.png`）畫面仍是「梯隊 8」被選取且標「部署中」，7 未被選取；23:57:30 `Cancel` → 23:57:32 `GFMissionTeamIn Start Mission` → 23:57:33 `MissionStartCombat` 被點。
- 程式面（MissionFunction.lua:376–422）：離開選人畫面只靠外層迴圈看到 `MissionStep.png`；`Start==1` 之後直接點 `MissionStartCombat`；沒有任何「第七隊確實被選中／已部署」的檢查。`exists("MissionTeamEdit.png",10)` 那行在 23:57:15→27 耗了約 12 秒（表示該畫面沒有該樣板），之後照常 Cancel。
- 未證實：Team7 分頁點擊為何沒切換（沒點到／點到沒反應／截圖時機）；戰鬥實際是否只有第八隊出戰（23:57:55 後的 log 尚未看）。
## 2026-10-19 23:53–23:58 Mission 52:第 8 隊疑似放在第 7 隊的節點(使用者觀察)

事實(Detail log + 截圖):
- 程式碼順序:trainteam=7 → PosiRun[1](左下指揮部,click away 約 236,555);subteam=8 → PosiRun[2](右上指揮部,away 961,136)。
- 23:53:40 click P[1] → 23:53:47 選 Team7 tab → GFChangeQuick(7,8)(23:55:28 換的是 GunChangeTeam8Leader)→ 23:56:05 Back。
- 23:56:30 click P[2] → 23:56:36 Team8 tab → 23:56:50 snapshot(Team8.png.png):tab 8 高亮、無「部署中」徽章。
- 23:57:08 再 click P[1](away 237,552)→ 23:57:14 點 Team7 tab → 23:57:27 snapshot(Team7.png.png):**tab 8 高亮且帶「部署中」、槽位只有 G11**(= 第 8 隊的編成)。
- 23:57:33 按 MissionStartCombat。Detail log 於 23:58:14 CancelSet End 後停止,無 Oct_20 檔,之後行為沒有 log 證據。

解讀(未證實):節點 P[1] 的編輯畫面一打開就是第 8 隊(部署中),與使用者「第 8 隊在第 7 隊位置」吻合;第 7 隊 tab 點擊後沒有生效。第 8 隊何時被放進 P[1](ChangeQuick 期間或其他)沒有 log 證據;GFMissionTeamIn 沒有「選到的是目標隊」的驗證。

### 補充推論(10-20,使用者回報:左下節點是第 8 隊、右上是空的)
- 觀察:最終左下=第 8 隊、右上=空。與 23:57:27 截圖(tab 8 高亮+「部署中」)合併,推論為:第 8 隊先放右上(23:56:50),23:57:14 點 Team7 tab 實際選到 tab 8,遊戲把已部署的第 8 隊從右上搬到左下。
- 未證實:為何 Team7.png 點到 tab 8(樣板比對 7/8 混淆?log 無分數);「選已部署隊伍=搬移」為依本觀察的反推,未另行驗證。
- 使用者已授權(10-20)在 GFMissionTeamIn 加「選隊後確認」檢查;實作與驗證結果見後。
- 離線比對(10-20,PowerShell 灰階 NCC,對 23:57 截圖 Team7.png.png):Team7.png→tab 7 位置(73,150)分數 0.964;Team8.png→tab 8 位置(73,240)0.905(高亮+徽章);Team9.png 0.967。→「Team7 樣板誤中 tab 8」被否定;樣板只含數字,選中/未選中分數差(0.905 vs 0.976)太小,**不能直接用 exists(TeamN.png) 判斷選中**。
- 同一張截圖:左下節點的選隊畫面一打開 tab 8 即為高亮+「部署中」,表示該節點在 23:57:08 前就可能已是第 8 隊(右上 click 實際落點可疑),亦與使用者回報吻合;點 tab 7 沒生效的原因仍未知。
- 實作阻礙:要確認「選中的是目標隊」需要各隊的「選中狀態」樣板(目前沒有 Team7 選中圖);Lua 目錄也沒有任何 getColor 用法。未動 Lua,等取得選中狀態截圖(下一輪 52 的 Team7.png.png 若成功選中即可裁切)再實作。

### 10-20 後續觀察（腳本 00:46 重載後）
- 07:59–09:37 Mission 52 連跑 5 輪（新隊 7/8）：首輪 08:13 `Mission 52 Fight: 0`、RemainCheck 25s、Result 89；其後 08:30/08:51/09:14/09:37 各 17–23 分、Result 88、Fight 1→4。
- 09:24:56 `GirlsFrontlineTeam7.png.png`：tab 7 高亮（選中）、tab 8「部署中」、5 槽位齊全；`Team8.png.png`：tab 8 高亮、僅 HK416 於槽 1。= 第 7 隊成功選中的狀態畫面，可裁切作選中狀態樣板（尚未裁切、尚未改 Lua）。
- 首輪（07:59，約 08:05 放隊）放置順序與前述相同（右上 968,135 → 第 8 隊；左下 227,550 → 第 7 隊）；該輪 Fight 0 原因未查，不與 10-19 23:57 的放錯位置混為同一原因。

## 2026-10-20 補充：選隊確認檢查（已實作、未實機驗證）與首輪 Result 89

事實（Lua）：
- `GirlsFrontlineMissionFunction.lua` 新增 `GFMissionTeamSelCheck(TeamIn)`，在 `GFMissionTeamIn` 的 `WaitClickRandom(TeamIn,3)` 之後呼叫。僅 Team7/Team8 有選取態樣板（`image\Team7Sel.png`、`Team8Sel.png`，由 10-20 09:24 好截圖 (8,148,120,176) 裁切），其餘隊略過。
- 行為：`GetmatchScore(Sel)>0.9` 視為已選；否則 `ExistClickRandom(TeamIn,3)` 重點，最多 3 次；仍失敗 → `Snapshot("GFMissionTeamSelFail_<隊>")` 並照原流程繼續（不中止）。
- 備份：scratchpad `GirlsFrontlineMissionFunction.lua.bak_1020`。0.9 門檻來自離線灰階 NCC（同態 1.000／異態 0.735），實機分數可能不同。
- 狀態：未實機驗證。需重載腳本才生效。驗證看點：log 的 `GetmatchScore: Team7Sel.png / Team8Sel.png` 分數、`GFMissionTeamSelCheck ... retry click`、`GFMissionTeamSelFail_*` 截圖。

事實（首輪 Result 89，10-20 08:11–08:12）：
- `GFMissionRemainCheck` 回傳：88=戰鬥正常結束；89=異常離開（含 GFCancelSet 找到 Cancel 圖、CombatIcon、Desktop 等）；90=找到 MissionStartCombat。
- 08:11:53 GFHelpMode → 08:11:59 CancelSet → 08:12:03 `ExistClickRandom: Cancel2.png` → 08:12:08 `Cancel find, break` → Result 89 → MissionQuit。即 RemainCheck 內 GFCancelSet 命中 Cancel2.png 而判定異常離開（Fight 0）。
- 未確定：Cancel2 對話框的實際內容（沒有該時刻截圖比對）；不推論原因。後四輪正常（Result 88）。

### 更正（2026-10-20）：選隊確認改為只截圖
使用者只授權截圖檢查。先前版本含 wait(1) 與最多 3 次重點，已移除。現行 GFMissionTeamSelCheck：點 tab 後比對一次 Sel 樣板（log 有分數），分數 <=0.9 只存 GFMissionTeamSelFail_<隊> 截圖，不重點、不等待、回傳值呼叫端不使用，流程與原本一致。仍未實機驗證。

## 2026-10-20 追加（game-log-review 第三輪，至 22:59）

事實：
- Mission 52 最後一場 09:59 起（today 5/6）→ 10:21:44 Result 88；10:21 後 log 沒有再出現 `Mission Start: 52`（今日計數至 5/6 啟動、第 6 場完成；未確認 6/6 計數行）。
- 10:28 後腳本多次 `Script Start`（10:28、12:04、13:28、18:45、20:25、21:31）。選隊確認 Lua 在 22:5x 才改，腳本尚未重載，log 沒有 `Team7Sel/Team8Sel` 分數。
- Mission 52 10-20 08:12 首輪 Result 89 的觸發：GFCancelSet 命中 `Cancel2.png`（`Cancel find, break`），與白圖 18:16 同一路徑；18:16 截圖是「是否中斷計畫？」對話框（見 done-mission-white-long-run-and-teamclickfail-0919.md）。08:12 沒有截圖。
- 白圖流程也使用 `Team7.png`（13:11、14:32、20:00、22:14），10-14~10-18 沒有出現過 Team7 TeamIn。

不能說：不能說 08:12 的 Cancel2 就是中斷計畫對話框；不能說選隊確認有效（未實機）。

待裁示：選隊確認需重載腳本後才會產生分數；是否於 RemainCheck GFCancelSet 命中時加截圖（見白圖 item）。


## 2026-10-22 追加：10-21 Mission 52 資料

### 事實
- 10-21 Mission 52 共 6 輪，全部 `MissionRemainCheck ... Result: 88`；用時 14／30／16／18／19／18 分（tmp 16／14／15／17／15／15）。每輪皆 Team8 → Team7 → Start Mission。
- 30 分那輪（10:08→10:38）之前是 10:12–10:23 退役流程與 ChangeTeamPOSClickError ×4；耗時差異在 Mission 52 之外，RemainCheck 本身仍為 tmp 14。
- log 內仍無 `Team7Sel.png`／`Team8Sel.png` 的 GetmatchScore 行：腳本尚未重新載入，截圖式選隊檢查尚無執行資料。

### 不能說
- 不能說截圖式選隊檢查有效或無效（尚未跑過）。

### 待裁示
- 無（需先由使用者重新載入腳本）。


## 2026-10-22 追加：選隊截圖檢查首批資料（腳本 01:18:59 重載後）

### 事實
- 腳本於 10-22 01:18:59 重載（DataFile read Keep 設定），此後 Mission 52 六輪（10:03 起；用時 16/19/19/20/18 分）全部 Result 88。Mission 81n 五輪（08:27–09:25）為 Result 1→88 路徑，無 Fail。
- `GetmatchScore: Team8Sel.png`：10:06 0.99999911，之後 10:25 0.9458、10:44 0.9537、11:03 0.9550、11:24 0.9537、11:42 0.9485（皆 >0.9）。`Team7Sel.png`：0.9995–0.99999。
- `GFMissionTeamSelFail_*` 截圖 0 張；10-22 全天 TeamClickFail 0、Run Fail 0。
- 10:06 之後 Team8Sel 分數由 0.99999 降到 ~0.95，原因未查。

### 不能說
- 不能說檢查「有效」：目前所有分數都過 0.9，尚無一次檢出失敗，不知道它對真正選錯隊能否抓到。
- 不能說 Team8Sel 0.95 與 0.99999 的差異有意義（未看截圖）。

### 待裁示
- 無。

## 2026-12-06 `/game-fix --all GF` 盤點結案。證據（全 log 09-30~12-06 逐日計數）：`ChangeTeamPOSClickError`／`ChangeQuickError` 最後出現 10-21；`GunChangeTeam2Leader` 最後出現 10-19；之後 46 天以上為 0。換隊失敗的剩餘症狀（`GFChange3Fail`，最近 12-03）由 todo-change3fail-chain-precedes-leader-empty 追蹤。
