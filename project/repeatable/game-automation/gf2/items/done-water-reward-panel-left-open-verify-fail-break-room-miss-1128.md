# 11-28 晚輪澆水：種植獎勵面板被留在畫面上，澆灌驗證失敗 5 次（ok=False），之後進休息室又連 Failed 2 次

建立：2026-11-28 22:2x（`/game-log-review gf2`）。狀態：未結案，只有事實；review 不改程式。與早輪調度室 item（`todo-livingroom-operations-claim-notfound-no-send-rerun-1128.md`）是不同症狀，分開記。

## 事實（來源：主 log、Detail log、Detail 截圖 `193328_WaterVerifyNotY.png`、`193340_1793420300003.p.png`、`193458_LivingRoomF3Not.png`、`193509_*.png`、`193538_*.png`；原始碼 `GF2.py` `LivingRoomWaterNew4` 第 881~986 行）
- 晚輪 19:25:04 起、20:13:42 結束（約 48.6 分）。
- 19:33:14 Detail `Found 1793600000002.png`（左下禮物圖示）→ 主 log 19:33:16 `Reward panel not open`、19:33:20 `Invite button not found`。
- 19:33:28 截圖 `WaterVerifyNotY`：畫面上其實開著「種植獎勵」面板，三項皆「未達成」（累積澆灌 7 天 2/7、30 天 28/30、60 天 28/60），沒有領取鈕。
- 之後 `1793420300003.png` 在 19:33:40、19:33:59、19:34:19、19:34:39 各 wait Failed 一次，驗證 5 次皆 `verify failed`，19:34:48 `WaterNew4_Result ok=False already=False`。19:33:40 起每張截圖都還是同一個面板。
- 19:34:58 截圖 `LivingRoomF3Not`（函式尾 ESC 之後）：面板已關，但仍停在澆灌場景；左下寫「再澆灌2天可領取」，澆灌鈕為灰色 1/1（今天已澆過），盛放值 52。
- 19:35:09（`1767585456836.png`）、19:35:38（`1767585524934.png`）進休息室兩次 wait Failed，兩張截圖都仍在澆灌場景；19:35:56 起才找到（Found `1767586701821.png`）、19:36:09 `Break room end`。
- 對照早輪兩次（06:31:08、07:37:05 也 Found 禮物圖示）：`1793420300005.png` 都 Found（有可領取）→ `Reward claimed`，面板有被處理；`1767585456836.png` 都立刻 Found。
- 原始碼：`_Reward()` 在 `1793420300005.png` 找不到時只記 `Reward panel not open` 就返回，沒有關面板；函式尾只送一次 ESC。`_Pour()` 的 `state[\"already\"]` 在第一次驗證失敗後被設回 False（第 974 行），所以 log 的 `already=False` 是被重設後的值，不能用來判斷當時有沒有澆過。

## 推論（有截圖支撐）
- 這次的「失敗」是畫面上疊著沒有領取鈕的獎勵面板，擋住澆灌／驗證；遊戲本身當天已澆過（澆灌鈕 1/1 灰色，早輪兩次都 `Water verified`）。對遊戲成果無損，影響是 log 出現假失敗與時間。
- 時間成本：澆水 19:32:38→19:34:52 約 2.2 分，加上休息室進入失敗到恢復 19:34:52→19:36:09 約 1.3 分；合計約 3.5 分（早輪同段約 2 分）。

## 不能說
- 不能說這是新壞掉：沒有更早的晚輪樣本比對（本 item 之前只有早輪有畫面證據）。
- 不能說「Reward panel not open」是設計成這樣：log 字樣與畫面（面板其實開著）不符，是事實；為何當初把「找不到領取鈕」記成「面板沒開」沒有出處。

## 附帶事實（盛放值 52，11-28 截圖）
- 邀請鈕寫「盛放值達60可邀請」且帶鎖；早輪 `Invite pick screen not open` 與此一致，不是失敗。11-27 盛放值約 48、`Invite confirmed` 成功（OPERATION-DETAILS 已記），所以門檻看來是逐段（45→60）。下一檔 60 以每天 +4 推算約 11-30（推算，非證據）。
- 獎勵面板顯示累積澆灌 30 天 28/30、60 天 28/60，「再澆灌2天可領取」→ 30 天獎勵預計 11-30 可領（與 `todo-water-reward-unclaimed-after-morning-pour-1126.md` 的 11-30 自然事件檢查一致）。

## 後續
- 要處理走 `/game-fix gf2`。
## 2026-11-29 21:5x /game-log-review gf2（再現：獎勵面板未開／邀請鈕找不到 → 驗證失敗，早輪）
- 11-29 早輪 06:46:49 Detail 找到禮物鈕 `1793600000002.png`（0.8），06:46:51 `Reward panel not open`，06:46:55 `Invite button not found`，06:47:27 `Water verify failed try 1, retry`，06:47:45 `Water verified try 2`（`ok=True already=False`）。與 11-28 晚輪同一段流程、同一串 log 序列，這是第二次出現；多花約 50 秒，第 2 次自己恢復，沒有後果。
- 該段 Detail 無對應截圖（`WaterVerifyNotYet` 檔未見），不能確認這次畫面上是否也是獎勵面板未關；只能說 log 序列與 11-28 相同。
- 晚輪 18:49:07 `Reward claimed`（累積 30 天獎勵，與 11-30 推算只差約 1 天，推算不準，非證據）→ `Invite pick screen not open` → `Water verified try 1`（`already=True`），無延誤。
- 不能說：不能說成因同 11-28（早輪無截圖）；不能說已修。要處理走 `/game-fix gf2`。

## 2026-12-02 10:2x /game-log-review gf2（再現：早輪）
- 12-02 08:50:31 `Reward claimed`、08:50:34 `Invite button not found`，之後驗證 try 1～5 全失敗（08:51:10/51:32/51:55/52:16/52:36），倒水鈕 `1793420300003.png` 每次 Failed，08:52:36 `WaterNew4_Result ok=False`，08:52:39 `Water end`、08:54:02 `Break room end`（休息室有進入並結束）。
- 畫面：Detail `085108_WaterVerifyNotY.png`、`085235_WaterVerifyNotY.png` 顯示「獲得道具／已達等級上限」獎勵彈窗仍在畫面上（彈窗從未被關），與 11-28/11-29 同一型態（彈窗擋住）。11-30、12-01 無此現象，12-02 再現。
- 影響：多花約 2 分；澆水本日 `ok=False`（是否已澆水未驗證）。
- 不能說：不能說成因；不能說已修。要處理走 `/game-fix gf2`。

## 2026-12-02 23:5x /game-log-review GF2（晚輪）
- 20:07:44 `Invite button not found`→驗證 try 1 失敗→20:08:16 try 2 通過。截圖 `200751_WaterVerifyNotY.png`：「種植獎勵」面板仍開著（盛放值 68/90；7天 6/7、30天 2/30、60天 32/60）。
- 本日早輪 try 1～5 全失敗那段（08:50:31～08:52:36）與另一 session 的 claude-in-chrome 呼叫（至 08:50:40）部分重疊；晚輪 20:07 沒有該類呼叫，同樣出現面板未關，所以橫幅不能解釋全部。

## 2026-12-03 07:32 再現（/game-log-review gf2）
- R2 07:32:27 `Invite button not found`，07:32:35 澆水驗證 try 1 失敗；`Detail\073234_WaterVerifyNotY.png`（已開圖）：「種植獎勵」面板仍開著（7/7 已打勾）。07:33:00 try 2 通過（`073300_WaterVerifyOk.png`，依檔名與 log）。

## 2026-12-04 補證據
- `Reward claimed` 不代表畫面已關：12-03 07:32 截圖種植獎勵面板仍開、12-02 08:50 停在「獲得道具」。`Reward panel not open` 也可能面板晚開（11-28 19:33、12-02 20:07 截圖面板開著）。逐輪表見 `todo-water-invite-locked-detect-log-and-skip-1204.md`。


## 2026-12-07 /game-fix --all gf2：已由 LivingRoomWaterNew5 接進主流程承接（觀察中，不稱已修復）
- 2026-12-06 起 LivingRoomNew 呼叫 LivingRoomWaterNew5()（GF2.py:601），最後交付版 12-06 12:42 單跑已看到確認事件；12-07 早輪排程 ok=True already=False 為觀察第 1 天。
- 晉升追蹤列在 STATE.md（晉升追蹤表 LivingRoomWaterNew5）；連續 5 個排程日 live 確認後走規則 11 晉升收尾（移除 New~New4、正名、拿掉測試碼），屆時本 item 一併結案。
- 本 item 依賴的稀有情境（鎖頭分支、倒數剩 1 天後獎勵、面板未關）尚待自然發生才能 live 驗證，發生時對照本 item 逐輪表。


觀察檢查：起算=2026-12-07 天數=5 事件=WaterNew5_Result.ok=True

## 2026-12-11 晉升收尾（規則 11，/game-fix --all gf2）
- 觀察 12-07～12-11 連續 5 天 `WaterNew5_Result ok=True`（observation-check 5/5）。已移除舊 `LivingRoom`、`LivingRoomWaterNew`～`New4`；`LivingRoomNew`→`LivingRoom`、`LivingRoomWaterNew5`→`LivingRoomWater`。log 文字（`Start (New)`、`WaterNew5_Result`）維持不變以免斷觀察與完成標記。舊 GF2.py 封存 `\\192.168.14.14\OldData\gf2-promotion-20261211\`。
- 最後交付版單跑（14:04–14:13）：`Invite locked`、`Water verified try 1`、`Result ok=True`、`Water end`、`Break room end`、ExitAPP＋鎖已刪。
- 狀態：已晉升。
