# 自律作戰 Auto 74 無法啟動，每輪 BackupMissionGo 重試 4 次（2026-10-18 觀察）

## 事實（10-18 主 log／Detail／截圖）
- 每輪 `BackupMissionGo Start` 之後，`Mission Enter: Auto: 74 ,diff: 3` 出現 4 次（間隔約 20 秒，對應 `GFCombatMissionAuto` 的 `tmp>3` 重試），然後 `GFTitle`／`CancelSet`／`BackToTitle`。10-18 從 00:40 起每輪都有（00:40、04:26、10:31、12:51、13:19、14:30、14:40、15:02、15:37、15:47、16:07、16:43…），早於今日隊伍調整與腳本重載（12:34），不是調整造成。
- 16:44 該輪：`Team :1~6 Running Disable`（TeamScheduleCheck 比對分數 0.999）；16:44:35 起進 Auto 74 → 16:44:52~16:46:37 兩次走 CombatIcon→CombatMission→MissionCombatN→Mission07→Mission0004→MissionNight2 → 16:47 回 GFTitle，約 3.5 分鐘主 log 無輸出，Detail 有持續動作，**腳本沒有卡死**。
- 截圖 `Detail\GirlsFrontlineCannotStartAutoCombatChooseTeam.png`（16:10:38）：A-4「黑箱」作戰設置頁，「自律作戰」按鈕為灰色（不可按），「普通作戰」可按；左下顯示隊伍 1。
- 該 snapshot 只剩一張（會被覆寫），只能代表 16:10 那次。

## 未知
- 為何自律作戰按鈕灰（單看這張圖無法判定原因；可能與所有隊伍都在執行任務有關，未證實）。
- 為何預期的自律夜戰（`AutoBackupMissionGoTeam1/2`＝5/6，15:16 改）沒有進行；調整前（7/8）同樣的現象。
- 這個重試迴圈每輪耗約 3~4 分鐘，累計影響未算。
- 與 `done-team-reassignment-1018.md`（隊伍編號調整）為不同症狀，分開記錄。

## 更正（使用者 16:5x 告知）
- 「自律作戰」按鈕灰色＝**自律作戰已經在跑**，不是異常。`Team 5/6 Running Disable`（及 1~6 全 Running）符合預期。前述「無法啟動」「為何按鈕灰」的措辭作廢。
- 剩下的事實：已在跑時，`GFCombatMissionAuto`（Mission.lua:169~196）仍走完 `GFCombatEnter("Auto",74,3)` → `ExistClickRandom("AutoCombat.png")` 失敗 → `exists("AutoCombatRunning.png")` 也沒命中（該判斷原意是偵測「已在跑」並 break；16:10 的截圖是灰色按鈕的作戰設置頁，顯然該樣板對不到這個畫面，**樣板是否對不到未實際比對，僅由 log 推論**）→ `Snapshot("CannotStartAutoCombat")` → `tmp` 到 4 次才放棄，再 `Snapshot("CannotStartAutoCombatChooseTeam")`。
- 效果：每輪 BackupMissionGo 在自律已在跑時白跑約 3~4 分鐘。是浪費時間的重試，不是故障。
- 待使用者決定：是否要處理（例如把灰按鈕畫面視為「已在跑」直接結束）；未動手。


## 2026-10-18 晚追加：過濾未生效的 log 證據（10-19 review）
- Detail log 的 `AutoBackupMissionGoTeam1/2` 只在 12:34:33~34 讀過一次（7／8）；之後 14:38、15:45、17:03、18:36、20:09、22:08 的 `Script Start` 都沒有再出現 `DataFile read`（那是主迴圈起點，不是重新載入）。故執行中的腳本記憶體仍是 7／8，與檔案內容（5／6，15:15 改）不一致。
- `AutoBackupMission Running Disable` 最後一筆 11:43:36；之後 0 筆。15:38 起每輪 BackupMissionGo 偵測到 Team 1~6（後來 2、4 先結束，只剩 1、3、5、6）都在 Running，但仍進入 Auto 74。
- 每輪 Auto 74 重試耗時（`Team :N Running Disable` 最後一行 → `CannotStartAutoCombatChooseTeam`）：15:38:20→15:41:12（約 3 分）、16:44:30→16:56:53（約 12 分，含 CombatEnterFail）、17:21:02→17:24:16、18:24:05→18:33:38（約 9.5 分）、18:40→18:43、19:01→19:04、20:14→20:17、21:46→22:01（約 15 分）、22:38→22:50（約 12 分）。今天 `CannotStartAutoCombatChooseTeam` 快照共 21 張。
- 事實：以上是「檔案已改、腳本未重載」的現象；是否重載後過濾就會生效，尚未驗證。

## 2026-12-08：另一種成因——戰鬥頁任務清單一直沒載入
- 09:19／09:29／09:38／09:48 各一次 `CombatEnterFail` → `CannotStartAutoCombat`，09:48:34 `CannotStartAutoCombatChooseTeam`。每次之前都是 `Wait_Mission07.png`、`Wait_Mission0004.png` 逾時，約 10 分鐘一次。
- 畫面（`runtime/evidence/2026-12-08-mission-list-not-loading/combat-page-empty-0957.png`，與 09:48 快照相同）：戰鬥頁 EP.14 夜戰標題在，下方任務清單沒有出現；09:56～09:57 `GFTitle` 按 `Back.png` 沒有反應。**不是**灰色按鈕（已在跑）那一種。
- 程式路徑：`GFCombatEnter`（Mission.lua:40 起）的 `GFIntoPage("CombatIcon.png","CombatMission.png")` 在這個壞畫面上會直接通過（左側「作戰任務」分頁看得到），不會走到 `GFTitle` 的重啟；`tmp>5` 後 `CombatEnterFail` 放棄（沒有復原），`GFCombatMissionAuto` 再重試 4 次，同一個壞畫面約花 40 分鐘，最後才由 `GFTitle` 第 25 輪重啟。
- 修法方向（規則 10／18）：進關卡時以「任務清單有出現」當確認；沒出現就回主頁重進，回不了主頁（返回鍵無反應）就重開遊戲後重試，不放棄跳過。清單為何載不出來：未知。

### 2026-12-08 處理中
- `GirlsFrontlineMission.lua` 新增 `GFCombatEnterAutoNew(MissionNum,MissionDiff)`（state flow：戰鬥頁→作戰設置頁；沒進到設置頁就 `GFTitle()` 後重進，不放棄；失敗截圖 `CombatEnterFail_時間`）。
- 尚未接進 `GFCombatMissionAuto`；待單跑通過後接線（只換 Auto 路徑，其他任務型別仍用 `GFCombatEnter`）。
- 灰色「自律作戰」按鈕（已在跑）那一種：不在本次改動範圍內，仍待處理。

## 2026-12-08 單跑（`GFCombatEnterAutoNew`）
- 10:3x 到達作戰設置（A-4 黑箱，已執行 605），155 秒；畫面為灰階，「自律作戰」鈕看似灰色，是否停用未確認。已接線 `GFCombatMissionAuto`。
- 同輪 `GFMissionPage` 等 `Mission07.png` 沒中（清單停在 EP.A，EP.07 被表頭遮住），多花約 2 分鐘（10:33:39→10:35:54）；`Wait_Mission07` 12-07 為 0 次、12-08 為 25 次。

## 2026-12-08 12:5x 現況查核（灰色按鈕那一種）
- 12-07：`Mission Enter: Auto` 3 次、`CannotStartAutoCombat` 0 次。12-08 的 5 次全是 09:19～09:48 任務清單沒載入。灰色按鈕重試目前沒有發生，不改碼、不需裁示；再出現時依本項處理。
