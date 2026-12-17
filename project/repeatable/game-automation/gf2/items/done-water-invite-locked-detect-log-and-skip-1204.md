# 澆花邀請鈕鎖住時：log 印得像失敗，且每輪白點約 40 秒

建立：2026-12-04（由 `done-water-invite-locked-below-45-log-ambiguous-1126.md` 拆出）。狀態：待 `/game-fix`。

## 事實
- `GF2.py` `LivingRoomWaterNew4._Invite`：找到邀請鈕就點，最多三次、每次等選人畫面 8 秒；鎖住時寫 `Invite pick screen not open`。
- 11-24～12-03 這行 19 筆全部是鎖頭（明細見上述 done item）。
- 耗時：12-03 18:50:08 `Reward claimed` → 18:50:48 `not open`，約 40 秒。

## 做法（提案，未實作）
- 另建 `_Invite` 新版：先比對鎖頭圖示（樣板從既有鎖頭截圖裁），看到鎖就寫 `Invite locked`、不點；沒鎖走原本流程。
- 效果：`not open` 之後只代表真失敗；鎖住的輪次省約 40 秒（加到 `todo-longterm-speedup-total-runtime.md`）。

## 驗證條件
- 樣板可先用既有截圖離線比對（鎖頭圖要中、11-27 可邀請畫面不中）。
- live：目前這株盛放值 76，12-04 06:26 邀請後截圖已沒有邀請鈕；鎖頭分支要等下一株（盛放值低於 45）才跑得到。
- 推測（非證據）：這株後續輪次會印 `Invite button not found`（鈕已消失）；下次 review 對 12-04 晚輪核對，若成立，新版要把這情況也寫清楚。

## 2026-12-04 追查 `Invite button not found`（使用者：「明明發現有不知道的，還默默放過」）
取代上面的「推測」與「要等下一株低於 45」。

### 正常情況（鈕本來就沒有）
- 紫陽花 11-11 13:51 `Invite confirmed`（最後一次）後，11-11 14:43～11-14 18:50 都印 `not found`；`063125`／`185031_WaterVerifyOk.png`（11-14）盛放值 88、沒有邀請鈕。番茄 12-04 起同此狀態。

### 異常情況：鈕應該在卻沒找到（同輪澆水第一次驗證失敗）
| 時間 | 領獎 log | 驗證失敗截圖 |
|---|---|---|
| 11-28 19:33 | Reward panel not open | 種植獎勵面板開著 |
| 12-02 20:07 | Reward panel not open | 種植獎勵面板開著 |
| 12-03 07:32 | Reward claimed | 種植獎勵面板開著 |
| 12-02 08:50 | Reward claimed | 「獲得道具」畫面開著 |
| 11-20 06:11 | Reward panel not open | 正常場景、鎖住的鈕看得到 |
| 11-29 06:46 | Reward panel not open | 同上 |
| 11-24 06:28 | Reward claimed | 同上 |
- 後三輪：截圖是約 30 秒後拍的，`not found` 當下畫面沒有留圖，原因無法從現有證據判定。
- 七輪當時盛放值都未到下一門檻，目前沒有因此漏邀。若發生在解鎖當輪，會延到下一輪。
- 未查：11-05～11-13 開發期間的其他 `not found`／`still open`（舊版函式）。

### 併入同一個新版 `_Invite` 的做法
- 找不到鈕時當下截圖存檔，下次發生就能判定後三輪那種情況。
- 領獎面板／獲得道具沒關的部分屬 `todo-water-reward-panel-left-open-verify-fail-break-room-miss-1128.md`。

### 鎖頭分支何時能實跑
- 新植物一種下就低於 15（鎖住）。番茄 12-04 為 76，+4/天約 12-08 可收穫（推算）；程式只略過收穫（11-15 裁示），收穫換株後就能實跑。

## 2026-12-05 /game-log-review GF2：「過 75 後 not found 正常」核對成立
- 12-04 晚輪 19:04:11、12-05 早輪 07:37:59 皆 `Invite button not found`；截圖盛放值 76／80、無邀請鈕、澆灌驗證成功。


## 2026-12-07 /game-fix --all gf2：已由 LivingRoomWaterNew5 接進主流程承接（觀察中，不稱已修復）
- 2026-12-06 起 LivingRoomNew 呼叫 LivingRoomWaterNew5()（GF2.py:601），最後交付版 12-06 12:42 單跑已看到確認事件；12-07 早輪排程 ok=True already=False 為觀察第 1 天。
- 晉升追蹤列在 STATE.md（晉升追蹤表 LivingRoomWaterNew5）；連續 5 個排程日 live 確認後走規則 11 晉升收尾（移除 New~New4、正名、拿掉測試碼），屆時本 item 一併結案。
- 本 item 依賴的稀有情境（鎖頭分支、倒數剩 1 天後獎勵、面板未關）尚待自然發生才能 live 驗證，發生時對照本 item 逐輪表。


觀察檢查：起算=2026-12-07 天數=5 事件=WaterNew5_Result.ok=True

## 2026-12-11 晉升收尾（規則 11，/game-fix --all gf2）
- 觀察 12-07～12-11 連續 5 天 `WaterNew5_Result ok=True`（observation-check 5/5）。已移除舊 `LivingRoom`、`LivingRoomWaterNew`～`New4`；`LivingRoomNew`→`LivingRoom`、`LivingRoomWaterNew5`→`LivingRoomWater`。log 文字（`Start (New)`、`WaterNew5_Result`）維持不變以免斷觀察與完成標記。舊 GF2.py 封存 `\\192.168.14.14\OldData\gf2-promotion-20261211\`。
- 最後交付版單跑（14:04–14:13）：`Invite locked`、`Water verified try 1`、`Result ok=True`、`Water end`、`Break room end`、ExitAPP＋鎖已刪。
- 狀態：已晉升。
