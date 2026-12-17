# 資料室已在生產卻記 `LivingRoomDataRoomNotMade`，該步花 10 分鐘

**狀態**：待辦（open）
**發現**：2026-12-06 第 34 輪 log review（唯讀）

## 事實
- 08:18 `LivingRoomDataRoomNotMade` 快照：作戰報告 X34 已在生產中（剩 00:57:53）。
- 該步用時 10 分 10 秒；正常約 1.7～1.9 分鐘（00:05、05:19）。12-04 有 5 次同名快照（當時未看畫面）。
- 程式：`GirlsFrontlineInfoRoom.lua:229-249`：找不到 `LivingRoomDataMade.png` 就存快照並照樣記完成。
- 10 分鐘花在哪一步：尚未查。

## 2026-12-06 game-fix --all 查證結果（結案）
- 10 分鐘＝計時假象：資料室實際作業 08:16:49→08:18:59 ＝ 2 分 10 秒（與正常 1.7～1.9 分相近）。`LogElapsed("LivingRoom Data Made", TimeStart)` 的 `TimeStart` 自 08:08:49（GetReward Start）起算，中間 GetShareD 後的 ExitGame＋BackToTitle（08:11→08:16:33，4 分 13 秒，`GFTitleLoop10`）與前面的「Need Wait」跳過步驟都沒重設 TimeStart，被併入。
- `LivingRoomDataRoomNotMade`：資料室已在生產（剩 00:57:53）時沒有 Made 按鈕，快照＋照記完成是預期行為，不是失敗。
- 真正耗時的是 GetShareD 後 BackToTitle 4m13s，歸 GetShareD 項目（InfoRoom.lua:86-94）處理。
- 結案，無程式變更。