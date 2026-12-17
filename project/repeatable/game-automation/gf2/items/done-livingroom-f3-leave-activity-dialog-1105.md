# F3 流程被「是否離開活動層？」對話框擋住（11-05 記錄）

## 事實
- `LivingRoom()` 在 `Water end` 之後按 F3、等 5 秒，接著 `wait` 點 `1767585456836.png`（羅盤星形圖示）與 `1767585524934.png`（「<」返回箭頭）。這兩張在 11-04 08:34:03／08:34:33、21:40:58／21:41:29，11-05 06:35:38／06:36:09 全部 wait-Failed，每輪都出現（3 輪 6 次）。
- 失敗截圖（`evidence-reward-1105/063538_1767585456836.p.png`、`063609_1767585524934.p.png`，相隔 30 秒、畫面相同）：整個畫面是「提示：是否離開活動層？」＋取消／確認，背後是首頁走廊，F3 面板沒開。
- 之後 `Break room end` 照樣在 06:36:16 出現，流程沒卡死（本輪該段約 54 秒）。
- 對照：10-31～11-03 主 log 沒有這兩張圖的 Failed。出現於 11-04 起，11-03 傍晚改過澆水段（領獎勵後多按兩次 ESC）；是否為成因**沒有證據**。

## 不能說
- 不能說是 ESC 造成對話框：沒有「Water end」前後的截圖，也不知道 11-03 21:51 那輪之後是否有同樣畫面。
- 不能說 F3 動作本身被取消；不知道對話框是誰彈出的、後來被誰關掉。

## 待裁示
- 先在 `Water end` 與按 F3 之間補 `#DBG` 截圖，確認對話框何時出現。
- 候選修法：LivingRoom 澆水段結束後狀態導向——看到此對話框就按「取消」（留在原頁）再繼續；不得把 wait 改成 exist（AGENT 規則 8）。
## 2026-11-08 追加（11-07 夜 23:18 正式輪，`/game-log-review GF2`）

### 事實
- 同兩張樣板再次 wait-Failed：23:33:27 `1767585456836.png`、23:33:58 `1767585524934.png`（log 第 57–58 行），之後 `Break room end` 23:34:17 照樣出現。前一行是 `Water end` 23:33:11。
- 這輪 `Water end` 前的水段：23:32:27 `Reward claimed`（有領到種植獎勵）→ 23:33:08 `Invite pick screen not open` → `WaterNew2_Result ok=True already=True`。
- 開兩張失敗截圖（`233327_…p.png`、`233358_…p.png`，已存 `items/evidence/2026-11-07_233327_1767585456836_corridor-no-dialog.png`）：兩張都是首頁走廊（角色背對鏡頭、F1~F7 圖示列、左下 Tab/B），**沒有**「是否離開活動層？」對話框，**F3 面板也沒開**。兩張相隔 30 秒，畫面幾乎沒變（只有角色站姿與左側海報輪播）。
- 與 11-05 的差別：11-05 同兩張樣板失敗時，畫面是「是否離開活動層？」對話框；這次沒有對話框、只是走廊。同一組樣板、兩種不同畫面，都是 F3 沒開。

### 不能說
- 不能說 11-05 的對話框成因與這次相同；這次畫面上沒有對話框，不知道 F3 為何沒開（按鍵沒送到、被吞、或面板開了又關，都沒有證據）。
- 不能說跟 `Reward claimed` 後的 ESC 次數有關；沒有 `Water end` 與按 F3 之間的截圖。
- 不能說影響到休息室好感度：`Break room end` 有印，但這段 15 分鐘 `while` 前後沒有畫面證據顯示好感度有被收。

### 待裁示
- 是否在 `type(Key.F3)`＋`sleep(5)` 之後，只在失敗時留一張 `CapturePic`（與 `#DBG` 規定一致，不新增動作），確認 F3 後到底是什麼畫面；這個問題仍是「F3 沒開」，並且 11-04、11-05、11-07 三天都出現。
- 候選修法（尚未動手）：F3 後用 `exists` 看 F3 面板樣板，沒開就再按一次 F3；不得把 wait 改成 exist（AGENT 規則 8）。需使用者裁示後走 `/game-fix`。

### 裁示結果（2026-11-08）
- 使用者選「只在失敗時多拍一張」：不改流程，只在 `type(Key.F3)`＋`sleep(5)` 後兩個 wait 點不到時留一張 `CapturePic`，看 F3 後停在哪。`待裁示` 已裁示。
- 下一步：defer 到 `/game-fix`（先快照、單跑，過 checklist）；尚未動手。

### game-fix 結果（2026-11-08）
- 改動（保留，非暫時碼）：`LivingRoom()` 在 `type(Key.F3); sleep(5)` 後加 `if not exists("1767585456836.png", 0): common.CapturePic(...+"_LivingRoomF3NotOpen")`；只存證，不新增動作。保留理由：F3 沒開三天出現、現有失敗截圖是 wait 10 秒之後才拍，看不到 F3 剛按完的畫面。
- 單跑**未涵蓋**這段（不在 `GetReward` 路徑）；語法由單跑載入整支 .py 成功（exit 0、流程正常）。要等正式排程輪出現 `_LivingRoomF3NotOpen` 截圖才有證據；若 F3 正常打開則不會產生任何新截圖。

## 2026-11-11 追加（`/game-log-review GF2`，11-11 06:01 輪）：第三種畫面——F3 沒開時還停在植物頁
### 事實
- 同兩張樣板 wait-Failed：06:13:33 `1767585456836.png`、06:14:05 `1767585524934.png`；`Water end` 06:13:15 → `Break room end` 06:14:36。這次 11-08 加的永久 `CapturePic` 有拍到：`061321_LivingRoomF3Not.png`（證據 `evidence/2026-11-11_061321_LivingRoomF3NotOpen_plant-page.png`，已開圖）。
- 畫面＝**仍在栽培（植物）頁**：左上有 `<`／`i`、右側紫陽花資訊（盛放值 76）、澆灌 0/1、施肥 0/1、右下「邀請人形」鈕。不是 11-05 的「是否離開活動層」對話框，也不是 11-07 的走廊。兩張 wait-Failed 截圖（06:13:33、06:14:05）畫面相同。
- 時序：`Invite pick screen still open`（見 [[todo-livingroom-water-tab-template-1101]] 11-11 追加）→ `Water end` → F3 → 仍在植物頁。
### 不能說
- 不能說 F3 沒開是因為邀請的選人畫面沒關：沒有 06:12:49~06:13:12 之間的截圖，不知道 pick 畫面何時消失、`_Pour` 之後有沒有退出植物頁。
- 不能說 11-04、11-05、11-07 與 11-11 同因：四次畫面分別是對話框、走廊、走廊、植物頁。
### 待裁示
- 與邀請確認鈕樣板修好後再看：先處理 [[todo-livingroom-water-tab-template-1101]] 的 `1793600000005`，下一輪 `_LivingRoomF3NotOpen` 是否仍出現再決定；本 item 沿用 11-08 的裁示（只留存證，不改流程）。


## 2026-11-21 /game-fix --all 本輪記錄（只讀 log，未改程式；來源：NAS GF2_2026-11-20、本機 GF2_2026-11-21）
- 事實：11-20／11-21 四輪 log 無 `Failed`／離開活動層相關失敗行；無再現。


## 2026-12-05 /game-fix：F3 面板沒開接在澆水驗證失敗後面
- 事實：11-28 19:34、12-02 08:52 兩張 `_LivingRoomF3Not` 截圖（已開圖）都仍停在植物栽培頁（澆灌 1/1、邀請鎖定），與 11-11 同畫面。11-19、11-28、12-02 的 log 同一段有 `Water verify failed try 5`。
- 判斷：`LivingRoomWaterNew4` 結尾只按一次 ESC，沒確認離開植物頁。
- 處理：尚未接線的 `LivingRoomWaterNew5` 結尾改成 ESC 後確認植物頁元素消失（重試），仍在則拍 `_WaterStillOnPlantPage`、記 `Water still on plant page after ESC`。語法檢查通過，**尚未實跑**。


## 2026-12-07 /game-fix --all gf2：已由 LivingRoomWaterNew5 接進主流程承接（觀察中，不稱已修復）
- 2026-12-06 起 LivingRoomNew 呼叫 LivingRoomWaterNew5()（GF2.py:601），最後交付版 12-06 12:42 單跑已看到確認事件；12-07 早輪排程 ok=True already=False 為觀察第 1 天。
- 晉升追蹤列在 STATE.md（晉升追蹤表 LivingRoomWaterNew5）；連續 5 個排程日 live 確認後走規則 11 晉升收尾（移除 New~New4、正名、拿掉測試碼），屆時本 item 一併結案。
- 本 item 依賴的稀有情境（鎖頭分支、倒數剩 1 天後獎勵、面板未關）尚待自然發生才能 live 驗證，發生時對照本 item 逐輪表。


觀察檢查：起算=2026-12-07 天數=5 事件=WaterNew5_Result.ok=True

## 2026-12-11 晉升收尾（規則 11，/game-fix --all gf2）
- 觀察 12-07～12-11 連續 5 天 `WaterNew5_Result ok=True`（observation-check 5/5）。已移除舊 `LivingRoom`、`LivingRoomWaterNew`～`New4`；`LivingRoomNew`→`LivingRoom`、`LivingRoomWaterNew5`→`LivingRoomWater`。log 文字（`Start (New)`、`WaterNew5_Result`）維持不變以免斷觀察與完成標記。舊 GF2.py 封存 `\\192.168.14.14\OldData\gf2-promotion-20261211\`。
- 最後交付版單跑（14:04–14:13）：`Invite locked`、`Water verified try 1`、`Result ok=True`、`Water end`、`Break room end`、ExitAPP＋鎖已刪。
- 狀態：已晉升。
