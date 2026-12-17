# ankulua-gf 運作細節（常駐文件，不隨 item 封存）

> 用途：下次修／查 ankulua-gf（Ankulua Lua 腳本）前先讀本檔；item 只留事件過程。規則與使用者裁示在 `agent/AGENT.md`，函式索引在 `agent/PROJECT.md`。
> 規則來源：`skills/game-fix` 規則 13。出處簡稱：Change3＝`items/todo-change3fail-chain-precedes-leader-empty.md`、Reassign＝`items/done-team-reassignment-1018.md`、PosErr＝`items/done-changeteam-pos-click-error-since-1018.md`、White＝`items/done-mission-white-long-run-and-teamclickfail-0919.md`、Nox白屏＝`items/todo-nox-white-screen-exitgamefail-since-1003-1855.md`、Silent＝`items/done-script-silent-stop-nox-home-lock-starved-1008.md`、Tab＝`items/done-team-tab-click-selects-neighbor.md`。

## Zas M21 換位流程（81n；關卡 52 的 Team 7/8 同理）
- 設計（使用者 2026-10-17 原話，Change3 §2）：Team 9 第 5 位 Zas M21 每場與 Team 10 第 1 位 Zas M21 對換；Team 10 先補滿彈藥口糧，下一場換去 Team 9 才有資源戰鬥。換位本身就是還原。
- 動作鏈（Change3 §2、§3）：點第 5 位使第 9 隊該格變空 → 列表補入「編隊中 10」徽章的 Zas → 按 `ChangeTeamCheck.png` → **遊戲內建**把原 9 隊第 5 位移到 10 隊第 1 位。腳本只做「清空→選人→確認」。
- 呼叫鏈：`GFMissionAutoGo81n` → `GFChangeQuick(9,10,"ChangeGunZasM21.png")` → `GFChange3` → `GFChangeTeamPOS(5)` → `GFChangeInSpeGun(type,TeamLeaderItem[10])`（樣板 `GunChangeTeam10Leader.png`，分數 <0.86 只記 `ChangeInSpe not find`，不重試，仍按確認）→ 回隊頁若 `exists("ChooseGunIn.png")` 則 `GFChange3Fail` 快照並無條件 `GFChangeReset()`（Change3 §3）。
- 判讀（Change3 §2、§3；PROJECT.md §7）：Team 10、Team 2 只有隊長一人是預期，`GFChange3Fail` 只代表「選中隊有空格」；`not find`＝換位前 Team 10 沒有可選的 Zas。看編隊截圖前先確認這點。
- `GFChangeReset` 內容（Change3 §3）：隊 9 第 5 格←Zas 左、隊 10 第 1 格←Zas 右（兩隻 Zas 以 X 座標排序）；不碰 11 隊。隊 1/2→7/8 已於 10-18 改（Reassign「13:0x」節，當時未驗證；STATE.md 10-22 列顯示 Team7Sel/Team8Sel 分數 0.946–0.99999、SelFail 0）。
- 正常恢復的簽名：Reset 後第一次找到 Zas、之後 5/5 found 無 Reset（10-04~10-07、10-11，Change3 §3「修正」段）。10-08 起間歇退化的第一次 not find 原因**無證據**。

## 診斷截圖（Lua 已加、log 看得到的）
- 判讀換隊問題以截圖為準：log 只記樣板檔名，看不出選中哪一隊；頁籤列灰底＝選中（PROJECT.md §6-5、Tab）。
- 已加的觀測截圖（僅加截圖、使用者授權）：`GFChangeInSpeGun_<Gun>_fail` 帶時間後綴（10-17，Change3 Lua 變更紀錄）；`ResetTeam7Before`（11-06）、`GFChange3Start`／`GFChangeChooseTeamFail`（11-14，11-18 實跑確認 GFChange3Start 有產生）、`GFTitleAfterExit`／`GFTitleLoop10`（11-06，已實跑）。出處 Change3 11-06／11-14 節、`items/done-gftitle-exitgame-loop-1023-1341.md`、STATE.md 11-08 列。
- 截圖存放：`0AutoLog\` 的截圖會被覆蓋，事故證據要搬到 `runtime/evidence/<日期-主題>/`（STATE.md 檔案結構）。

## 白色任務／Mission 52 判讀
- 回合 00＝進關後、戰鬥前的部署準備模式；`GFMissionTeamIn(team,1)` 第二參數 1＝部署完進關開始作戰（使用者 11-18 說明；White 11-18 兩段補充）。
- 11-17 16:59 起每輪 `Result 90`＋`PosiRunError`：`GFMissionAutoGo52e` 行 459 `GFMissionPosiRun(52)` 5 秒找不到 `Mission52e2Step3.png` 即返回跳過（White、STATE.md 11-17 列；為何找不到未查）。
- `GFMissionRemainCheck` 回傳碼：88＝完成（PROJECT.md §4）；`GFMissionRemainCheck` 行 289–292 elseif 串使 1200 秒／TimeLimit 分支不可達（`items/todo-team-not-deployed-start-blocked-1118.md`，STATE.md 11-18 列）。
- 彈窗「我方總部必須部署小隊！」＝進關前 `MissionTeamEdit` 未出現卻仍按開始作戰（同上 item）。
- 隊伍編制（使用者 10-18／10-22，Reassign、PosErr）：Mission 52 用 7/8 隊、後勤 1–4 隊、自動野戰 5/6 隊；`STeam` 已改 8；`GFMissionAutorun` 內寫死隊伍（`52`→`(7,8)`、`white`→`(11,9,7,12,13)`、`Limit`→`(11,8)`，使用者口述）。Team 2 後勤中屬預期。

## 單跑／卡死後的環境細節
- 白屏／桌面卡死：Nox 行程仍 Responding 但畫面全白，`GFTitle` 25 輪→`ExitGame`→`ExitGameFail` 空轉；恢復方式有 Nox 重啟（10-04、10-09、10-12）、`BackToTitle` 逾時自行脫離（11-24、11-25~26）、Script Load（11-22）。腳本端無偵測；使用者 11-22 裁示先不動，11-29 已取消（見 white-screen item 末段）（Nox白屏＝、STATE.md 11-22~26 列）。
- 換 `Desktop.png` 樣板對「Nox 在 Android 桌面開不了遊戲」**無效**，已還原；使用者重啟 Nox 後 01:46 腳本重載、02:13 `BackToTitle` 起正常（Silent 10-09 兩節）。
- `Ankulua.py` 遇 PokeCard 占鎖會拿不到鎖（10-08 14:25→17:59 約 3.5 小時，Silent）；排程每 5 分鐘觸發、遇鎖 skip，見 `../game-scheduler/`。
- 彈窗「第N梯隊沒有分配隊長」時 `GFTitle()` 無出口空轉，使用者在 Nox 手動補隊長後才脫困（10-01、10-03、10-09、10-12、10-13、10-14，STATE.md；11 隊隊長＝代理人，使用者 10-05 說明，PROJECT.md §7）。
- log 判讀：主 log 是精簡版，完整在 `Detail`（Detail 11-18 補記，`PROCESS_LOG.md` 續58）；`game-log-query` 抓不到此格式，改手動 grep（`items/todo-game-log-query-girlsfrontline-unsupported.md`）；改動後 Lua 需重載才生效（Reassign：腳本重載才生效；以 `Script Load` 行確認）。
- 夜間 29 分間隔的 `TimeLimit Wait 30 min` 是設計等待，不是卡死（STATE.md 11-08~12 列、PROJECT.md §3-2）。

## 刻意略過（無證據）
- 第一次 `not find` 的成因、Team10 簽名機制（H4）、白屏成因、Team3／4／7 第 5 位消失的點、PosiRunError 找不到樣板的原因：各 item 皆標「未知／未證實」，不寫成運作細節。

## 外層 Ankulua.py 復原（2026-12-05 接進主流程；觀察期起算 12-05）
- 函式 `runNoxAdbNew`／`noxScreencapOkNew`／`startAnkuluaIfGoneNew`（`Ankulua.sikuli/Ankulua.py`）。Nox 行程在時：adb 截圖 0 byte → `restartNox_inner()`；否則 AnkuLua 行程不在（`ps` 有 system_server 但沒有 `com.appautomatic.ankulua.pro2`）→ `am start`。
- 實測：正常狀態連 3 次無誤判；停掉 AnkuLua 後跑正式 `Ankulua.bat`：22:07:01 偵測 → 22:07:10 Script Load → 22:07:19 Script Start。`restartNox_inner()` 單跑 22:01:44～22:06:17，22:06:24 腳本重新載入。
- 沒實跑到：「0 byte」分支本身（無法人為製造）。下次發生看外層 log `adb screencap returned 0 byte`。
- 改前版本：`D:\GameKnownGood\Ankulua-outer\2026-12-05_pre-recover\Ankulua.py`。
- 觀察期（game-fix 規則 11）：連續 5 個排程日無誤觸發、遇到症狀時有復原，才改名拿掉 New。
- **閃退 → 重開模擬器**（12-09 接進，起算 12-09）：`gameCrashedSinceBootNew()` 讀模擬器 `/data/system/dropbox` 的 `data_app_crash@*`／`data_app_native_crash@*`，內含 `tw.txwy.and.snqx` 且時間在「本次開機之後」（`date +%s` − `/proc/uptime`）→ `restartNox_inner()`。成因查證：13 次 UnityMain 閃退堆疊最上層全是 `libhoudini`（ARM 轉譯層），全在 12-08 04:13～10:24 同一次開機，之後 0 次；使用者裁示「閃退就重開模擬器」。測試：`am crash tw.txwy.and.snqx` 可造出真實紀錄。實測 12-09 12:06:15 觸發重開並恢復；之後排程輪未再誤觸發。known-good：`D:\GameKnownGood\GF\2026-12-09_0938\Ankulua.py`。
- **GF 白畫面結束 → 重起 AnkuLua**（12-09 接進，起算 12-09）：GF 在截圖全白時寫 `ExitGameFail: capture is white, scriptExit` 後結束腳本。`gfScriptExitedWhiteNew()` 看 GF 主 log（`0AutoLog\GirlsFrontline_<Mon>_<DD>.txt`，今天沒有就看昨天）最新一行含該字串 → `restartAnkuluaNew()`（force-stop＋am start）。注意：一般 `scriptExit("Stop")` 會跳「訊息 Stop／好」對話框＋▶ 開始鈕，外層本來就接得住，不是白底空白。known-good：`D:\GameKnownGood\GF\2026-12-09_1422\Ankulua.py`。
- 暫時腳本重現的做法（供下次類似驗證）：持鎖擋排程 → force-stop AnkuLua → 只改 `shared_prefs/AnkuLua.xml` 的 `exeFileName`（該檔含明文帳密，只 grep 該欄位，不印內容）→ am start → 驗完改回 `Auto1.lua`、刪暫時腳本、放鎖。

## 遊戲畫面凍結（2026-12-08 查證）
- 症狀：大廳看得到、`GFTitle()` 回報正常，但任何點擊都沒反應。登入後常見 60～120 秒的停頓會自行恢復；最長實測 08:04–08:29 凍結 26 分鐘以上（重開遊戲才恢復）。
- 判定方法：相隔數十秒的兩張截圖位元組相同＝凍結（活著的大廳每幾秒畫面就不同）。查「點了沒反應」類失敗先做這個比對，再懷疑樣板或點位。
- `TeamSchedule.png`：左緣時鐘頁籤，約 x0–40、y320–395；正常畫面 12/12 點得開。

## 2026-12-08 接進主流程的函式（觀察期起算 12-08，5 個排程日後移除舊版、拿掉 New）
- `GFTitleScheduleOpenNew()`：面板打不開超過 10 次 → `GFExitGameStateNew()` 重開再試。
- `GFLivingRoomGoNew`、`GFLivingRoomLeaveNew`（也掛在 `GFTitle()` 迴圈內）、`GFExitGameStateNew`、`GFCombatEnterAutoNew`、`GFEquipOpenListNew`、`GFGetShareDNew`（含 `MissionEndcheck("Set","GetShareD")`）。

## 單跑方法（Ankulua）
- 見 `skills/game-fix/references/sop-ankulua.md`。接線後要比對 `Script Load` 時間晚於檔案修改時間；較早就重啟 Ankulua（`am force-stop`＋`am start`），否則跑的是舊版。

## 工廠人形回收（2026-12-08）
- 主流程用 `GFGunSellNew(TYPE)`（`GirlsFrontlineFactory.lua`，state flow：retirePage → twoStar → sell）；舊 `GFGunSell` 觀察期後移除。
- 按「拆解」後可能跳「高星級稀有單位」二次確認；視窗要等一下才出現，按下的同一瞬間比對一定抓不到。`GFRetireDismantleNew()` 先等 `Cancel5.png`，再用 `GFCancelSet(2)`（取消右移 219 px）按確定。
- 這個視窗的確定鈕用 `RetireCheck.png`、`RetireDCheckHighLevel.png` 實跑都比對不到。
- 高星一律按確定（使用者 12-08 裁示）：要保留的人形靠遊戲內上鎖。
- 完成確認：log `Retire high star confirm`；軍營容量下降。

## 進關卡 `GFCombatEnterNew`（2026-12-09 接進主流程，觀察期起算 12-09）
- 進不去就回主頁重進；唯二出口：`BackupMissionRunnung.png`（點到執行中那欄會跳「確定要取消這次行動嗎」）、`CombatMoniEnergyOut.png`。
- 融合演習：要等 `MoniCombine.png`、`MoniCombineIcon.png` 出現才點，頁面載入可超過 3 秒。
- `Limit`／`Gray` 仍走舊版 `GFCombatEnter`。

## 領任務獎勵進任務頁 `GFGetRewardPageNew`（2026-12-09 接進主流程，觀察期起算 12-09）
- 順序：回大廳 → 點工廠（收合左側部隊狀態）→ 看到 `FactoryPage.png` 才回大廳 → 點任務 → 看到 `GetRewardRunning/Finish.png`；沒到就回大廳重走。
- 舊版 `GFGetRewardPage` 保留；`GFGetReward` 4 個呼叫點已改新版。單跑 12-09 10:24 到任務頁（含點工廠約 69 秒）。
- 觀察：正式 log 不再出現 `Wait_GetRewardPage.png`。

## 灰域進關 `GFCombatEnterNew("Gray",0,0)`（2026-12-09 接進主流程，觀察期起算 12-09）
- 流程：戰役頁 → `MissionGray.png` → `MissionGrayIn.png` → 灰域地圖。
- 到頁判斷用 `MissionGrayMap.png`（地圖左下「當前…積分」的「當前」）。灰域地圖上沒有 `MissionStep.png`（點完觀察 202 秒都找不到），舊版因此一定判失敗。
- 載入畫面超過 14 秒：點完約 15 秒仍在載入、約 34 秒內看到地圖，所以 Gray 的等圖上限設 40 秒（看到就立刻往下）。
- 12-09 10:52 單跑成功（點完 33 秒到頁，之後 `GFTitle` 可正常回主頁）。`GFMissionGary` 兩個呼叫點已改走新版；`GFMissionGary` 本身要灰域出擊畫面才會進去，呼叫點尚未實跑。

## 單跑逾時中斷後的陷阱（2026-12-09）
- 推定成因：`TEST_TIMEOUT` 打斷在 `usePreviousSnap(true)` 之後，後續找圖一直看舊截圖（遊戲已關、`Desktop.png` 與實際畫面差異 0，`RunFlow fail: desktop` 仍一直重複）。`TestGuard.lua` 已在測試結束後補 `usePreviousSnap(false)`；逾時路徑尚未再跑到，下次遇到逾時看 `ExitGame end` 有沒有出現。
- `GFTitle` 不處理「戰役地圖」畫面：任務中途停腳本後再啟動會一直繞，點左上「任務選擇」(68,45) 可脫離。
- 踩雷：Jython 在 SikuliX 外層腳本裡 `time.strftime("%b")` 依 Windows 地區設定回「12月」，不是 `Dec`；要組 GF log 檔名（`GirlsFrontline_Dec_09.txt`）一律用固定英文月份清單。除錯方式：`runsikulix.cmd` 要在 PowerShell 用完整路徑呼叫，輸出寫檔（console 沒輸出）。

## 進情報中心（2026-12-09）
- 到達判斷用 `InfoRoomPageCheck.png`（標題）；「解析」(`GetRewardPageInfoMission.png`) 只在有任務時出現，不可單獨當到達依據。
- `GFGoInfoRoomNew` 不跳過，畫面凍結才重開；`GFIntoPageNew` 同樣以 `GFScreenFrozenNew` 判凍結。
- 預期行為：`CombatMoniFail`（體力 0）、`CombatEnterFail_0930`（床位不足）不是 bug。

## PosiRunError 取證（2026-12-10）
- `PosiRunError` 快照帶時間（`GirlsFrontlinePosiRunError_HHMM.png`，放 `0AutoLog\`）；白色任務失敗時以該圖比對 `MissionWhiteCheck01~06`。
