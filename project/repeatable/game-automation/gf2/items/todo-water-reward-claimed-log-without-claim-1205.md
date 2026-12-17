# 澆花 `Reward claimed` 沒東西可領也照印

建立：2026-12-05（`/game-log-review GF2`）。狀態：待 `/game-fix`。

## 事實
- `GF2.py` `LivingRoomWaterNew4._Reward`（約 915-931）：只要 `1793420300005.png` 出現就點、接 `GetRewardClick()`、寫 `Reward claimed`；沒有任何領到東西的確認。
- 12-05 07:37:55 印 `Reward claimed`，但左下倒數 12-04「6天」→ 12-05「5天」（正常遞減），截圖上沒有可領取。

## 影響
- 這行 log 不能當「有領到」的證據；查漏領要看 `WaterVerifyOk` 截圖左下。

## 做法（提案，未實作）
- 與 `todo-water-reward-unclaimed-after-morning-pour-1126.md` 同一個新版函式一起處理：依畫面上實際領取結果寫 log（出現獲得道具畫面＝claimed，否則＝nothing to claim）。
- 驗證：需要一次有可領、一次沒可領的實跑畫面。有可領的畫面長相目前沒有存圖，要先蒐集。

## 2026-12-05 晚輪追加（/game-log-review GF2 第二次）
- 20:42:56 又印 `Reward claimed`；6 秒後 `Detail\204302_WaterVerifyOk.png` 左下「再澆灌5天可領取」（與早輪同值，沒有可領）。同日第 2 次。

## 2026-12-06 /game-log-review gf2
- 12-05 23:22 單跑 `Detail\232205_RewardClaimable.png`：種植獎勵三列全「未達成」（7天 2/7、30天 5/30、60天 35/60），`1793420300005.png`（預設相似度）仍命中。這張樣板只能證明「鈕在」，不能證明「可領」。
- 同次單跑 `WaterNew5` 依獲得道具畫面判斷，寫 `Reward claim clicked, no item popup` ×2，沒有誤寫 claimed（本 item 提案的行為，未接主流程）。
- 12-06 07:08:28 正式輪（`WaterNew4`）又寫 `Reward claimed`；New4 點完不確認就寫，與上述同型，不能當有領到。

## 2026-12-06 11:40 /game-fix
- `LivingRoomNew` 休息室澆水已由 `LivingRoomWaterNew4()` 改為 `LivingRoomWaterNew5()`（`GF2.py:601`，語法 OK）。待單跑最終版確認（規則 7），確認後進晉升觀察（規則 11：連續 5 個排程日）。
- 12:42 單跑最終版（已接進 `LivingRoomNew`）：`WaterNew5_Result ok=True already=True harvest=False`，Reward 兩次都是 `Reward claim clicked, no item popup`（未達成時不誤報 `Reward claimed`），ExitAPP 完成、鎖放。已加 STATE 晉升追蹤列；本 item 的誤報問題以 New5 解決，改由晉升觀察接手。

## 2026-12-07 /game-log-review gf2：誤判原因查到（未改程式）
- 「一鍵領取」樣板 `1793420300005.png`（110x36）命中的不是按鈕，是面板後面左下角的「天可領取」字樣（「再澆灌3天可領取」）。
- 離線全畫面比對（同 CCOEFF_NORMED，非 SikuliX 本體）：`200441_RewardClaimable` 0.741、`200521_RewardClaimable` 0.753、`200501_RewardNoItemPop` 0.795，位置都是 (235,954)；高於預設 0.70。面板區域內最高只有 0.644。
- 後果：沒東西可領時也去點那行字、再等 14 秒獲得道具，每輪兩次（今晚 20:04:42→20:05:02、20:05:21→20:05:41，約各 20 秒）。舊版寫的假 `Reward claimed` 同一個來源。
- 修法建議（走 /game-fix）：該樣板改 `Pattern(...).similar(0.90)`（誤命中最高 0.795；樣板取自真按鈕）。沒有可領狀態的存圖，真按鈕分數未實測；可領時要看到 `Reward claimed` 才算驗證。

## 2026-12-09 /game-fix --all gf2：已改（待驗證，不宣稱已修）
- `GF2.py` `LivingRoomWaterNew5._Reward`：`1793420300005.png` 的 `exists` 與 `pic_click` 改 `Pattern(...).similar(0.90)`（誤命中最高 0.795，見 12-07）。快照 `D:\GameKnownGood\GF2\2026-12-09_1416`；Jython compile 通過。
- 離線再比對三張存圖：誤命中位置 (235,954) 為 0.741／0.755／0.795，面板內最高 0.644——都低於 0.90，所以「不可領」時新版不會再點左下那行字、直接寫 `Reward nothing to claim`（省約 40 秒／輪）。
- 未驗證：「真的可領」畫面下真按鈕分數沒有樣本（預計 12-10 前後 7 天獎勵可領）。驗證條件：可領那輪 log 出現 `Reward claimed`（不是 `nothing to claim`）；若可領卻寫 `nothing to claim`，把門檻降到 0.85 並重驗。

## 2026-12-09 simply-check 後更正
- 上節的 0.90 改動已還原（0.90 與「降到 0.85」都沒有使用者原話出處；真按鈕分數未量測）。正式碼回到預設相似度。誤命中證據（0.741／0.755／0.795 在 (235,954)）保留；門檻數字待使用者裁示。

## 2026-12-09 使用者裁示後重做
- 使用者答 AskUserQuestion「提高比對門檻 (Recommended)」（選項內容：領取鈕相似度 0.90，誤點最高 0.795；可領那天看 log 驗證，漏領就退回）。據此 `LivingRoomWaterNew5._Reward` 兩處改 `Pattern("1793420300005.png").similar(0.90)`，Jython compile 通過，未 live 驗證。
- 驗證：下次可領那輪 log 要出現 `Reward claimed`；若可領卻寫 `nothing to claim`＝漏領，退回預設相似度。

## 2026-12-10 早輪 live 證據（/game-log-review gf2，唯讀）
- 10:08:30 `Reward nothing to claim`（澆水前）→ 10:09:00 `Water verified try 1` → 10:09:06 截圖 `Detail\100906_RewardClaimable.png`（0.90 改動後新增的截圖）→ 10:09:12 `Reward claimed` → 10:09:29 `WaterNew5_Result ok=True already=False harvest=False`。
- 截圖畫面：種植獎勵視窗，「累積澆灌7天（7/7）」旁有可點的「領取」鈕，30 天、60 天為「未達成」。即這輪確實有可領獎勵，且 0.90 門檻下有偵測到、log 出現 `Reward claimed`，沒有「可領卻說 nothing to claim」。
- 缺口：沒有點擊後的畫面，無法證明「領取」鈕點下後獎勵真的入帳（鈕消失）。依 12-05 item 規則：不稱已修復。下次可領日（累積澆灌 30 天，約 20 天後）再看，或在下次修時補一張點後截圖。

## 2026-12-11 /game-fix --all gf2 收尾
- 本 item 的誤報（沒東西可領也印 `Reward claimed`）由 `LivingRoomWater`（原 New5，依獲得道具畫面判斷、`similar(0.90)`）取代；舊 New4 已於 12-11 隨晉升移除。12-10 早輪 live 看到可領時 `Reward claimed`、不可領時 `Reward nothing to claim`，12-11 單跑兩次皆 `nothing to claim` 路徑正常。
- 缺口維持：點「領取」後獎勵入帳（鈕消失）沒有畫面證據；下次可領日（累積澆灌 30 天，約 12-30 前後）補一張點後截圖再結案。

## 2026-12-13 /game-fix --all gf2
- 早輪 08:06:42 `WaterNew5_Result ok=True already=False harvest=False`。點「領取」後的畫面證據仍缺，下次可領日約 12-30。不改程式。
