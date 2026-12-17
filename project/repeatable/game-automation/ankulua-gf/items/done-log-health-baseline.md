# log 健康度基準盤點尚未做

**狀態**：待辦（open）
**發現日期**：2026-10-01

## 內容

本專案建立時只確認「log 有在寫」，**沒有**掃過任何 fail／error 型態。其他遊戲專案（gf2／nikke／pokecard）都有逐日 fail 追蹤；本專案沒有基準，無法判斷什麼算異常。

可用資源：
- log：`D:\...\Game\Ankulua\0AutoLog\GirlsFrontline_<Mon>_<DD>.txt`（主）＋ `Detail\` 同名（細）；新紀錄在最前
- 診斷截圖：`0AutoLog\GirlsFrontline*.png`（如 `GirlsFrontlineGFChange3Fail_1234.png`、`GirlsFrontlineGFMissionTeamInStartfail_1315.png`），`image\00*Fail.png`
- 工具：`work-script/game-log-query`（`-Project GirlsFrontline`；注意其 README 提到該專案檔名格式與其他不同）
- 內建失敗標記線索：`MissionNetworkError`、`GFMissionRunningClose`、`GFExitGame`、`Snapshot ... Fail`、`Runtime Error`（`GlobalErrorHandler` 僅 debug 路徑）、`TimeLimit`

待做：選定一段天數（建議近 7 天），統計各類 Fail／Reboot／Error 事件，產出基準，再決定哪些值得立專屬 todo。

**disposition**：open。

## 待使用者決定

- 要做嗎？範圍幾天？是否也要比照 GF2 建 `runtime/` 逐日追蹤檔？


## 2026-10-22 追加：非主流程 Fail 截圖計數（00:24–12:54）

### 事實
- `CombatMoniFailCombatMoni` 3（07:28、09:44、12:19）、`CombatMoniFailMoniCombine` 2（07:29、12:21）、`CombatEnterFail` 1（09:48:57）、`GFMoniQuickError` 1（09:49:13）、`GoInfoRoomFail` 2（02:42、12:48）、`LivingRoom Click Good Fail` 1（02:03）。皆未開截圖。
- 03:19–07:11 每約 29 分一次 `Script Start`（Wait ADpro & Arknights run check2），期間走日常流程。

### 不能說
- 不能說這些與 7/8 隊重新分配或 Team2 事件有關。

### 待裁示
- 是否抽看 CombatMoniFail／GoInfoRoomFail 截圖。

## 2026-10-23 追加（review 10-22 12:54 → 10-23 09:39）

**事實**
- 窗內 Script Load 2 次（10-22 13:09、18:22；`GirlsFrontline*.lua` 最後修改 10-22 01:00 `GirlsFrontlineChangeTeam.lua`，兩次載入時檔案沒變）。10-23 沒有 Load。
- 計數：CombatMoniFail 3、GoInfoRoomFail 1、CombatEnterFail 0、SelFail 0、`Run Fail` 0、LongClickFail 233（見白色 item）。
- 81n（10-23 08:13–09:30）5 輪完成，Result 序列 88、1、1、1、1（tmp 3、16、16、14、16）；`MissionRemainCheck` 的 Result 在 :260 是 OCR 數字（剩餘次數）或 88/89/90，Result 1 為 OCR 讀到「剩餘 1」，10-22 的 81n 是 88。Selection check（Team7Sel／Team8Sel）本窗沒有輸出：10-23 81n 用 Team9／Team10，Mission 52 本窗沒跑。
- 10-22 15:47 白色（Result 90→Team9→Team11）→ 16:21 結束；16:46 同；19:03 同（卡死，見白色 item）。

**不能說**
- Result 1 連續出現不能說是異常；未開 CombatMoniFail／GoInfoRoomFail 截圖。

**待裁示**
- 無。

## 2026-10-24 追加（review 10-23 09:39 → 10-24 01:42）

**事實**
- Script Load：10-23 13:41:32、20:38、20:41（Lua 最後修改仍為 10-22 01:00／10-20／10-18）。
- 10-23 21:44–23:47 Mission 52 ×6，MissionRemainCheck 皆 Result 88；21:46:05 `PosiRunError.png`（已開）為 52 關地圖畫面「開始作戰」，回合 00，有 `PosiRunError` 後重啟。
- 10-24 00:11:49 `CombatEnterFail`／00:12:04 `GFMoniQuickError`；`CombatEnterFail.png`（已開）為戰鬥選單（經驗特訓頁）。
- 10-23 22:31–22:51 排程器停滯警告（Ankulua／Nikke／PokeCard 同時）；22:53:49 Stop-GameScripts 殺 9 個程序；10-24 01:42:06 Stop-GameScripts（killed 0）。
- 81n 10-24：01:18 完成 1/5，01:22 GFChange3Fail → Reset，01:33:58 `Fight error, force end`（Result 89）；01:40:56 ExitGame 結束。
- 52 流程的 Team7Sel／Team8Sel 分數自 10-23 21:53 起的 run 才有，尚未逐筆擷取。

**不能說**
- 不能說 21:46 PosiRunError、00:11 CombatEnterFail 與凍結警告、白畫面是同一原因。

**待裁示**
- 無。
## 2026-10-24 追加（review 10-24 01:42 → 10:56，第八輪）

**事實**
- 81n 10-24：01:18 1/5 → 02:01 2/5 → 02:37 3/5 → 02:48 4/5 → 02:59:51 `MissionAutoCount81n=5`（`AutoMissionGo, Use Time: 114min 25sec`），接 GunRestoreGo。
- 03:45:53、03:47:09、03:48:24、03:49:36 `LivingRoom Click Good Fail` ×4（03:40–03:43 同一輪 `Click Good` 5→9 成功）。
- 04:30:30 `GetRewardDailyCheck`、04:33:05／07:35:56／09:55:59 `TakeBackSangvisFerri` snapshot；`CombatMoniFail` 04:07、07:19、09:43，`CombatMoniFailMoniCombine` 07:20、09:45；`GunPowerupError` 08:01；`GoInfoRoomFail` 09:53。
- Mission 52 ×6：07:38–09:23，`MissionRemainCheck` 皆 Result 88；Mission 66 自 09:58（今日 0/4）起，10:06 1/4、10:16 2/4，10:21 起第 3 次進場。
- 04:36:47 `TimeLimit Wait 30 min`，05:05–07:01 主 log 每 29 分鐘一組 `Script Start`／`TimeLimit Wait`。
- Script Load 本窗 0 次。

**不能說**
- 不能說 `LivingRoom Click Good Fail` 與 `CombatMoniFail` 同因；沒有開對應截圖（本窗只有 `GetRewardDailyCheck.png`、`TakeBackSangvisFerri.png`、`MissionRunning.png` 在 0AutoLog，尚未打開）。

**待裁示**
- 無。
## 2026-10-25 追加（review 10-24 10:56 → 10-25 11:08，第九輪）

**事實**
- 10-24 10:56 後：10:59 ExitGame、11:01 `Script Start`、11:14 `CombatMoniFailMoniCombine`、白色 11:26 起三次（見白色 item）、14:30 `Round finish` 後 14:34 `Script Start`、14:38 ExitGame、14:47 白色，15:00:46 起進入空轉迴圈。
- 15:00 之後沒有 Script Load／Script Start；10-24 Detail 30831 行（其中迴圈約 3471×5 行）。
- 排程器 10-24：20:50／20:51 兩次 Stop-GameScripts killed 6；10-25 00:01:42 orphan lock + untracked java.exe 警告；Ankulua 5 分鐘觸發 10-24 共 115 次、10-25 至 11:06 共 45 次。
- 10-25 Detail 檔起於 10:09:18（非 00:00），與前日檔起於 00:00:07 不同；未查原因。

**不能說**
- 不能說 Detail 10-25 起點偏晚是 log 被截斷或輪替，未查證。

**待裁示**
- 無。
## 2026-10-26 追加（review 10-25 11:08 → 10-26 16:38，第十輪）

- 本窗主 log 的 Script Start／Round finish：10-25 16:25（305 分）、19:20（170 分）、22:17（173 分）；23:18 腳本重載（見 [todo-white-script-reload-1025-2314](done-white-script-reload-1025-2314.md)）；10-26 07:45（505 分）、09:44（114 分）、12:11（146 分）、13:47（92 分）、14:40（50 分）。
- 81n：10-25 ×5（14:41–16:23）、10-26 ×5（08:33–09:38）；Mission 52：10-25 ×6（17:00–19:16）、10-26 ×6（10:10–12:06）；Mission 66：10-25 ×3（20:04–21:51 起）、10-26 ×4（12:51–13:42）。
- `GFChange3Fail` 10-25 15:30、16:06；10-26 09:01（皆接 `Change Team Reset`）。`Fight error, force end` 10-25 18:28、10-26 10:19；`Mission not start, force end` 10-26 03:33、10:46。
- `LivingRoom Click Good Fail` 10-25 ×7（13:30–13:37）、10-26 ×4（07:27–07:31）；`GunPowerupError` 10-26 13:19；`GFTitleScheduleOpenFail` 10-25 16:54、23:45，10-26 14:06；`CombatMoniFail*` 每輪 1–2。
- 以上為計數，成因皆未查。
## 2026-12-05 補記：12-04 全日 Fail／Alert 次數（只數次數，沒開截圖、沒查原因）
來源 `0AutoLog\GirlsFrontline_Dec_04.txt`（00:00 抓）。
- ExitGameFail 30（最後 07:07）；GFTitleGFExitGame_HHMM 快照集中在 00:04–07:20
- TakeBackSangvisFerri 12（23:55）、TakeBackSangvisFerriFail 2（18:13）
- GFTitleScheduleOpenFail 9（23:30）、PosiRunError 8（23:23）、GFMissionLongClickFail 6（15:28）
- GFMoniSkillBookCheck 3（22:19，之前的 item 都沒記過）
- CombatMoniFailCombatMoni 3、CombatMoniFailMoniCombine 3、LivingRoom Click Good Fail 3、CombatEnterFail 2、GoInfoRoomFail 2
- 各 1：CombatPageFail:FactoryPageCheck、MissionAutoGo Run Fail、TeamClickFail、GFMissionTeamInStartfail、GetRewardDailyCheck
- 21:54:16 `TestRun error` 是測試管道實測造成的，不算正式流程。

## 2026-12-05 更正上一節
- `TakeBackSangvisFerri`（`GirlsFrontlineInfoRoom.lua:264-265`，找到收歸商店圖時存的成功路徑截圖）、`GFMoniSkillBookCheck`（`GirlsFrontlineMoni.lua:9-10`，三種票券圖都找到時）、`GetRewardDailyCheck`（`GirlsFrontlineInfoRoom.lua:184`，檢查每日獎勵前固定存）是例行診斷截圖，**不是失敗**。log 寫 `Snapshot Alert:` 只代表 `Snapshot` 第二個參數為 true（`GeneralFunction.lua:167-176`：決定存檔位置與字樣）。上一節把它們列在 Fail／Alert 次數裡是我誤列。
- 真正的失敗另開 item：gftitle-schedule-open-fail、goinforoom-fail、combatmoni-quick-fail、combatenter-fail、takeback-sangvisferri-fail、livingroom-clickgood-fail（檔名 `todo-<名稱>-1204.md`）。

## 2026-12-05 第 31 輪（12-04 08:23 → 12-05 08:40，只數次數、未查因）
- PosiRunError 9（17:15、17:50、18:27、19:20、20:00、21:23、22:41、23:23、00:10；GirlsFrontlineMission.lua:459-759 的中止出口）
- GFTitleScheduleOpenFail 9、CombatMoniFail 6、LivingRoomDataRoomNotMade 5（InfoRoom.lua:252）、GoInfoRoomFail 3、TakeBackSangvisFerriFail 2、CombatEnterFail 2、GFMoniQuickError 2
- 各 1：NoGunSell（Factory.lua:395，17:04）、GunPowerupError（Factory.lua:431，15:59）、CombatPageFail:FactoryPageCheck（22:10）、MissionAutoGo Run Fail break（20:34）
- 15:29～15:31 TeamClickFail→TeamInTimeout→TeamInStartTimeout→TeamInStartfail
- ExitGame Start 20、ExitGameFail 0

- 第32輪（12-05 08:43→14:33）：Round finish 0；ExitGame Start 1、ExitGameFail 1；外層 log 10:59 後到 14:08 無「Clicking Ankulua start button」。

- 第33輪（12-05 14:33→21:23）：Round finish 0；自 14:12 累計 ExitGame Start 30、ExitGameFail 30、全白快照 61。

## 第 34 輪（12-05 23:05 → 12-06 09:22，只數次數）
- Round finish 1 個（04:06，301min 45sec）；無超過 10 分鐘的停滯（05:30→07:26 的 4 次 `Wait 30 min` 是 TimeLimit 設計）；09:22 仍在跑。
- ExitGame Start 6、PosiRunError 2（01:23、08:25）、GoInfoRoomFail 2（23:59、05:11）、CombatMoniFail 3（23:39、23:41、08:07）、CombatEnterFail 1（04:27）、GFMoniQuickError 1（04:28）、NoMissionRunning 多次。
- 外層 `Ankulua_2026-12-05_Log.txt`：`am start` 2 次（22:01:21、22:07:01，都在當晚改外層的實測時段）；12-06 沒有任何復原訊息（沒有誤觸發）。

## 2026-12-08 基準（近 7 天，唯讀統計主 log 的行數；12-08 到約 14:55 且含我的單跑）
| 標記 | 12-02 | 12-03 | 12-04 | 12-05 | 12-06 | 12-07 | 12-08 |
|---|---|---|---|---|---|---|---|
| ExitGame Start | 2 | 25 | 51 | 37 | 42 | 34 | 33 |
| ExitGameFail | 0 | 2 | 30 | 30 | 1 | 5 | 0 |
| GFTitleScheduleOpenFail | 0 | 6 | 9 | 0 | 6 | 0 | 25 |
| CombatPageFail | 0 | 5 | 1 | 0 | 11 | 0 | 5 |
| PosiRunError | 0 | 9 | 8 | 1 | 10 | 0 | 0 |
| LivingRoom Click Good Fail | 8 | 43 | 3 | 0 | 7 | 29 | 8 |
| CombatMoniFail | 0 | 6 | 6 | 2 | 6 | 0 | 2 |
| CombatEnterFail | 2 | 1 | 2 | 0 | 1 | 0 | 4 |
| GoInfoRoomFail | 2 | 3 | 2 | 2 | 3 | 1 | 1 |
| TakeBackSangvisFerriFail | 0 | 3 | 2 | 0 | 0 | 0 | 1 |
| GFChange3Fail | 4 | 1 | 0 | 0 | 0 | 0 | 0 |
| GFMissionTeamInStartfail | 3 | 0 | 1 | 0 | 0 | 0 | 0 |
| Runtime Error | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
- 基準已做（7 天），原「待使用者決定：要做嗎／幾天」不需再問；之後逐日追蹤由 log review 承擔。結案：本項完成。
