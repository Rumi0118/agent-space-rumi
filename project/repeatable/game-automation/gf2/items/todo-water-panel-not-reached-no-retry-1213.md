# 澆水走不到面板時沒重試就往下做（2026-12-13）

- 事實：12-13 13:03 單跑，遊戲畫面凍住，`WaterNew5_Result ok=False`，之後直接進下一步，沒有重試。
- 修（12-13）：`LivingRoomWater` 外層改為沒成功就 `BackTitle`→`LivingRoomEnter` 重試，累計 15 分鐘重開遠端機。
- 待驗：成功路徑單跑；失敗分支只能等自然發生（log `Water not done, retry`）。

觀察檢查：起算=2026-12-13 天數=5 事件=WaterNew5_Result

## 2026-12-17 live 事件（/game-log-review gf2）
- 12-17 06:51:36 `OpenPanel` 在 `unknown after recover, start from step 0` 後 06:53:03 `OpenPanel fail`，`WaterNew5_Result ok=False`、`Water not done, retry`（12-13 修的重試分支第一次自然出現）。
- 重試走 `BackTitle`：06:53:10～07:07:42 連續 21 次 `detect RemoteList`／`OpenRemote already open`，BackTitle 一直沒回到首頁；07:08:49 累計滿 15 分鐘 → `EnterGame RebootRemote`，07:13:52 `BackTitle_WhileForceBreak_Reboot`，07:14:53 重進遊戲，07:19:59 `ok=True`。
- 結果：重試分支有觸發、最後靠重開遠端機才成功，沒有靠 BackTitle 救回；本輪多花約 26 分。尚未查 06:53 當時畫面停在哪（log 無畫面），下次 `/game-fix` 要抓：`OpenPanel` 失敗時存畫面，並查 BackTitle 為何 15 分都找不到首頁。
- 不能說：重試機制已有效（本次是 15 分上限的重開救的）。
