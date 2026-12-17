# 宿舍點讚迴圈：參觀面板已開著卻被當成迷路退回標題

**狀態**：待辦（open）
**發現**：2026-12-06 第 34 輪 log review（唯讀）

## 事實
- 03:52 `LivingRoomTitle` 快照：參觀面板已打開（「我的訪客」分頁，「隨機參觀」看得到）。
- 程式 `GirlsFrontlineLivingRoom.lua:108-110`：只認 `LivingRoomVisit.png`／`LivingRoomVisit2.png`，認不到就 `GFLivingRoomEnterNew()` → 復原路徑退回標題，約 2.7 分鐘。本段 1 次。

## 修法構想（未做）
- 迴圈內先看 `LivingRoomVisitRandom.png`：已看得到就直接按，不做復原。

## 2026-12-06 game-fix --all 處理（已接進主流程，觀察中）
- 新函式 `GFLivingRoomOpenVisitPanelNew`（state flow：inRoom→panel；面板已開就直接用，認不得先等載入才退標題）取代 `GFLivingRoomGo` 點讚迴圈開頭的「找不到 Visit 就 GFLivingRoomEnterNew」。
- live 證據：面板已開 0s 通過；接線後最終版單跑（Runtime=3，12:26–12:34）：Click Good 1、2、3 完成、`LivingRoomGo end` 8min01sec、ok=true；中間 1 次 `Click Good Fail` 下一圈即恢復。
- 觀察期同 friend-dorm-slow-load（5 個排程日，確認 `LivingRoomTitle` 快照不再出現）。
## 2026-12-08 觀察期
- 本日 `LivingRoomGo end` 3 次。觀察期未滿，維持 open。
