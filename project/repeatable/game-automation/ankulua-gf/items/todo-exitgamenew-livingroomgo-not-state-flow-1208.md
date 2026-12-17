# GFExitGameNew、GFLivingRoomGo 沒做成 state flow（2026-12-08 使用者詢問後查出，agent 漏做）

使用者：「先把問題記錄到 item／等下一輪 game-fix 再來處理」。本次只記錄，沒有改程式。

## 事實（查現役 .lua）
- `GFExitGameNew`（`GirlsFrontline/GirlsFrontline.lua:36`，12-06 新增、已接進主流程）：仍是 `while` 迴圈加次數判斷。
- `GFLivingRoomGo`（`GirlsFrontlineLivingRoom.lua`）：12-06 只把部分段落換成呼叫 state flow 新函式，主函式本身沒轉。
- 已轉的：`GFEquipPowerupNew`、`GFGetShareDNew`、`GFLivingRoomEnterNew`／`VisitFriendNew`／`OpenVisitPanelNew`。
- `GFExitGameNew` 超過 3 次就 `break`，沒回到桌面也往下走（沿用舊 `GFExitGame` 寫法）。

## 下一輪 /game-fix 要做
1. `GFExitGameNew` 轉 state flow（`FlowFunction.lua` 的 `RunFlow`）：關 App → 回桌面 → 確認桌面；截圖全白才結束腳本。
2. 同時對照規則 10、19 處理超過 3 次 `break` 的出口。
3. `GFLivingRoomGo` 轉 state flow。
4. 單跑要先處理 `done-testrun-residue-resynced-stubs-production-1207.md`（測試掛鉤會污染正式流程）。

相關：game-fix `items/todo-fix-plan-omitted-state-flow-rule18-20261206.md`（流程機制）。

## 轉換時一併對照
- 「全白才結束腳本」之後外層沒有自己恢復：`todo-script-exit-white-ankulua-blank-not-restarted-1207.md`。這個出口要和規則 10、19 一起看。

## 2026-12-08 處理中
- 已新增 `GFExitGameStateNew`（running→desktop；全白才 scriptExit；無放棄出口）與 `GFLivingRoomGoNew`（start→ownBattery→gunHeart→friendBattery→clickGood）。
- 兩者尚未接線、尚未單跑。按讚迴圈沒載入成功仍會算一次房間，需單跑時看畫面找「房間已載入」的依據後再改。
- `GFExitGameStateNew`：10:3x 單跑回到桌面（55 秒），已接線全部呼叫點；舊 `GFExitGameNew` 觀察期保留。
- `GFLivingRoomGoNew` 第 2、3 輪單跑：自己電池、人形愛心、好友電池（走 3 間）都走完；按讚迴圈兩次都因次數已滿未走到，另跑聚焦測試。

## 2026-12-08 11:34–11:45 最後版本單跑成功，已接進主流程
- 單跑第 6 次（含 `GFLivingRoomLeaveNew`）：按讚 26 → 11:44:11 `LivingRoom Leave` → `LivingRoomGo end`（05min48sec）→ `TestRun End: success`。按讚結束到宿舍流程結束 43 秒。
- `GirlsFrontline.lua` 三個呼叫點改成 `GFLivingRoomGoNew(20)`；舊 `GFLivingRoomGo` 保留。11:51 起正式腳本用新版。
- 晉升觀察（規則 11）：5 個排程日看 `LivingRoomGo end`。
