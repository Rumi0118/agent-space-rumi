# 停在好友宿舍時 GFTitle 退不出（Back.png 低於門檻）
- 症狀：畫面在好友 93GM 宿舍，GFTitle 滿 25 輪才 ExitGame 恢復（2026-12-05 22:33–22:51）。
- 證據：離線比對 `Back.png` 0.825（門檻 0.85）；同畫面 `LivingRoomVisitFriendNext` 0.999、`LivingRoomVisitClickGood` 1.000，可當「人在好友宿舍」的判斷依據。
- 觸發情境：重啟腳本時遊戲停在好友宿舍。

## 2026-12-08
- 單跑第 3 次：人在好友宿舍時 `GFTitle` 11:03:40→11:07:30（7 輪）退不出，重現成功。
- 宿舍流程結尾已加 `GFLivingRoomLeaveNew()`（點左上返回鈕座標），11:44:11 實測成功。
- 未覆蓋：腳本重啟時停在好友宿舍（在 `GFTitle` 內）。本輪續做。
- `GFTitle` 迴圈內加 `GFLivingRoomLeaveNew(0)`（`GFHelpMode()` 之前）。13:5x 單跑：人在好友宿舍直接呼叫 `GFTitle`，13:52:08、13:52:29 兩次 `LivingRoom Leave` 後回主畫面，共 68 秒（11:03 那次 3 分 50 秒仍退不出）。
- 待正式流程觀察。
