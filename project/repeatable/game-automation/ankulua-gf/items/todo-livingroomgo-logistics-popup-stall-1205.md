# LivingRoomGo 被後勤支援結算彈窗卡住（2026-12-05）

## 事實（第 31 輪 review，唯讀；證據 runtime/evidence/2026-12-05-logistics-popup-stall/）
- LivingRoomGo 12-05 03:03:42 開始；好友宿舍迴圈 03:05:50 起。電池只成功 1 次（04:53:07）；最後一次成功拜訪結束 05:24:46。
- 05:25～05:28:31 `GFTitle` 回主畫面；05:28:41 起 detail log 約每 39 秒只有 `WaitClickRandom: LivingRoomIconSchedule.png`；05:36 快照已是彈窗。
- 05:36 之後 `GFTitle Start` 0 次。08:43 畫面仍是同一彈窗；12-05 00:30:35 之後沒有 Round finish（到 08:43）。

## 卡住的機制（讀碼＋log＋截圖推得）
- `GFTitleScheduleOpen`（GirlsFrontline.lua:228-235）：左側圖示隔著半透明彈窗仍比對成立，所以不呼叫 `GFTitle` 就返回。
- `GFLivingRoomEnter`（GirlsFrontlineLivingRoom.lua:6-14）：點圖示沒有作用，`LivingRoomExit.png` 找不到，11 次後返回。
- 外層（LivingRoom.lua:59-86）內圈 12 次、外圈 tmp<25：外圈一次約 96 分。已跑約 8 次，推估剩約 27 小時（推估），之後還有 ClickGood 迴圈。

## 相關既有處理
- `MissionCompleteGoAgain.png` 圖樣就是「全體出征」（12-05 讀圖）。`GFHelpMode`（GirlsFrontline.lua:86、96-102）會點它再 `GFCancelSet(2)`；`GFTitle` 迴圈內會呼叫 `GFHelpMode`。卡住路徑沒走到這兩個。
- 與 done-gftitle-no-escape-for-unknown-dialog 不同：那是 `GFTitle` 空轉，這裡是沒呼叫 `GFTitle`。

## 未驗證
- `GFTitle` 在此畫面是否會因 `CombatIcon.png`（「戰鬥」字樣）隔著彈窗成立而不進迴圈。
- 彈窗 05:28～05:36 之間跳出的確切時間與觸發點。

## 構想（未實作）
- 在進宿舍路徑（點圖示後找不到 `LivingRoomExit.png`）加復原：直接呼叫既有的 `GFHelpMode()` 處理彈窗後重試（依據：game-fix 規則 10「逾時＝復原後再試」；沿用既有彈窗處理）。
- 動手走 `/game-fix ankulua-gf`；改 Lua 需使用者許可（AGENT.md 規則 11）。

## 2026-12-05 14:25 追加（唯讀）
- 主 log 在 09:36:46 之後沒有行，直到 14:08:54 `Script Load`（腳本重載；誰／什麼觸發未查），所以彈窗迴圈沒有自己解開的證據。
- 之後：14:12 GFTitleLoop10、14:20 ExitGame Start、14:23 ExitGameFail；`GFTitleAfterExit_1423` 全白（見 nox-white-screen item）。

## 2026-12-05 第32輪更正
- 彈窗停滯到 09:37 PC 電源關閉／睡眠為止（System log 1074）；結束原因是關機，不是腳本自己解開。05:28→09:37 約 4h9m。

## 2026-12-05 22:3x 修法與驗證（進行中）
- 新函式 `GFLivingRoomEnterNew`（state flow，`FlowFunction.lua`），`GFLivingRoomGo` 5 處已改呼叫；舊 `GFLivingRoomEnter` 保留。
- 離線樣板比對（SikuliX Finder，08:43／05:35 彈窗截圖）：`MissionCompleteGoAgain` 0.998／0.958；`LivingRoomIconSchedule` 0.968、`GFTitleScheduleOpenCheck` 0.997／0.994 在彈窗畫面上**同樣比得到**（門檻 0.85）。→ 步驟判斷必須排除彈窗，已在 `scheduleOpen` 的 check 加 `not exists("MissionCompleteGoAgain.png",0)`，彈窗時走 recover=`GFHelpMode`。
- 彈窗分支尚未 live 看到；之後由 agent 自己從 log 查（`RunFlow unknown stage` 後接 `CancelSet`／成功進宿舍），不需使用者回報。

## 2026-12-05 23:05 實跑結果（使用者問「電池跟點讚都沒點擊」）
- 第一次實跑（22:22–22:33）：電池／讚沒有任何新增。點進好友宿舍後約 13 秒內認不到 `LivingRoomVisitFriendNext`，內圈呼叫回自己宿舍，把剛進的好友宿舍退掉。
- 第二次（22:33–22:46）：重啟時停在好友 93GM 宿舍，`Back.png` 離線比對 0.825 < 0.85，GFTitle 退不出去，滿 25 輪 ExitGame 後恢復（共 17 分 20 秒）。
- ExitGame 後同一版本（22:51–23:03）：好友電池 10/10、點讚 13；畫面確認領到電池、點讚鈕變「留言」。1800 秒測試逾時中斷，點讚迴圈（到 20）與 LivingRoomGo 完成標記未跑到。
- 清晨正式排程（舊函式，Dec 05 03:06–04:52）有同樣「進好友宿舍→退回主畫面」循環，非本次改動引入。
- 未驗證：後勤彈窗分支、點讚迴圈、完成標記。

## 新發現（各自獨立 item：todo-friend-dorm-slow-load-kicked-out-1205、todo-friend-dorm-back-button-unmatched-1205）
1. 好友宿舍載入較慢時被當成「不在宿舍」退掉。
2. 好友宿舍背景較亮／暗時 `Back.png` 低於門檻，GFTitle 退不出。

## 第 34 輪（12-06 查到 09:22）
- 宿舍整段跑完（電池 10/10、讚 20/20、完成標記）；點讚迴圈與完成標記已在正式排程看到。
- 該段沒有遇到後勤彈窗（`MissionCompleteGoAgain` 只在 04:34:47，由 GFTitle 路徑點掉），彈窗分支仍未 live 看到。

## 2026-12-08 觀察期
- 本日宿舍段 3 次跑完，沒有停在後勤彈窗；彈窗分支仍未在正式排程看到。維持 open。
